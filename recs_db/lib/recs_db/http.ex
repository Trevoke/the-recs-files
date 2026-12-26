defmodule RecsDb.HTTP do
  # UI-151: The reply recs-db gives when the service cannot be reached or fails
  # ADR-103 §Decision: Serve the records service over HTTP
  def request(service, method, path, body) do
    {:ok, _} = Application.ensure_all_started([:inets, :ssl])
    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    # docs/knowledge-base/otps-ssl-writes-a-tls-alert-to-standard-output-as-a-notice-unless-its-log-level-is-none.org: OTP's ssl writes a TLS alert to standard output as a notice, unless its log_level is none
    :ok = :logger.set_application_level(:ssl, :none)
    url = String.to_charlist(service <> path)
    opts = [timeout: 120_000, connect_timeout: 5_000, ssl: ssl()]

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

  # docs/knowledge-base/httpc-looks-for-the-systems-certificates-at-each-request-http-too-and-raises-where-there-are-none-unless-it-is-given-ssl-options.org: httpc looks for the system's certificates at each request, http too, and raises where there are none, unless it is given ssl options
  defp ssl do
    :httpc.ssl_verify_host_options(true)
  rescue
    _ -> [verify: :verify_peer, cacerts: []]
  end
end
