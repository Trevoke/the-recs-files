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

  test "a datetime in a row is given as a string of its version, and the rest of the row as it came", sockets do
    # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
    # IO-211: A version file
    assert <<0xB1, 0x71, 0x92, 0xD0, 30, "2026-12-22T21:39:28.694951473Z", 0x01, 0, 0>> ==
             received(sockets, <<0xB1, 0x71, 0x92, @datetime::binary, 0x01, 0, 0>>),
           "the datetime is given as a string"
  end

  test "a row of two chunks is given whole, its datetime as a string", %{client: client, relate: relate} do
    first = <<0xB1, 0x71, 0x93, @datetime::binary, 0xD1, 4::16, "ab">>
    second = <<"cd", 0x01>>
    :ok = :gen_tcp.send(relate, [first, <<byte_size(second)::16>>, second, 0, 0])
    {:ok, given} = RelateSocket.recv({:gen_tcp, client}, byte_size(first) + 2, 5_000)

    # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
    # docs/knowledge-base/bolt-gives-a-message-longer-than-65535-bytes-in-more-than-one-chunk-and-boltx-0-0-6-reads-one.org: Bolt gives a message longer than 65,535 bytes in more than one chunk, and Boltx 0.0.6 reads one
    assert <<0xB1, 0x71, 0x93, 0xD0, 30, "2026-12-22T21:39:28.694951473Z", 0xD1, 4::16, "abcd", 0x01, 0, 0>> == given,
           "the chunks are put together, and the datetime in them is given as a string"
  end

  test "whatever is no whole row is given as it came", sockets do
    for {what, bytes} <- [
          {"a message that is no row", <<0xB1, 0x70, 0xA1, 0x81, "t", @datetime::binary, 0, 0>>},
          {"the length of a chunk, of the bytes a row starts with", <<0xB1, 0x71>>}
        ] do
      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a row as its length
      assert bytes == received(sockets, bytes), "#{what} is given as it came"
    end
  end
end
