defmodule RecsService.ReadsTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  alias RecsService.Reads

  @term "UL-1"
  @rule "BR-1"
  @uc "UC-1"
  @old "ADR-1"
  @new "ADR-2"

  defp seed(w) do
    %{"?term" => @term, "?rule" => @rule, "?uc" => @uc} =
      standing!(w, [
        term("?term", %{"title" => "Term", "text" => "A word defined within one bounded context."}),
        draft("BR", "?rule", %{
          "title" => "A term is defined once",
          "text" => "Text of ?rule, about a [[?term][term]].",
          "sections" => [
            %{"kind" => "Example", "key" => "1", "text" => "The one where the word is taken"}
          ],
          "cites" => [%{"to" => "?term", "rel" => "USES"}]
        }),
        draft("UC", "?uc", %{
          "title" => "Rename a term",
          "fields" => %{"level" => "User goal"},
          "sections" => [
            %{"kind" => "Step", "key" => "1", "text" => "Record keeper names the term"},
            %{"kind" => "Step", "key" => "2", "text" => "Agent checks the new spelling"},
            %{"kind" => "Extension", "key" => "1a", "text" => "The new term is taken"}
          ],
          "cites" => [%{"to" => "?rule", "from" => "2", "sections" => ["1"]}]
        })
      ])
  end

  # UI-185: The reply that shows a record
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "show gives a record with its status, history, sections and citations", %{writer: w, conn: c} do
    seed(w)
    {:ok, shown} = Reads.show(c, @uc)

    assert shown.record["title"] == "Rename a term"
    assert shown.status == "Accepted"
    assert Enum.map(shown.history, & &1["status"]) == ["Proposed", "Accepted"]
    assert Enum.map(shown.sections, & &1["key"]) == ["1", "2", "1a"]

    assert [
             %{
               "to" => @rule,
               "title" => "A term is defined once",
               "from" => "2",
               "sections" => ["1"],
               "rel" => "CITES"
             }
           ] = shown.cites
  end

  test "show gives a superseded F record's Requirement sections, in the record's order", %{conn: c} do
    seed_record(c, "F-1", "F", 1)
    for {status, n} <- Enum.with_index(~w(Proposed Accepted Superseded), 1), do: seed_status(c, "F-1", status, n)

    rows!(c, """
    MATCH (f:Record {id: 'F-1'})
    CREATE (f)-[:HAS_SECTION]->(:Section {kind: 'Requirement', key: '10', text: 'The library shall fine a late book.', order: 2})
    CREATE (f)-[:HAS_SECTION]->(:Section {kind: 'Requirement', key: '2', text: 'The library shall renew a loan once.', order: 1})
    CREATE (f)-[:HAS_SECTION]->(:Section {kind: 'Requirement', key: '1', text: 'The library shall lend each book.', order: 0})
    """)

    {:ok, shown} = Reads.show(c, "F-1")

    # UI-185: The reply that shows a record
    assert shown.status == "Superseded", "F-1 is shown superseded"

    # UI-185: The reply that shows a record
    assert Enum.map(shown.sections, &Map.take(&1, ["kind", "key", "text"])) == [
             %{"kind" => "Requirement", "key" => "1", "text" => "The library shall lend each book."},
             %{"kind" => "Requirement", "key" => "2", "text" => "The library shall renew a loan once."},
             %{"kind" => "Requirement", "key" => "10", "text" => "The library shall fine a late book."}
           ],
           "F-1 is shown with its three Requirement sections, each with its kind, key and text, in the record's order"
  end

  # UI-185 §4: The reply that shows a record
  test "show of a record not in the store is not found", %{conn: c} do
    assert :not_found = Reads.show(c, "UC-20261128-zzzz")
  end

  # UI-148: The reply that lists the records with an edge to a record
  test "cited_by gives what cites a record, from which section, citing which sections", %{
    writer: w,
    conn: c
  } do
    seed(w)

    assert [%{"from" => @uc, "title" => "Rename a term", "section" => "2", "sections" => ["1"]}] =
             Reads.cited_by(c, @rule)
  end

  # UI-148: The reply that lists the records with an edge to a record
  test "uses gives the records that use a UL term", %{writer: w, conn: c} do
    seed(w)
    assert [%{"from" => @rule, "title" => "A term is defined once"}] = Reads.uses(c, @term)
  end

  # BR-281: A search finds by its words each record that holds any of them
  # UI-157: The reply that lists the records a search finds
  test "search finds standing records by title, text and section", %{writer: w, conn: c} do
    seed(w)
    assert @uc in Enum.map(Reads.search(c, "rename"), & &1["id"])
    assert @term in Enum.map(Reads.search(c, "bounded"), & &1["id"])
    assert @uc in Enum.map(Reads.search(c, "spelling"), & &1["id"])
    assert [%{"id" => @uc, "sections" => ["2"]}] = Enum.filter(Reads.search(c, "spelling"), &(&1["id"] == @uc))
  end

  test "search gives the keys of the sections holding a word in the record's order", %{writer: w, conn: c} do
    seed(w)
    [found] = Enum.filter(Reads.search(c, "new"), &(&1["id"] == @uc))
    # UI-157: The reply that lists the records a search finds
    assert found["sections"] == ["2", "1a"], "the keys of the sections holding the word come in the record's order"
  end

  test "search reads AND between words as a word", %{writer: w, conn: c} do
    seed(w)
    # BR-281 §1: A search finds by its words each record that holds any of them
    assert @uc in Enum.map(Reads.search(c, "spelling AND zzzqqq"), & &1["id"]),
           "a search for spelling AND zzzqqq finds the record holding spelling"
  end

  test "search reads a trailing * as part of the word", %{writer: w, conn: c} do
    seed(w)
    # BR-281 §3: A search finds by its words each record that holds any of them
    refute @uc in Enum.map(Reads.search(c, "spell*"), & &1["id"]),
           "a search for spell* does not find the record holding only spelling"
  end

  test "search reads a word in quotes or with a colon as a word", %{writer: w, conn: c} do
    seed(w)
    # BR-281: A search finds by its words each record that holds any of them
    # docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org: Relate 1.2.0's full-text query reads each word as a word once AND, OR and NOT are lower case, its syntax escaped and a word of no letter or digit left out
    assert @uc in Enum.map(Reads.search(c, ~s("spelling)), & &1["id"]),
           "a search for a word after an unclosed quote finds the record holding the word"
    # BR-281 §1: A search finds by its words each record that holds any of them
    # docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org: Relate 1.2.0's full-text query reads each word as a word once AND, OR and NOT are lower case, its syntax escaped and a word of no letter or digit left out
    assert @uc in Enum.map(Reads.search(c, ~s("spelling" zzzqqq)), & &1["id"]),
           "a search for a word in quotes and a word no record holds finds the record holding the quoted word"
    # docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org: Relate 1.2.0's full-text query reads each word as a word once AND, OR and NOT are lower case, its syntax escaped and a word of no letter or digit left out
    assert @uc in Enum.map(Reads.search(c, "zzzqqq:spelling"), & &1["id"]),
           "a search for a word after a colon finds the record holding the word"
  end

  test "search in upper case finds a record whose title holds the word", %{writer: w, conn: c} do
    seed(w)
    # BR-281 §2: A search finds by its words each record that holds any of them
    assert @uc in Enum.map(Reads.search(c, "RENAME"), & &1["id"]),
           "a search for RENAME finds the record titled Rename a term"
  end

  # UI-157: The reply that lists the records a search finds
  test "search leaves out records that are not standing unless asked", %{writer: w, conn: c} do
    category = term("?category", %{"title" => "Category"})
    {:ok, _} = propose(w, [category | use_case_leading_to([category])])
    assert [] == Reads.search(c, "category")
    assert ["UL-1"] == Enum.map(Reads.search(c, "category", all: true), & &1["id"])
  end

  # UI-117: The reply that lists the records a record supersedes and its successors
  test "lineage gives what a record superseded and what superseded it", %{writer: w, conn: c} do
    old = draft("ADR", "?old")
    standing!(w, [old | use_case_leading_to([old])])
    standing!(w, draft("ADR", "?new", %{"supersedes" => [@old]}), moves: [leading_move("UC-1", @old, "?new")])

    assert %{predecessors: [%{"id" => @old}], successors: []} = Reads.lineage(c, @new)

    assert %{predecessors: [], successors: [%{"id" => @new, "status" => "Accepted"}]} =
             Reads.lineage(c, @old)
  end

  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "a read as of a stamp gives the records as they stood then", %{writer: w, conn: c} do
    old = draft("ADR", "?old")
    standing!(w, [old | use_case_leading_to([old])])
    {:ok, shown} = Reads.show(c, @old)
    before = List.last(shown.history)["at"]
    standing!(w, draft("ADR", "?new", %{"supersedes" => [@old]}), moves: [leading_move("UC-1", @old, "?new")])

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, @old, as_of: before)
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, @old)
    assert :not_found = Reads.show(c, @new, as_of: before)
  end

  # UI-180: The reply that lists a projection's records
  # DD-63: Identifier
  test "projection gives a kind's standing records by record name, in identifier order", %{
    writer: w,
    conn: c
  } do
    old = draft("ADR", "?old", %{"title" => "Older"})
    new = draft("ADR", "?new", %{"title" => "Newer"})
    later = draft("ADR", "?later", %{"title" => "Not yet"})
    {:ok, %{proposal: first}} = propose(w, [old | use_case_leading_to([old])])
    {:ok, %{proposal: second}} = propose(w, [new | use_case_leading_to([new])])
    {:ok, _} = agree(w, second)
    {:ok, _} = agree(w, first)
    standing!(w, draft("UC", "?uc"))
    {:ok, _} = propose(w, [later | use_case_leading_to([later])])

    assert [%{"id" => @old, "title" => "Older"}, %{"id" => @new, "title" => "Newer"}] ==
             Reads.projection(c, "ADR")
  end

  # UI-180: The reply that lists a projection's records
  # DD-63: Identifier
  test "projection orders a kind's records by the number of the identifier", %{writer: w, conn: c} do
    for n <- 1..10 do
      adr = draft("ADR", "?adr#{n}", %{"title" => "Decision #{n}"})
      standing!(w, [adr | use_case_leading_to([adr])])
    end

    assert Enum.map(1..10, &"ADR-#{&1}") == Enum.map(Reads.projection(c, "ADR"), & &1["id"])
  end

  # UI-189: The reply that shows a use case and the records it has edges to
  # DD-63: Identifier
  test "context orders the records a workflow cites by the number of the identifier", %{
    writer: w,
    conn: c
  } do
    for n <- 1..10 do
      ui = draft("UI", "?ui#{n}", %{"title" => "Screen #{n}"})
      standing!(w, [ui | use_case_leading_to([ui])])
    end

    standing!(
      w,
      draft("UC", "?uc", %{
        "title" => "Cite screens",
        "sections" => [%{"kind" => "Step", "key" => "1", "text" => "Cite"}],
        "cites" => for(n <- [10, 2], do: %{"to" => "UI-#{n}", "from" => "1"})
      })
    )

    assert {:ok, %{cited: cited}} = Reads.context(c, "UC-11")
    assert ["UI-2", "UI-10"] == Enum.map(cited, & &1["id"])
  end

  # UI-189: The reply that shows a use case and the records it has edges to
  # DD-63: Identifier
  test "context gives each UL term a cited record uses once, in the order of the identifiers", %{writer: w, conn: c} do
    for n <- 1..10 do
      term = term("?term#{n}", %{"title" => "Term #{n}"})
      standing!(w, [term | use_case_leading_to([term])])
    end

    rule =
      draft("BR", "?rule", %{
        "text" => "A [[UL-10][late]] [[UL-2][loan]].\n\n1. The [[UL-10][late]] one\n",
        "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The [[UL-10][late]] one"}],
        "cites" => [%{"to" => "UL-10", "rel" => "USES"}, %{"to" => "UL-2", "rel" => "USES"}, %{"to" => "UL-10", "rel" => "USES", "from" => "1"}]
      })

    standing!(w, [rule | use_case_leading_to([rule])])

    assert {:ok, %{cited: [%{"id" => "BR-1", "uses" => uses}]}} = Reads.context(c, "UC-11")
    assert uses == [%{"id" => "UL-2", "title" => "Term 2"}, %{"id" => "UL-10", "title" => "Term 10"}]
  end

  # UI-180: The reply that lists a projection's records
  test "projection gives the proposed records of a kind when asked", %{writer: w, conn: c} do
    old = draft("ADR", "?old", %{"title" => "Older"})
    later = draft("ADR", "?later", %{"title" => "Not yet"})
    standing!(w, [old | use_case_leading_to([old])])
    {:ok, _} = propose(w, [later | use_case_leading_to([later])])

    assert [%{"id" => "ADR-2", "title" => "Not yet"}] ==
             Reads.projection(c, "ADR", proposed: true)
  end

  # UI-180: The reply that lists a projection's records
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "projection as of a stamp gives the records as they stood then", %{writer: w, conn: c} do
    old = draft("ADR", "?old")
    standing!(w, [old | use_case_leading_to([old])])
    {:ok, shown} = Reads.show(c, @old)
    before = List.last(shown.history)["at"]
    standing!(w, draft("ADR", "?new", %{"supersedes" => [@old]}), moves: [leading_move("UC-1", @old, "?new")])

    assert [@old] == Enum.map(Reads.projection(c, "ADR", as_of: before), & &1["id"])
    assert [@new] == Enum.map(Reads.projection(c, "ADR"), & &1["id"])
  end

  defp since_seed(w) do
    gone = draft("BR", "?gone", %{"title" => "Gone"})
    old = draft("ADR", "?old", %{"title" => "Older"})
    later = draft("ADR", "?later", %{"title" => "Not yet"})
    {:ok, %{proposal: gone}} = propose(w, [gone | use_case_leading_to([gone])])
    {:ok, %{proposal: first}} = propose(w, [old | use_case_leading_to([old])])
    {:ok, %{version: v1}} = agree(w, first)
    {:ok, _} = agree(w, gone)
    :ok = retire!(w, "BR-1", "No longer needed.")
    {:ok, %{proposal: second}} =
      propose(w, draft("ADR", "?new", %{"title" => "Newer", "supersedes" => [@old]}), moves: [leading_move("UC-2", @old, "?new")])
    {:ok, %{version: v2}} = agree(w, second)
    {:ok, %{version: v3}} = propose(w, [later | use_case_leading_to([later])])
    {v1, v2, v3}
  end

  # UI-130: The reply that names each record standing at one version and not the other
  # ADR-204 §Consequences: Write each record change under a version of its own
  test "since names each record standing at one version and not the other, against the latest version", %{writer: w, conn: c} do
    {v1, _v2, v3} = since_seed(w)

    assert_match {:ok,
            %{
              version: ^v3,
              since: ^v1,
              records: [
                %{"id" => "UC-1", "title" => "Title of ?use-case", "stands" => true},
                %{"id" => @old, "title" => "Older", "stands" => false},
                %{"id" => @new, "title" => "Newer", "stands" => true}
              ]
            }} = Reads.since(c, v1),
           "since names the superseded and the superseding record and the use case agreed to between, not the record retired between, against the latest version"
  end

  @by_identifier ~w(BC-1 UL-1 UC-1 BR-9 BR-10 UI-1 SG-1 IO-1 DD-1 ADR-1 PERF-1)

  test "since names records of several categories in the order of their identifiers", %{conn: c} do
    for id <- Enum.sort(@by_identifier, :desc) do
      seed_record(c, id, id |> String.split("-") |> hd(), 1)
      seed_status(c, id, "Proposed", 1)
      seed_status(c, id, "Accepted", 2)
    end

    # UI-130: The reply that names each record standing at one version and not the other
    assert {:ok, %{version: stamp(3), since: stamp(1), records: Enum.map(@by_identifier, &%{"id" => &1, "title" => "t", "stands" => true})}} ==
             Reads.since(c, stamp(1), as_of: stamp(3)),
           "since names the records by their category's prefix, then by number"
  end

  test "lineage gives the records equally near, and a search those equally good, in the order of their identifiers", %{conn: c} do
    for id <- Enum.sort(@by_identifier, :desc), do: seed_standing(c, id)
    seed_standing(c, "BR-2")
    for id <- @by_identifier, do: seed_edge(c, id, nil, "SUPERSEDES", "BR-2")
    seed_standing(c, "BR-11")
    for id <- @by_identifier, do: seed_edge(c, "BR-11", nil, "SUPERSEDES", id)

    # DD-63: Identifier
    assert Enum.map(Reads.lineage(c, "BR-2").successors, & &1["id"]) == @by_identifier ++ ["BR-11"],
           "lineage gives the successors equally near by identifier"

    # DD-63: Identifier
    assert Enum.map(Reads.lineage(c, "BR-11").predecessors, & &1["id"]) == @by_identifier ++ ["BR-2"],
           "lineage gives the predecessors equally near by identifier"

    assert {:ok, %{supersedes: supersedes}} = Reads.show(c, "BR-11")

    # DD-63: Identifier
    assert Enum.map(supersedes, & &1["id"]) == @by_identifier, "show gives the records a record supersedes by identifier"

    # DD-63: Identifier
    assert Enum.map(Reads.search(c, "t"), & &1["id"]) ==
             ~w(BC-1 BC-99 UL-1 UC-1 BR-2 BR-9 BR-10 BR-11 UI-1 SG-1 IO-1 DD-1 ADR-1 PERF-1),
           "a search gives the records equally good by identifier"
  end

  test "context gives the records a use case cites in the order of their identifiers", %{conn: c} do
    for id <- Enum.sort(@by_identifier, :desc), do: seed_standing(c, id)
    seed_standing(c, "UC-5")
    for id <- Enum.sort(@by_identifier, :desc), do: seed_edge(c, "UC-5", nil, "CITES", id)
    assert {:ok, %{cited: cited}} = Reads.context(c, "UC-5")

    # DD-63: Identifier
    assert Enum.map(cited, & &1["id"]) == @by_identifier, "context gives the cited records by their category's prefix, then by number"
  end

  # UI-130: The reply that names each record standing at one version and not the other
  test "since against a later version given names the records as they stood at it", %{writer: w, conn: c} do
    {v1, v2, _v3} = since_seed(w)

    assert_match {:ok, %{version: ^v2, records: [%{"id" => "UC-1", "stands" => true}, %{"id" => @old, "stands" => false}, %{"id" => @new, "stands" => true}]}} =
             Reads.since(c, v1, as_of: v2),
             "since names each record as it stood at the later version given"
  end

  # UI-130 §1: The reply that names each record standing at one version and not the other
  test "since names no record where none stands at one version and not the other", %{writer: w, conn: c} do
    {_v1, v2, v3} = since_seed(w)
    assert_match {:ok, %{version: ^v3, records: []}} = Reads.since(c, v2), "since names no record where none differs"
  end

  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  test "since gives each version with the nine digits of its fraction", %{conn: c} do
    assert_match {:ok, %{version: "2026-12-03T00:00:00.200000000Z", since: "2026-12-03T00:00:00.100000000Z", records: []}} =
             Reads.since(c, "2026-12-03T00:00:00.1Z", as_of: "2026-12-03T00:00:00.2Z"),
             "since gives both versions with nine digits of fraction"
  end

  # UI-130 §2: The reply that names each record standing at one version and not the other
  test "since refuses a later version earlier than the other, naming both", %{writer: w, conn: c} do
    {v1, v2, _v3} = since_seed(w)
    assert_match {:earlier, %{version: ^v1, since: ^v2}} = Reads.since(c, v2, as_of: v1),
           "since names both versions where the later is earlier than the other"
  end

  # UI-130 §1: The reply that names each record standing at one version and not the other
  test "since against the same version names no record", %{writer: w, conn: c} do
    {v1, _v2, _v3} = since_seed(w)
    assert_match {:ok, %{version: ^v1, records: []}} = Reads.since(c, v1, as_of: v1),
           "since names no record where the two versions are one"
  end

  # UI-178: The reply that says what a check of the citations finds
  test "check_citations finds standing records that cite a record no longer standing", %{
    writer: w,
    conn: c
  } do
    old = draft("UI", "?old")
    standing!(w, [old | use_case_leading_to([old])])
    standing!(w, [draft("UI", "?new", %{"supersedes" => ["UI-1"]}), draft("UC", "?uc", %{"cites" => [%{"to" => "UI-1"}]})],
      moves: [leading_move("UC-1", "UI-1", "?new")]
    )

    assert [%{"from" => "UC-2", "to" => "UI-1", "status" => "Superseded", "successors" => ["UI-2"]}] =
             Reads.check_citations(c)
  end

  # UI-178: The reply that says what a check of the citations finds
  test "check_citations gives the section that cites a record no longer standing", %{writer: w, conn: c} do
    old = draft("UI", "?old")
    standing!(w, [old | use_case_leading_to([old])])

    standing!(
      w,
      [
        draft("UI", "?new", %{"supersedes" => ["UI-1"]}),
        draft("UC", "?uc", %{
          "sections" => [%{"kind" => "Step", "key" => "1", "text" => "Record keeper looks"}],
          "cites" => [%{"to" => "UI-1", "from" => "1"}]
        })
      ],
      moves: [leading_move("UC-1", "UI-1", "?new")]
    )

    assert [%{"from" => "UC-2", "to" => "UI-1", "section" => "1"}] = Reads.check_citations(c)
  end

  describe "check_citations on a use of a UL term" do
    @t1 "UL-1"
    @t2 "UL-2"

    # UI-178: The reply that says what a check of the citations finds
    test "a use of a superseded UL term with a standing successor is stale", %{writer: w, conn: c} do
      t1 = term("?t1")
      standing!(w, [t1 | use_case_leading_to([t1])])
      rule = draft("BR", "?rule", %{"text" => "A [[#{@t1}][term]].", "cites" => [%{"to" => @t1, "rel" => "USES"}]})
      standing!(w, [term("?t2", %{"supersedes" => [@t1]}), rule | use_case_leading_to([rule])], moves: [leading_move("UC-1", @t1, "?t2")])

      assert [%{"from" => @rule, "to" => @t1, "rel" => "USES", "status" => "Superseded"}] =
               Reads.check_citations(c)
    end

    # UI-178: The reply that says what a check of the citations finds
    test "a use of a UL term superseded twice is stale", %{writer: w, conn: c} do
      t1 = term("?t1")
      standing!(w, [t1 | use_case_leading_to([t1])])
      rule = draft("BR", "?rule", %{"text" => "A [[#{@t1}][term]].", "cites" => [%{"to" => @t1, "rel" => "USES"}]})
      standing!(w, [term("?t2", %{"supersedes" => [@t1]}), rule | use_case_leading_to([rule])], moves: [leading_move("UC-1", @t1, "?t2")])
      standing!(w, term("?t3", %{"supersedes" => [@t2]}),
        moves: [leading_move("UC-1", @t2, "?t3")]
      )

      assert [%{"from" => @rule, "to" => @t1, "rel" => "USES"}] = Reads.check_citations(c)
    end

    # UI-178: The reply that says what a check of the citations finds
    test "a use of a UL term whose successor is retired is stale", %{writer: w, conn: c} do
      t1 = term("?t1")
      standing!(w, [t1 | use_case_leading_to([t1])])
      rule = draft("BR", "?rule", %{"text" => "A [[#{@t1}][term]].", "cites" => [%{"to" => @t1, "rel" => "USES"}]})
      standing!(w, [term("?t2", %{"supersedes" => [@t1]}), rule | use_case_leading_to([rule, "BC-99"])], moves: [leading_move("UC-1", @t1, "?t2")])

      :ok = retire!(w, @t2, "no longer needed")

      assert [
               %{"from" => "UC-1", "section" => "1", "to" => @t2, "rel" => "USES", "status" => "Retired"},
               %{"from" => @rule, "to" => @t1, "rel" => "USES"}
             ] = Reads.check_citations(c)
    end

    # UI-178: The reply that says what a check of the citations finds
    test "a citation of a superseded UL term is still stale", %{writer: w, conn: c} do
      t1 = term("?t1")
      standing!(w, [t1 | use_case_leading_to([t1])])
      rule = draft("BR", "?rule", %{"cites" => [%{"to" => @t1, "rel" => "CITES"}]})
      standing!(w, [term("?t2", %{"supersedes" => [@t1]}), rule | use_case_leading_to([rule])], moves: [leading_move("UC-1", @t1, "?t2")])
      assert [%{"from" => @rule, "to" => @t1, "rel" => "CITES"}] = Reads.check_citations(c)
    end
  end

  # UI-189: The reply that shows a use case and the records it has edges to
  test "context gives a use case, its sections, and the records they cite with the sections cited",
       %{writer: w, conn: c} do
    seed(w)
    {:ok, ctx} = Reads.context(c, @uc)

    assert ctx.record["id"] == @uc
    assert Enum.map(ctx.sections, & &1["key"]) == ["1", "2", "1a"]

    assert [
             %{
               "id" => @rule,
               "sections" => [%{"key" => "1", "text" => "The one where the word is taken"}]
             } = cited
           ] = ctx.cited

    assert [%{"id" => @term}] = cited["uses"]
  end

  test "context gives a record an edge means as a whole by its text, whatever sections another edge means", %{writer: w, conn: c} do
    rule = draft("BR", "?rule", %{"title" => "A loan renews twice", "text" => "Rule: A loan renews twice.\n\n1. The one where Ola renews", "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where Ola renews"}]})
    step = fn n, sections -> %{"to" => "?rule", "from" => n, "sections" => sections} end
    renew = draft("UC", "?uc", %{"title" => "Renew a loan", "fields" => %{"level" => "User goal"}, "text" => "1. As [[?rule §1]] gives.\n2. As [[?rule]] gives.", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "As [[?rule §1]] gives."}, %{"kind" => "Step", "key" => "2", "text" => "As [[?rule]] gives."}], "cites" => [step.("1", ["1"]), step.("2", [])]})
    standing!(w, [rule, renew])

    assert {:ok, %{cited: [cited]}} = Reads.context(c, "UC-1")
    # UI-189: The reply that shows a use case and the records it has edges to
    assert {cited["sections"], cited["text"]} == {[], "Rule: A loan renews twice.\n\n1. The one where Ola renews"}, "the rule is given by its text, and by no section apart from it"
  end

  # UI-189: The reply that shows a use case and the records it has edges to
  test "context gives each cited record the edges of its own, with their titles", %{writer: w, conn: c} do
    seed(w)
    {:ok, ctx} = Reads.context(c, @uc)
    {:ok, rule} = Reads.show(c, @rule)

    assert [%{"cites" => cites}] = ctx.cited
    assert cites == rule.cites
    assert Enum.any?(cites, &(&1["to"] == @term and is_binary(&1["title"])))
  end

  # BR-322 §4: A read with Cypher finds only records that stand, unless asked for all
  test "a Cypher read is never written", %{writer: w, conn: c} do
    seed(w)
    assert {:ok, [%{"n" => 4}]} = Reads.read(c, "MATCH (r:Record) RETURN count(r) AS n")
    assert {:ok, _} = Reads.read(c, "CREATE (:Record {id:'X'}) RETURN 1 AS one")
    assert [%{"n" => 4}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    # UI-165 §2: The reply recs-db gives to a read with Cypher
    assert {:error, _} = Reads.read(c, "THIS IS NOT CYPHER")
  end

  # UI-185: The reply that shows a record
  test "show names the proposal that proposed a record, and its status", %{writer: w, conn: c} do
    a = term("?a")
    _ = standing!(w, [a | use_case_leading_to([a])], title: "Define a quote")

    assert {:ok, %{proposals: [%{"id" => "TRF-1", "title" => "Define a quote", "rel" => "PROPOSES", "status" => "Accepted"}]}} =
             Reads.show(c, "UL-1")
  end

  # UI-185 §3: The reply that shows a record
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "show names the proposals that propose a record or would retire it, as they are now, whatever version it is shown as of", %{writer: w, conn: c} do
    a = draft("ADR", "?a")
    {:ok, %{proposal: "TRF-1", version: proposed}} = propose(w, [a | use_case_leading_to([a])], title: "Serve over HTTP")
    by = fn opts -> {:ok, %{status: status, proposals: proposals}} = Reads.show(c, "ADR-1", opts); {status, Enum.map(proposals, &{&1["id"], &1["rel"], &1["status"]})} end

    assert by.(as_of: proposed) == {"Proposed", [{"TRF-1", "PROPOSES", nil}]}, "one still open is named as of the version it was made at"

    {:ok, %{version: agreed}} = agree(w, "TRF-1")
    assert by.(as_of: proposed) == {"Proposed", [{"TRF-1", "PROPOSES", "Accepted"}]}, "and once it is accepted, with the status it has now"

    {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Retire it")
    both = [{"TRF-1", "PROPOSES", "Accepted"}, {"TRF-2", "RETIRES", nil}]
    assert {by.([]), by.(as_of: agreed)} == {{"Accepted", both}, {"Accepted", both}}, "one open now that would retire it is named as of a version before it was made"
  end
end
