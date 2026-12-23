defmodule RecsService.Start do
  @quiet_until_started :recs_service_start

  # UC-231 §4a, §4a1: Start the records service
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

  # docs/knowledge-base/io-binwrite-to-standard-error-writes-bytes-as-given-once-its-encoding-is-latin1-and-a-raw-file-on-dev-stderr-can-write-into-another-file.org: IO.binwrite to standard error writes bytes as given once its encoding is latin1, and a raw file on /dev/stderr can write into another file
  defp fail(reason) do
    :io.setopts(:standard_error, encoding: :latin1)
    IO.binwrite(:stderr, ["the service did not start: ", reason(reason), "\n"])
    System.halt(1)
  end

  # UI-133: The reply the service gives when it refuses to start
  def reason({:each_lacks, store, copy}) do
    "the records store it writes, at #{store}, and the copy, at #{copy}, each hold a record change the other lacks; neither was changed\n" <>
      "to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held"
  end

  # UI-137: The reply the service gives when a start fails
  def reason({:copy_ahead, store, copy}),
    do: "the copy, at #{copy}, holds a record change the records store it writes, at #{store}, lacks; neither was changed"

  def reason({:shutdown, {:failed_to_start_child, _child, reason}}), do: reason(reason)
  def reason({:relate_serve_did_not_start, output}), do: relate_reason(output)

  def reason({exception, stack}) when is_exception(exception) and is_list(stack), do: reason(exception)
  def reason({error, [{_, _, _, _} | _] = stack}), do: reason(Exception.normalize(:error, error, stack))
  def reason(exception) when is_exception(exception), do: first_line(Exception.message(exception)) || inspected(exception)
  def reason(text) when is_binary(text), do: first_line(text) || inspected(text)
  def reason({statement, message}) when is_binary(statement) and is_binary(message), do: reason(message)
  def reason(other), do: inspected(other)

  defp relate_reason(output) do
    lines =
      for line <- String.split(output, "\n"),
          error? <- [String.starts_with?(line, "Error: ")],
          line <- [line |> String.replace_prefix("Error: ", "") |> String.replace_prefix("Failed to open Relate: ", "")],
          String.trim(line) != "",
          do: {error?, line}

    case Enum.find(lines, &elem(&1, 0)) || List.first(lines) do
      {_, line} -> line
      nil -> "relate serve did not answer"
    end
  end

  defp first_line(text), do: text |> String.split("\n") |> Enum.find(&(String.trim(&1) != ""))

  defp inspected(term), do: term |> inspect(width: :infinity) |> String.replace(~r/\s*\n\s*/, " ")
end
