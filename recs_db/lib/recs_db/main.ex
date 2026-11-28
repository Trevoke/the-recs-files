defmodule RecsDb.Main do
  def main(argv) do
    {service, argv} = service(argv)
    {code, out} = RecsDb.CLI.run(argv, &RecsDb.HTTP.request(service, &1, &2, &3))
    IO.write(if(code in [0, 1], do: :stdio, else: :stderr), out)
    System.halt(code)
  end

  defp service(argv) do
    case Enum.split_while(argv, &(&1 != "--service")) do
      {before, ["--service", url | rest]} -> {url, before ++ rest}
      _ -> {System.get_env("RECS_SERVICE", "http://127.0.0.1:4790"), argv}
    end
  end
end
