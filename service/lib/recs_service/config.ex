defmodule RecsService.Config do
  def relate_bin do
    System.get_env("RECS_RELATE_BIN") ||
      Path.expand("../../../.relate/bin/relate", __DIR__)
  end

  def relate_address, do: System.get_env("RECS_RELATE_ADDRESS", "bolt://127.0.0.1:17687")

  def run_relate? do
    case System.get_env("RECS_RUN_RELATE") do
      nil -> local?(relate_address())
      value -> value in ~w(1 true yes on)
    end
  end

  def store do
    System.get_env("RECS_STORE") ||
      Path.join([
        System.get_env("XDG_DATA_HOME") || Path.expand("~/.local/share"),
        "recs",
        "store"
      ])
  end

  def http_ip do
    {:ok, ip} =
      System.get_env("RECS_HOST", "127.0.0.1") |> String.to_charlist() |> :inet.parse_address()

    ip
  end

  def http_port, do: String.to_integer(System.get_env("RECS_PORT", "4790"))

  def bolt_port(address), do: URI.parse(address).port

  def local?(address), do: URI.parse(address).host in ["127.0.0.1", "localhost", "::1"]
end
