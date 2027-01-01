# BR-323: A proposal moves each standing record's edge to what it supersedes
defmodule RecsService.EdgeMovesAgreeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  setup %{writer: w} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    :ok
  end

  # BR-323 §1: A proposal moves each standing record's edge to what it supersedes
  test "agreeing moves the edge to the successor's sections", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-3", "sections" => ["5"], "from" => "2", "rel" => "CITES"}] = Reads.cites(c, "UC-2")
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "agreeing rewrites the text where it cites the edge", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")

    assert {:ok,
            %{
              record: %{"text" => "2. A reserved book is refused, as [[UC-3 §5]] says.\n"},
              sections: [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}]
            }} = Reads.show(c, "UC-2")
  end

  # BR-323 §1: A proposal moves each standing record's edge to what it supersedes
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  test "agreeing rewrites the text where it cites an edge whose section holds a tab", %{writer: w, conn: c} do
    step = "A reserved book is refused, as [[?lend §4\t]] says."

    drafts = [
      draft("UC", "?lend", %{"title" => "Lend a book", "text" => "4\t. x\n", "sections" => [%{"kind" => "Step", "key" => "4\t", "text" => "x"}]}),
      draft("UC", "?hold", %{"title" => "Hold a book", "text" => "2. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}],
                             "cites" => [%{"to" => "?lend", "sections" => ["4\t"], "from" => "2"}]})
    ]

    %{"?lend" => lend, "?hold" => hold, "?use-case" => use_case} = standing!(w, drafts ++ use_case_leading_to(drafts))
    successor = draft("UC", "?lend2", %{"title" => "Lend a book", "supersedes" => [lend], "text" => "5. x\n", "sections" => [%{"kind" => "Step", "key" => "5", "text" => "x"}]})
    move = %{"record" => hold, "edge" => %{"to" => lend, "rel" => "CITES", "sections" => ["4\t"], "from" => "2"}, "successor" => "?lend2", "sections" => ["5"]}

    # UC-314 §2: Send a proposal
    assert_match {:ok, %{proposal: p, ids: %{"?lend2" => lend2}}} = propose(w, successor, moves: [move, leading_move(use_case, lend, "?lend2")]), "the service makes the proposal holding the move"
    # UC-311 §5: Agree to a proposal
    assert_match {:ok, _} = agree(w, p), "the service accepts the proposal"

    {:ok, %{record: %{"text" => text}, sections: [%{"text" => section}]}} = Reads.show(c, hold)
    # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
    # IO-225: An edge in a record's text
    assert text == "2. A reserved book is refused, as [[#{lend2} §5]] says.\n", "the record's text cites #{lend2} §5 in place of #{lend} §4 and its tab"
    # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
    # IO-225: An edge in a record's text
    assert section == "A reserved book is refused, as [[#{lend2} §5]] says.", "the step cites #{lend2} §5 in place of #{lend} §4 and its tab"
    # BR-323 §1: A proposal moves each standing record's edge to what it supersedes
    assert_match [%{"to" => ^lend2, "sections" => ["5"], "from" => "2"} | _] = Reads.cites(c, hold), "the edge names #{lend2} §5"
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # BR-323: A proposal moves each standing record's edge to what it supersedes
  test "agreeing rewrites a citation with no words of a UL term the record only uses", %{writer: w, conn: c} do
    {hold, term, successor} = held_term!(w, c, "A [[?loan][loan]] is one, as [[?loan]] says.", "USES")

    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
    assert text_of(c, hold) == "A [[#{successor}][loan]] is one, as [[#{successor}]] says.", "no citation of #{term} is left"
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # BR-323: A proposal moves each standing record's edge to what it supersedes
  test "agreeing rewrites a citation with words beside a cites edge to the same UL term", %{writer: w, conn: c} do
    {hold, term, successor} = held_term!(w, c, "As [[?loan]] says.", "CITES", "As [[?loan]] says, a [[?loan][loan]] is one.")

    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
    assert text_of(c, hold) == "As [[#{successor}]] says, a [[#{successor}][loan]] is one.", "no citation of #{term} is left"
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # BR-279: A proposed record's text cites the sections its edges mean
  test "agreeing rewrites a citation with no words of a use case a step calls, beside a cites edge to one of its sections", %{writer: w, conn: c} do
    lend = draft("UC", "?lend", %{"title" => "Lend a book", "text" => "4. x\n", "sections" => [%{"kind" => "Step", "key" => "4", "text" => "x"}]})
    step = "Ola [[?lend][lends]] it, as [[?lend §4]] and [[?lend]] say."
    edges = [%{"to" => "?lend", "rel" => "CALLS", "from" => "2"}, %{"to" => "?lend", "sections" => ["4"], "from" => "2"}]
    hold = draft("UC", "?hold", %{"title" => "Hold a book", "text" => "2. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}], "cites" => edges})
    %{"?lend" => lend_id, "?hold" => hold_id, "?use-case" => use_case} = standing!(w, [lend, hold] ++ use_case_leading_to([lend, hold]))

    successor = draft("UC", "?lend2", %{"title" => "Lend a book", "supersedes" => [lend_id], "text" => "5. x\n", "sections" => [%{"kind" => "Step", "key" => "5", "text" => "x"}]})
    move = fn rel, edge_sections, sections ->
      %{"record" => hold_id, "edge" => %{"to" => lend_id, "rel" => rel, "sections" => edge_sections, "from" => "2"}, "successor" => "?lend2", "sections" => sections}
    end

    # UC-314 §2: Send a proposal
    {:ok, %{proposal: p, ids: %{"?lend2" => new}}} = propose(w, successor, moves: [move.("CALLS", [], []), move.("CITES", ["4"], ["5"]), leading_move(use_case, lend_id, "?lend2")])
    # UC-311 §5: Agree to a proposal
    {:ok, _} = agree(w, p)

    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
    assert text_of(c, hold_id) == "2. Ola [[#{new}][lends]] it, as [[#{new} §5]] and [[#{new}]] say.\n", "no citation of #{lend_id} is left"
  end

  for order <- [["CITES", "CALLS"], ["CALLS", "CITES"]] do
    # BR-279: A proposed record's text cites the sections its edges mean
    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
    test "agreeing keeps a citation outside every section to the whole record's calls edge, the moves given #{Enum.join(order, " then ")}", %{writer: w, conn: c} do
      lend = draft("UC", "?lend", %{"title" => "Lend a book", "text" => "4. x\n", "sections" => [%{"kind" => "Step", "key" => "4", "text" => "x"}]})
      step = "It is done, as [[?lend]] says."
      edges = [%{"to" => "?lend", "rel" => "CALLS"}, %{"to" => "?lend", "from" => "2"}]
      text = "Ola [[?lend][lends]] books, as [[?lend]] says.\n2. #{step}\n"
      hold = draft("UC", "?hold", %{"title" => "Hold a book", "text" => text, "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}], "cites" => edges})
      %{"?lend" => lend_id, "?hold" => hold_id, "?use-case" => use_case} = standing!(w, [lend, hold] ++ use_case_leading_to([lend, hold]))

      successor = draft("UC", "?lend2", %{"title" => "Lend a book", "supersedes" => [lend_id], "text" => "7. x\n", "sections" => [%{"kind" => "Step", "key" => "7", "text" => "x"}]})
      moves = %{"CITES" => {"2", ["7"]}, "CALLS" => {nil, []}}

      given =
        for rel <- unquote(order), {from, sections} = moves[rel] do
          %{"record" => hold_id, "edge" => %{"to" => lend_id, "rel" => rel, "sections" => [], "from" => from}, "successor" => "?lend2", "sections" => sections}
        end

      # UC-314 §2: Send a proposal
      {:ok, %{proposal: p, ids: %{"?lend2" => new}}} = propose(w, successor, moves: given ++ [leading_move(use_case, lend_id, "?lend2")])
      # UC-311 §5: Agree to a proposal
      {:ok, _} = agree(w, p)

      # BR-279: A proposed record's text cites the sections its edges mean
      assert text_of(c, hold_id) == "Ola [[#{new}][lends]] books, as [[#{new}]] says.\n2. It is done, as [[#{new} §7]] says.\n",
             "the citation outside every section is of #{new} whole, and the step's is of its section 7"
    end
  end

  for order <- [[nil, "1"], ["1", nil]] do
    # UC-311 §5: Agree to a proposal
    # BR-323: A proposal moves each standing record's edge to what it supersedes
    # IO-216: The text of a use case
    test "agreeing rewrites a use case's primary actor and a step that says the same, the moves given #{Enum.map_join(order, " then ", &(&1 || "the whole record's"))}", %{writer: w, conn: c} do
      seed_bounded_context(c)
      borrower = term("?borrower", %{"title" => "Borrower"})
      text = "** Primary actor\nThe [[?borrower][borrower]]\n\n** Main success scenario\n1. The [[?borrower][borrower]] asks for a book.\n"
      step = %{"kind" => "Step", "key" => "1", "text" => "The [[?borrower][borrower]] asks for a book."}
      edges = [%{"to" => "?borrower", "rel" => "USES"}, %{"to" => "?borrower", "rel" => "USES", "from" => "1"}]
      lend = draft("UC", "?lend", %{"title" => "Lend a book", "text" => text, "fields" => %{"actor" => "The [[?borrower][borrower]]"}, "sections" => [step], "cites" => edges})
      %{"?borrower" => old, "?lend" => held} = standing!(w, [borrower, lend])

      moves = for from <- unquote(order), do: %{"record" => held, "edge" => %{"to" => old, "rel" => "USES", "sections" => [], "from" => from}, "successor" => "?borrower2", "sections" => []}
      # UC-314 §2: Send a proposal
      {:ok, %{proposal: p, version: made, ids: %{"?borrower2" => new}}} = propose(w, term("?borrower2", %{"title" => "Borrower", "supersedes" => [old]}), moves: moves)
      # UC-311 §5: Agree to a proposal
      assert_match {:ok, _} = agree(w, p), "the service accepts the proposal"

      {:ok, %{record: now, sections: [%{"text" => now_step}]}} = Reads.show(c, held)
      # IO-216: The text of a use case
      assert {now["actor"], now_step} == {"The [[#{new}][borrower]]", "The [[#{new}][borrower]] asks for a book."}, "the primary actor and the step each name #{new}"
      # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
      assert now["text"] == String.replace(text, "?borrower", new), "no citation of #{old} is left in the text"

      {:ok, %{record: before, sections: [%{"text" => step_before}]}} = Reads.show(c, held, as_of: made)
      # ADR-191 §Consequences: Keep a node for each move of an edge
      assert {before["actor"], step_before, before["text"]} == {"The [[#{old}][borrower]]", "The [[#{old}][borrower]] asks for a book.", String.replace(text, "?borrower", old)},
             "as of before the agreement, each names #{old}"
    end
  end

  # IO-181 §section: The text of an I/O record
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # BR-323: A proposal moves each standing record's edge to what it supersedes
  test "agreeing moves an edge a record holds whose entry of two keys gives two sections with one text", %{writer: w, conn: c} do
    seed_bounded_context(c)
    loan = term("?loan", %{"title" => "Loan"})
    entry = "The day the [[?loan][loan]] is due, as [[?loan]] says."
    sections = for key <- ~w(first last), do: %{"kind" => "Section", "key" => key, "text" => entry}
    holder = draft("IO", "?slip", %{"title" => "A loan slip", "text" => "Each member:\n- first, last: #{entry}\n", "sections" => sections, "cites" => [%{"to" => "?loan", "rel" => "USES"}]})
    %{"?loan" => term_id, "?slip" => hold, "?use-case" => use_case} = standing!(w, [loan, holder] ++ use_case_leading_to([loan, holder]))

    successor = term("?loan2", %{"title" => "Loan", "supersedes" => [term_id]})
    move = %{"record" => hold, "edge" => %{"to" => term_id, "rel" => "USES", "sections" => [], "from" => nil}, "successor" => "?loan2", "sections" => []}

    # UC-314 §2: Send a proposal
    {:ok, %{proposal: p, ids: %{"?loan2" => new}}} = propose(w, successor, moves: [move, leading_move(use_case, term_id, "?loan2")])
    # UC-311 §5: Agree to a proposal
    assert_match {:ok, _} = agree(w, p), "the service accepts the proposal"

    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
    assert text_of(c, hold) == "Each member:\n- first, last: The day the [[#{new}][loan]] is due, as [[#{new}]] says.\n", "no citation of #{term_id} is left"
  end

  defp text_of(conn, id) do
    {:ok, %{record: %{"text" => text}}} = Reads.show(conn, id)
    text
  end

  # BR-315: A proposed record's text cites a record with no words of its own
  defp held_term!(w, c, text, rel, stored \\ nil) do
    seed_bounded_context(c)
    loan = term("?loan", %{"title" => "Loan"})
    holder = draft("UI", "?holder", %{"title" => "The loan screen", "text" => text, "cites" => [%{"to" => "?loan", "rel" => rel}]})
    %{"?loan" => term, "?holder" => hold, "?use-case" => use_case} = standing!(w, [loan, holder] ++ use_case_leading_to([loan, holder]))

    if stored, do: rows!(c, "MATCH (r:Record {id: $id}) SET r.text = $text", %{id: hold, text: String.replace(stored, "?loan", term)})

    successor = term("?loan2", %{"title" => "Loan", "supersedes" => [term]})
    move = %{"record" => hold, "edge" => %{"to" => term, "rel" => rel, "sections" => [], "from" => nil}, "successor" => "?loan2", "sections" => []}

    # UC-314 §2: Send a proposal
    {:ok, %{proposal: p, ids: %{"?loan2" => new}}} = propose(w, successor, moves: [move, leading_move(use_case, term, "?loan2")])
    # UC-311 §5: Agree to a proposal
    {:ok, _} = agree(w, p)
    {hold, term, new}
  end

  # ADR-191 §Decision: Keep a node for each move of an edge
  test "the move is kept on a node joined to the record, at the agreement's version", %{writer: w, conn: c} do
    {:ok, %{version: v}} = agree(w, "TRF-2")

    assert [
             %{
               "to" => "UC-1",
               "edge_sections" => ["4"],
               "successor" => "UC-3",
               "sections" => ["5"],
               "at" => at,
               "cited" => ["[[UC-1 §4]]", "[[UC-1 §4]]"]
             }
           ] =
             rows!(c, "MATCH (:Record {id: 'UC-2'})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m {.*, at: toString(m.at)} AS m", %{})
             |> Enum.map(& &1["m"])

    assert RecsService.Stamp.nine(at) == v
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "the record whose edge moved takes no successor, and check citations no longer lists it", %{writer: w, conn: c} do
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-2")
    assert [] = Reads.check_citations(c)
  end

  # UC-311 §6: Agree to a proposal
  test "what now needs attention leaves out the moved edge", %{writer: w} do
    assert {:ok, %{attention: []}} = agree(w, "TRF-2")
  end

  # BR-323 §7: A proposal moves each standing record's edge to what it supersedes
  test "an edge of a record of another open proposal is not moved", %{writer: w, conn: c} do
    {:ok, _} =
      propose(
        w,
        draft("UC", "?lend", %{
          "sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
          "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "1"}]
        })
      )

    {:ok, _} = agree(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-4")
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  test "a UL term's edge to its bounded context moves to the bounded context's successor", %{writer: w, conn: c} do
    loan = draft("UL", "?loan", %{"cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]})
    _ = standing!(w, [draft("BC", "?bc"), loan | use_case_leading_to([loan])])

    {:ok, %{proposal: p}} =
      propose(w, draft("BC", "?bc2", %{"supersedes" => ["BC-1"]}),
        moves: [%{"record" => "UL-1", "edge" => %{"to" => "BC-1", "rel" => "BELONGS_TO"}, "successor" => "?bc2"}]
      )

    {:ok, _} = agree(w, p)
    assert [%{"to" => "BC-2", "rel" => "BELONGS_TO"}] = Reads.cites(c, "UL-1")
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "an imports edge moves to the successor, and its citation in the text with it", %{writer: w, conn: c} do
    ids = standing!(w, [draft("DD", "?base") | use_case_leading_to([draft("DD", "?base")])])
    base = ids["?base"]
    text = "[[#{base}]]\n#+begin_src lean\n/-- A. -/\nstructure A where\n  x : Nat\n#+end_src\n"
    importing = draft("DD", "?importer", %{"text" => text, "cites" => [%{"to" => base, "rel" => "IMPORTS"}]})
    importer = standing!(w, [importing | use_case_leading_to([importing])])["?importer"]

    {:ok, %{ids: new, version: made}} =
      propose(w, draft("DD", "?base2", %{"supersedes" => [base]}),
        moves: [%{"record" => importer, "edge" => %{"to" => base, "rel" => "IMPORTS"}, "successor" => "?base2"},
                leading_move(ids["?use-case"], base, "?base2")]
      )

    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?base2"]))
    base2 = new["?base2"]
    assert [%{"to" => ^base2, "rel" => "IMPORTS"}] = Reads.cites(c, importer)
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, importer)
    assert now == String.replace(text, "[[#{base}]]", "[[#{base2}]]")
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, importer, as_of: made)
  end

  # IO-225: An edge in a record's text
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "a uses edge moves to the UL term's successor, and its citation in the text keeps its words", %{writer: w, conn: c} do
    bc = standing!(w, [draft("BC", "?bc") | use_case_leading_to([draft("BC", "?bc")])])["?bc"]
    belongs = [%{"to" => bc, "rel" => "BELONGS_TO"}]
    lending = draft("UL", "?lend", %{"title" => "Lend", "cites" => belongs})
    lent = standing!(w, [lending | use_case_leading_to([lending])])
    lend = lent["?lend"]
    text = "The library [[#{lend}][lent]] the book to Ola on 1 October.\n"
    loaning = draft("UL", "?loan", %{"title" => "Loan", "text" => text, "cites" => belongs ++ [%{"to" => lend, "rel" => "USES"}]})
    loan = standing!(w, [loaning | use_case_leading_to([loaning])])["?loan"]

    {:ok, %{ids: new, version: made}} =
      propose(w, draft("UL", "?lend2", %{"title" => "Lend", "supersedes" => [lend], "cites" => belongs}),
        moves: [%{"record" => loan, "edge" => %{"to" => lend, "rel" => "USES"}, "successor" => "?lend2"},
                leading_move(lent["?use-case"], lend, "?lend2")]
      )

    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?lend2"]))
    lend2 = new["?lend2"]
    assert [%{"to" => ^lend2, "rel" => "USES"}] = Enum.filter(Reads.cites(c, loan), &(&1["rel"] == "USES"))
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, loan)
    assert now == "The library [[#{lend2}][lent]] the book to Ola on 1 October.\n"
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, loan, as_of: made)
  end

  # IO-225: An edge in a record's text
  # IO-232: A record in a file
  test "a proposed UL term's text keeps the words of a described edge to a UL term of the same proposal", %{writer: w, conn: c} do
    ids =
      standing!(w, [
        draft("BC", "?bc"),
        draft("UL", "?quote", %{"title" => "Quote", "cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}]}),
        draft("UL", "?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[?quote][quote]] can be accepted.\n",
                                 "cites" => [%{"to" => "?bc", "rel" => "BELONGS_TO"}, %{"to" => "?quote", "rel" => "USES"}]})
        | use_case_leading_to([draft("UL", "?expiry")])
      ])

    quote = ids["?quote"]
    assert {:ok, %{record: %{"text" => text}}} = Reads.show(c, ids["?expiry"])
    assert text == "The last day on which a [[#{quote}][quote]] can be accepted.\n"
  end

  # UC-298: Abandon a proposal
  test "abandoning the proposal moves nothing", %{writer: w, conn: c} do
    {:ok, _} = abandon(w, "TRF-2")
    assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-2")
  end

  describe "a use case whose precondition shows an edge in a block and cites it after" do
    @block "#+begin_example\n[[?card §Decision]]\n#+end_example\n"

    defp decision(handle, overrides \\ %{}) do
      said = [{"Context", "Cards are read by hand."}, {"Decision", "Read each card by its chip."}, {"Consequences", "A desk needs a reader."}]
      sections = for {key, text} <- said, do: %{"kind" => "Section", "key" => key, "text" => text}
      draft("ADR", handle, Map.merge(%{"title" => "Read a card by its chip", "text" => Enum.map_join(said, fn {key, text} -> "** #{key}\n#{text}\n" end), "sections" => sections}, overrides))
    end

    defp lend(name, opening) do
      body = opening <> @block <> "As [[?card §Decision]] gives."
      step = "Ola reads the card, as [[?card]] gives."

      Map.merge(name, %{
        "kind" => "UC",
        "title" => "Lend a book",
        "text" => "** Precondition\n#{body}\n** Main success scenario\n1. #{step}\n",
        "fields" => %{"level" => "User goal", "precondition" => String.replace(body, "\n", " ")},
        "sections" => [%{"kind" => "Step", "key" => "1", "text" => step}],
        "cites" => [%{"to" => "?card", "sections" => ["Decision"]}, %{"to" => "?card", "from" => "1"}]
      })
    end

    defp precondition(opening, id), do: String.replace(opening <> @block, "\n", " ") <> "As [[#{id} §Decision]] gives."

    for {said, opening} <- [{"opens with the block", ""}, {"holds the block after a line", "Write:\n"}] do
      # IO-216: The text of a use case
      # BR-318: An identifier takes the place of a handle only inside an edge
      # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
      test "has its field name what its text names, as it is proposed and as the edge moves, where it #{said}", %{writer: w, conn: c} do
        opening = unquote(opening)
        %{"?card" => old, "?lend" => held} = standing!(w, [decision("?card"), lend(%{"handle" => "?lend"}, opening)])
        {:ok, %{record: proposed}} = Reads.show(c, held)
        assert proposed["precondition"] == precondition(opening, old), "the field cites #{old} where the text does, and shows the handle in the block"

        moves = for {from, sections} <- [{nil, ["Decision"]}, {"1", []}], do: %{"record" => held, "edge" => %{"to" => old, "rel" => "CITES", "sections" => sections, "from" => from}, "successor" => "?chip", "sections" => sections}
        {:ok, %{proposal: p, ids: %{"?chip" => new}}} = propose(w, decision("?chip", %{"supersedes" => [old]}), moves: moves)
        {:ok, _} = agree(w, p)
        {:ok, %{record: moved}} = Reads.show(c, held)
        assert moved["precondition"] == precondition(opening, new), "the field cites #{new} where the text does"
        assert moved["text"] == String.replace(proposed["text"], old, new), "no citation of #{old} is left in the text"
      end

      # IO-216: The text of a use case
      # IO-191: A revision as sent to the service
      # BR-318: An identifier takes the place of a handle only inside an edge
      test "has its field name what its text names, as a revision replaces it, where it #{said}", %{writer: w, conn: c} do
        opening = unquote(opening)
        {:ok, %{proposal: p, ids: %{"?first" => held}}} = propose(w, draft("UC", "?first", %{"title" => "Lend a book"}))
        {:ok, %{ids: %{"?card" => card}}} = revise(w, p, %{"records" => [decision("?card"), lend(%{"id" => held}, opening)]})
        {:ok, %{record: revised}} = Reads.show(c, held)
        assert revised["precondition"] == precondition(opening, card), "the field cites #{card} where the text does, and shows the handle in the block"
      end
    end
  end

  # IO-216: The text of a use case
  # IO-218 §kept: An attachment in a record's text
  test "a use case's field gives an attachment as its text does, after a block that opens it", %{writer: w, conn: c} do
    body = "#+begin_example\nx\n#+end_example\nAs [[file:desk.png][the desk]] shows."
    lend = draft("UC", "?lend", %{"title" => "Lend a book", "text" => "** Precondition\n#{body}\n", "fields" => %{"precondition" => String.replace(body, "\n", " ")}, "attachments" => %{"desk.png" => Base.encode64("desk")}})
    {:ok, %{ids: %{"?lend" => held}}} = propose(w, lend)
    {:ok, %{record: record}} = Reads.show(c, held)
    kept = "As [[attachment:#{RecsService.Attachments.name("desk.png", "desk")}][the desk]] shows."
    assert {record["precondition"], record["text"]} == {"#+begin_example x #+end_example " <> kept, "** Precondition\n#+begin_example\nx\n#+end_example\n#{kept}\n"}, "the field and the text each give it by the name it is kept under"
  end

  # IO-216: The text of a use case
  # UC-311 §i1: Agree to a proposal
  test "an agreement that moves an edge a field cites and its body in the text does not fails, and nothing is written", %{writer: w, conn: c} do
    rows!(c, "MATCH (r:Record {id: 'UC-2'}) SET r.scope = 'As [[UC-1 §4]] says.'")
    before = {Reads.show(c, "UC-2"), Reads.cites(c, "UC-2")}
    assert_match {:error, _} = agree(w, "TRF-2"), "the service does not accept the proposal"
    assert {Reads.show(c, "UC-2"), Reads.cites(c, "UC-2")} == before, "the use case, its edge and its text are as they were"
    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m")
  end

  # UC-311 §i1, §5: Agree to a proposal
  test "an agreement whose held edge is gone is refused, and nothing is moved", %{writer: w, conn: c} do
    _ = rows!(c, "MATCH (:Record {id: 'UC-2'})-[:HAS_SECTION]->(:Section {key: '2'})-[e:CITES]->(:Record {id: 'UC-1'}) DELETE e")
    assert {:malformed, [%{at: "proposal.moves[0]"}]} = agree(w, "TRF-2")
    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"}}} = Reads.show(c, "UC-2")
    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m")
  end

  # IO-225: An edge in a record's text
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "a move rewrites the edge in the text outside the section that holds it, and a read before gives it as it stood", %{writer: w, conn: c} do
    ruled = standing!(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
    rule = ruled["?rule"]
    steps = [%{"kind" => "Step", "key" => "7", "text" => "The agent drafts."}, %{"kind" => "Step", "key" => "8", "text" => "The agent gives."}]
    text = "7. The agent drafts.\n8. The agent gives.\n\n** Business rules\n- 7, 8: [[#{rule}]]\n"
    cites = [%{"to" => rule, "from" => "7"}, %{"to" => rule, "from" => "8"}]
    holder = standing!(w, draft("UC", "?holder", %{"text" => text, "sections" => steps, "cites" => cites}))["?holder"]

    moves = for from <- ["7", "8"], do: %{"record" => holder, "edge" => %{"to" => rule, "rel" => "CITES", "from" => from}, "successor" => "?rule2"}
    moves = moves ++ [leading_move(ruled["?use-case"], rule, "?rule2")]
    {:ok, %{ids: new, version: made}} = propose(w, draft("BR", "?rule2", %{"supersedes" => [rule]}), moves: moves)
    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?rule2"]))

    rule2 = new["?rule2"]
    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, holder)
    assert now == String.replace(text, "[[#{rule}]]", "[[#{rule2}]]")
    assert {:ok, %{record: %{"text" => ^text}}} = Reads.show(c, holder, as_of: made)
  end

  # IO-225: An edge in a record's text
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "a section's edge moved leaves the citation outside the sections where the record holds a whole-record edge of the same record", %{writer: w, conn: c} do
    ruled = standing!(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
    rule = ruled["?rule"]
    steps = [%{"kind" => "Step", "key" => "7", "text" => "The agent drafts."}]
    text = "7. The agent drafts.\n\n** Business rules\n- 7: [[#{rule}]]\n"
    cites = [%{"to" => rule, "from" => "7"}, %{"to" => rule}]
    holder = standing!(w, draft("UC", "?holder", %{"text" => text, "sections" => steps, "cites" => cites}))["?holder"]

    moves = [
      %{"record" => holder, "edge" => %{"to" => rule, "rel" => "CITES", "from" => "7"}, "successor" => "?rule2"},
      %{"record" => holder, "edge" => %{"to" => rule, "rel" => "CITES"}, "successor" => "?rule2"},
      leading_move(ruled["?use-case"], rule, "?rule2")
    ]

    {:ok, %{ids: new}} = propose(w, draft("BR", "?rule2", %{"supersedes" => [rule]}), moves: moves)
    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?rule2"]))

    assert {:ok, %{record: %{"text" => now}}} = Reads.show(c, holder)
    assert now == String.replace(text, "[[#{rule}]]", "[[#{new["?rule2"]}]]")

    assert [%{"from" => "7", "n" => 0}, %{"from" => nil, "n" => 1}] =
             rows!(c, "MATCH (:Record {id: $id})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m.from AS from, size(m.cited) AS n ORDER BY m.from", %{id: holder})
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "two moves of one record in one agreement are made and undone", %{writer: w, conn: c} do
    ids =
      standing!(w, [
        draft("UC", "?a", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}]}),
        draft("UC", "?b", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "b"}]}),
        draft("UC", "?x", %{
          "text" => "1. See [[?a §1]].\n2. See [[?b §1]].\n",
          "sections" => [%{"kind" => "Step", "key" => "1", "text" => "See [[?a §1]]."}, %{"kind" => "Step", "key" => "2", "text" => "See [[?b §1]]."}],
          "cites" => [%{"to" => "?a", "sections" => ["1"], "from" => "1"}, %{"to" => "?b", "sections" => ["1"], "from" => "2"}]
        })
      ])

    {a, b, x} = {ids["?a"], ids["?b"], ids["?x"]}
    {:ok, %{ids: new}} = propose(w, [draft("UC", "?a2", %{"supersedes" => [a], "sections" => [%{"kind" => "Step", "key" => "1", "text" => "a"}]}),
                                      draft("UC", "?b2", %{"supersedes" => [b], "sections" => [%{"kind" => "Step", "key" => "1", "text" => "b"}]})],
                                 moves: [%{"record" => x, "edge" => %{"to" => a, "rel" => "CITES", "sections" => ["1"], "from" => "1"}, "successor" => "?a2", "sections" => ["1"]},
                                         %{"record" => x, "edge" => %{"to" => b, "rel" => "CITES", "sections" => ["1"], "from" => "2"}, "successor" => "?b2", "sections" => ["1"]}])

    {:ok, shown} = Reads.show(c, x)
    before = %{text: shown.record["text"], sections: shown.sections}
    edges_before = Reads.cites(c, x)
    {:ok, _} = agree(w, "TRF-" <> trf(c, new["?a2"]))

    a2 = new["?a2"]
    b2 = new["?b2"]
    {:ok, now} = Reads.show(c, x)
    assert now.record["text"] == "1. See [[#{a2} §1]].\n2. See [[#{b2} §1]].\n"
    assert [%{"to" => ^a2, "from" => "1"}, %{"to" => ^b2, "from" => "2"}] = Reads.cites(c, x)

    moves =
      rows!(c, "MATCH (:Record {id: $id})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m {.*, at: toString(m.at)} AS m", %{id: x})
      |> Enum.map(& &1["m"])

    assert length(moves) == 2
    record = %{text: now.record["text"], sections: now.sections, fields: %{}}
    {edges, back} = RecsService.EdgeMoves.undo(Reads.cites(c, x), record, moves, "2000-01-01T00:00:00Z")
    assert back.text == before.text
    assert Enum.map(back.sections, & &1["text"]) == Enum.map(before.sections, & &1["text"])
    assert Enum.map(edges, &{&1["to"], &1["sections"], &1["from"]}) == Enum.map(edges_before, &{&1["to"], &1["sections"], &1["from"]})
  end

  @rule "a_move_of_an_edge_acts_on_a_standing_record"

  # BR-323 §9: A proposal moves each standing record's edge to what it supersedes
  # UI-155 §2: The reply that says why a write rule refused a record change
  test "Mara's successor of the record agreed first: the acceptance is refused, naming it, and nothing is written", %{writer: w, conn: c} do
    {:ok, %{proposal: mara}} =
      propose(
        w,
        draft("UC", "?return2", %{
          "title" => "Return a book",
          "supersedes" => ["UC-2"],
          "sections" => [%{"kind" => "Step", "key" => "2", "text" => "x"}],
          "cites" => [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}]
        })
      )

    {:ok, %{version: v}} = agree(w, mara)

    assert {:refused,
            [
              %{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "rel" => "CITES", "to" => "UC-1", "edge_sections" => ["4"], "successor" => "UC-3",
                                      "sections" => ["5"], "status" => "Superseded", "version" => ^v, "successors" => [_]}]},
              %{rule: "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes",
                rows: [%{"record" => "UC-4", "section" => "2", "rel" => "CITES", "superseded" => "UC-1", "sections" => ["4"], "successors" => ["UC-3"]}]}
            ]} = agree(w, "TRF-2")

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UC-1")
    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m", %{})
    assert [%{"s" => "Proposed"}] = rows!(c, "MATCH (:Proposal {id: 'TRF-2'})-[:PROPOSES]->(:Record {id: 'UC-3'}) RETURN 'Proposed' AS s")
    assert [] = rows!(c, "MATCH (:Proposal {id: 'TRF-2'})-[:STATUS_CHANGE]->(s:StatusChange) RETURN s")
    assert [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2")
  end

  # BR-209 §3: A successor replaces only a standing record
  test "two proposals hold the move of one edge: the second agreed is refused by the rules, not malformed", %{writer: w} do
    {:ok, %{proposal: second}} = propose(w, renew_successor(%{"title" => "Renew a loan again"}) |> Map.put("handle", "?renew3"), moves: [return_move(%{"successor" => "?renew3"})])
    {:ok, %{version: v}} = agree(w, "TRF-2")

    assert {:refused, [%{rule: "supersedes_standing", rows: [%{"superseded" => "UC-1", "status" => "Superseded", "version" => ^v}]}]} =
             agree(w, second)
  end

  # BR-323: A proposal moves each standing record's edge to what it supersedes
  test "the record retired first: the acceptance is refused, naming the retirement and its reason", %{writer: w} do
    :ok = retire!(w, "UC-2", "Returns are taken at the desk.")

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "status" => "Retired", "reason" => "Returns are taken at the desk.", "successors" => []}]}]} =
             agree(w, "TRF-2")
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for {id, n} <- Enum.with_index(~w(UL-10 BR-12 UL-9 UC-11), 1), do: seed_record(c, id, id |> String.split("-") |> hd(), n)

    move = &%{"record" => &1, "section" => nil, "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-2", "sections" => []}
    rows = rule_rows(c, @rule, %{"moves" => for(id <- ~w(UL-10 BR-12 UL-9 UC-11), do: move.(id)), "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end

  test "a row lists the successors in the order of their identifiers", %{conn: c} do
    seed_record(c, "ADR-9", "ADR", 1)
    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

    move = %{"record" => "ADR-9", "section" => nil, "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-2", "sections" => []}
    rows = rule_rows(c, @rule, %{"moves" => [move], "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["successors"]) == [~w(UL-9 UL-10 UC-11 BR-12)],
           "the row lists the successors UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end

  defp trf(c, record) do
    [%{"p" => p}] = rows!(c, "MATCH (q:Proposal)-[:PROPOSES]->(:Record {id: $id}) RETURN q.id AS p", %{id: record})
    String.trim_leading(p, "TRF-")
  end
end
