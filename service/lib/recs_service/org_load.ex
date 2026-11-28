defmodule RecsService.OrgLoad do
  alias RecsService.Writer

  def load(writer, records) do
    case plan(records) do
      {:ok, groups} ->
        by_id = Map.new(records, &{&1.record["id"], &1})

        {changes, refused} =
          Enum.reduce(groups, {0, []}, fn ids, {changes, refused} ->
            proposals = Enum.map(ids, &%{"op" => "propose", "record" => by_id[&1].record})

            case Writer.apply_change(writer, proposals) do
              {:ok, _} ->
                case Writer.apply_change(writer, Enum.map(ids, &%{"op" => "accept", "id" => &1})) do
                  {:ok, _} -> {changes + 2, refused}
                  other -> {changes + 1, [refusal(ids, :accept, other) | refused]}
                end

              other ->
                {changes, [refusal(ids, :propose, other) | refused]}
            end
          end)

        {:ok, %{changes: changes, refused: Enum.reverse(refused)}}

      stop ->
        stop
    end
  end

  defp refusal(ids, op, {:refused, refusals}), do: %{ids: ids, op: op, refusals: refusals}
  defp refusal(ids, op, other), do: %{ids: ids, op: op, refusals: [], error: other}

  def plan(records) do
    case problems(records) do
      [] ->
        case groups(records) do
          {:stuck, ids} -> {:stop, [%{records: ids, problem: :no_order}]}
          groups -> {:ok, groups}
        end

      problems ->
        {:stop, problems}
    end
  end

  defp problems(records) do
    superseded = records |> Enum.flat_map(& &1.record["supersedes"]) |> MapSet.new()

    Enum.flat_map(records, fn r ->
      id = r.record["id"]

      case r.status do
        "Accepted" ->
          []

        "Superseded" ->
          if id in superseded,
            do: [],
            else: [%{record: id, path: r.path, problem: :superseded_without_successor}]

        other ->
          [%{record: id, path: r.path, problem: {:status, other}}]
      end
    end)
  end

  defp groups(records) do
    on_disk = MapSet.new(records, & &1.record["id"])
    pending = Enum.sort_by(records, &order/1)
    groups(pending, MapSet.new(), on_disk, [])
  end

  defp groups([], _loaded, _on_disk, acc), do: Enum.reverse(acc)

  defp groups(pending, loaded, on_disk, acc) do
    waits = fn r, ids ->
      Enum.filter(ids, &(&1 in on_disk and &1 not in loaded and &1 != r.record["id"]))
    end

    candidates = Enum.filter(pending, &(waits.(&1, &1.record["supersedes"]) == []))
    candidate_ids = MapSet.new(candidates, & &1.record["id"])
    cited = fn r -> waits.(r, Enum.map(r.record["cites"], & &1["to"])) end

    group =
      case Enum.find(candidates, &(cited.(&1) == [])) do
        nil -> Enum.find_value(candidates, &closure(&1, pending, cited, candidate_ids))
        ready -> [ready.record["id"]]
      end

    case group do
      nil ->
        {:stuck, Enum.map(pending, & &1.record["id"])}

      ids ->
        groups(
          Enum.reject(pending, &(&1.record["id"] in ids)),
          MapSet.union(loaded, MapSet.new(ids)),
          on_disk,
          [ids | acc]
        )
    end
  end

  defp closure(start, pending, cited, candidate_ids) do
    by_id = Map.new(pending, &{&1.record["id"], &1})
    ids = reach([start.record["id"]], MapSet.new(), by_id, cited)

    if MapSet.subset?(ids, candidate_ids),
      do: pending |> Enum.filter(&(&1.record["id"] in ids)) |> Enum.map(& &1.record["id"])
  end

  defp reach([], seen, _by_id, _cited), do: seen

  defp reach([id | rest], seen, by_id, cited) do
    if id in seen,
      do: reach(rest, seen, by_id, cited),
      else: reach(cited.(by_id[id]) ++ rest, MapSet.put(seen, id), by_id, cited)
  end

  defp order(r) do
    [_, date, _] = String.split(r.record["id"], "-")
    {date, r.record["id"]}
  end
end
