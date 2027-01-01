defmodule RecsService.DataDescriptions do
  alias RecsService.{Lean, Ordering, Reads, Relate, Rules}

  @rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # UI-155: The reply that says why a write rule refused a record change
  # IO-197 §refused, §error: The service's answer to a record change
  def check(tx, params, handles, lean \\ [])

  def check(tx, %{"op" => op} = params, handles, lean)
      when op in ["propose", "revise", "agree"] do
    case resting(tx, params) do
      {_, []} ->
        {:ok, []}

      {all, checked} ->
        with {:ok, said} <-
               all |> in_order(checked) |> Enum.map(&{&1, all[&1].lean}) |> Lean.compile(lean) do
          rows =
            for id <- checked,
                says <- if(all[id].block?, do: said[id], else: ["its text holds no Lean block"]),
                do: %{"record" => Map.get(handles, id, id), "says" => by_handle(says, handles)}

          {:ok, Rules.refusals(@rule, rows)}
        else
          {:error, why} -> {:error, by_handle(why, handles)}
        end
    end
  end

  def check(_tx, _params, _handles, _lean), do: {:ok, []}

  @check_within 100_000
  @now %{"version" => "9999-12-31T23:59:59.999999999Z", "proposal" => "", "supersedes" => [], "retires" => [], "moves" => []}

  # UC-301 §4, §5, §5a1: Take the recs-db and the service of a newer release
  # UI-162 §1, §2: The reply that says which data descriptions Lean does not compile
  def check_standing(conn, lean \\ []) do
    all = held(conn, @now)
    titles = for %{"id" => id, "title" => title} <- Reads.projection(conn, "DD"), is_map_key(all, id), into: %{}, do: {id, title}
    # DD-63: Identifier
    ordered = in_order(all, titles |> Map.keys() |> Enum.sort_by(&Ordering.key/1))
    lean = Keyword.put_new(lean, :within, @check_within)

    with false <- titles == %{},
         {:ok, said} <- ordered |> Enum.map(&{&1, all[&1].lean}) |> Lean.compile(lean),
         {:ok, version} <- Lean.version(lean) do
      not_compiled =
        for id <- ordered,
            is_map_key(titles, id),
            says = if(all[id].block?, do: said[id], else: ["its text holds no Lean block"]),
            says != [],
            do: %{"id" => id, "title" => titles[id], "says" => says}

      {:ok, %{"standing" => map_size(titles), "lean" => version, "not_compiled" => not_compiled}}
    else
      true -> {:ok, %{"standing" => 0, "lean" => nil, "not_compiled" => []}}
      {:error, why} -> {:error, why}
    end
  end

  defp resting(tx, %{"proposal" => proposal, "op" => op} = params) do
    proposing? =
      Relate.query!(
        tx,
        "MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:DD) RETURN r.id AS id LIMIT 1",
        %{id: proposal}
      ) != []

    all = if proposing?, do: held(tx, params), else: %{}

    proposed =
      for {id, r} <- all,
          r.proposed,
          r.status == if(op == "agree", do: "Accepted", else: "Proposed"),
          do: id

    standing = for {id, r} <- all, r.stands, do: id
    {all, all |> rest_on(standing, MapSet.new(proposed)) |> Enum.sort_by(&Ordering.key/1)}
  end

  defp rest_on(all, standing, found) do
    case Enum.filter(
           standing,
           &(&1 not in found and Enum.any?(all[&1].imports, fn id -> id in found end))
         ) do
      [] -> found
      more -> rest_on(all, standing, MapSet.union(found, MapSet.new(more)))
    end
  end

  defp in_order(all, ids),
    do:
      ids
      |> Enum.reduce({[], MapSet.new()}, &after_its_imports(&1, &2, all))
      |> elem(0)
      |> Enum.reverse()

  defp after_its_imports(id, {ordered, seen}, all) do
    if id in seen or not is_map_key(all, id) do
      {ordered, seen}
    else
      {ordered, seen} =
        Enum.reduce(
          all[id].imports,
          {ordered, MapSet.put(seen, id)},
          &after_its_imports(&1, &2, all)
        )

      {[id | ordered], seen}
    end
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  defp held(tx, params) do
    withdrawn =
      Enum.map(params["supersedes"], & &1["old"]) ++ Enum.map(params["retires"], & &1["id"])

    moves =
      for %{"rel" => "IMPORTS"} = m <- params["moves"],
          into: %{},
          do: {{m["record"], m["to"]}, m["successor"]}

    tx
    |> Relate.query!(
      """
      MATCH (r:DD)-[:STATUS_CHANGE]->(x:StatusChange) WHERE x.at <= datetime($version)
      WITH r, x ORDER BY x.at DESC
      WITH r, head(collect(x.status)) AS status
      OPTIONAL MATCH (r)-[:HAS_SECTION*0..1]->()-[:IMPORTS]->(t:Record)
      WITH r, status, collect(DISTINCT t.id) AS imports
      RETURN r.id AS id, r.text AS text, status, imports, EXISTS { MATCH (:Proposal {id: $proposal})-[:PROPOSES]->(r) } AS proposed
      """,
      Map.take(params, ["version", "proposal"])
    )
    |> Map.new(fn %{"id" => id, "text" => text, "status" => status} = r ->
      {before, block} = lean(text)
      stands = status == "Accepted" and id not in withdrawn

      imports =
        r["imports"]
        |> Enum.sort_by(&{place(before, &1), Ordering.key(&1)})
        |> Enum.map(&if(stands, do: Map.get(moves, {id, &1}, &1), else: &1))

      {id,
       %{
         status: status,
         stands: stands,
         proposed: r["proposed"],
         imports: imports,
         block?: block != nil,
         lean: lean_file(imports, block || "")
       }}
    end)
  end

  # IO-226: The text of a data description
  # IO-107: A block in a record's text
  # BR-327: A file or object is read in any case or order only where this rule says
  defp lean(text) do
    case Regex.run(~r/\A(.*?)^#\+begin_src lean(?:[ \t\r][^\n]*)?\n(.*?)^#\+end_src/msi, text) do
      [_, before, block] -> {before, Regex.replace(~r/^,(?=,*(\*|#\+))/m, block, "")}
      nil -> {text, nil}
    end
  end

  # IO-226: The text of a data description
  defp place(before, id) do
    case :binary.match(before, "[[" <> id <> "]") do
      {at, _} -> {0, at}
      :nomatch -> {1, 0}
    end
  end

  # IO-226: The text of a data description
  defp lean_file([], block), do: block

  defp lean_file(imports, block),
    do: Enum.map_join(imports, "", &"import «#{&1}»\n") <> "\n" <> block

  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  defp by_handle(says, handles),
    do: Regex.replace(~r/\bDD-\d+\b/, says, &Map.get(handles, &1, &1))
end
