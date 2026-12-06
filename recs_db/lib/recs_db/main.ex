defmodule RecsDb.Main do
  def main(argv) do
    {service, argv} = service(argv)
    {code, out} = RecsDb.CLI.run(argv, &RecsDb.HTTP.request(service, &1, &2, &3))
    write(if(code in [0, 1], do: :stdio, else: :stderr), out)
    System.halt(code)
  end

  defp write(:stderr, out), do: IO.write(:stderr, out)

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
    case Enum.split_while(argv, &(&1 != "--service")) do
      {before, ["--service", url | rest]} -> {url, before ++ rest}
      _ -> {System.get_env("RECS_SERVICE", "http://127.0.0.1:4790"), argv}
    end
  end
end
