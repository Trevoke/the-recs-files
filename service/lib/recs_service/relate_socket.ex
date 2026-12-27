defmodule RecsService.RelateSocket do
  def send({transport, socket}, bytes), do: transport.send(socket, bytes)
  def close({transport, socket}), do: transport.close(socket)

  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: Boltx 0.0.6 cuts a datetime to six digits as it reads a row, and hands each row whole to the socket module of its client first
  def recv({transport, socket}, length, timeout) do
    with {:ok, bytes} <- transport.recv(socket, length, timeout),
         {:ok, message} <- if(length > 2, do: whole(transport, socket, timeout, bytes, []), else: {:ok, bytes}),
         do: {:ok, versions_as_strings(message)}
  end

  # docs/knowledge-base/bolt-gives-a-message-longer-than-65535-bytes-in-more-than-one-chunk-and-boltx-0-0-6-reads-one.org: Bolt gives a message longer than 65,535 bytes in more than one chunk, and Boltx 0.0.6 reads one
  defp whole(transport, socket, timeout, read, before) do
    held = byte_size(read) - 2

    case read do
      <<_::binary-size(^held), 0, 0>> ->
        {:ok, IO.iodata_to_binary([before, read])}

      <<chunk::binary-size(^held), size::16>> ->
        with {:ok, more} <- transport.recv(socket, size + 2, timeout), do: whole(transport, socket, timeout, more, [before, chunk])
    end
  end

  # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a row as its length
  defp versions_as_strings(<<0xB1, 0x71, values::binary>> = message) do
    if binary_part(message, byte_size(message), -2) == <<0, 0>>, do: walk(values, <<0xB1, 0x71>>), else: message
  end

  defp versions_as_strings(message), do: message

  defp walk(<<0, 0>>, walked), do: walked <> <<0, 0>>

  defp walk(<<0xB3, 0x49, rest::binary>>, walked) do
    {seconds, after_seconds} = integer(rest)
    {nanoseconds, after_nanoseconds} = integer(after_seconds)
    {_offset, after_offset} = integer(after_nanoseconds)

    case DateTime.from_unix(seconds) do
      {:ok, time} -> walk(after_offset, walked <> string(version(time, nanoseconds)))
      {:error, _} -> walk(rest, walked <> <<0xB3, 0x49>>)
    end
  end

  defp walk(values, walked) do
    size = size(values)
    <<value::binary-size(^size), rest::binary>> = values
    walk(rest, walked <> value)
  end

  defp size(<<0x8::4, length::4, _::binary>>), do: 1 + length
  defp size(<<0xD0, length, _::binary>>), do: 2 + length
  defp size(<<0xD1, length::16, _::binary>>), do: 3 + length
  defp size(<<0xD2, length::32, _::binary>>), do: 5 + length

  defp size(<<0xB::4, _::4, _::binary>>), do: 2
  defp size(<<0xDC, _::binary>>), do: 3
  defp size(<<0xDD, _::binary>>), do: 4

  defp size(<<0xC8, _::binary>>), do: 2
  defp size(<<0xC9, _::binary>>), do: 3
  defp size(<<0xCA, _::binary>>), do: 5
  defp size(<<marker, _::binary>>) when marker in [0xC1, 0xCB], do: 9

  defp size(<<marker, _::binary>>) when marker in [0xD4, 0xD8], do: 2
  defp size(<<marker, _::binary>>) when marker in [0xD5, 0xD9], do: 3
  defp size(<<marker, _::binary>>) when marker in [0xD6, 0xDA], do: 5

  defp size(_), do: 1

  defp integer(<<0xC8, n::signed-8, rest::binary>>), do: {n, rest}
  defp integer(<<0xC9, n::signed-16, rest::binary>>), do: {n, rest}
  defp integer(<<0xCA, n::signed-32, rest::binary>>), do: {n, rest}
  defp integer(<<0xCB, n::signed-64, rest::binary>>), do: {n, rest}
  defp integer(<<n::signed-8, rest::binary>>), do: {n, rest}

  defp version(time, nanoseconds) do
    fraction = nanoseconds |> Integer.to_string() |> String.pad_leading(9, "0")
    "#{time |> DateTime.to_naive() |> NaiveDateTime.to_iso8601()}.#{fraction}Z"
  end

  defp string(text), do: <<0xD0, byte_size(text), text::binary>>
end
