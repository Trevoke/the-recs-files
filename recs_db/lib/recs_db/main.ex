defmodule RecsDb.Main do
  def main(argv) do
    {service, argv} = service(argv)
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
    case :file.open(~c"/dev/stdout", [:append, :raw, :binary]) do
      {:ok, device} -> raw_write(device, out)
      {:error, _} -> IO.write(:stdio, out)
    end
  end

  defp raw_write(device, out) do
    case :file.write(device, out) do
      :ok -> :ok
      {:error, :epipe} -> :ok
      {:error, reason} -> raise File.Error, reason: reason, action: "write", path: "/dev/stdout"
    end
  end

  defp service(argv) do
    # UI-122: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    case Enum.split_while(argv, &(&1 != "--service" and not String.starts_with?(&1, "--service="))) do
      {before, ["--service=" <> url | rest]} -> {url, before ++ rest}
      {before, ["--service", url | rest]} -> {url, before ++ rest}
      _ -> {System.get_env("RECS_SERVICE", "http://127.0.0.1:4790"), argv}
    end
  end
end
