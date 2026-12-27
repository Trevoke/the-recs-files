defmodule RecsDb.Main do
  # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
  def binary do
    {:ok, _} = Application.ensure_all_started(:recs_db)
    Kernel.CLI.run(fn _ -> :init.get_plain_arguments() |> Enum.map(&bytes/1) |> main() end)
  end

  # docs/knowledge-base/init-get-plain-arguments-gives-an-argument-that-is-not-utf-8-as-a-tuple-where-the-vm-reads-names-as-utf-8-and-elixirs-command-line-ends-on-it.org: init:get_plain_arguments gives an argument that is not UTF-8 as a tuple where the VM reads names as UTF-8, and Elixir's command line ends on it
  defp bytes({_, read, rest}), do: List.to_string(read) <> rest
  defp bytes(argument), do: List.to_string(argument)

  # UI-151: The reply recs-db gives when the service cannot be reached or fails
  # UI-169: The reply recs-db gives when it is called wrongly
  # IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db
  def main(argv) do
    {service, argv} = argv |> Enum.map(&as_given/1) |> service()
    {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3), &folder/0, fn -> place(service) end)
    write(if(code in [0, 1], do: :stdio, else: :stderr), out)
    System.halt(code)
  end

  # UI-151: The reply recs-db gives when the service cannot be reached or fails
  # UI-169: The reply recs-db gives when it is called wrongly
  # IO-182 §2, §3: Exit statuses and streams of recs-db
  defp write(:stderr, out) do
    # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
    :ok = :io.setopts(:standard_error, encoding: :latin1)
    IO.binwrite(:stderr, out)
  end

  defp write(:stdio, out) do
    # docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org: A raw file on /dev/stdout gives the cause of a failed write, which IO.write hides behind :terminated
    # docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org: Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in
    if reading_alone?(), do: not_written(:ebadf)

    case standard_output([:append, :raw, :binary]) do
      {:ok, device} -> raw_write(device, out)
      {:error, _} -> IO.write(:stdio, out)
    end
  end

  # IO-182 §0, §1: Exit statuses and streams of recs-db
  # docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org: Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in
  defp standard_output(modes) do
    if File.regular?("/dev/stdout"), do: :prim_file.file_desc_to_ref(1, modes), else: :file.open(~c"/dev/stdout", modes)
  end

  defp reading_alone? do
    # docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org: Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in
    with {:ok, info} <- File.read("/proc/self/fdinfo/1"),
         [_, flags] <- Regex.run(~r/^flags:\s*([0-7]+)$/m, info) do
      rem(String.to_integer(flags, 8), 4) == 0
    else
      _ -> false
    end
  end

  defp raw_write(device, out) do
    case :file.write(device, out) do
      :ok -> :ok
      {:error, :epipe} -> :ok
      {:error, reason} -> not_written(reason)
    end
  end

  defp not_written(reason), do: raise(File.Error, reason: reason, action: "write", path: "/dev/stdout")

  # UI-151 §2, §3, §4, §5, §6: The reply recs-db gives when the service cannot be reached or fails
  # UI-169: The reply recs-db gives when it is called wrongly
  defp as_given(value) do
    # docs/knowledge-base/the-vm-reads-each-argument-and-environment-variable-as-latin-1-where-the-locale-is-not-utf-8.org: The VM reads each argument and environment variable as Latin-1 where the locale is not UTF-8
    if :file.native_name_encoding() == :latin1, do: :unicode.characters_to_binary(value, :utf8, :latin1), else: value
  end

  # BR-266 §1: --service names the service's place for one call of recs-db
  defp service(argv) do
    case Enum.split_while(argv, &(&1 != "--service" and not String.starts_with?(&1, "--service="))) do
      {before, ["--service=" <> url | rest]} -> {url, before ++ rest}
      {before, ["--service", url | rest]} -> {url, before ++ rest}
      _ -> {nil, argv}
    end
  end

  # UC-304 §1, §2c: Send a proposal
  defp ask(service, method, path, body) do
    with {:ok, service} <- place(service), do: RecsDb.HTTP.request(service, method, path, body)
  end

  # BR-259 §1, §4: A committed file names another place for a system's service
  # BR-266 §1, §2, §3: --service names the service's place for one call of recs-db
  defp place(nil), do: Process.get(:place) || tap(RecsDb.Place.place(folder()), &Process.put(:place, &1))
  defp place(service), do: RecsDb.Place.named(service)

  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
  defp folder, do: as_given(File.cwd!())
end
