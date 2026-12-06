defmodule RecsService.MigrationPlanTest do
  use ExUnit.Case, async: true

  alias RecsService.Migration

  @rows %{
    records: [
      %{"id" => "UL-20261015-bbbb", "kind" => "UL"},
      %{"id" => "UL-20261015-aaaa", "kind" => "UL"},
      %{"id" => "ADR-20261015-cccc", "kind" => "ADR"},
      %{"id" => "BC-20261202-rngh", "kind" => "BC", "title" => "Record management"}
    ],
    statuses: [
      %{"id" => "UL-20261015-aaaa", "status" => "Proposed", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Proposed", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-aaaa", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Proposed", "at" => "2026-11-28T00:00:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Accepted", "at" => "2026-11-28T00:30:00.000000000Z", "reason" => nil},
      %{"id" => "ADR-20261015-cccc", "status" => "Retired", "at" => "2026-11-28T03:00:00.000000000Z", "reason" => "Gone."},
      %{"id" => "BC-20261202-rngh", "status" => "Proposed", "at" => "2026-11-28T00:00:00.000000000Z", "reason" => nil},
      %{"id" => "BC-20261202-rngh", "status" => "Accepted", "at" => "2026-11-28T00:30:00.000000000Z", "reason" => nil}
    ],
    belongs: []
  }

  @grouping [%{"heading" => "Record management", "term" => "UL-20261015-aaaa"}, %{"heading" => "Record management", "term" => "UL-20261015-bbbb"}]
  @titles %{"2026-11-28T00:00:00.000000000Z" => "First", "2026-11-28T01:00:00.000000000Z" => "Two terms", "2026-11-28T03:00:00.000000000Z" => "Retire it"}

  test "records are numbered within each kind in the order of their old identifiers" do
    {:ok, plan} = Migration.plan(@rows, @grouping, @titles, %{})
    assert plan.numbers == %{"UL-20261015-aaaa" => "UL-1", "UL-20261015-bbbb" => "UL-2", "ADR-20261015-cccc" => "ADR-1", "BC-20261202-rngh" => "BC-1"}
  end

  test "each group proposed at one version and accepted whole is a proposal, numbered in the order of its versions; a direct retirement is one too" do
    {:ok, plan} = Migration.plan(@rows, @grouping, @titles, %{})

    assert [
             %{id: "TRF-1", title: "First", made_at: "2026-11-28T00:00:00.000000000Z", agreed_at: "2026-11-28T00:30:00.000000000Z", records: ["ADR-1", "BC-1"], retires: []},
             %{id: "TRF-2", title: "Two terms", records: ["UL-1", "UL-2"]},
             %{id: "TRF-3", title: "Retire it", made_at: "2026-11-28T03:00:00.000000000Z", agreed_at: "2026-11-28T03:00:00.000000000Z", records: [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}]}
           ] = plan.proposals
  end

  test "a group not accepted whole at one version stops the plan" do
    statuses = Enum.map(@rows.statuses, fn
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted"} = s -> %{s | "at" => "2026-11-28T02:30:00.000000000Z"}
      s -> s
    end)

    assert {:stop, [%{problem: :not_accepted_whole, at: "2026-11-28T01:00:00.000000000Z"}]} =
             Migration.plan(%{@rows | statuses: statuses}, @grouping, @titles, %{})
  end

  test "a proposal with no agreed title stops the plan" do
    assert {:stop, [%{problem: :no_title, at: "2026-11-28T03:00:00.000000000Z"}]} =
             Migration.plan(@rows, @grouping, Map.delete(@titles, "2026-11-28T03:00:00.000000000Z"), %{})
  end

  test "each standing term with no bounded context is linked, from the grouping or as placed; sequences end at each kind's count" do
    {:ok, plan} = Migration.plan(@rows, [hd(@grouping)], @titles, %{"UL-20261015-bbbb" => "Record management"})
    assert plan.links == [%{"term" => "UL-1", "bc" => "BC-1"}, %{"term" => "UL-2", "bc" => "BC-1"}]
    assert plan.sequences == %{"ADR" => 1, "BC" => 1, "UL" => 2, "TRF" => 3}
  end

  test "repointing replaces each mapped old identifier and leaves any other" do
    assert "UL-1 and BR-20261202-zz9q" == Migration.repoint("UL-20261015-aaaa and BR-20261202-zz9q", %{"UL-20261015-aaaa" => "UL-1"})
  end

  @edit_rows %{
    records: [%{"id" => "UL-20261015-aaaa", "kind" => "UL"}, %{"id" => "UL-20261015-bbbb", "kind" => "UL"}, %{"id" => "UL-20261015-cccc", "kind" => "UL"}],
    statuses: [
      %{"id" => "UL-20261015-aaaa", "status" => "Accepted", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-aaaa", "status" => "Superseded", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-bbbb", "status" => "Accepted", "at" => "2026-11-28T02:00:00.000000000Z", "reason" => nil},
      %{"id" => "UL-20261015-cccc", "status" => "Accepted", "at" => "2026-11-28T01:00:00.000000000Z", "reason" => nil}
    ],
    supersedes: [%{"new" => "UL-20261015-bbbb", "old" => "UL-20261015-aaaa"}]
  }
  @edit_numbers %{"UL-20261015-aaaa" => "UL-1", "UL-20261015-bbbb" => "UL-2", "UL-20261015-cccc" => "UL-3"}

  test "an edit-list entry whose record no longer stands is left out, naming the record's standing successors" do
    e = %{"record" => "UL-20261015-aaaa", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-cccc", "sections" => [], "from" => nil}
    assert %{edits: [], left_out: [%{entry: 0, record: "UL-1", status: "Superseded", successors: ["UL-2"]}], retargeted: [], problems: []} =
             Migration.edit_list([e], @edit_rows, @edit_numbers)
  end

  test "an add from a standing record to one superseded since points at its standing successor, renumbered, its text repointed" do
    e = %{"record" => "UL-20261015-cccc", "action" => "add", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil,
          "text" => [%{"old" => "A UL-20261015-aaaa.", "new" => "A UL-20261015-bbbb."}]}
    assert %{edits: [%{"entry" => 0, "record" => "UL-3", "to" => "UL-2", "text" => [%{"old" => "A UL-1.", "new" => "A UL-2."}]}],
             retargeted: [%{entry: 0, record: "UL-3", from: "UL-1", to: "UL-2"}], left_out: [], problems: []} =
             Migration.edit_list([e], @edit_rows, @edit_numbers)
  end

  test "an add that points at a record with no one standing successor stops the plan" do
    rows = %{@edit_rows | supersedes: []}
    e = %{"record" => "UL-20261015-cccc", "action" => "add", "rel" => "USES", "to" => "UL-20261015-aaaa", "sections" => [], "from" => nil}
    assert %{problems: [%{problem: :no_single_successor, entry: 0, to: "UL-1", successors: []}]} = Migration.edit_list([e], rows, @edit_numbers)
  end

  defp rec(id), do: %{"id" => id, "kind" => hd(String.split(id, "-"))}
  defp st(id, status, at), do: %{"id" => id, "status" => status, "at" => at, "reason" => nil}

  test "ids are numbered by the integer of their number, not as text" do
    rows = %{records: [rec("EX-10-aaaa"), rec("EX-9-aaaa")], statuses: [], belongs: []}
    {:ok, plan} = Migration.plan(rows, [], %{}, %{})
    assert %{"EX-9-aaaa" => "EX-1", "EX-10-aaaa" => "EX-2"} = plan.numbers
  end

  test "a proposal lists its records in the numeric order of their numbers" do
    ids = for n <- 1..11, do: "EX-20261015-" <> String.pad_leading("#{n}", 2, "0")
    at = "2026-11-28T00:00:00.000000000Z"
    rows = %{records: Enum.map(ids, &rec/1), statuses: Enum.flat_map(ids, &[st(&1, "Proposed", at), st(&1, "Accepted", at)]), belongs: []}
    {:ok, plan} = Migration.plan(rows, [], %{at => "All"}, %{})
    assert [%{records: records}] = plan.proposals
    assert records == for(n <- 1..11, do: "EX-#{n}")
  end

  test "versions of different digit counts are ordered as instants" do
    rows = fn first, second ->
      %{@edit_rows | statuses: [st("UL-20261015-aaaa", "Accepted", first), st("UL-20261015-aaaa", "Superseded", second) | tl(tl(@edit_rows.statuses))]}
    end

    e = %{"record" => "UL-20261015-aaaa", "action" => "drop", "rel" => "USES", "to" => "UL-20261015-cccc", "sections" => [], "from" => nil}

    assert %{left_out: [%{status: "Superseded"}]} =
             Migration.edit_list([e], rows.("2026-11-28T00:00:00.12Z", "2026-11-28T00:00:00.123Z"), @edit_numbers)

    assert %{left_out: [%{status: "Superseded"}]} =
             Migration.edit_list([e], rows.("2026-11-28T00:00:00Z", "2026-11-28T00:00:00.5Z"), @edit_numbers)
  end

  test "records proposed at one instant written with different digit counts are one group" do
    a = "EX-20261015-aaaa"
    b = "EX-20261015-bbbb"
    rows = %{
      records: [rec(a), rec(b)],
      statuses: [st(a, "Proposed", "2026-11-28T00:00:01Z"), st(b, "Proposed", "2026-11-28T00:00:01.000000000Z"),
                 st(a, "Accepted", "2026-11-28T00:00:02Z"), st(b, "Accepted", "2026-11-28T00:00:02.000000000Z")],
      belongs: []
    }

    {:ok, plan} = Migration.plan(rows, [], %{"2026-11-28T00:00:01.000000000Z" => "Both"}, %{})
    assert [%{records: ["EX-1", "EX-2"], made_at: "2026-11-28T00:00:01.000000000Z"}] = plan.proposals
  end

  test "the problems of groups not accepted whole come in the order of their versions" do
    ids = for n <- 1..3, do: "EX-20261015-" <> "a#{n}"
    [x, y, z] = ids
    t = fn n -> "2026-11-28T00:00:0#{n}.000000000Z" end
    rows = %{
      records: Enum.map(ids, &rec/1),
      statuses: [st(z, "Proposed", t.(3)), st(y, "Proposed", t.(2)), st(x, "Proposed", t.(1))],
      belongs: []
    }

    assert {:stop, [%{at: a1}, %{at: a2}, %{at: a3}]} = Migration.plan(rows, [], %{}, %{})
    assert [a1, a2, a3] == [t.(1), t.(2), t.(3)]
  end

  @moved_rows %{
    records: @rows.records ++ for(id <- ~w(ADR-20261015-dddd ADR-20261015-ffff ADR-20261128-eeee ADR-20261015-gggg), do: %{"id" => id, "kind" => "ADR"}),
    statuses:
      @rows.statuses ++
        [
          %{"id" => "ADR-20261015-dddd", "status" => "Proposed", "at" => "2026-11-28T04:00:00.000000000Z", "reason" => nil},
          %{"id" => "ADR-20261015-ffff", "status" => "Proposed", "at" => "2026-11-28T04:00:00.000000000Z", "reason" => nil},
          %{"id" => "ADR-20261015-dddd", "status" => "Accepted", "at" => "2026-11-28T05:00:00.000000000Z", "reason" => nil},
          %{"id" => "ADR-20261015-ffff", "status" => "Accepted", "at" => "2026-11-28T05:00:00.000000000Z", "reason" => nil},
          %{"id" => "ADR-20261128-eeee", "status" => "Proposed", "at" => "2026-11-28T06:00:00.000000000Z", "reason" => nil},
          %{"id" => "ADR-20261128-eeee", "status" => "Accepted", "at" => "2026-11-28T07:00:00.000000000Z", "reason" => nil},
          %{"id" => "ADR-20261015-dddd", "status" => "Superseded", "at" => "2026-11-28T07:00:00.000000000Z", "reason" => nil}
        ],
    belongs: [],
    supersedes: [%{"new" => "ADR-20261128-eeee", "old" => "ADR-20261015-dddd"}]
  }
  @moved_titles Map.merge(@titles, %{"2026-11-28T04:00:00.000000000Z" => "Rest", "2026-11-28T06:00:00.000000000Z" => "Move"})
  @move %{
    "record" => "ADR-20261015-ffff",
    "part" => "Context",
    "rel" => "CITES",
    "from" => %{"to" => "ADR-20261015-dddd", "sections" => ["Decision"]},
    "to" => %{"to" => "ADR-20261128-eeee", "sections" => ["Decision"]}
  }

  defp moved(moves), do: Migration.plan(@moved_rows, @grouping, @moved_titles, %{}, [], [], moves)

  test "each move is held by the past proposal whose record it moves to, in the new identifiers" do
    {:ok, plan} = moved([@move])

    assert [%{id: "TRF-5", records: ["ADR-5"], moves: [held]}] = Enum.filter(plan.proposals, &(&1.moves != []))

    assert held == %{
             "record" => "ADR-3",
             "rel" => "CITES",
             "from" => "Context",
             "to" => "ADR-2",
             "edge_sections" => ["Decision"],
             "successor" => "ADR-5",
             "sections" => ["Decision"]
           }
  end

  test "a move to a record no past proposal holds, or that does not supersede the record the edge names, stops the plan" do
    no_supersede = put_in(@move, ["to", "to"], "ADR-20261015-cccc")
    no_proposal = put_in(@move, ["to", "to"], "ADR-20261015-gggg")
    unknown = put_in(@move, ["to", "to"], "ADR-20261015-zzzz")

    assert {:stop, [%{move: 0, problem: :does_not_supersede}, %{move: 1, problem: :no_proposal}, %{move: 2, problem: :unknown_record}]} =
             moved([no_supersede, no_proposal, unknown])
  end

  test "an edge moved twice stops the plan" do
    assert {:stop, [%{move: 1, problem: :moved_twice}]} = moved([@move, @move])
  end

  @numbers %{"UC-20261205-h9yd" => "UC-7", "BR-20261203-8rrx" => "BR-3", "ADR-20261205-fpbt" => "ADR-12"}
  defp cite(text, edges \\ ["UC-20261205-h9yd", "BR-20261203-8rrx", "ADR-20261205-fpbt"]), do: Migration.cite_as_edges(text, edges, @numbers)

  test "a record name in backticks becomes the edge, with its sections and no title" do
    assert {"- 5a1: [[BR-3]]; [[UC-7 §5, §6]]\n", 2, []} =
             cite("- 5a1: `BR-20261203-8rrx: A successor replaces only a standing record`; `UC-20261205-h9yd §5, §6: Agree to a proposal`\n")
  end

  test "a record name wrapped over two lines is one citation" do
    assert {"as [[ADR-12]] found.", 1, []} = cite("as `ADR-20261205-fpbt: A record refers to another\nrecord by an org link to its file` found.")
  end

  test "an org link becomes the edge" do
    assert {"as [[ADR-12]] says", 1, []} = cite("as [[./adr-x.org][ADR-20261205-fpbt: A record's text cites each of its edges without the record name of the record it names]] says")
  end

  test "a bare identifier, and one in backticks alone, become the edge" do
    assert {"as [[UC-7 §2b]] gives; [[BR-3]]", 2, []} = cite("as UC-20261205-h9yd §2b gives; `BR-20261203-8rrx`")
  end

  test "a place inside a block is left to renumbering" do
    text = "#+begin_src lean\nimport «BR-20261203-8rrx»\n#+end_src\n"
    assert {^text, 0, []} = cite(text)
  end

  test "a place naming a record the record has no edge to is left, and listed" do
    assert {"as IO-20261203-ptjt gives", 0, [%{id: "IO-20261203-ptjt", offset: 3}]} = cite("as IO-20261203-ptjt gives")
  end

  test "a text that names no record is unchanged" do
    assert {"Nothing cited.", 0, []} = cite("Nothing cited.")
  end

  test "a bare identifier takes every section written after it" do
    assert {"as [[UC-7 §2, §3]] and [[UC-7 §2, §3, §4a]] hold", 2, []} =
             cite("as UC-20261205-h9yd §2, §3 and UC-20261205-h9yd §2, §3, §4a hold")
  end

  test "a bare section at a sentence end leaves the full stop" do
    assert {"see [[UC-7 §3]].", 1, []} = cite("see UC-20261205-h9yd §3.")
  end

  test "an edge already written is left, and running twice changes nothing" do
    text = "as [[UC-20261205-h9yd §2]] and [[BR-20261203-8rrx]] say"
    assert {^text, 0, []} = cite(text)
    {once, _, _} = cite("as `UC-20261205-h9yd §2: X` say")
    assert {^once, 0, []} = cite(once)
  end

  test "an identifier in the edges with no number raises, naming it" do
    assert_raise ArgumentError, ~r/UC-20261205-zzzz/, fn -> cite("as UC-20261205-zzzz", ["UC-20261205-zzzz"]) end
  end

  test "an org link and a record name inside a block are untouched, and an unknown one is not listed" do
    text = "#+begin_src lean\n[[./x.org][UC-20261205-h9yd: T]] `BR-20261203-8rrx: T` IO-20261203-ptjt\n#+end_src\n"
    assert {^text, 0, []} = cite(text)
  end

  test "an unknown identifier written as an org link with sections is listed" do
    assert {_, 0, [%{id: "IO-20261203-ptjt", offset: 3}]} = cite("as [[./x.org][IO-20261203-ptjt §2: T]] ok")
  end

  test "sections wrapped over lines are one list" do
    assert {"as [[UC-7 §1, §3]] ok", 1, []} = cite("as `UC-20261205-h9yd §1,\n§3: T` ok")
  end

  test "an offset counts codepoints after multibyte text" do
    assert {_, 0, [%{id: "IO-20261203-ptjt", offset: 6}]} = cite("é«»é« IO-20261203-ptjt")
  end

  test "rewritten and left places come in the order of the text" do
    assert {"[[UC-7]] IO-20261203-aaaa [[BR-3]] IO-20261203-bbbb", 2, [%{id: "IO-20261203-aaaa", offset: 17}, %{id: "IO-20261203-bbbb", offset: 51}]} =
             cite("UC-20261205-h9yd IO-20261203-aaaa BR-20261203-8rrx IO-20261203-bbbb")
  end

  test "a numbered identifier is rewritten, and a prefix that is no record kind is neither rewritten nor listed" do
    assert {"as [[UC-7 §2]] in UTF-8 and ISO-8601, IO-9 left", 1, [%{id: "IO-9", offset: 39}]} =
             Migration.cite_as_edges("as `UC-7 §2: T` in UTF-8 and ISO-8601, IO-9 left", ["UC-7"], %{"UC-7" => "UC-7"})
  end

  defp unedged_rows do
    %{
    records: for(id <- ~w(IO-20261203-pppp IO-20261204-gggg IO-20261205-jjjj IO-20261205-kkkk IO-20261204-ssss IO-20261204-tttt IO-20261204-uuuu ADR-20261015-dddd ADR-20261128-eeee ADR-20261128-hhhh UC-20261015-aaaa F-20261015-ffff UW-20261015-wwww), do: rec(id)),
    statuses: [
      st("IO-20261203-pppp", "Superseded", "2026-11-28T01:00:00Z"),
      st("IO-20261204-gggg", "Superseded", "2026-11-28T01:00:00Z"),
      st("IO-20261205-jjjj", "Accepted", "2026-11-28T01:00:00Z"),
      st("IO-20261205-kkkk", "Accepted", "2026-11-28T01:00:00Z"),
      st("IO-20261204-ssss", "Retired", "2026-11-28T01:00:00Z"),
      st("IO-20261204-tttt", "Abandoned", "2026-11-28T01:00:00Z"),
      st("IO-20261204-uuuu", "Superseded", "2026-11-28T01:00:00Z"),
      st("ADR-20261015-dddd", "Superseded", "2026-11-28T01:00:00Z"),
      st("ADR-20261128-eeee", "Accepted", "2026-11-28T01:00:00Z"),
      st("ADR-20261128-hhhh", "Accepted", "2026-11-28T01:00:00Z"),
      st("UC-20261015-aaaa", "Accepted", "2026-11-28T01:00:00Z"),
      st("F-20261015-ffff", "Accepted", "2026-11-28T01:00:00Z"),
      st("UW-20261015-wwww", "Accepted", "2026-11-28T01:00:00Z")
    ],
    supersedes: [
      %{"new" => "IO-20261204-gggg", "old" => "IO-20261203-pppp"},
      %{"new" => "IO-20261205-jjjj", "old" => "IO-20261204-gggg"},
      %{"new" => "IO-20261204-tttt", "old" => "IO-20261204-uuuu"},
      %{"new" => "ADR-20261128-eeee", "old" => "ADR-20261015-dddd"},
      %{"new" => "ADR-20261128-hhhh", "old" => "ADR-20261015-dddd"}
    ]
    }
  end
  @unedged_numbers %{
    "IO-20261203-pppp" => "IO-1", "IO-20261204-gggg" => "IO-2", "IO-20261205-jjjj" => "IO-3", "IO-20261205-kkkk" => "IO-4",
    "IO-20261204-ssss" => "IO-5", "IO-20261204-tttt" => "IO-6", "IO-20261204-uuuu" => "IO-7", "ADR-20261015-dddd" => "ADR-1", "ADR-20261128-eeee" => "ADR-2", "ADR-20261128-hhhh" => "ADR-3",
    "UC-20261015-aaaa" => "UC-1", "F-20261015-ffff" => "F-1", "UW-20261015-wwww" => "UW-1"
  }
  defp unedged(record, id), do: Migration.unedged([%{record: record, id: id, offset: 3}], unedged_rows(), @unedged_numbers)

  test "a standing record's place leads, one successor at a step, to the successor that stands" do
    assert [{:edge, "IO-3"}] = unedged("IO-4", "IO-1")
  end

  test "a place that names a standing record leads to it" do
    assert [{:edge, "IO-3"}] = unedged("IO-4", "IO-3")
  end

  test "a chain that splits is asked about" do
    assert [{:ask, "two or more successors"}] = unedged("IO-4", "ADR-1")
  end

  test "a feature's place whose successor is of a category its category does not point to is an edge" do
    assert [{:edge, "ADR-2"}] = Migration.unedged([%{record: "F-1", id: "ADR-2", offset: 3}], unedged_rows(), @unedged_numbers)
  end

  test "a user workflow's place whose successor is of a category its category does not point to is an edge" do
    assert [{:edge, "UC-1"}] = Migration.unedged([%{record: "UW-1", id: "UC-1", offset: 3}], unedged_rows(), @unedged_numbers)
  end

  test "a chain that ends in a retired record is asked about" do
    assert [{:ask, "retired"}] = unedged("IO-4", "IO-5")
  end

  test "a successor of a category the record's category does not point to is asked about" do
    assert [{:ask, "category"}] = unedged("IO-4", "UC-1")
  end

  test "a chain that ends at a record that does not stand names that record's status" do
    assert [{:ask, "ends at an Abandoned record"}] = unedged("IO-4", "IO-6")
  end

  test "a supersession that was not accepted gives no successor" do
    assert [{:ask, "ends at a Superseded record"}] = unedged("IO-4", "IO-7")
  end

  test "a place naming the record itself stays as text" do
    assert [:text] = unedged("IO-4", "IO-4")
  end

  test "a made-up identifier stays as text" do
    assert [:text] = unedged("IO-4", "BR-20261202-zz9q")
  end

  test "a withdrawn record's place is left" do
    assert [:left] = unedged("IO-1", "IO-2")
  end
end
