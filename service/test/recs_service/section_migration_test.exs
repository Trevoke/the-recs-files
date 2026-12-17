defmodule RecsService.SectionMigrationTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, SectionMigration}

  setup %{conn: c}, do: seed_bounded_context(c)

  @unmigrate [
    "MATCH (p:Section) WHERE p.kind <> 'Section' REMOVE p:Section SET p:Part",
    "MATCH (p:Section) WHERE p.kind = 'Section' SET p:Part",
    "MATCH (r)-[h:HAS_SECTION]->(p) CREATE (r)-[:HAS_PART]->(p) DELETE h",
    "MATCH (m:EdgeMove) WHERE m.keys IS NOT NULL SET m.keys = [k IN m.keys | CASE WHEN k STARTS WITH 'section:' THEN 'part:' + substring(k, 8) ELSE k END]",
    "DROP INDEX sectionSearch IF EXISTS",
    "CREATE FULLTEXT INDEX partSearch IF NOT EXISTS FOR (n:Part) ON EACH [n.key, n.text]"
  ]

  defp unmigrate!(c), do: Enum.each(@unmigrate, &rows!(c, &1))

  defp moved!(w) do
    library!(w)
    {:ok, %{proposal: p, version: before}} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, p)
    before
  end

  defp reads(c, before) do
    {:ok, now} = Reads.show(c, "UC-2")
    {:ok, then} = Reads.show(c, "UC-2", as_of: before)
    {Map.delete(now, :proposals), then, Reads.search(c, "reserved"), Reads.cited_by(c, "UC-3"), Reads.cites(c, "UC-2", as_of: before)}
  end

  test "a store of parts reads as it did once its parts are migrated to sections", %{writer: w, conn: c} do
    before = moved!(w)
    expected = reads(c, before)
    unmigrate!(c)

    assert {:ok, %{sections: s, has_section: h, edge_moves: m}} = SectionMigration.run(c)
    assert s > 0, "the migration relabels the store's parts"
    assert h > 0, "the migration moves the store's HAS_PART edges"
    assert m > 0, "the migration rewrites the keys of the store's edge moves"
    assert reads(c, before) == expected
    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Part) RETURN count(p) AS n")
    assert [%{"n" => 0}] = rows!(c, "MATCH ()-[h:HAS_PART]->() RETURN count(h) AS n")
  end

  test "a read as of a version before a move gives the section's text as it stood", %{writer: w, conn: c} do
    before = moved!(w)
    unmigrate!(c)
    {:ok, _} = SectionMigration.run(c)

    {:ok, then} = Reads.show(c, "UC-2", as_of: before)
    assert then.record["text"] =~ "[[UC-1 §4]]"
  end

  test "an architectural decision's section reads by its key once migrated", %{writer: w, conn: c} do
    decision = draft("ADR", "?adr", %{"title" => "Decide", "text" => "** Context\nThe context.\n",
                                      "sections" => [%{"kind" => "Section", "key" => "Context", "text" => "The context."}]})
    %{"?adr" => adr} = standing!(w, [decision | use_case_leading_to([decision])])

    expected = Reads.show(c, adr)
    unmigrate!(c)
    assert [%{"l" => labels}] = rows!(c, "MATCH (:Record {id: $id})-[:HAS_PART]->(p {key: 'Context'}) RETURN labels(p) AS l", %{"id" => adr})
    assert Enum.sort(labels) == ["Part", "Section"]

    {:ok, _} = SectionMigration.run(c)

    assert Reads.show(c, adr) == expected
    assert [%{"l" => ["Section"], "k" => "Section"}] =
             rows!(c, "MATCH (:Record {id: $id})-[:HAS_SECTION]->(p:Section {key: 'Context'}) RETURN labels(p) AS l, p.kind AS k", %{"id" => adr})
  end

  test "a property named part is renamed section", %{conn: c} do
    rows!(c, "CREATE (:Probe {part: 'Context'})")
    {:ok, %{properties: 1}} = SectionMigration.run(c)
    assert [%{"s" => "Context", "p" => nil}] = rows!(c, "MATCH (n:Probe) RETURN n.section AS s, n.part AS p")
  end

  test "a migrated store is left as it is", %{writer: w, conn: c} do
    moved!(w)
    assert {:ok, %{sections: 0, has_section: 0, edge_moves: 0, properties: 0}} = SectionMigration.run(c)
  end
end
