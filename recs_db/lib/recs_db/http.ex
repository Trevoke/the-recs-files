defmodule RecsDb.HTTP do
  # UI-144: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  def request(service, method, path, body),
    do: if(address?(service), do: send_request(service, method, path, body), else: {:error, {service, :einval}})

  # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  defp address?(service) do
    %URI{host: host, port: port} = URI.parse(service)
    String.valid?(service) and to_string(host) =~ ~r/\A([^%]|%[0-9A-Fa-f]{2})+\z/ and (port == nil or port <= 65_535)
  end

  # UI-144: The reply recs-db gives when the service cannot be reached or fails
  # ADR-103 §Decision: Serve the records service over HTTP
  defp send_request(service, method, path, body) do
    {:ok, _} = Application.ensure_all_started([:inets, :ssl])
    # UI-144: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    # docs/knowledge-base/otps-ssl-writes-a-tls-alert-to-standard-output-as-a-notice-unless-its-log-level-is-none.org: OTP's ssl writes a TLS alert to standard output as a notice, unless its log_level is none
    :ok = :logger.set_application_level(:ssl, :none)
    url = String.to_charlist(String.trim_trailing(service, "/") <> path)
    opts = [timeout: 120_000, connect_timeout: 5_000]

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
end
