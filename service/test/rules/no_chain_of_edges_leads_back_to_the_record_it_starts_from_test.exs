defmodule RecsService.Rules.NoChainOfEdgesLeadsBackToTheRecordItStartsFromTest do
  use RecsService.RelateCase, async: false

  @rule "no_chain_of_edges_leads_back_to_the_record_it_starts_from"

  defp rule_rows_of({:refused, refusals}), do: Enum.find(refusals, &(&1.rule == @rule)).rows
  defp citing(ids), do: %{"cites" => Enum.map(ids, &%{"from" => nil, "to" => &1, "rel" => "CITES", "sections" => []})}

  # BR-226 §1: No chain of up to eleven edges leads back to its start
  test "the one where an I/O format cites the one that cites it", %{writer: w} do
    _ = standing!(w, [draft("IO", "?date", %{"title" => "The date format"}) | use_case_leading_to([draft("IO", "?date")])])
    _ = standing!(w, [draft("IO", "?export", Map.put(citing(["IO-1"]), "title", "The loan export")) | use_case_leading_to([draft("IO", "?export")])])
    successor = draft("IO", "?date2", Map.merge(citing(["IO-2"]), %{"title" => "The date format", "supersedes" => ["IO-1"]}))
    assert [%{"record" => "?date2", "chain" => ["?date2", "IO-2", "IO-1"]}] = rule_rows_of(propose(w, successor, moves: [leading_move("UC-1", "IO-1", "?date2")]))
  end

  # BR-226 §2: No chain of up to eleven edges leads back to its start
  test "the one where three decisions close a loop", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?db", %{"title" => "Run one database"}) | use_case_leading_to([draft("ADR", "?db")])])
    _ = standing!(w, [draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")) | use_case_leading_to([draft("ADR", "?postgres")])])
    _ = standing!(w, [draft("ADR", "?retry", Map.put(citing(["ADR-2"]), "title", "Retry from one queue")) | use_case_leading_to([draft("ADR", "?retry")])])
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-3"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    assert [%{"record" => "?db2", "chain" => ["?db2", "ADR-3", "ADR-2", "ADR-1"]}] = rule_rows_of(propose(w, successor, moves: [leading_move("UC-1", "ADR-1", "?db2")]))
  end

  # BR-226 §3: No chain of up to eleven edges leads back to its start
  test "the one where two decisions cite a third", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?db", %{"title" => "Run one database"}) | use_case_leading_to([draft("ADR", "?db")])])
    _ = standing!(w, [draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")) | use_case_leading_to([draft("ADR", "?postgres")])])
    _ = standing!(w, [draft("ADR", "?retry", Map.put(citing(["ADR-1"]), "title", "Retry from one queue")) | use_case_leading_to([draft("ADR", "?retry")])])
    both = draft("ADR", "?both", citing(["ADR-2", "ADR-3"]))
    assert {:ok, _} = propose(w, [both | use_case_leading_to([both])])
  end

  # BR-226 §3: No chain of up to eleven edges leads back to its start
  test "a loop already standing is not refused for a change that does not write it", %{writer: w, conn: conn} do
    _ = standing!(w, draft("UC", "?first", %{"title" => "Lend a book"}))
    _ = standing!(w, draft("UC", "?second", Map.put(citing(["UC-1"]), "title", "Return a book")))
    rows!(conn, "MATCH (a:Record {id: 'UC-1'}), (b:Record {id: 'UC-2'}) CREATE (a)-[:CITES {sections: []}]->(b)")

    assert {:ok, _} = propose(w, draft("UC", "?third", citing(["UC-1"])))
  end

  # BR-226: No chain of up to eleven edges leads back to its start
  test "a successor that cites the record it supersedes is outside the rule", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?db", %{"title" => "Run one database"}) | use_case_leading_to([draft("ADR", "?db")])])
    assert {:ok, _} = propose(w, draft("ADR", "?db2", Map.merge(citing(["ADR-1"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]})), moves: [leading_move("UC-1", "ADR-1", "?db2")])
  end

  # BR-226: No chain of up to eleven edges leads back to its start
  test "a held move of an edge counts as the edge it will become", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?db", %{"title" => "Run one database"}) | use_case_leading_to([draft("ADR", "?db")])])
    _ = standing!(w, [draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")) | use_case_leading_to([draft("ADR", "?postgres")])])
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-2"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    move = %{"record" => "ADR-2", "edge" => %{"to" => "ADR-1", "rel" => "CITES", "sections" => [], "from" => nil}, "successor" => "?db2", "sections" => []}
    assert [%{"record" => "?db2", "chain" => ["?db2", "ADR-2", "ADR-1"]}] = rule_rows_of(propose(w, successor, moves: [move, leading_move("UC-1", "ADR-1", "?db2")]))
  end

  # BR-226: No chain of up to eleven edges leads back to its start
  # BR-225 §7: A proposal moves each standing record's edge to what it supersedes
  test "a record another proposal proposes is not a link of a chain", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?db", %{"title" => "Run one database"}) | use_case_leading_to([draft("ADR", "?db")])])
    postgres = draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres"))
    {:ok, _} = propose(w, [postgres | use_case_leading_to([postgres])])
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-2"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    refute @rule in broken_rules(propose(w, successor, moves: [leading_move("UC-1", "ADR-1", "?db2")]))
  end

  # BR-226: No chain of up to eleven edges leads back to its start
  test "a loop that needs two held moves is refused", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?o2", %{"title" => "Run one database"}) | use_case_leading_to([draft("ADR", "?o2")])])
    _ = standing!(w, [draft("ADR", "?o3", %{"title" => "Queue jobs in Postgres"}) | use_case_leading_to([draft("ADR", "?o3")])])
    _ = standing!(w, [draft("ADR", "?x", Map.put(citing(["ADR-1"]), "title", "Retry from one queue")) | use_case_leading_to([draft("ADR", "?x")])])
    _ = standing!(w, [draft("ADR", "?y", Map.put(citing(["ADR-2"]), "title", "Back off between retries")) | use_case_leading_to([draft("ADR", "?y")])])
    s2 = draft("ADR", "?s2", Map.merge(citing(["ADR-4"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    s3 = draft("ADR", "?s3", Map.merge(citing(["ADR-3"]), %{"title" => "Queue jobs in Postgres", "supersedes" => ["ADR-2"]}))
    move = fn record, to, successor -> %{"record" => record, "edge" => %{"to" => to, "rel" => "CITES", "sections" => [], "from" => nil}, "successor" => successor, "sections" => []} end

    assert [
             %{"record" => "?s2", "chain" => ["?s2", "ADR-4", "?s3", "ADR-3", "ADR-1"]},
             %{"record" => "?s3", "chain" => ["?s3", "ADR-3", "?s2", "ADR-4", "ADR-2"]}
           ] =
             rule_rows_of(propose(w, [s2, s3], moves: [move.("ADR-3", "ADR-1", "?s2"), move.("ADR-4", "ADR-2", "?s3"), leading_move("UC-1", "ADR-1", "?s2"), leading_move("UC-2", "ADR-2", "?s3")]))
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    seed_proposal(c, "TRF-9", ~w(UL-10 BR-12 UL-9 UC-11))
    seed_standing(c, "ADR-9")
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), {from, to} <- [{id, "ADR-9"}, {"ADR-9", id}], do: seed_edge(c, from, nil, "CITES", to)

    rows = rule_rows(c, @rule, %{"op" => "propose", "proposal" => "TRF-9", "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
