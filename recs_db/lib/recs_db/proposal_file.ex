defmodule RecsDb.ProposalFile do
  alias RecsDb.RecordInFile

  # IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  def read(path) do
    with {:ok, lines} <- lines(path),
         {:ok, preamble, chunks} <- RecordInFile.split(lines, path) do
      kept = keywords(preamble, ~w(TITLE PROPOSAL), path)
      {items, item_faults} = items(chunks, path, :propose)

      faults =
        file_faults(kept, path) ++
          item_faults ++
          errors([RecordInFile.check_handles(for({:record, r} <- items, do: r), path)])

      case Enum.min_by(faults, &line_of(&1, path), fn -> nil end) do
        nil ->
          {:ok, %{"TITLE" => %{value: title}}} = kept
          {:ok, read_of(%{"op" => "propose", "title" => title}, items)}

        fault ->
          {:error, fault}
      end
    end
  end

  defp file_faults({:error, fault}, _path), do: [fault]

  defp file_faults({:ok, keywords}, path),
    do: errors([not_sent(keywords, path), title(keywords, path)])

  defp errors(results), do: for({:error, fault} <- results, do: fault)

  defp line_of(fault, path),
    do: fault |> String.trim_leading(path <> ":") |> Integer.parse() |> elem(0)

  defp lines(path) do
    case File.read(path) do
      {:ok, contents} -> {:ok, String.split(contents, "\n")}
      {:error, reason} -> {:error, "cannot read #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp keywords(preamble, allowed, path) do
    Enum.reduce_while(preamble, {:ok, %{}}, fn {line, i}, {:ok, acc} ->
      case Regex.run(~r/^#\+([A-Za-z_]+):\s?(.*)$/, line) do
        [_, name, value] ->
          name = String.upcase(name)

          if name in allowed,
            do: {:cont, {:ok, Map.put(acc, name, %{value: String.trim(value), line: i + 1})}},
            else: {:halt, {:error, "#{path}:#{i + 1}: #{name} is no keyword this file reads"}}

        nil ->
          if String.trim(line) == "",
            do: {:cont, {:ok, acc}},
            else: {:halt, {:error, "#{path}:#{i + 1}: this line is no keyword"}}
      end
    end)
  end

  defp not_sent(%{"PROPOSAL" => %{value: p, line: line}}, path),
    do:
      {:error,
       "#{path}:#{line}: this file was sent already, as #{p}; a change to #{p} goes in a revision file"}

  defp not_sent(_, _), do: :ok

  defp title(%{"TITLE" => %{value: t}}, _path) when t != "", do: {:ok, t}
  defp title(_, path), do: {:error, "#{path}:1: this file has no #+TITLE"}

  defp items(chunks, path, op) do
    results = Enum.map(chunks, &item(&1, path, op))
    {for({:ok, item} <- results, do: item), errors(results)}
  end

  defp item(%{heading: "* Retire " <> rest} = c, path, _op), do: retirement(c, rest, path)

  defp item(c, path, op) do
    with {:ok, r} <- RecordInFile.read(c, path) do
      if op == :propose and not RecordInFile.handle?(r.name),
        do: {:error, "#{path}:#{r.line}: a record of a proposal file is headed by a handle"},
        else: {:ok, {:record, r}}
    end
  end

  defp retirement(%{at: at, lines: lines}, rest, path) do
    [id | title] = String.split(rest, " ", parts: 2)

    reason =
      lines
      |> Enum.map(&elem(&1, 0))
      |> Enum.reverse()
      |> Enum.drop_while(&(String.trim(&1) == ""))
      |> Enum.reverse()

    if reason == [],
      do: {:error, "#{path}:#{at + 1}: the retirement of #{id} gives no reason"},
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
