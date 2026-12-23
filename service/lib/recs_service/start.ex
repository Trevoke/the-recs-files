defmodule RecsService.Start do
  @quiet_until_started :recs_service_start

  # UC-230 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
  def start_link(children, opts) do
    :logger.add_primary_filter(@quiet_until_started, {&quiet/2, nil})

    result =
      try do
        Supervisor.start_link(children.(), opts)
      rescue
        error -> {:error, {error, __STACKTRACE__}}
      end

    :logger.remove_primary_filter(@quiet_until_started)

    case result do
      {:ok, _} = started -> started
      {:error, reason} -> fail(reason)
    end
  end

  defp quiet(%{level: level}, _) when level in [:emergency, :alert, :critical, :error, :warning, :notice], do: :stop
  defp quiet(_, _), do: :ignore

  # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1
  defp fail(reason) do
    :io.setopts(:standard_error, encoding: :latin1)
    IO.binwrite(:stderr, ["the service did not start: ", reason(reason), "\n"])
    System.halt(1)
  end

  def reason({:shutdown, {:failed_to_start_child, _child, reason}}), do: reason(reason)
  def reason({:relate_serve_did_not_start, output}), do: relate_reason(output)

  def reason({exception, stack}) when is_exception(exception) and is_list(stack), do: reason(exception)
  def reason({error, [{_, _, _, _} | _] = stack}), do: reason(Exception.normalize(:error, error, stack))
  def reason(exception) when is_exception(exception), do: message_line(Exception.message(exception)) || inspected(exception)
  def reason(text) when is_binary(text), do: first_line(text) || inspected(text)
  def reason({statement, message}) when is_binary(statement) and is_binary(message), do: reason(message)
  def reason(other), do: inspected(other)

  defp relate_reason(output) do
    error =
      for "Error: " <> error <- String.split(output, "\n"),
          error = String.replace_prefix(error, "Failed to open Relate: ", ""),
          String.trim(error) != "",
          do: error

    case error do
      [error | _] -> error
      [] -> first_line(output) || "relate serve did not answer"
    end
  end

  defp first_line(text) do
    with line when is_binary(line) <- text |> String.split("\n") |> Enum.find(&(String.trim(&1) != "")),
         do: String.trim_trailing(line)
  end

  defp message_line(message) do
    with line when is_binary(line) <- first_line(message),
         line when line != "" <- String.trim_trailing(line, ":") do
      line
    else
      _ -> nil
    end
  end

  defp inspected(term), do: term |> inspect(width: :infinity) |> String.replace(~r/\s*\n\s*/, " ")
end
