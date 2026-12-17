defmodule RecsService.MigrationRunTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Migration, Reads}

  defp sections!(c), do: {:ok, _} = RecsService.SectionMigration.run(c)

  defp seed!(c) do
    RecsService.MigrationStore.seed!(c)
    sections!(c)
  end

  @titles %{"2026-11-28T00:00:00.000000000Z" => "Name Record management", "2026-11-28T01:00:00.000000000Z" => "Define a term", "2026-11-28T03:00:00.000000000Z" => "Retire the old decision", "2026-11-28T04:00:00.000000000Z" => "Grow"}
  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}]

  defp migrate!(c) do
    rows = Migration.read(c)
    {:ok, plan} = Migration.plan(rows, @grouping, @titles, %{})
    Migration.run(c, plan)
  end

  test "every record is renumbered in place, its old identifier kept, its text, sections and fields repointed", %{conn: c} do
    seed!(c)
    assert {:ok, _counts} = migrate!(c)
    assert {:ok, %{record: r, sections: [p]}} = Reads.show(c, "ADR-1")
    assert r["former_id"] == "ADR-20261015-cccc"
    assert r["text"] == "Uses [[UL-1]], not BR-20261202-zz9q."
    assert r["used_by"] == "[[UL-1 §1]]"
    assert p["text"] == "See [[UL-1]]."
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
    n = draft("UL", "?n", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]})
    assert {:ok, %{proposal: "TRF-4", ids: %{"?n" => "UL-2"}}} = propose(w, [n | use_case_leading_to([n])])
  end

  test "a store that already has a proposal or a sequence is not migrated again", %{conn: c} do
    seed!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{})
    {:ok, _} = Migration.run(c, plan)
    assert {:stop, :already_migrated} = Migration.run(c, plan)
  end

  test "the edit list is applied in place, before the renumbering; an entry whose record no longer stands is left out", %{conn: c} do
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

  defp grow!(c) do
    rows!(c, """
    MATCH (t:Record {id: 'UL-20261015-aaaa'})
    CREATE (u:Record:ADR {id: 'ADR-20261015-eeee', kind: 'ADR', title: 'Other', text: 'Cites `UL-20261015-aaaa: Term`.', recorded_at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (u)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T01:00:00.000000000Z')})
    CREATE (u)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T02:00:00.000000000Z')})
    CREATE (u)-[:HAS_PART]->(:Part:Section {kind: 'Section', key: 'Context', text: 'Also `UL-20261015-aaaa: Term`.', order: 0})
    CREATE (u)-[:USES {sections: []}]->(t)
    """)
  end

  test "each citation is rewritten as an edge in double brackets, in the text and in its sections", %{conn: c} do
    seed!(c)
    grow!(c)
    sections!(c)
    assert {:ok, _} = migrate!(c)
    assert {:ok, %{record: r, sections: [p]}} = Reads.show(c, "ADR-2")
    assert r["text"] == "Cites [[UL-1]]."
    assert p["text"] == "Also [[UL-1]]."
  end

  test "a superseded F record is renumbered, the citations in its Requirement sections rewritten, each section's kind, key and order kept", %{conn: c} do
    seed!(c)
    RecsService.MigrationStore.grow_feature!(c)
    sections!(c)
    assert {:ok, _} = migrate!(c)
    assert {:ok, %{record: r, status: status, sections: sections}} = Reads.show(c, "F-1")

    # ADR-193 §Decision: Migrate the records once, in place
    assert {r["former_id"], status} == {"F-20261015-ffff", "Superseded"}, "F-20261015-ffff is renumbered F-1, superseded still"

    # ADR-193 §Decision: Migrate the records once, in place
    assert r["text"] == "1. Uses [[UL-1]].\n2. Rests on [[UL-1]].\n", "each citation in F-1's text is rewritten as an edge in double brackets"

    # ADR-193 §Decision: Migrate the records once, in place
    assert Enum.map(sections, &Map.take(&1, ["kind", "key", "text"])) == [
             %{"kind" => "Requirement", "key" => "1", "text" => "Uses [[UL-1]]."},
             %{"kind" => "Requirement", "key" => "2", "text" => "Rests on [[UL-1]]."}
           ],
           "F-1 holds its two Requirement sections, their kinds, keys and order kept and each citation rewritten as an edge in double brackets"
  end

  test "read as of a point before the migration, the record shows the rewritten text", %{conn: c} do
    seed!(c)
    grow!(c)
    sections!(c)
    assert {:ok, _} = migrate!(c)
    assert {:ok, %{record: r}} = Reads.show(c, "ADR-2", as_of: "2026-11-28T03:00:00.000000000Z")
    assert r["text"] == "Cites [[UL-1]]."
  end

  test "the counts give the citations rewritten and the places left", %{conn: c} do
    seed!(c)
    grow!(c)
    sections!(c)
    assert {:ok, %{cited_as_edges: 5, left: 1, left_places: [%{record: "ADR-1", id: "BR-20261202-zz9q"}]}} = migrate!(c)
  end

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  test "a made-up numbered identifier in an old text stays text, and only the dated citation of the record it collides with becomes the edge", %{conn: c} do
    seed!(c)
    rows!(c, "MATCH (r:Record {id: 'ADR-20261015-cccc'}) SET r.text = 'Uses UL-20261015-aaaa and the made-up UL-1.'")
    assert {:ok, %{left_places: left}} = migrate!(c)
    assert {:ok, %{record: r}} = Reads.show(c, "ADR-1")
    assert r["text"] == "Uses [[UL-1]] and the made-up UL-1."
    assert [] = for(%{id: "UL-1"} = p <- left, do: p)
  end

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  test "an edit-list entry whose text holds an old dated identifier applies to the original text", %{conn: c} do
    seed!(c)
    grow!(c)
    sections!(c)
    edits = [%{"record" => "ADR-20261015-eeee", "action" => "add", "rel" => "CITES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil, "text" => [%{"old" => "Cites `UL-20261015-aaaa: Term`.", "new" => "Names `UL-20261015-aaaa: Term`."}]}]
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{}, edits)
    assert {:ok, _} = Migration.run(c, plan)
    assert {:ok, %{record: r}} = Reads.show(c, "ADR-2")
    assert r["text"] == "Names [[UL-1]]."
  end

  defp plan_with(c, resolutions) do
    RecsService.MigrationStore.grow_unedged!(c)
    sections!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @titles, %{}, [], resolutions)
    plan
  end

  defp resolution(offset \\ 15), do: %{"record" => "UC-1", "id" => "IO-1", "offset" => offset, "successor" => "IO-3", "sections" => []}

  test "a vetted place is written as the edge to the successor that stands, from the section that holds it", %{conn: c} do
    seed!(c)
    {:ok, counts} = Migration.run(c, plan_with(c, [resolution()]))
    assert {:ok, %{record: %{"text" => "1. cafe\u0301\n2. as [[IO-3]] gives it\n"}, sections: [%{"text" => "2. as [[IO-3]] gives it\n"}]}} = Reads.show(c, "UC-1")
    assert [%{"to" => "IO-3", "rel" => "CITES", "from" => "2"}] = Reads.cites(c, "UC-1")
    assert %{unedged_edges: 1, unedged_text: 0, unedged_left: 1} = counts
  end

  test "a drafted place names its record and identifier by their new identifiers, its offset in the original text, and its resolution is written", %{conn: c} do
    seed!(c)
    plan = plan_with(c, [])
    assert {:ok, places} = Migration.draft_unedged(c, plan)
    assert [%{record: "UC-1", id: "IO-1", offset: 15, key: "", outcome: {:edge, "IO-3"}}] = Enum.filter(places, &(&1.record == "UC-1" and &1.key == ""))
    assert {:ok, _} = Migration.run(c, %{plan | resolutions: [resolution()]})
    assert {:ok, %{record: %{"text" => "1. cafe\u0301\n2. as [[IO-3]] gives it\n"}}} = Reads.show(c, "UC-1")
  end

  test "a vetted place with sections is written with them", %{conn: c} do
    seed!(c)
    {:ok, _} = Migration.run(c, plan_with(c, [%{resolution() | "sections" => ["1", "2"]}]))
    assert {:ok, %{record: %{"text" => "1. cafe\u0301\n2. as [[IO-3 §1, §2]] gives it\n"}}} = Reads.show(c, "UC-1")
    assert [%{"sections" => ["1", "2"]}] = Reads.cites(c, "UC-1")
  end

  test "a standing record's place with no resolution stops the migration, and nothing is written", %{conn: c} do
    seed!(c)
    assert {:stop, {:unedged, problems}} = Migration.run(c, plan_with(c, []))
    assert [%{problem: :unresolved, record: "UC-1", id: "IO-1", offset: 15}] = problems
    assert [] = rows!(c, "MATCH (p:Proposal) RETURN p", %{})
  end

  test "a resolution whose record does not hold the id at the offset stops the migration, naming it", %{conn: c} do
    seed!(c)
    assert {:stop, {:unedged, problems}} = Migration.run(c, plan_with(c, [resolution(), resolution(16)]))
    assert [%{problem: :unmatched, record: "UC-1", id: "IO-1", offset: 16}] = problems
    assert [] = rows!(c, "MATCH (p:Proposal) RETURN p", %{})
    assert [%{"id" => "UC-20261015-rrrr"}] = rows!(c, "MATCH (r:Record:UC) RETURN r.id AS id", %{})
  end

  test "a resolution of the section's key does not match a place in the record's text", %{conn: c} do
    seed!(c)
    assert {:stop, {:unedged, problems}} = Migration.run(c, plan_with(c, [Map.put(resolution(), "key", "section:2")]))
    assert %{problem: :unmatched, record: "UC-1", id: "IO-1", offset: 15, key: "section:2"} in problems
    assert %{problem: :unresolved, record: "UC-1", id: "IO-1", offset: 15} in problems
  end

  defp second_successor!(c) do
    rows!(c, """
    CREATE (k:Record:IO {id: 'IO-20261206-kkkk', kind: 'IO', title: 'Fourth', text: 'x', recorded_at: datetime('2026-11-28T04:00:00.000000000Z')})
    CREATE (k)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T04:00:00.000000000Z')})
    CREATE (k)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T05:00:00.000000000Z')})
    """)

    rows!(c, "MATCH (k:Record {id: 'IO-20261206-kkkk'}), (p:Record {id: 'IO-20261203-pppp'}) CREATE (k)-[:SUPERSEDES {sections: []}]->(p)")
  end

  # BR-80 §1, §2: An updated edge goes to the successor and sections that carry what its record rests on
  test "an asking place resolved to text stays as written, writes no edge, and is counted and listed as left", %{conn: c} do
    seed!(c)
    second_successor!(c)
    text = %{"record" => "UC-1", "id" => "IO-1", "offset" => 15, "text" => true}
    assert {:ok, %{unedged_edges: 0, unedged_text: 1, left_places: left}} = Migration.run(c, plan_with(c, [text]))
    assert {:ok, %{record: %{"text" => "1. cafe\u0301\n2. as IO-1 gives it\n"}, sections: [%{"text" => "2. as IO-1 gives it\n"}]}} = Reads.show(c, "UC-1")
    assert [] = Reads.cites(c, "UC-1")
    assert %{record: "UC-1", id: "IO-1", offset: 15} in left
  end

  test "a resolution with both a successor and text stops the migration naming the place", %{conn: c} do
    seed!(c)
    both = Map.put(resolution(), "text", true)
    assert {:stop, {:unedged, [%{problem: :resolution_form, record: "UC-1", id: "IO-1", offset: 15}]}} = Migration.run(c, plan_with(c, [both]))
  end

  test "a resolution with neither a successor nor text stops the migration naming the place", %{conn: c} do
    seed!(c)
    neither = %{"record" => "UC-1", "id" => "IO-1", "offset" => 15}
    assert {:stop, {:unedged, [%{problem: :resolution_form, record: "UC-1", id: "IO-1", offset: 15}]}} = Migration.run(c, plan_with(c, [neither]))
  end

  test "a resolution whose successor does not stand stops the migration, naming it", %{conn: c} do
    seed!(c)
    assert {:stop, {:unedged, [%{problem: :successor_not_standing, record: "UC-1", successor: "IO-2"}]}} = Migration.run(c, plan_with(c, [%{resolution() | "successor" => "IO-2"}]))
    assert [] = rows!(c, "MATCH (p:Proposal) RETURN p", %{})
  end

  test "a resolution whose successor is of a category the record's category does not point to stops the migration", %{conn: c} do
    seed!(c)
    assert {:stop, {:unedged, [%{problem: :successor_out_of_category, record: "UC-1", successor: "BC-1"}]}} = Migration.run(c, plan_with(c, [%{resolution() | "successor" => "BC-1"}]))
  end

  test "a resolution whose successor is of a category a feature's category does not point to is written", %{conn: c} do
    seed!(c)
    rows!(c, """
    CREATE (z:Record:IO {id: 'IO-20261204-zzzz', kind: 'IO', title: 'Lone', text: 'x', recorded_at: datetime('2026-11-28T04:00:00.000000000Z')})
    CREATE (f:Record:F {id: 'F-20261015-ffff', kind: 'F', title: 'Do', text: 'as IO-20261204-zzzz gives it\n', recorded_at: datetime('2026-11-28T04:00:00.000000000Z')})
    CREATE (z)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T04:00:00.000000000Z')})
    CREATE (z)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T05:00:00.000000000Z')})
    CREATE (z)-[:STATUS_CHANGE]->(:StatusChange {status: 'Superseded', at: datetime('2026-11-28T06:00:00.000000000Z')})
    CREATE (f)-[:STATUS_CHANGE]->(:StatusChange {status: 'Proposed', at: datetime('2026-11-28T04:00:00.000000000Z')})
    CREATE (f)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime('2026-11-28T05:00:00.000000000Z')})
    """)
    adr = %{"record" => "F-1", "id" => "IO-3", "offset" => 3, "successor" => "UL-1", "sections" => []}
    assert {:ok, _} = Migration.run(c, plan_with(c, [%{resolution() | "successor" => "IO-4"}, adr]))
  end

  @moved_titles Map.merge(@titles, %{"2026-11-28T06:00:00.000000000Z" => "Move"})
  @move %{
    "record" => "ADR-20261015-ffff",
    "section" => "Context",
    "rel" => "CITES",
    "from" => %{"to" => "ADR-20261015-dddd", "sections" => ["Decision"]},
    "to" => %{"to" => "ADR-20261128-eeee", "sections" => ["Decision"]}
  }

  defp migrate_moved!(c) do
    seed!(c)
    RecsService.MigrationStore.grow_moved!(c)
    sections!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @moved_titles, %{}, [], [], [@move])
    {:ok, _} = Migration.run(c, plan)
  end

  test "the edge is moved at the version that accepted its proposal, with its node", %{conn: c} do
    migrate_moved!(c)
    assert [%{"to" => "ADR-4", "sections" => ["Decision"], "from" => "Context"}] = Reads.cites(c, "ADR-3")
    assert {:ok, %{record: %{"text" => "Intro.\nCites [[ADR-4 §Decision]] here.\n"}}} = Reads.show(c, "ADR-3")

    assert {:ok, %{"history" => [%{"at" => agreed}]}} = Reads.proposal(c, "TRF-5")
    assert [%{"at" => at}] = rows!(c, "MATCH (:Record {id: 'ADR-3'})-[:EDGE_MOVE]->(m:EdgeMove) RETURN toString(m.at) AS at")
    assert RecsService.Stamp.nine(at) == agreed
    assert agreed == "2026-11-28T07:00:00.000000000Z"
  end

  test "the past proposal holds the move", %{conn: c} do
    migrate_moved!(c)

    assert {:ok, %{"moves" => [%{"record" => "ADR-3", "rel" => "CITES", "from" => "Context", "to" => "ADR-2", "edge_sections" => ["Decision"], "successor" => "ADR-4", "sections" => ["Decision"]}]}} =
             Reads.proposal(c, "TRF-5")
  end

  test "read as of before that version, the edge names the record it named", %{conn: c} do
    migrate_moved!(c)
    assert [%{"to" => "ADR-2"}] = Reads.cites(c, "ADR-3", as_of: "2026-11-28T06:00:00.000000000Z")
  end

  test "an edge a move names that the record does not hold, as the move names it, stops the migration, and nothing is written", %{conn: c} do
    seed!(c)
    RecsService.MigrationStore.grow_moved!(c)
    sections!(c)
    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, @moved_titles, %{}, [], [], [put_in(@move, ["from", "sections"], ["Consequences"])])
    assert {:stop, {:moves, [%{move: 0, problem: :edge_not_found}]}} = Migration.run(c, plan)
    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Proposal) RETURN count(p) AS n")
  end

  test "read as of before the version that accepted the proposal, the record shows its old text and edge; as of that version, the new", %{conn: c} do
    migrate_moved!(c)
    assert {:ok, %{record: %{"text" => "Intro.\nCites [[ADR-2 §Decision]] here.\n"}}} = Reads.show(c, "ADR-3", as_of: "2026-11-28T06:59:59.999999999Z")
    assert [%{"to" => "ADR-2"}] = Reads.cites(c, "ADR-3", as_of: "2026-11-28T06:59:59.999999999Z")
    assert {:ok, %{record: %{"text" => "Intro.\nCites [[ADR-4 §Decision]] here.\n"}}} = Reads.show(c, "ADR-3", as_of: "2026-11-28T07:00:00.000000000Z")
    assert [%{"to" => "ADR-4"}] = Reads.cites(c, "ADR-3", as_of: "2026-11-28T07:00:00.000000000Z")
  end

  defp move_of(record, named, successor, sections),
    do: %{"record" => record, "section" => "Context", "rel" => "CITES", "from" => %{"to" => named, "sections" => ["Decision"]}, "to" => %{"to" => successor, "sections" => sections}}

  defp twice_titles, do: Map.put(@moved_titles, "2026-11-28T06:30:00.000000000Z", "Move again")

  test "two proposals on one record, agreed in the opposite order to their making, are undone latest version first", %{conn: c} do
    seed!(c)
    RecsService.MigrationStore.grow_moved!(c)
    RecsService.MigrationStore.grow_moved_twice!(c)
    sections!(c)

    moves = [
      move_of("ADR-20261015-ffff", "ADR-20261015-dddd", "ADR-20261128-eeee", []),
      move_of("ADR-20261015-ffff", "ADR-20261015-hhhh", "ADR-20261128-iiii", [])
    ]

    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, twice_titles(), %{}, [], [], moves)
    assert {:ok, _} = Migration.run(c, plan)
    prefix = "Intro.\nCites "
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, "ADR-3")
    assert now == prefix <> "[[ADR-5]] and [[ADR-6]] here.\n"
    assert {:ok, %{record: %{"text" => between}}} = Reads.show(c, "ADR-3", as_of: "2026-11-28T06:50:00.000000000Z")
    assert between == prefix <> "[[ADR-2 §Decision]] and [[ADR-6]] here.\n"
    assert {:ok, %{record: %{"text" => before}}} = Reads.show(c, "ADR-3", as_of: "2026-11-28T06:40:00.000000000Z")
    assert before == prefix <> "[[ADR-2 §Decision]] and [[ADR-4 §Decision]] here.\n"
  end

  test "two moves on one record in one proposal are undone, and a read before the agreement gives the original text", %{conn: c} do
    seed!(c)
    RecsService.MigrationStore.grow_moved!(c)
    RecsService.MigrationStore.grow_moved_twice!(c)
    sections!(c)
    rows!(c, "MATCH (e:Record {id: 'ADR-20261128-eeee'}), (h:Record {id: 'ADR-20261015-hhhh'}) CREATE (e)-[:SUPERSEDES {sections: []}]->(h)")

    moves = [
      move_of("ADR-20261015-ffff", "ADR-20261015-dddd", "ADR-20261128-eeee", []),
      move_of("ADR-20261015-ffff", "ADR-20261015-hhhh", "ADR-20261128-eeee", ["Decision"])
    ]

    {:ok, plan} = Migration.plan(Migration.read(c), @grouping, twice_titles(), %{}, [], [], moves)
    assert {:ok, _} = Migration.run(c, plan)
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, "ADR-3")
    assert now == "Intro.\nCites [[ADR-5]] and [[ADR-5 §Decision]] here.\n"
    assert {:ok, %{record: %{"text" => before}}} = Reads.show(c, "ADR-3", as_of: "2026-11-28T06:59:00.000000000Z")
    assert before == "Intro.\nCites [[ADR-2 §Decision]] and [[ADR-4 §Decision]] here.\n"
  end
end
