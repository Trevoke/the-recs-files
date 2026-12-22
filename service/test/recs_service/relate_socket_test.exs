defmodule RecsService.RelateSocketTest do
  use ExUnit.Case, async: true

  alias RecsService.RelateSocket

  setup do
    {:ok, listening} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, port} = :inet.port(listening)
    {:ok, client} = :gen_tcp.connect({127, 0, 0, 1}, port, [:binary, active: false])
    {:ok, relate} = :gen_tcp.accept(listening)
    on_exit(fn -> for socket <- [client, relate, listening], do: :gen_tcp.close(socket) end)

    %{client: client, relate: relate}
  end

  defp received(%{client: client, relate: relate}, bytes) do
    :ok = :gen_tcp.send(relate, bytes)
    {:ok, given} = RelateSocket.recv({:gen_tcp, client}, byte_size(bytes), 5_000)
    given
  end

  @datetime <<0xB3, 0x49, 0xCA, 0x6B2AEE10::32, 0xCA, 0x296C1E31::32, 0x00>>

  test "a datetime in a record is given as a string of its version, and the rest of the record as it came", sockets do
    # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
    # IO-171: A version file
    assert <<0xB1, 0x71, 0x92, 0xD0, 30, "2026-12-22T21:39:28.694951473Z", 0x01, 0, 0>> ==
             received(sockets, <<0xB1, 0x71, 0x92, @datetime::binary, 0x01, 0, 0>>),
           "the datetime is given as a string"
  end

  test "whatever is no whole record is given as it came", sockets do
    for {what, bytes} <- [
          {"a message that is no record", <<0xB1, 0x70, 0xA1, 0x81, "t", @datetime::binary, 0, 0>>},
          {"the first chunk of a record of more than one", <<0xB1, 0x71, 0x92, @datetime::binary, 0xD1, 40_000::16, "a", 0x13, 0x88>>},
          {"the length of a chunk, of the bytes a record starts with", <<0xB1, 0x71>>}
        ] do
      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: A record of more than one chunk is not read
      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-record-and-hands-each-record-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a record as its length
      assert bytes == received(sockets, bytes), "#{what} is given as it came"
    end
  end
end
