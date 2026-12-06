defmodule RecsService.Rules.NoChainOfEdgesLeadsBackToTheRecordItStartsFromTest do
  use RecsService.RelateCase, async: false

  @rule "no_chain_of_edges_leads_back_to_the_record_it_starts_from"

  defp rule_rows_of({:refused, refusals}), do: Enum.find(refusals, &(&1.rule == @rule)).rows
  defp citing(ids), do: %{"cites" => Enum.map(ids, &%{"from" => nil, "to" => &1, "rel" => "CITES", "sections" => []})}

  # BR-28 §1: No chain of edges leads back to the record it starts from
  test "the one where an I/O format cites the one that cites it", %{writer: w} do
    _ = standing!(w, draft("IO", "?date", %{"title" => "The date format"}))
    _ = standing!(w, draft("IO", "?export", Map.put(citing(["IO-1"]), "title", "The loan export")))
    successor = draft("IO", "?date2", Map.merge(citing(["IO-2"]), %{"title" => "The date format", "supersedes" => ["IO-1"]}))
    assert [%{"record" => "IO-3", "chain" => ["IO-3", "IO-2", "IO-1"]}] = rule_rows_of(propose(w, successor))
  end

  # BR-28 §2: No chain of edges leads back to the record it starts from
  test "the one where three decisions close a loop", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    _ = standing!(w, draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")))
    _ = standing!(w, draft("ADR", "?retry", Map.put(citing(["ADR-2"]), "title", "Retry from one queue")))
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-3"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    assert [%{"record" => "ADR-4", "chain" => ["ADR-4", "ADR-3", "ADR-2", "ADR-1"]}] = rule_rows_of(propose(w, successor))
  end

  # BR-28 §3: No chain of edges leads back to the record it starts from
  test "the one where two decisions cite a third", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    _ = standing!(w, draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")))
    _ = standing!(w, draft("ADR", "?retry", Map.put(citing(["ADR-1"]), "title", "Retry from one queue")))
    assert {:ok, _} = propose(w, draft("ADR", "?both", citing(["ADR-2", "ADR-3"])))
  end

  # BR-28: No chain of edges leads back to the record it starts from
  test "a loop already standing is not refused for a change that does not write it", %{writer: w, conn: conn} do
    _ = standing!(w, draft("UC", "?first", %{"title" => "Lend a book"}))
    _ = standing!(w, draft("UC", "?second", Map.put(citing(["UC-1"]), "title", "Return a book")))
    rows!(conn, "MATCH (a:Record {id: 'UC-1'}), (b:Record {id: 'UC-2'}) CREATE (a)-[:CITES {sections: []}]->(b)")

    assert {:ok, _} = propose(w, draft("UC", "?third", citing(["UC-1"])))
  end

  # BR-28: No chain of edges leads back to the record it starts from
  test "a successor that cites the record it supersedes is outside the rule", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    assert {:ok, _} = propose(w, draft("ADR", "?db2", Map.merge(citing(["ADR-1"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]})))
  end

  # BR-28: No chain of edges leads back to the record it starts from
  test "a held move of an edge counts as the edge it will become", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    _ = standing!(w, draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")))
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-2"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    move = %{"record" => "ADR-2", "edge" => %{"to" => "ADR-1", "rel" => "CITES", "sections" => [], "from" => nil}, "successor" => "?db2", "sections" => []}
    assert [%{"record" => "ADR-3", "chain" => ["ADR-3", "ADR-2", "ADR-1"]}] = rule_rows_of(propose(w, successor, moves: [move]))
  end

  # BR-28: No chain of edges leads back to the record it starts from
  test "a record another proposal proposes is not a link of a chain", %{writer: w} do
    _ = standing!(w, draft("ADR", "?db", %{"title" => "Run one database"}))
    {:ok, _} = propose(w, draft("ADR", "?postgres", Map.put(citing(["ADR-1"]), "title", "Queue jobs in Postgres")))
    successor = draft("ADR", "?db2", Map.merge(citing(["ADR-2"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    refute @rule in broken_rules(propose(w, successor))
  end

  # BR-28: No chain of edges leads back to the record it starts from
  test "a loop that needs two held moves is refused", %{writer: w} do
    _ = standing!(w, draft("ADR", "?o2", %{"title" => "Run one database"}))
    _ = standing!(w, draft("ADR", "?o3", %{"title" => "Queue jobs in Postgres"}))
    _ = standing!(w, draft("ADR", "?x", Map.put(citing(["ADR-1"]), "title", "Retry from one queue")))
    _ = standing!(w, draft("ADR", "?y", Map.put(citing(["ADR-2"]), "title", "Back off between retries")))
    s2 = draft("ADR", "?s2", Map.merge(citing(["ADR-4"]), %{"title" => "Run one database", "supersedes" => ["ADR-1"]}))
    s3 = draft("ADR", "?s3", Map.merge(citing(["ADR-3"]), %{"title" => "Queue jobs in Postgres", "supersedes" => ["ADR-2"]}))
    move = fn record, to, successor -> %{"record" => record, "edge" => %{"to" => to, "rel" => "CITES", "sections" => [], "from" => nil}, "successor" => successor, "sections" => []} end

    assert [
             %{"record" => "ADR-5", "chain" => ["ADR-5", "ADR-4", "ADR-6", "ADR-3", "ADR-1"]},
             %{"record" => "ADR-6", "chain" => ["ADR-6", "ADR-3", "ADR-5", "ADR-4", "ADR-2"]}
           ] =
             rule_rows_of(propose(w, [s2, s3], moves: [move.("ADR-3", "ADR-1", "?s2"), move.("ADR-4", "ADR-2", "?s3")]))
  end
end
