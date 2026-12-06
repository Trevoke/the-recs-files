defmodule RecsService.Migration do
  alias RecsService.{Ordering, Stamp}

  @dated ~r/\b[A-Z]+-\d{8}-[0-9a-z]{4}\b/

  @placed %{
    "UL-20261128-yyb8" => "Proposal context",
    "UL-20261128-h0vf" => "Record management",
    "UL-20261128-x9mt" => "Record management"
  }

  def placed, do: @placed

  def repoint(text, numbers) when is_binary(text),
    do: Regex.replace(@dated, text, fn old -> Map.get(numbers, old, old) end)

  def repoint(list, numbers) when is_list(list), do: Enum.map(list, &repoint(&1, numbers))
  def repoint(other, _numbers), do: other

  # ADR-20261205-w0s5 §Decision
  def plan(rows, grouping, titles, placed, edits \\ []) do
    numbers = numbers(rows.records)
    by_record = Enum.group_by(rows.statuses, & &1["id"])
    latest = Map.new(by_record, fn {id, ss} -> {id, List.last(Enum.sort_by(ss, &Stamp.nine(&1["at"])))["status"]} end)

    {groups, group_problems} = groups(rows.statuses, by_record)
    retirements = for s <- rows.statuses, s["status"] == "Retired", do: s

    entries =
      Enum.map(groups, fn {made, agreed, ids} -> %{made_at: made, agreed_at: agreed, records: ids |> Enum.sort_by(&Ordering.key/1) |> Enum.map(&numbers[&1]), retires: []} end) ++
        Enum.map(retirements, fn s -> %{made_at: Stamp.nine(s["at"]), agreed_at: Stamp.nine(s["at"]), records: [], retires: [%{"id" => numbers[s["id"]], "reason" => s["reason"]}]} end)

    proposals =
      entries
      |> Enum.sort_by(& &1.made_at)
      |> Enum.with_index(1)
      |> Enum.map(fn {e, n} -> Map.merge(e, %{id: "TRF-#{n}", title: titles[e.made_at]}) end)

    title_problems = for p <- proposals, p.title in [nil, ""], do: %{problem: :no_title, at: p.made_at}

    {links, link_problems} = links(rows, grouping, Map.merge(@placed, placed), numbers, latest)

    sequences =
      rows.records
      |> Enum.frequencies_by(& &1["kind"])
      |> Map.put("TRF", length(proposals))

    edit_list = edit_list(edits, rows, numbers)

    case group_problems ++ title_problems ++ link_problems ++ edit_list.problems do
      [] ->
        {:ok, %{numbers: numbers, proposals: proposals, links: links, sequences: sequences,
                edits: edit_list.edits, left_out: edit_list.left_out, retargeted: edit_list.retargeted}}

      problems ->
        {:stop, problems}
    end
  end

  # ADR-20261205-w0s5 §Decision, §Consequences
  def edit_list(edits, rows, numbers) do
    latest = rows.statuses |> Enum.group_by(& &1["id"]) |> Map.new(fn {id, ss} -> {id, List.last(Enum.sort_by(ss, &Stamp.nine(&1["at"])))["status"]} end)
    successors = Enum.group_by(Map.get(rows, :supersedes, []), & &1["old"], & &1["new"])

    edits
    |> Enum.with_index()
    |> Enum.flat_map(fn {e, i} -> edit(e, i, &standing(&1, successors, latest), numbers, latest) end)
    |> Enum.reduce(%{edits: [], left_out: [], retargeted: [], problems: []}, fn {key, x}, acc -> Map.update!(acc, key, &(&1 ++ [x])) end)
  end

  defp edit(e, i, standing, numbers, latest) do
    cond do
      not Map.has_key?(numbers, e["record"]) or (e["to"] != nil and not Map.has_key?(numbers, e["to"])) ->
        [problems: %{problem: :unknown_record, entry: i}]

      latest[e["record"]] != "Accepted" ->
        [left_out: %{entry: i, record: numbers[e["record"]], status: latest[e["record"]], successors: Enum.map(standing.(e["record"]), &numbers[&1])}]

      e["action"] == "add" and latest[e["to"]] != "Accepted" ->
        case standing.(e["to"]) do
          [to] -> [retargeted: %{entry: i, record: numbers[e["record"]], from: numbers[e["to"]], to: numbers[to]}, edits: renumber(%{e | "to" => to}, i, numbers)]
          many -> [problems: %{problem: :no_single_successor, entry: i, to: numbers[e["to"]], successors: Enum.map(many, &numbers[&1])}]
        end

      true ->
        [edits: renumber(e, i, numbers)]
    end
  end

  defp standing(id, successors, latest) do
    case latest[id] do
      "Accepted" -> [id]
      "Superseded" -> successors |> Map.get(id, []) |> Enum.flat_map(&standing(&1, successors, latest)) |> Enum.uniq()
      _ -> []
    end
  end

  defp renumber(e, i, numbers) do
    e
    |> Map.put("entry", i)
    |> Map.update!("record", &numbers[&1])
    |> Map.update("to", nil, &(&1 && numbers[&1]))
    |> Map.update("text", [], fn ts -> Enum.map(ts, &%{"old" => repoint(&1["old"], numbers), "new" => repoint(&1["new"], numbers)}) end)
  end

  # ADR-20261205-w0s5 §Consequences
  defp numbers(records) do
    records
    |> Enum.group_by(& &1["kind"])
    |> Enum.flat_map(fn {kind, rs} ->
      rs |> Enum.map(& &1["id"]) |> Enum.sort_by(&Ordering.key/1) |> Enum.with_index(1) |> Enum.map(fn {old, n} -> {old, "#{kind}-#{n}"} end)
    end)
    |> Map.new()
  end

  defp groups(statuses, by_record) do
    statuses
    |> Enum.filter(&(&1["status"] == "Proposed"))
    |> Enum.group_by(&Stamp.nine(&1["at"]), & &1["id"])
    |> Enum.map(fn {made, ids} ->
      agreed = ids |> Enum.map(fn id -> Enum.find(by_record[id], &(&1["status"] == "Accepted")) end) |> Enum.map(&(&1 && Stamp.nine(&1["at"]))) |> Enum.uniq()

      case agreed do
        [at] when is_binary(at) -> {:ok, {made, at, ids}}
        _ -> {:error, %{problem: :not_accepted_whole, at: made}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, g}, {gs, ps} -> {[g | gs], ps}
      {:error, p}, {gs, ps} -> {gs, [p | ps]}
    end)
    |> then(fn {gs, ps} -> {gs, Enum.sort_by(ps, & &1.at)} end)
  end

  # ADR-20261203-tjg9 §Decision
  defp links(rows, grouping, placed, numbers, latest) do
    linked = MapSet.new(rows.belongs, & &1["term"])
    bc_by_title = for r <- rows.records, r["kind"] == "BC", latest[r["id"]] == "Accepted", into: %{}, do: {r["title"], r["id"]}
    heading = Map.new(grouping, &{&1["term"], &1["heading"]}) |> Map.merge(placed)

    rows.records
    |> Enum.filter(&(&1["kind"] == "UL" and latest[&1["id"]] == "Accepted" and &1["id"] not in linked))
    |> Enum.sort_by(&Ordering.key(&1["id"]))
    |> Enum.map(fn t ->
      case bc_by_title[heading[t["id"]]] do
        nil -> {:error, %{problem: :no_bounded_context, term: t["id"]}}
        bc -> {:ok, %{"term" => numbers[t["id"]], "bc" => numbers[bc]}}
      end
    end)
    |> Enum.reduce({[], []}, fn
      {:ok, l}, {ls, ps} -> {ls ++ [l], ps}
      {:error, p}, {ls, ps} -> {ls, ps ++ [p]}
    end)
  end
end
