defmodule RecsService.Change do
  @kinds ~w(UC BR DD IO UI PERF SG UL ADR F UW MSG)
  @part_kinds ~w(Step Extension Variation Trigger Interest Example Violation Section Requirement)
  @rels ~w(CITES USES CALLS IMPORTS)
  @moves %{
    "accept" => "Accepted",
    "reject" => "Rejected",
    "withdraw" => "Withdrawn",
    "retire" => "Retired"
  }

  def kinds, do: @kinds
  def part_kinds, do: @part_kinds
  def rels, do: @rels

  def parse(ops) when is_list(ops) and ops != [] do
    {parsed, errors} =
      ops
      |> Enum.with_index()
      |> Enum.map(fn {op, i} -> op(op, i) end)
      |> Enum.split_with(&match?({:ok, _}, &1))

    case errors do
      [] -> {:ok, build(Enum.map(parsed, fn {:ok, op} -> op end))}
      _ -> {:malformed, Enum.flat_map(errors, fn {:error, e} -> e end)}
    end
  end

  def parse(_),
    do: {:malformed, [%{at: "ops", problem: "a change is a non-empty list of operations"}]}

  defp op(%{"op" => "propose", "record" => record}, i),
    do: record(record, "ops[#{i}].record", :propose)

  defp op(%{"op" => "revise", "record" => record}, i),
    do: record(record, "ops[#{i}].record", :revise)

  defp op(%{"op" => move, "id" => id} = op, i) when is_map_key(@moves, move) and is_binary(id) do
    case Map.get(op, "reason") do
      reason when is_nil(reason) or is_binary(reason) ->
        {:ok, {:status, %{"id" => id, "status" => @moves[move], "reason" => reason}}}

      _ ->
        {:error, [%{at: "ops[#{i}].reason", problem: "a reason is a string"}]}
    end
  end

  defp op(_, i),
    do:
      {:error,
       [
         %{
           at: "ops[#{i}]",
           problem: "an operation is propose, revise, accept, reject, withdraw or retire"
         }
       ]}

  defp record(record, at, tag) when is_map(record) do
    errors =
      []
      |> need_string(record, "id", at)
      |> need_string(record, "title", at)
      |> need_string(record, "text", at)
      |> need_member(record, "kind", @kinds, at)
      |> check_fields(record, at)
      |> check_parts(record, at)
      |> check_cites(record, at)
      |> check_supersedes(record, at)

    case errors do
      [] ->
        {:ok,
         {tag,
          %{
            "id" => record["id"],
            "kind" => record["kind"],
            "title" => record["title"],
            "text" => record["text"],
            "fields" => Map.get(record, "fields", %{}),
            "parts" => Enum.with_index(Map.get(record, "parts", []), &normalize_part/2),
            "cites" => Enum.map(Map.get(record, "cites", []), &normalize_cite(&1, record["id"])),
            "supersedes" => Map.get(record, "supersedes", [])
          }}}

      _ ->
        {:error, Enum.reverse(errors)}
    end
  end

  defp record(_, at, _tag), do: {:error, [%{at: at, problem: "a record is an object"}]}

  defp normalize_part(part, i) do
    %{
      "kind" => part["kind"],
      "key" => part["key"],
      "text" => Map.get(part, "text", ""),
      "order" => Map.get(part, "order", i),
      "stakeholder" => part["stakeholder"]
    }
  end

  defp normalize_cite(cite, from) do
    %{
      "from" => from,
      "to" => cite["to"],
      "part" => cite["from"],
      "rel" => Map.get(cite, "rel", "CITES"),
      "sections" => Map.get(cite, "sections", [])
    }
  end

  defp need_string(errors, map, key, at) do
    case map[key] do
      value when is_binary(value) and value != "" -> errors
      _ -> [%{at: "#{at}.#{key}", problem: "a non-empty string is needed"} | errors]
    end
  end

  defp need_member(errors, map, key, allowed, at) do
    if map[key] in allowed,
      do: errors,
      else: [%{at: "#{at}.#{key}", problem: "one of " <> Enum.join(allowed, ", ")} | errors]
  end

  defp check_fields(errors, record, at) do
    case Map.get(record, "fields", %{}) do
      fields when is_map(fields) ->
        Enum.reduce(fields, errors, fn {key, value}, acc ->
          cond do
            key in ~w(id kind title text recorded_at) ->
              [
                %{
                  at: "#{at}.fields.#{key}",
                  problem: "a field cannot take a record property's name"
                }
                | acc
              ]

            not String.match?(key, ~r/^[a-z][a-z0-9_]*$/) ->
              [
                %{
                  at: "#{at}.fields.#{key}",
                  problem: "a field name is lower case letters, digits and _"
                }
                | acc
              ]

            is_binary(value) or (is_list(value) and Enum.all?(value, &is_binary/1)) ->
              acc

            true ->
              [
                %{at: "#{at}.fields.#{key}", problem: "a field is a string or a list of strings"}
                | acc
              ]
          end
        end)

      _ ->
        [%{at: "#{at}.fields", problem: "fields are an object"} | errors]
    end
  end

  defp check_parts(errors, record, at) do
    case Map.get(record, "parts", []) do
      parts when is_list(parts) ->
        parts
        |> Enum.with_index()
        |> Enum.reduce(errors, fn
          {part, i}, acc when is_map(part) ->
            pat = "#{at}.parts[#{i}]"

            acc
            |> need_member(part, "kind", @part_kinds, pat)
            |> need_string(part, "key", pat)
            |> then(fn acc ->
              case {part["stakeholder"], part["kind"]} do
                {nil, "Interest"} ->
                  [
                    %{at: "#{pat}.stakeholder", problem: "an interest names its stakeholder"}
                    | acc
                  ]

                {nil, _} ->
                  acc

                {s, _} when is_binary(s) and s != "" ->
                  acc

                _ ->
                  [%{at: "#{pat}.stakeholder", problem: "a non-empty string is needed"} | acc]
              end
            end)

          {_, i}, acc ->
            [%{at: "#{at}.parts[#{i}]", problem: "a part is an object"} | acc]
        end)

      _ ->
        [%{at: "#{at}.parts", problem: "parts are a list"} | errors]
    end
  end

  defp check_cites(errors, record, at) do
    case Map.get(record, "cites", []) do
      cites when is_list(cites) ->
        cites
        |> Enum.with_index()
        |> Enum.reduce(errors, fn
          {cite, i}, acc when is_map(cite) ->
            cat = "#{at}.cites[#{i}]"
            acc = need_string(acc, cite, "to", cat)

            acc =
              if Map.get(cite, "rel", "CITES") in @rels,
                do: acc,
                else: [%{at: "#{cat}.rel", problem: "one of " <> Enum.join(@rels, ", ")} | acc]

            acc =
              case Map.get(cite, "sections", []) do
                s when is_list(s) ->
                  if Enum.all?(s, &(is_binary(&1) and &1 != "")),
                    do: acc,
                    else: [
                      %{at: "#{cat}.sections", problem: "sections are non-empty strings"} | acc
                    ]

                _ ->
                  [%{at: "#{cat}.sections", problem: "sections are a list"} | acc]
              end

            case Map.get(cite, "from") do
              nil ->
                acc

              f when is_binary(f) and f != "" ->
                acc

              _ ->
                [
                  %{at: "#{cat}.from", problem: "from is the key of a part of the citing record"}
                  | acc
                ]
            end

          {_, i}, acc ->
            [%{at: "#{at}.cites[#{i}]", problem: "a citation is an object"} | acc]
        end)

      _ ->
        [%{at: "#{at}.cites", problem: "cites are a list"} | errors]
    end
  end

  defp check_supersedes(errors, record, at) do
    case Map.get(record, "supersedes", []) do
      s when is_list(s) ->
        if Enum.all?(s, &(is_binary(&1) and &1 != "")),
          do: errors,
          else: [%{at: "#{at}.supersedes", problem: "identifiers are non-empty strings"} | errors]

      _ ->
        [%{at: "#{at}.supersedes", problem: "supersedes is a list of identifiers"} | errors]
    end
  end

  defp build(ops) do
    proposed = for {:propose, r} <- ops, do: r
    revised = for {:revise, r} <- ops, do: r
    records = proposed ++ revised
    status = for {:status, s} <- ops, do: s
    cites = Enum.flat_map(records, & &1["cites"])
    supersedes = for r <- records, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old}

    references =
      Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"]}) ++
        Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"]}) ++
        Enum.map(status, &%{"record" => &1["id"], "referenced" => &1["id"]})

    %{
      records: proposed,
      revisions: revised,
      status: status,
      params: %{
        "ids" => Enum.map(records, & &1["id"]),
        "revised" => Enum.map(revised, & &1["id"]),
        "cites" => cites,
        "supersedes" => supersedes,
        "status" => status,
        "references" => references
      }
    }
  end
end
