defmodule RecsService.Fetch do
  @connects_within 30_000
  @silent_for 60_000

  # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
  # UI-153: The reply the service gives when it fetches what its binary does not carry
  def fetch!(%{name: name} = pinned, folder, opts \\ []) do
    # UI-158 §14: The reply the service gives when a start fails
    with {:error, why} <- other_than(pinned, folder), do: not_fetched!(name, pinned.address, why)

    IO.binwrite(:stderr, "the service is fetching #{name} before it starts: #{round(pinned.size / 1_000_000)} MB\n")
    silent_for = Keyword.get(opts, :silent_for, @silent_for)

    case in_part(folder, &whole(pinned, &1, folder, silent_for)) do
      :ok ->
        :ok

      # UI-158 §15: The reply the service gives when a start fails
      {:error, address, :checksum} ->
        raise ArgumentError, "#{name}, fetched from #{address}, does not have the checksum this release carries"

      {:error, address, why} ->
        not_fetched!(name, address, why)

      {:error, why} ->
        not_fetched!(name, pinned.address, why)
    end
  end

  # UI-158 §14: The reply the service gives when a start fails
  defp not_fetched!(name, address, why), do: raise(ArgumentError, "#{name} could not be fetched from #{address}: #{why}")

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  defp other_than(pinned, folder) do
    with {:ok, [_ | _]} <- File.ls(folder),
         false <- File.regular?(Path.join(folder, pinned.holds)) do
      {:error, "#{folder} holds something other than #{pinned.called}"}
    else
      _ -> :ok
    end
  end

  defp whole(pinned, part, folder, silent_for) do
    fetched = Path.join(part, "unpacked")

    with :ok <- named(File.mkdir(fetched), fetched),
         :ok <- into(fetched, pinned, part, silent_for),
         :ok <- write_through(fetched) do
      put(fetched, folder, pinned.holds)
    end
  end

  defp into(fetched, %{files: files, address: address}, _part, silent_for) do
    folder = Path.join(fetched, "files")

    with :ok <- named(File.mkdir(folder), folder) do
      Enum.reduce_while(files, :ok, fn {name, sha256}, :ok ->
        case checked(address <> name, Path.join(folder, name), sha256, silent_for) do
          :ok -> {:cont, :ok}
          refused -> {:halt, refused}
        end
      end)
    end
  end

  defp into(fetched, %{address: address, sha256: sha256}, part, silent_for) do
    packed = Path.join(part, "packed")
    with :ok <- checked(address, packed, sha256, silent_for), do: unpack(packed, fetched)
  end

  defp checked(address, path, sha256, silent_for) do
    case download(address, path, silent_for) do
      {:ok, ^sha256} -> :ok
      {:ok, _} -> {:error, address, :checksum}
      {:error, why} -> {:error, address, why}
    end
  end

  # docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
  defp in_part(folder, fun) do
    name = "partial." <> Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)
    part = Path.join(Path.dirname(folder), name)
    {:ok, held} = hold(name)

    try do
      with :ok <- named(File.mkdir_p(part), part), do: fun.(part)
    after
      File.rm_rf(part)
      :gen_tcp.close(held)
    end
  end

  defp hold(name), do: :gen_tcp.listen(0, ifaddr: {:local, <<0, "recs-service-", name::binary>>})

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  # docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
  def remove_left(folder) do
    beside = Path.dirname(folder)

    with {:ok, names} <- File.ls(beside) do
      for "partial." <> _ = name <- names, {:ok, held} <- [hold(name)] do
        File.rm_rf(Path.join(beside, name))
        :gen_tcp.close(held)
      end
    end

    :ok
  end

  defp download(address, packed, silent_for) do
    with {:ok, file} <- named(:file.open(packed, [:write, :raw, :binary]), packed) do
      options = [connect_timeout: @connects_within, ssl: ssl()]

      try do
        {:ok, request} = :httpc.request(:get, {String.to_charlist(address), []}, options, sync: false, stream: {:self, :once}, body_format: :binary)
        take(request, nil, file, packed, :crypto.hash_init(:sha256), silent_for)
      after
        :file.close(file)
      end
    end
  end

  defp take(request, from, file, packed, sha256, silent_for) do
    receive do
      {:http, {^request, :stream_start, _headers, from}} ->
        :httpc.stream_next(from)
        take(request, from, file, packed, sha256, silent_for)

      {:http, {^request, :stream, bytes}} ->
        with :ok <- named(:file.write(file, bytes), packed) do
          :httpc.stream_next(from)
          take(request, from, file, packed, :crypto.hash_update(sha256, bytes), silent_for)
        end

      {:http, {^request, :stream_end, _headers}} ->
        {:ok, sha256 |> :crypto.hash_final() |> Base.encode16(case: :lower)}

      {:http, {^request, {:error, cause}}} ->
        {:error, why(cause)}

      {:http, {^request, {{_, status, phrase}, _headers, _body}}} ->
        {:error, "#{status} #{phrase}"}
    after
      silent_for ->
        :httpc.cancel_request(request)
        {:error, why(:etimedout)}
    end
  end

  # docs/knowledge-base/httpc-looks-for-the-systems-certificates-at-each-request-http-too-and-raises-where-there-are-none-unless-it-is-given-ssl-options.org: httpc looks for the system's certificates at each request, http too, and raises where there are none, unless it is given ssl options
  defp ssl do
    :httpc.ssl_verify_host_options(true)
  rescue
    _ -> [verify: :verify_peer, cacerts: []]
  end

  # UI-158 §14: The reply the service gives when a start fails
  defp why({:failed_connect, [{:to_address, {host, _}}, {_, _, :nxdomain} | _]}), do: "no address for #{host}"
  defp why({:failed_connect, [_, {_, _, cause} | _]}), do: why(cause)
  defp why({:tls_alert, {_, said}}), do: said |> to_string() |> String.replace(~r/\s+/, " ") |> String.trim()
  defp why(:timeout), do: why(:etimedout)
  defp why(cause) when cause in [:closed, :socket_closed_remotely, {:shutdown, :server_closed}], do: why(:econnreset)
  defp why(cause) when is_atom(cause), do: to_string(:inet.format_error(cause))
  defp why(cause), do: inspect(cause)

  # docs/knowledge-base/erlang-otp-28s-zstd-and-erl-tar-unpack-leans-661-mb-archive-as-tar-does-in-under-500-mb-of-memory-where-each-file-is-gathered-in-one-binary.org: Erlang/OTP 28's zstd and erl_tar unpack Lean's 661 MB archive as tar does, in under 500 MB of memory where each file is gathered in one binary
  defp unpack(packed, unpacked) do
    with {:ok, file} <- named(:file.open(packed, [:read, :raw, :binary]), packed) do
      {:ok, context} = :zstd.context(:decompress)
      Process.put(__MODULE__, {0, ""})
      {:ok, tar} = :erl_tar.init({file, context}, :read, &answer/2)

      try do
        # UI-158 §14: The reply the service gives when a start fails
        with {:error, cause} <- :erl_tar.extract(tar, cwd: String.to_charlist(unpacked)), do: {:error, "#{unpacked}: #{:erl_tar.format_error(cause)}"}
      after
        Process.delete(__MODULE__)
        :file.close(file)
      end
    end
  end

  defp answer(:read2, {from, size}), do: read(from, size)
  defp answer(:position, {_from, {:cur, 0}}), do: {:ok, elem(Process.get(__MODULE__), 0)}

  defp answer(:position, {from, to}) do
    {at, _} = Process.get(__MODULE__)
    with {:ok, _} <- read(from, to - at), do: answer(:position, {from, {:cur, 0}})
  end

  defp read(from, size) do
    {at, held} = Process.get(__MODULE__)

    case gather(from, size, held) do
      {:error, _} = refused ->
        refused

      "" when size > 0 ->
        :eof

      held ->
        size = min(size, byte_size(held))
        <<given::binary-size(^size), left::binary>> = held
        Process.put(__MODULE__, {at + size, :binary.copy(left)})
        {:ok, given}
    end
  end

  defp gather(_from, size, held) when byte_size(held) >= size, do: held

  defp gather({file, context} = from, size, held) do
    case :file.read(file, 65_536) do
      {:ok, bytes} -> gather(from, size, decompress(context, bytes, held))
      :eof -> held
      refused -> refused
    end
  end

  defp decompress(context, bytes, held) do
    case :zstd.stream(context, bytes) do
      {:continue, more} -> held <> more
      {:continue, left, more} -> decompress(context, IO.iodata_to_binary(left), held <> more)
    end
  end

  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  # docs/knowledge-base/a-file-and-a-folder-are-written-through-to-disk-from-otp-with-file-sync-and-a-folder-is-opened-for-it-with-the-directory-mode.org: A file and a folder are written through to disk from OTP with file sync, and a folder is opened for it with the directory mode
  defp write_through(path) do
    case File.lstat(path) do
      {:ok, %{type: :directory}} ->
        with {:ok, names} <- named(File.ls(path), path),
             :ok <- Enum.reduce_while(names, :ok, &write_through_next(Path.join(path, &1), &2)),
             do: sync(path, [:directory])

      {:ok, %{type: :regular}} ->
        sync(path, [])

      {:ok, _} ->
        :ok

      refused ->
        named(refused, path)
    end
  end

  defp write_through_next(path, :ok) do
    case write_through(path) do
      :ok -> {:cont, :ok}
      refused -> {:halt, refused}
    end
  end

  defp sync(path, modes) do
    with {:ok, file} <- named(:file.open(path, [:read, :raw] ++ modes), path) do
      synced = named(:file.sync(file), path)
      :ok = :file.close(file)
      synced
    end
  end

  defp put(unpacked, folder, holds) do
    with {:ok, [one]} <- File.ls(unpacked),
         {:error, cause} <- File.rename(Path.join(unpacked, one), folder) do
      if File.regular?(Path.join(folder, holds)), do: :ok, else: named({:error, cause}, folder)
    end
  end

  defp named({:error, cause}, path), do: {:error, "#{path}: #{:file.format_error(cause)}"}
  defp named(done, _path), do: done
end
