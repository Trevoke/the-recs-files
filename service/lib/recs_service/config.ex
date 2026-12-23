defmodule RecsService.Config do
  def relate_bin do
    System.get_env("RECS_RELATE_BIN") ||
      Path.expand("../../../.relate/bin/relate", __DIR__)
  end

  # BR-254 §1, §4, §5: RECS_STORE names another folder for the records store
  # UI-137 §2: The reply the service gives when a start fails
  def store do
    case System.get_env("RECS_STORE", "") do
      "" ->
        Path.join([
          System.get_env("XDG_DATA_HOME") || Path.expand("~/.local/share"),
          "recs",
          "store"
        ])

      "/" <> _ = path ->
        path

      value ->
        raise ArgumentError, "RECS_STORE is not an absolute path: " <> value
    end
  end

  def http_ip do
    value = System.get_env("RECS_HOST", "127.0.0.1")

    case value |> String.to_charlist() |> :inet.parse_address() do
      {:ok, ip} -> ip
      {:error, _} -> raise ArgumentError, "RECS_HOST is not an IP address: " <> value
    end
  end

  def http_port do
    value = System.get_env("RECS_PORT", "4790")

    case Integer.parse(value) do
      {port, ""} when port in 0..65535 -> port
      _ -> raise ArgumentError, "RECS_PORT is not a port: " <> value
    end
  end
end
