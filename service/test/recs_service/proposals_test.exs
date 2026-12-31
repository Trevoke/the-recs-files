defmodule RecsService.ProposalsTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  alias RecsService.Reads

  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
  # BR-211: A proposal has a title
  test "a proposal is a node with its title, made at the change's version, linked to what it proposes", %{writer: w, conn: c} do
    # IO-197: The service's answer to a record change
    assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote", ids: %{"?q" => "UL-1"}}} =
             propose(w, [term("?q") | use_case_leading_to([term("?q")])], title: "Define a quote")

    assert [%{"title" => "Define a quote", "at" => at, "proposes" => ["UC-1", "UL-1"]}] =
             rows!(c, """
             MATCH (p:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r:Record)
             WITH p, r ORDER BY r.id
             RETURN p.title AS title, toString(p.recorded_at) AS at, collect(r.id) AS proposes
             """)

    # ADR-204 §Consequences: Write each record change under a version of its own
    assert RecsService.Stamp.nine(at) == v
    # UL-130: Proposed
    assert {:ok, %{status: "Proposed"}} = Reads.show(c, "UL-1")
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "each record takes the next number of its kind's sequence", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1", ids: %{"?a" => "UL-1", "?b" => "BR-1", "?c" => "UL-2"}}} =
             propose(w, [term("?a"), draft("BR", "?b"), term("?c") | use_case_leading_to([term("?a"), draft("BR", "?b"), term("?c")])])

    assert {:ok, %{proposal: "TRF-2", ids: %{"?d" => "UL-3"}}} = propose(w, [term("?d") | use_case_leading_to([term("?d")])])
  end

  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
  # IO-229: A record in a file
  test "handles are replaced in text, sections and edges", %{writer: w, conn: c} do
    {:ok, _} =
      propose(w, [
        term("?term"),
        draft("BR", "?rule", %{
          "text" => "Rule: [[?term][term]] is used.",
          "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where [[?term][term]] is used"}],
          "cites" => [%{"to" => "?term", "rel" => "USES"}]
        })
        | use_case_leading_to([draft("BR", "?rule")])
      ])

    assert {:ok, shown} = Reads.show(c, "BR-1")
    assert shown.record["text"] == "Rule: [[UL-1][term]] is used."
    assert [%{"text" => "The one where [[UL-1][term]] is used"}] = shown.sections
    assert [%{"to" => "UL-1", "rel" => "USES"}] = shown.cites
  end

  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a handle in an edge whose section holds a tab is replaced by the identifier drawn", %{writer: w, conn: c} do
    step = "A reserved book is refused, as [[?lend §4\t]] says."

    drafts = [
      draft("UC", "?lend", %{"text" => "4\t. x\n", "sections" => [%{"kind" => "Step", "key" => "4\t", "text" => "x"}]}),
      draft("UC", "?hold", %{"text" => "2. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}],
                             "cites" => [%{"to" => "?lend", "sections" => ["4\t"], "from" => "2"}]})
    ]

    # UC-310 §2: Send a proposal
    assert {:ok, %{ids: %{"?lend" => lend, "?hold" => hold}}} = propose(w, drafts ++ use_case_leading_to(drafts)), "the service makes the proposal"
    {:ok, shown} = Reads.show(c, hold)
    # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
    # IO-225: An edge in a record's text
    assert shown.record["text"] == "2. A reserved book is refused, as [[#{lend} §4\t]] says.\n",
           "the record's text names #{lend} in place of ?lend, keeping the tab in the edge's section"
    # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
    # IO-225: An edge in a record's text
    assert ["A reserved book is refused, as [[#{lend} §4\t]] says."] == Enum.map(shown.sections, & &1["text"]),
           "the step names #{lend} in place of ?lend, keeping the tab in the edge's section"
  end

  # ADR-192 §Decision, §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "a retirement is an edge with its reason, and the record still stands", %{writer: w, conn: c} do
    standing_adr!(c)

    assert {:ok, %{proposal: "TRF-1"}} =
             propose(w, [], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], title: "Stop serving over HTTP")

    assert [%{"reason" => "No longer holds."}] =
             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->(:Record {id: 'ADR-20261015-aaaa'}) RETURN e.reason AS reason")

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a refused proposal draws no number", %{writer: w} do
    # BR-223 §3: No citation joins a missing record or section
    assert {:refused, [%{rule: "referenced_record_exists"}]} =
             propose(w, [term("?a", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a")])])

    assert {:ok, %{proposal: "TRF-1", ids: %{"?b" => "UL-1"}}} = propose(w, [term("?b") | use_case_leading_to([term("?b")])])
  end

  defp statuses(c, id),
    do: rows!(c, "MATCH (n {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{"id" => id})

  defp standing_adr!(c) do
    seed_record(c, "ADR-20261015-aaaa", "ADR", 1)
    seed_status(c, "ADR-20261015-aaaa", "Accepted", 2)
  end

  # BR-202 §1: A proposal is accepted or abandoned once
  # BR-152 §1: Only a proposed or an accepted record changes status
  # UC-311 §5: Agree to a proposal
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "agreeing accepts the proposal and every record it proposes, at one version", %{writer: w, conn: c} do
    {:ok, _} = propose(w, [term("?a"), draft("BR", "?b") | use_case_leading_to([term("?a"), draft("BR", "?b")])], title: "Define a quote")
    assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote"}} = agree(w, "TRF-1")

    for id <- ["TRF-1", "UL-1", "BR-1"] do
      assert %{"status" => "Accepted", "at" => at} = List.last(statuses(c, id))
      assert RecsService.Stamp.nine(at) == v
    end
  end

  # BR-209 §1: A successor replaces only a standing record
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "agreeing supersedes what the proposal's records supersede", %{writer: w, conn: c} do
    standing_adr!(c)
    {:ok, _} = propose(w, [draft("ADR", "?n", %{"supersedes" => ["ADR-20261015-aaaa"]}) | use_case_leading_to([draft("ADR", "?n")])])
    {:ok, %{version: v}} = agree(w, "TRF-1")
    assert %{"status" => "Superseded", "at" => at} = List.last(statuses(c, "ADR-20261015-aaaa"))
    assert RecsService.Stamp.nine(at) == v
  end

  # BR-210 §1: A proposal retires only a standing record
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "agreeing retires what the proposal retires, with the reason", %{writer: w, conn: c} do
    standing_adr!(c)
    {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], title: "Stop it")
    {:ok, _} = agree(w, "TRF-1")
    assert {:ok, %{status: "Retired", history: history}} = Reads.show(c, "ADR-20261015-aaaa")
    # UI-181 §2: The reply that shows a record
    assert %{"status" => "Retired", "reason" => "No longer holds."} = List.last(history)
  end

  test "agreeing to, abandoning or revising a proposal that does not exist is refused, naming it", %{writer: w} do
    for {done, refused} <- [agree: agree(w, "TRF-9"), abandon: abandon(w, "TRF-9"), revise: revise(w, "TRF-9", %{"title" => "Define a loan"})] do
      # BR-317: A record change names only what the records store holds
      assert refused == {:refused, [%{rule: "referenced_record_exists", title: "A record change names only what the records store holds", rows: [%{"record" => "TRF-9", "section" => nil, "referenced" => "TRF-9", "rel" => nil}]}]},
             "#{done} of TRF-9 is refused, naming TRF-9"
    end
  end

  # UC-298 §2: Abandon a proposal
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "abandoning marks the proposal and every record it proposes Abandoned, and a retired record still stands", %{writer: w, conn: c} do
    standing_adr!(c)
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
    assert {:ok, %{proposal: "TRF-1", abandoned: [%{"id" => "UL-1", "title" => "Title of ?a"}, %{"id" => "UC-1", "title" => "Title of ?use-case"}]}} = abandon(w, "TRF-1")
    assert %{"status" => "Abandoned"} = List.last(statuses(c, "TRF-1"))
    assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "UL-1")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  # BR-213: An abandoned record keeps its text and its identifier
  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
  test "an abandoned record keeps its number", %{writer: w} do
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
    {:ok, _} = abandon(w, "TRF-1")
    assert {:ok, %{ids: %{"?b" => "UL-2"}}} = propose(w, [term("?b") | use_case_leading_to([term("?b")])])
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  # BR-303 §2: A record a revision removes from its proposal is abandoned
  test "a revision replaces a record by its identifier, wholesale, at its version", %{writer: w, conn: c} do
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
    {:ok, %{version: v}} = revise(w, "TRF-1", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "New.", "cites" => [%{"to" => "BC-99", "rel" => "BELONGS_TO"}]}]})
    assert {:ok, %{status: "Proposed", record: %{"title" => "Quote", "text" => "New.", "recorded_at" => ^v}}} = Reads.show(c, "UL-1")
  end

  # IO-203: A revision file
  test "a revision adds a record by handle, and a replaced record may cite it", %{writer: w, conn: c} do
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])

    # IO-197: The service's answer to a record change
    assert {:ok, %{ids: %{"?b" => "UL-2"}}} =
             revise(w, "TRF-1", %{"records" => [
               term("?b"),
               %{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "See [[?b]].", "cites" => [%{"to" => "?b"}, %{"to" => "BC-99", "rel" => "BELONGS_TO"}]}
             ]})

    # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
    assert [%{"id" => "UC-1"}, %{"id" => "UL-1"}, %{"id" => "UL-2"}] =
             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r) RETURN r.id AS id ORDER BY id")

    # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
    assert {:ok, %{record: %{"text" => "See [[UL-2]]."}}} = Reads.show(c, "UL-1")
  end

  # BR-303: A record a revision removes from its proposal is abandoned
  test "a record a revision removes is Abandoned, and the agreement leaves it so", %{writer: w, conn: c} do
    {:ok, _} = propose(w, [term("?a"), draft("BR", "?b") | use_case_leading_to([term("?a"), draft("BR", "?b")])])
    led = use_case_leading_to(["UL-1"]) |> hd() |> Map.delete("handle") |> Map.put("id", "UC-1")
    # IO-197: The service's answer to a record change
    assert {:ok, %{abandoned: [%{"id" => "BR-1", "title" => "Title of ?b"}]}} = revise(w, "TRF-1", %{"records" => [led], "remove" => ["BR-1"]})
    {:ok, _} = agree(w, "TRF-1")
    # BR-152: Only a proposed or an accepted record changes status
    assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "BR-1")
    # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-1")
  end

  # IO-203: A revision file
  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
  test "a revision adds or rewords a retirement, on one edge", %{writer: w, conn: c} do
    standing_adr!(c)
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
    {:ok, _} = revise(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "First."}]})
    {:ok, _} = revise(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "Second."}]})
    assert [%{"reason" => "Second."}] = rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e.reason AS reason")
  end

  # IO-203: A revision file
  test "a retirement a revision removes leaves the record standing, with no edge", %{writer: w, conn: c} do
    standing_adr!(c)
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
    {:ok, _} = revise(w, "TRF-1", %{"remove" => ["ADR-20261015-aaaa"]})
    assert [] == rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e")
    {:ok, _} = agree(w, "TRF-1")
    # BR-303 §3: A record a revision removes from its proposal is abandoned
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
  end

  # IO-203: A revision file
  test "a revision may give the proposal a new title", %{writer: w, conn: c} do
    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
    {:ok, _} = revise(w, "TRF-1", %{"title" => "Define a price"})
    assert [%{"t" => "Define a price"}] = rows!(c, "MATCH (p:Proposal {id: 'TRF-1'}) RETURN p.title AS t")
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement answers each standing record and open proposal that rests on what it superseded", %{writer: w} do
    _ = standing!(w, [draft("BR", "?old") | use_case_leading_to([draft("BR", "?old")])])
    {:ok, %{proposal: other}} = propose(w, draft("UC", "?other", %{"cites" => [%{"to" => "BR-1"}]}), title: "Other")
    {:ok, %{proposal: p}} = propose(w, [draft("BR", "?new", %{"supersedes" => ["BR-1"]}), draft("UC", "?uc", %{"sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}], "cites" => [%{"to" => "BR-1", "from" => "3"}]})],
                                    moves: [leading_move("UC-1", "BR-1", "?new")])

    assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Superseded", "records" => records, "proposals" => [%{"id" => ^other, "title" => "Other"}]}]}} =
             agree(w, p)

    assert [%{"id" => "UC-3", "section" => "3", "rel" => "CITES"}] == Enum.map(records, &Map.take(&1, ["id", "section", "rel"]))
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement answers each use case that calls what it superseded", %{writer: w} do
    _ = standing!(w, draft("UC", "?old"))
    {:ok, %{proposal: p}} = propose(w, [draft("UC", "?caller", %{"text" => "2. Ola [[UC-1][agrees]].\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => "Ola [[UC-1][agrees]]."}], "cites" => [%{"to" => "UC-1", "from" => "2", "rel" => "CALLS"}]}), draft("UC", "?new", %{"supersedes" => ["UC-1"]})])

    assert {:ok, %{attention: [%{"id" => "UC-1", "status" => "Superseded", "records" => [%{"id" => "UC-2", "section" => "2", "rel" => "CALLS"}]}]}} =
             agree(w, p)
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement answers each I/O format that imports what it superseded", %{writer: w} do
    _ = standing!(w, [draft("IO", "?old") | use_case_leading_to([draft("IO", "?old")])])

    {:ok, %{proposal: p}} =
      propose(w, [draft("IO", "?importer", %{"cites" => [%{"to" => "IO-1", "rel" => "IMPORTS"}]}), draft("IO", "?new", %{"supersedes" => ["IO-1"]}) | use_case_leading_to([draft("IO", "?importer")])],
        moves: [leading_move("UC-1", "IO-1", "?new")])

    assert {:ok, %{attention: [%{"id" => "IO-1", "status" => "Superseded", "records" => [%{"id" => "IO-2", "rel" => "IMPORTS"}]}]}} =
             agree(w, p)
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement answers each UL term that belongs to a bounded context it superseded", %{writer: w} do
    _ = standing!(w, [draft("BC", "?old") | use_case_leading_to([draft("BC", "?old")])])

    {:ok, %{proposal: p}} =
      propose(w, [draft("UL", "?term", %{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}), draft("BC", "?new", %{"supersedes" => ["BC-1"]}) | use_case_leading_to([draft("UL", "?term")])],
        moves: [leading_move("UL-1", "BC-1", "?new")])

    assert {:ok, %{attention: [%{"id" => "BC-1", "status" => "Superseded", "records" => [%{"id" => "UL-2", "rel" => "BELONGS_TO"}]}]}} =
             agree(w, p)
  end

  # UC-311 §6a: Agree to a proposal
  test "an agreement that supersedes and retires nothing answers nothing to attend to", %{writer: w} do
    {:ok, %{proposal: p}} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
    assert {:ok, %{attention: []}} = agree(w, p)
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement answers what rests on a record it retired", %{writer: w} do
    _ = standing!(w, [draft("BR", "?old"), draft("UC", "?uc", %{"cites" => [%{"to" => "?old"}]})])
    {:ok, %{proposal: p}} = propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Gone."}], title: "Retire")
    assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Retired", "records" => [%{"id" => "UC-1"}]}]}} = agree(w, p)
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement answers each open proposal that would retire what it retired", %{writer: w} do
    old = draft("BR", "?old")
    _ = standing!(w, [old | use_case_leading_to([old])])
    {:ok, %{proposal: first}} = propose(w, [], retires: [%{"id" => "BR-1", "reason" => "One."}], title: "First")
    {:ok, %{proposal: second}} = propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Two."}], title: "Second")

    assert {:ok,
            %{
              attention: [
                %{
                  "id" => "BR-1",
                  "status" => "Retired",
                  "records" => [%{"id" => "UC-1", "title" => "Title of ?use-case", "rel" => "CITES", "section" => "1"}],
                  "proposals" => [%{"id" => ^second, "title" => "Second"}]
                }
              ]
            }} =
             agree(w, first)
  end

  # UC-311 §6: Agree to a proposal
  # DD-63: Identifier
  test "an agreement answers its withdrawn records in identifier order", %{writer: w} do
    _ = standing!(w, [draft("BR", "?a") | use_case_leading_to([draft("BR", "?a")])])
    _ = standing!(w, [draft("BR", "?b") | use_case_leading_to([draft("BR", "?b")])])

    {:ok, %{proposal: p}} =
      propose(w, [draft("BR", "?new", %{"supersedes" => ["BR-2", "BR-1"]}), draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1"}, %{"to" => "BR-2"}]})],
        moves: [leading_move("UC-1", "BR-1", "?new"), leading_move("UC-2", "BR-2", "?new")])

    assert {:ok, %{attention: [%{"id" => "BR-1"}, %{"id" => "BR-2"}]}} = agree(w, p)
  end

  test "an agreement answers withdrawn records of several categories, and those that cite them, in the order of their identifiers", %{writer: w, conn: c} do
    withdrawn = ~w(UL-90 BR-90 BR-100 UI-90 IO-90 DD-90 ADR-90 PERF-90)
    citing = ~w(UL-80 UC-80 BR-80 UI-80 IO-80 DD-80 ADR-80 PERF-80)
    for id <- Enum.sort(withdrawn ++ citing, :desc), do: seed_standing(c, id)
    for from <- Enum.sort(citing, :desc), to <- withdrawn, do: seed_edge(c, from, nil, "CITES", to)
    {:ok, %{proposal: p}} = propose(w, [], retires: for(id <- Enum.reverse(withdrawn), do: %{"id" => id, "reason" => "Gone."}))
    records = for id <- citing, do: %{"id" => id, "title" => "t", "rel" => "CITES", "section" => nil}
    assert {:ok, %{attention: attention}} = agree(w, p)

    # DD-63: Identifier
    assert attention == for(id <- withdrawn, do: %{"id" => id, "title" => "t", "status" => "Retired", "records" => records, "proposals" => []}),
           "an agreement answers the withdrawn records, and the records that cite each, by their category's prefix, then by number"
  end

  test "a revision and an abandonment answer the records they abandon in the order of their identifiers", %{writer: w} do
    records = [draft("PERF", "?perf"), draft("ADR", "?adr"), draft("DD", "?dd"), draft("IO", "?io"), draft("UI", "?ui"), draft("BR", "?br"), term("?ul")]
    {:ok, %{proposal: p}} = propose(w, records ++ use_case_leading_to(records) ++ use_case_leading_to("BC-99", "?kept"))
    {:ok, %{proposal: q}} = propose(w, records ++ use_case_leading_to(records))
    removed = ~w(UL-1 UC-1 BR-1 UI-1 IO-1 DD-1 ADR-1 PERF-1)

    assert {:ok, %{abandoned: abandoned}} = revise(w, p, %{"remove" => Enum.reverse(removed)})

    # DD-63: Identifier
    assert Enum.map(abandoned, & &1["id"]) == removed, "a revision answers the records it abandons by their category's prefix"

    assert {:ok, %{abandoned: abandoned}} = abandon(w, q)

    # DD-63: Identifier
    assert Enum.map(abandoned, & &1["id"]) == ~w(UL-3 UC-3 BR-2 UI-2 IO-2 DD-2 ADR-2 PERF-2),
           "an abandonment answers the records it abandons by their category's prefix"
  end

  # BR-297: A proposed record's text cites each UL term used and use case called
  test "a field that is empty, whatever its empty form, is not given to the rules", %{} do
    record = %{"id" => "UC-1", "fields" => %{"actor" => "Borrower", "a" => "", "b" => [], "c" => nil, "d" => %{}}, "cites" => [], "supersedes" => [], "text" => "", "sections" => []}

    assert [%{"record" => "UC-1", "field" => "actor"}] =
             RecsService.Proposals.params("TRF-1", "propose", [record], [], [], [])["fields"]
  end
end
