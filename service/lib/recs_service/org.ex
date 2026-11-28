defmodule RecsService.Org do
  @categories ~w(ubiquitous-language architectural-decisions features user-workflows message-catalog)
  @link ~r/\[\[([^\]]+)\]\[([^\]]+)\]\]/
  @file_id ~r/^(ul|adr|f|uw|msg)-(\d{8})-([0-9a-z]{4})(?:-|\.org$)/
  @described ~r/^[A-Z]+-\d{8}-[0-9a-z]{4}((?:,? §[^\s,:]+)*):/

  def read_dir(docs) do
    for dir <- @categories,
        path <- Path.wildcard(Path.join([docs, dir, "*.org"])) |> Enum.sort() do
      path |> File.read!() |> parse(path)
    end
  end

  def parse(contents, path) do
    [heading | rest] = String.split(contents, "\n")
    [_, id, title] = Regex.run(~r/^\* (\S+) (.+)$/, heading)
    {drawer, body} = drawer(rest)
    kind = id |> String.split("-") |> hd()
    {status, superseded_by} = status(drawer["STATUS"])
    sections = sections(kind, body)

    %{
      path: path,
      status: status,
      superseded_by: superseded_by,
      record: %{
        "id" => id,
        "kind" => kind,
        "title" => title,
        "text" => Enum.join(body, "\n"),
        "fields" =>
          drawer
          |> Map.drop(~w(STATUS SUPERSEDES))
          |> Map.new(fn {k, v} -> {String.downcase(k), v} end),
        "parts" =>
          for({part_kind, key, text, _} <- sections, part_kind, do: part(part_kind, key, text)),
        "cites" => cites(sections),
        "supersedes" => drawer |> Map.get("SUPERSEDES", "") |> links() |> Enum.map(&elem(&1, 0))
      }
    }
  end

  defp drawer([":PROPERTIES:" | rest]) do
    {props, [":END:" | body]} = Enum.split_while(rest, &(&1 != ":END:"))

    {Map.new(props, fn line ->
       [_, k, v] = Regex.run(~r/^:([A-Z_]+):\s*(.*)$/, line)
       {k, v}
     end), body}
  end

  defp status("Accepted"), do: {"Accepted", nil}

  defp status("Superseded by " <> link) do
    [{successor, _}] = links(link)
    {"Superseded", successor}
  end

  defp status(other), do: {other, nil}

  defp part(kind, key, text), do: %{"kind" => kind, "key" => key, "text" => text}

  defp sections(kind, body) do
    body
    |> Enum.reduce([{nil, nil, [], []}], fn line, [{pk, key, first, lines} | done] = acc ->
      case start(kind, line) do
        {:part, part_kind, part_key, head} -> [{part_kind, part_key, head, []} | close(acc)]
        :outside -> [{nil, nil, [], []} | close(acc)]
        :inside -> [{pk, key, first, [line | lines]} | done]
      end
    end)
    |> close()
    |> Enum.reverse()
  end

  defp close([{pk, key, first, lines} | done]) do
    all =
      (List.wrap(first) ++ Enum.reverse(lines))
      |> Enum.reverse()
      |> Enum.drop_while(&(&1 == ""))
      |> Enum.reverse()

    [{pk, key, Enum.join(all ++ [""], "\n"), all} | done]
  end

  defp start("F", line) do
    case Regex.run(~r/^(\d+)\. (.*)$/, line) do
      [_, key, head] -> {:part, "Requirement", key, head}
      nil -> :inside
    end
  end

  defp start("ADR", line) do
    case Regex.run(~r/^\*\* (.+)$/, line) do
      [_, key] -> {:part, "Section", key, []}
      nil -> :inside
    end
  end

  defp start("UW", line) do
    cond do
      m = Regex.run(~r/^\*\*\* (\d+)\. (.*)$/, line) ->
        {:part, "Step", Enum.at(m, 1), Enum.at(m, 2)}

      m = Regex.run(~r/^\*\*\* (\d+[a-z])\. (.*)$/, line) ->
        {:part, "Extension", Enum.at(m, 1), Enum.at(m, 2)}

      String.match?(line, ~r/^\*{2,3} /) ->
        :outside

      true ->
        :inside
    end
  end

  defp start(_, _), do: :inside

  defp cites(sections) do
    sections
    |> Enum.flat_map(fn {part_kind, key, _, lines} ->
      for line <- lines, {to, described} <- links(line) do
        %{
          "to" => to,
          "rel" => if(String.starts_with?(to, "UL-"), do: "USES", else: "CITES"),
          "from" => if(part_kind, do: key),
          "sections" => described
        }
      end
    end)
    |> Enum.reduce([], fn cite, acc ->
      case Enum.find_index(
             acc,
             &(Map.take(&1, ~w(to rel from)) == Map.take(cite, ~w(to rel from)))
           ) do
        nil ->
          acc ++ [cite]

        i ->
          List.update_at(
            acc,
            i,
            &%{&1 | "sections" => Enum.uniq(&1["sections"] ++ cite["sections"])}
          )
      end
    end)
  end

  defp links(text) do
    for [_, target, description] <- Regex.scan(@link, text),
        [_, prefix, date, tail] <- [Regex.run(@file_id, Path.basename(target))] do
      sections =
        case Regex.run(@described, description) do
          [_, s] -> Regex.scan(~r/§([^\s,:]+)/, s) |> Enum.map(&Enum.at(&1, 1))
          nil -> []
        end

      {"#{String.upcase(prefix)}-#{date}-#{tail}", sections}
    end
  end
end
