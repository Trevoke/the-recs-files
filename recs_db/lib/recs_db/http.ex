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
      {:ok, {{_, status, _}, _headers, body}} ->
        {:ok, status, body}

      {:error, {:failed_connect, [_, {_, _, reason} | _]}} ->
        {:error, {service, reason}}

      {:error, reason} ->
        {:error, {service, reason}}
    end
  end

  # UI-122: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  # docs/knowledge-base/otps-ssl-writes-a-tls-alert-to-standard-output-as-a-notice-unless-its-log-level-is-none.org: OTP's ssl writes a TLS alert to standard output as a notice, unless its log_level is none
  defp tls("https:" <> _), do: [ssl: [{:log_level, :none} | :httpc.ssl_verify_host_options(true)]]
  defp tls(_service), do: []
end
