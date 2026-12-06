defmodule RecsDb.ProposalFile do
  alias RecsDb.RecordInFile

  # IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  def read(path) do
    with {:ok, lines} <- lines(path),
         {:ok, preamble, chunks} <- RecordInFile.split(lines, path) do
      kept = keywords(preamble, ~w(TITLE PROPOSAL))
      {items, item_faults} = items(chunks, path, :propose)

      headed = for %{heading: "* " <> h} <- chunks, do: h |> String.split(" ") |> hd()

      faults =
        file_faults(kept) ++
          Enum.map(item_faults, &located(&1, path)) ++
          List.wrap(
            RecordInFile.handle_fault(
              for({:record, r} <- items, do: r),
              MapSet.new(headed)
            )
          )

      case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
        nil ->
          {:ok, %{"TITLE" => %{value: title}}} = kept
          {:ok, read_of(%{"op" => "propose", "title" => title}, items)}

        {line, message} ->
          {:error, "#{path}:#{line}: #{message}"}
      end
    end
  end

  defp file_faults({:error, fault}), do: [fault]

  defp file_faults({:ok, keywords}),
    do: errors([not_sent(keywords), title(keywords)])

  defp errors(results), do: for({:error, fault} <- results, do: fault)

  # the one place a fault of RecordInFile.read/2, which is a printed line, is read back into its line
  defp located({_line, _message} = fault, _path), do: fault

  defp located(printed, path) when is_binary(printed) do
    {line, ": " <> message} = printed |> String.trim_leading(path <> ":") |> Integer.parse()
    {line, message}
  end

  defp lines(path) do
    case File.read(path) do
      {:ok, contents} -> {:ok, String.split(contents, "\n")}
      {:error, reason} -> {:error, "cannot read #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp keywords(preamble, allowed) do
    Enum.reduce_while(preamble, {:ok, %{}}, fn {line, i}, {:ok, acc} ->
      case Regex.run(~r/^#\+([A-Za-z_]+):\s?(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          if name in allowed,
            do: {:cont, {:ok, Map.put(acc, name, %{value: String.trim(value), line: i + 1})}},
            else: {:halt, {:error, {i + 1, "#{name} is no keyword this file reads"}}}

        nil ->
          if String.trim(line) == "",
            do: {:cont, {:ok, acc}},
            else: {:halt, {:error, {i + 1, "this line is no keyword"}}}
      end
    end)
  end

  defp not_sent(%{"PROPOSAL" => %{value: p, line: line}}),
    do:
      {:error,
       {line, "this file was sent already, as #{p}; a change to #{p} goes in a revision file"}}

  defp not_sent(_), do: :ok

  defp title(%{"TITLE" => %{value: t}}) when t != "", do: {:ok, t}
  defp title(_), do: {:error, {1, "this file has no #+TITLE"}}

  defp items(chunks, path, op) do
    results = Enum.map(chunks, &item(&1, path, op))
    {for({:ok, item} <- results, do: item), errors(results)}
  end

  defp item(%{heading: "* Retire " <> rest} = c, _path, _op), do: retirement(c, rest)

  defp item(c, path, op) do
    with {:ok, r} <- RecordInFile.read(c, path) do
      if op == :propose and not RecordInFile.handle?(r.name),
        do: {:error, {r.line, "a record of a proposal file is headed by a handle"}},
        else: {:ok, {:record, r}}
    end
  end

  defp retirement(%{at: at, lines: lines}, rest) do
    [id | title] = String.split(rest, " ", parts: 2)

    reason =
      lines
      |> Enum.map(&elem(&1, 0))
      |> Enum.reverse()
      |> Enum.drop_while(&(String.trim(&1) == ""))
      |> Enum.reverse()

    if reason == [],
      do: {:error, {at + 1, "the retirement of #{id} gives no reason"}},
      else:
        {:ok,
         {:retire,
          %{
            id: id,
            name: id,
            title: List.first(title, ""),
            reason: Enum.join(reason, "\n") <> "\n",
            line: at + 1
          }}}
  end

  defp read_of(base, items) do
    %{
      payload:
        Map.merge(base, %{
          "records" => for({:record, r} <- items, do: RecordInFile.payload(r)),
          "retires" => for({:retire, r} <- items, do: %{"id" => r.id, "reason" => r.reason}),
          "moves" => []
        }),
      titles:
        for(
          {kind, r} <- items,
          kind in [:retire, :move],
          do: %{id: r.id, title: r.title, line: r.line}
        ),
      headings: Map.new(for({kind, r} <- items, kind in [:record, :retire], do: {r.name, r.line}))
    }
  end
end
