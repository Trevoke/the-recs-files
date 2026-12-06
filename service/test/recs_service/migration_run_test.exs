defmodule RecsService.MigrationRunTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Migration, Reads}

  defp seed!(c) do
    rows!(c, """
    CREATE (bc:Record:BC {id: 'BC-20261202-rngh', kind: 'BC', title: 'Record management', text: 'The bounded context of record changes.', recorded_at: datetime('2026-11-28T00:00:00.000000000Z')})
    CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T00:00:00.000000000Z')})
    CREATE (bc)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T00:30:00.000000000Z')})
    CREATE (t:Record:UL {id: 'UL-20261015-aaaa', kind: 'UL', title: 'Term', text: 'A word.', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (t)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (a:Record:ADR {id: 'ADR-20261015-cccc', kind: 'ADR', title: 'Old', text: 'Uses UL-20261015-aaaa, not BR-20261202-zz9q.', used_by: 'UL-20261015-aaaa §1', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (a)-[:STATUS_CHANGE]->(:StatusChange {status: 'Retired', at: datetime('2026-11-28T03:00:00.000000000Z'), reason: 'Gone.'})
    CREATE (a)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'See UL-20261015-aaaa.', order: 0})
    CREATE (a)-[:USES {sections: []}]->(t)
    """)
  end

  @titles %{"2026-11-28T00:00:00.000000000Z" => "Name Record management", "2026-11-28T01:00:00.000000000Z" => "Define a term", "2026-11-28T03:00:00.000000000Z" => "Retire the old decision"}
  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}]

  defp migrate!(c) do
    rows = Migration.read(c)
    {:ok, plan} = Migration.plan(rows, @grouping, @titles, %{})
    Migration.run(c, plan)
  end

  test "every record is renumbered in place, its old identifier kept, its text, parts and fields repointed", %{conn: c} do
    seed!(c)
    assert {:ok, _counts} = migrate!(c)
    assert {:ok, %{record: r, parts: [p]}} = Reads.show(c, "ADR-1")
    assert r["former_id"] == "ADR-20261015-cccc"
    assert r["text"] == "Uses UL-1, not BR-20261202-zz9q."
    assert r["used_by"] == "UL-1 §1"
    assert p["text"] == "See UL-1."
  end

  test "each past proposal is a node at its own versions, outside the clock", %{conn: c} do
    seed!(c)
    [%{"last" => clock}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
    {:ok, _} = migrate!(c)
    assert {:ok, %{"title" => "Define a term", "status" => "Accepted", "recorded_at" => "2026-11-28T01:00:00.000000000Z", "records" => [%{"id" => "ADR-1"}, %{"id" => "UL-1"}]}} = Reads.proposal(c, "TRF-2")
    assert {:ok, %{"retires" => [%{"id" => "ADR-1", "reason" => "Gone."}], "history" => [%{"at" => "2026-11-28T03:00:00.000000000Z"}]}} = Reads.proposal(c, "TRF-3")
    assert [%{"last" => ^clock}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
  end

  test "every standing term belongs to its bounded context, and the sequences go on from the last number", %{conn: c, writer: w} do
    seed!(c)
    {:ok, _} = migrate!(c)
    assert [%{"bc" => "BC-1"}] = rows!(c, "MATCH (:Record {id: 'UL-1'})-[:BELONGS_TO]->(b) RETURN b.id AS bc")
    assert {:ok, %{proposal: "TRF-4", ids: %{"?n" => "UL-2"}}} = propose(w, draft("UL", "?n", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}))
  end

  test "a store that already has a proposal or a sequence is not migrated again", %{conn: c} do
    seed!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{})
    {:ok, _} = Migration.run(c, plan)
    assert {:stop, :already_migrated} = Migration.run(c, plan)
  end

  test "the edit list is applied in place, after the renumbering; an entry whose record no longer stands is left out", %{conn: c} do
    seed!(c)
    rows!(c, """
    MATCH (bc:Record {id: 'BC-20261202-rngh'}), (t:Record {id: 'UL-20261015-aaaa'})
    CREATE (bc)-[:USES {sections: []}]->(t)
    CREATE (u:Record:UL {id: 'UL-20261015-dddd', kind: 'UL', title: 'Word', text: 'A unit of speech.', used_by: 'UL-20261015-aaaa', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (u)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (u)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    """)

    edits = [
      %{"record" => "BC-20261202-rngh", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil,
        "text" => [%{"old" => "The bounded context of record changes.", "new" => "Keeps what a project has decided written down."}]},
      %{"record" => "UL-20261015-aaaa", "action" => "add", "rel" => "USES", "to" => "UL-20261015-dddd", "sections" => [], "from" => nil},
      %{"record" => "UL-20261015-dddd", "action" => "remove-field", "field" => "used_by"},
      %{"record" => "ADR-20261015-cccc", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}
    ]

    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{"UL-20261015-dddd" => "Record management"}, edits)
    assert [%{entry: 3, record: "ADR-1", status: "Retired"}] = plan.left_out
    assert {:ok, _} = Migration.run(c, plan)
    assert [] = rows!(c, "MATCH (:Record {id: 'BC-1'})-[e:USES]->() RETURN type(e) AS t")
    assert [%{"text" => "Keeps what a project has decided written down."}] = rows!(c, "MATCH (b:Record {id: 'BC-1'}) RETURN b.text AS text")
    assert [%{"t" => "UL-2"}] = rows!(c, "MATCH (:Record {id: 'UL-1'})-[:USES]->(t) RETURN t.id AS t")
    assert [%{"f" => nil}] = rows!(c, "MATCH (u:Record {id: 'UL-2'}) RETURN u.used_by AS f")
    assert [%{"n" => 1}] = rows!(c, "MATCH (:Record {id: 'ADR-1'})-[e:USES]->() RETURN count(e) AS n")
  end

  test "an edit-list entry naming an edge that does not stand stops the migration, and nothing is written", %{conn: c} do
    seed!(c)
    edits = [%{"record" => "BC-20261202-rngh", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}]
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{}, edits)
    assert {:stop, {:edit_list, 0, :edge_not_found}} = Migration.run(c, plan)
    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Proposal) RETURN count(p) AS n")
    assert [%{"id" => "BC-20261202-rngh"}] = rows!(c, "MATCH (b:Record:BC) RETURN b.id AS id")
  end

  test "an edge out of its category stops the migration after the writes, and nothing is written", %{conn: c} do
    seed!(c)
    rows!(c, "MATCH (bc:Record {id: 'BC-20261202-rngh'}), (t:Record {id: 'UL-20261015-aaaa'}) CREATE (bc)-[:USES {sections: []}]->(t)")
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{})
    assert {:stop, {:after, problems}} = Migration.run(c, plan)
    assert %{problem: :edge_out_of_category, record: "BC-1", to: "UL-1", rel: "USES"} in problems
    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Proposal) RETURN count(p) AS n")
    assert [%{"id" => "BC-20261202-rngh"}] = rows!(c, "MATCH (b:Record:BC) RETURN b.id AS id")
  end
end
