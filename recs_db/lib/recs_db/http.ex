defmodule RecsDb.HTTP do
  def request(service, method, path, body) do
    {:ok, _} = Application.ensure_all_started(:inets)
    url = String.to_charlist(String.trim_trailing(service, "/") <> path)
    opts = [timeout: 120_000, connect_timeout: 5_000] ++ tls(String.downcase(service))

    request =
      case body do
        nil -> {url, []}
        body -> {url, [], ~c"application/json", JSON.encode!(body)}
      end

    case :httpc.request(method, request, opts, body_format: :binary) do
      {:ok, {{_, status, _}, _headers, answer}} ->
        case JSON.decode(answer) do
          {:ok, decoded} -> {:ok, status, decoded}
          {:error, _} -> {:ok, status, %{"error" => answer}}
        end

      {:error, {:failed_connect, [_, {_, _, reason} | _]}} ->
        {:error, {service, reason}}

      {:error, reason} ->
        {:error, {service, reason}}
    end
  end

  # IO-182 §3: Exit statuses and streams of recs-db
  defp tls("https:" <> _), do: [ssl: [{:log_level, :none} | :httpc.ssl_verify_host_options(true)]]
  defp tls(_service), do: []
end
