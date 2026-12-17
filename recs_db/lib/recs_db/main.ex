defmodule RecsDb.Main do
  def main(argv) do
    # docs/knowledge-base/the-main-function-an-escript-of-mixs-calls-cannot-take-an-argument-that-is-not-utf-8-unless-the-projects-language-is-erlang.org: The main function an escript of Mix's calls cannot take an argument that is not UTF-8, unless the project's language is :erlang
    Kernel.CLI.run(fn _ -> answer(argv) end)
  end

  # UI-122: The reply recs-db gives when the service cannot be reached or fails
  # UI-126: The reply recs-db gives when it is called wrongly
  # IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db
  defp answer(argv) do
    {service, argv} = argv |> Enum.map(&as_given/1) |> service()
    {code, out} = RecsDb.CLI.run(argv, &RecsDb.HTTP.request(service, &1, &2, &3))
    write(if(code in [0, 1], do: :stdio, else: :stderr), out)
    System.halt(code)
  end

  # UI-122: The reply recs-db gives when the service cannot be reached or fails
  # UI-126: The reply recs-db gives when it is called wrongly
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

    case :file.open(~c"/dev/stdout", [:append, :raw, :binary]) do
      {:ok, device} -> raw_write(device, out)
      {:error, _} -> IO.write(:stdio, out)
    end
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

  # UI-122: The reply recs-db gives when the service cannot be reached or fails
  # UI-126: The reply recs-db gives when it is called wrongly
  # docs/knowledge-base/the-main-function-an-escript-of-mixs-calls-cannot-take-an-argument-that-is-not-utf-8-unless-the-projects-language-is-erlang.org: The main function an escript of Mix's calls cannot take an argument that is not UTF-8, unless the project's language is :erlang
  defp as_given({_, read, rest}), do: as_given(read) <> rest

  # UI-122: The reply recs-db gives when the service cannot be reached or fails
  # UI-126: The reply recs-db gives when it is called wrongly
  defp as_given(value) do
    # docs/knowledge-base/the-vm-reads-each-argument-and-environment-variable-as-latin-1-where-the-locale-is-not-utf-8.org: The VM reads each argument and environment variable as Latin-1 where the locale is not UTF-8
    :unicode.characters_to_binary(value, :utf8, :file.native_name_encoding())
  end

  defp service(argv) do
    # UI-122: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    case Enum.split_while(argv, &(&1 != "--service" and not String.starts_with?(&1, "--service="))) do
      {before, ["--service=" <> url | rest]} -> {url, before ++ rest}
      {before, ["--service", url | rest]} -> {url, before ++ rest}
      _ -> {recs_service(), argv}
    end
  end

  # UI-122: The reply recs-db gives when the service cannot be reached or fails
  defp recs_service do
    # docs/knowledge-base/where-the-locale-is-utf-8-the-vm-reads-the-byte-e9-of-an-environment-variable-as-it-reads-c3-a9-and-proc-self-environ-holds-the-bytes-given.org: Where the locale is UTF-8, the VM reads the byte E9 of an environment variable as it reads C3 A9, and /proc/self/environ holds the bytes given
    with {:ok, held} <- File.read("/proc/self/environ"),
         "RECS_SERVICE=" <> address <- held |> :binary.split(<<0>>, [:global]) |> Enum.find(&String.starts_with?(&1, "RECS_SERVICE=")) do
      address
    else
      _ -> as_given(System.get_env("RECS_SERVICE", "http://127.0.0.1:4790"))
    end
  end
end
