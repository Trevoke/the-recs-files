# BR-304: No two UL terms of one bounded context are spelled alike
defmodule RecsService.Rules.NoTwoTermsOfOneBoundedContextAreSpelledAlikeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "no_two_terms_of_one_bounded_context_are_spelled_alike"

  setup %{writer: w} do
    contexts = [draft("BC", "?sales", %{"title" => "Sales"}), draft("BC", "?shipping", %{"title" => "Shipping"})]
    %{"?sales" => "BC-1", "?shipping" => "BC-2"} = standing!(w, contexts ++ use_case_leading_to(contexts))

    :ok
  end

  defp term_in(handle, title, bc, overrides \\ %{}),
    do: draft("UL", handle, Map.merge(%{"title" => title, "cites" => [%{"to" => bc, "rel" => "BELONGS_TO"}]}, overrides))

  defp revised_term(id, title, bc, overrides \\ %{}),
    do:
      Map.merge(
        %{"id" => id, "kind" => "UL", "title" => title, "text" => "Text of #{id}",
          "cites" => [%{"to" => bc, "rel" => "BELONGS_TO"}]},
        overrides
      )

  defp seed_alike_terms(c) do
    for id <- ["UL-90", "UL-91"] do
      rows!(
        c,
        """
        MATCH (bc:Record {id: 'BC-1'})
        CREATE (:Record:UL {id: $id, kind: 'UL', title: 'Offer', text: 't', recorded_at: datetime($at)})-[:BELONGS_TO]->(bc)
        """,
        %{"id" => id, "at" => stamp(1)}
      )

      seed_status(c, id, "Accepted", 1)
    end
  end

  defp row(record, title, alike, bc \\ "BC-1"),
    do: %{"record" => record, "title" => title, "bounded_context" => bc, "spelled_alike" => alike}

  # BR-304 §4: No two UL terms of one bounded context are spelled alike
  test "refuses a new UL term spelled like a UL term of its bounded context", %{writer: w} do
    %{"?offer" => "UL-3"} = standing!(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])])

    assert {:refused, [%{rule: @rule, rows: rows}]} = propose(w, [term_in("?new", "Offer", "BC-1") | use_case_leading_to([term_in("?new", "Offer", "BC-1")])])
    assert rows == [row("?new", "Offer", ["UL-3"])]
  end

  # BR-304 §7: No two UL terms of one bounded context are spelled alike
  test "refuses a new UL term spelled like a UL term of its bounded context, whatever its case", %{writer: w} do
    %{"?offer" => "UL-3"} = standing!(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])])

    assert {:refused, [%{rule: @rule, rows: rows}]} = propose(w, [term_in("?new", "offer", "BC-1") | use_case_leading_to([term_in("?new", "offer", "BC-1")])])
    assert rows == [row("?new", "offer", ["UL-3"])]
  end

  # BR-304: No two UL terms of one bounded context are spelled alike
  test "refuses two UL terms of one proposal spelled alike in one bounded context", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, [term_in("?a", "Offer", "BC-1"), term_in("?b", "OFFER", "BC-1")] ++ use_case_leading_to([term_in("?a", "Offer", "BC-1"), term_in("?b", "OFFER", "BC-1")]))

    assert rows == [row("?a", "Offer", ["?b"]), row("?b", "OFFER", ["?a"])]
  end

  # BR-304 §3: No two UL terms of one bounded context are spelled alike
  test "takes a successor spelled like a UL term of another bounded context", %{writer: w} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")]))

    assert {:ok, _} = propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?new", "1")])
  end

  # BR-304 §1: No two UL terms of one bounded context are spelled alike
  test "refuses nothing for a clash in the store that the proposal has no UL term in", %{writer: w, conn: c} do
    seed_alike_terms(c)

    assert {:ok, _} = propose(w, [term_in("?bid", "Bid", "BC-1") | use_case_leading_to([term_in("?bid", "Bid", "BC-1")])])
  end

  # BR-304: No two UL terms of one bounded context are spelled alike
  test "refuses a successor that keeps a spelling another UL term of the store has", %{writer: w, conn: c} do
    seed_alike_terms(c)

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, [term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-90"]}) | use_case_leading_to([term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-90"]})])])

    assert rows == [row("?new", "Offer", ["UL-91"])]
  end

  # BR-304: No two UL terms of one bounded context are spelled alike
  test "takes a successor that keeps a spelling while its proposal retires the other UL term", %{writer: w, conn: c} do
    seed_alike_terms(c)

    assert {:ok, _} =
             propose(w, [term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-90"]}) | use_case_leading_to([term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-90"]})])],
               retires: [%{"id" => "UL-91", "reason" => "Offer is one term."}]
             )
  end

  # BR-304 §1: No two UL terms of one bounded context are spelled alike
  test "takes a successor spelled unlike any UL term of its bounded context", %{writer: w} do
    %{"?quote" => "UL-3"} = standing!(w, [term_in("?quote", "Quote", "BC-1") | use_case_leading_to([term_in("?quote", "Quote", "BC-1")])])

    assert {:ok, _} = propose(w, term_in("?offer", "Offer", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?offer", "1")])
  end

  # BR-304 §2: No two UL terms of one bounded context are spelled alike
  test "refuses a successor spelled like another UL term of its bounded context", %{writer: w, conn: c} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")]))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?new", "1")])

    assert rows == [row("?new", "Offer", ["UL-4"])]
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-3")
  end

  # BR-304 §5: No two UL terms of one bounded context are spelled alike
  test "takes a UL term spelled like a UL term its own proposal supersedes", %{writer: w} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")]))

    assert {:ok, _} =
             propose(w, [
               term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-4"]}),
               term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})
             ], moves: [leading_move("UC-2", "UL-4", "?bid", "2"), leading_move("UC-2", "UL-3", "?new", "1")])
  end

  # BR-304: No two UL terms of one bounded context are spelled alike
  test "takes a UL term spelled like a UL term its own proposal retires", %{writer: w} do
    %{"?offer" => "UL-3"} = standing!(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])])

    assert {:ok, _} =
             propose(w, [term_in("?new", "Offer", "BC-1") | use_case_leading_to([term_in("?new", "Offer", "BC-1")])], retires: [%{"id" => "UL-3", "reason" => "Offer is redefined."}])
  end

  # BR-304 §1: No two UL terms of one bounded context are spelled alike
  test "takes a revised successor spelled unlike any UL term of its bounded context", %{writer: w} do
    %{"?quote" => "UL-3"} = standing!(w, [term_in("?quote", "Quote", "BC-1") | use_case_leading_to([term_in("?quote", "Quote", "BC-1")])])
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?bid", "1")])

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-4", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})]})
  end

  # BR-304 §2: No two UL terms of one bounded context are spelled alike
  test "refuses a revised successor spelled like another UL term of its bounded context", %{writer: w, conn: c} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")]))

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?bid", "1")])

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-5", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})]})

    assert rows == [row("UL-5", "Offer", ["UL-4"])]
    assert {:ok, %{record: %{"title" => "Bid"}, status: "Proposed"}} = Reads.show(c, "UL-5")
  end

  # BR-304 §3: No two UL terms of one bounded context are spelled alike
  test "takes a revised successor spelled like a UL term of another bounded context", %{writer: w} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")]))

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?bid", "1")])

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-5", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})]})
  end

  # BR-304 §4: No two UL terms of one bounded context are spelled alike
  test "refuses a revised new UL term spelled like a UL term of its bounded context", %{writer: w} do
    %{"?offer" => "UL-3"} = standing!(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])])
    {:ok, %{proposal: "TRF-3"}} = propose(w, [term_in("?bid", "Bid", "BC-1") | use_case_leading_to([term_in("?bid", "Bid", "BC-1")])])

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-4", "Offer", "BC-1")]})

    assert rows == [row("UL-4", "Offer", ["UL-3"])]
  end

  # BR-304 §5: No two UL terms of one bounded context are spelled alike
  test "takes a UL term added by revision spelled like a UL term its proposal supersedes", %{writer: w} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")]))

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-4"]}), moves: [leading_move("UC-2", "UL-4", "?bid", "2")])

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})], "moves" => [leading_move("UC-2", "UL-4", "UL-5", "2"), leading_move("UC-2", "UL-3", "?new", "1")]})
  end

  # BR-304 §2: No two UL terms of one bounded context are spelled alike
  test "refuses a UL term left spelled like a UL term whose successor a revision removes", %{writer: w} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")]))

    {:ok, %{proposal: "TRF-3", ids: %{"?bid" => "UL-5", "?new" => "UL-6"}}} =
      propose(w, [
        term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-4"]}),
        term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})
      ], moves: [leading_move("UC-2", "UL-4", "?bid", "2"), leading_move("UC-2", "UL-3", "?new", "1")])

    assert {:refused, [%{rule: @rule, rows: rows}]} = revise(w, "TRF-3", %{"remove" => ["UL-5"], "moves" => [leading_move("UC-2", "UL-3", "UL-6", "1")]})
    assert rows == [row("UL-6", "Offer", ["UL-4"])]
  end

  # BR-304 §7: No two UL terms of one bounded context are spelled alike
  test "refuses a revised UL term spelled like a UL term of its bounded context, whatever its case", %{writer: w} do
    %{"?offer" => "UL-3"} = standing!(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])])
    {:ok, %{proposal: "TRF-3"}} = propose(w, [term_in("?bid", "Bid", "BC-1") | use_case_leading_to([term_in("?bid", "Bid", "BC-1")])])

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-4", "OFFER", "BC-1")]})

    assert rows == [row("UL-4", "OFFER", ["UL-3"])]
  end

  # BR-304 §6: No two UL terms of one bounded context are spelled alike
  test "refuses the acceptance of a UL term spelled like a UL term another proposal had accepted", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-2", ids: %{"?offer" => "UL-3"}}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Ola's")
    {:ok, %{proposal: "TRF-3", ids: %{"?offer" => "UL-4"}}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Mara's")

    assert {:ok, _} = agree(w, "TRF-2")
    assert {:refused, [%{rule: @rule, rows: rows}]} = agree(w, "TRF-3")
    assert rows == [row("UL-4", "Offer", ["UL-3"])]
    assert {:ok, %{status: "Proposed"}} = Reads.show(c, "UL-4")
  end

  # BR-304 §4: No two UL terms of one bounded context are spelled alike
  test "refuses the revision of a UL term spelled like a UL term another proposal had accepted", %{writer: w} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Ola's")
    {:ok, %{proposal: "TRF-3"}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Mara's")
    {:ok, _} = agree(w, "TRF-2")

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-4", "Offer", "BC-1")]})

    assert rows == [row("UL-4", "Offer", ["UL-3"])]
  end

  # BR-304 §6, §7: No two UL terms of one bounded context are spelled alike
  test "refuses the acceptance of a UL term spelled like an accepted UL term, whatever its case", %{writer: w} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Ola's")
    {:ok, %{proposal: "TRF-3"}} = propose(w, [term_in("?offer", "offer", "BC-1") | use_case_leading_to([term_in("?offer", "offer", "BC-1")])], title: "Mara's")

    assert {:ok, _} = agree(w, "TRF-2")
    assert {:refused, [%{rule: @rule, rows: rows}]} = agree(w, "TRF-3")
    assert rows == [row("UL-4", "offer", ["UL-3"])]
  end

  # BR-304 §1: No two UL terms of one bounded context are spelled alike
  test "accepts a successor spelled unlike any UL term of its bounded context", %{writer: w, conn: c} do
    %{"?quote" => "UL-3"} = standing!(w, [term_in("?quote", "Quote", "BC-1") | use_case_leading_to([term_in("?quote", "Quote", "BC-1")])])
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?offer", "Offer", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?offer", "1")])

    assert {:ok, _} = agree(w, "TRF-3")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UL-3")
  end

  # BR-304 §3: No two UL terms of one bounded context are spelled alike
  test "accepts a successor spelled like a UL term of another bounded context", %{writer: w} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")]))

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]}), moves: [leading_move("UC-2", "UL-3", "?new", "1")])
    assert {:ok, _} = agree(w, "TRF-3")
  end

  # BR-304 §5: No two UL terms of one bounded context are spelled alike
  test "accepts a UL term spelled like a UL term its own proposal supersedes", %{writer: w, conn: c} do
    %{"?quote" => "UL-3", "?offer" => "UL-4"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")] ++ use_case_leading_to([term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")]))

    {:ok, %{proposal: "TRF-3"}} =
      propose(w, [
        term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-4"]}),
        term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-3"]})
      ], moves: [leading_move("UC-2", "UL-4", "?bid", "2"), leading_move("UC-2", "UL-3", "?new", "1")])

    assert {:ok, _} = agree(w, "TRF-3")
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UL-4")
  end

  # BR-304: No two UL terms of one bounded context are spelled alike
  test "accepts a UL term spelled like a UL term its own proposal retires", %{writer: w, conn: c} do
    %{"?offer" => "UL-3"} = standing!(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])])

    {:ok, %{proposal: "TRF-3"}} =
      propose(w, [term_in("?new", "Offer", "BC-1") | use_case_leading_to([term_in("?new", "Offer", "BC-1")])], retires: [%{"id" => "UL-3", "reason" => "Offer is redefined."}])

    assert {:ok, _} = agree(w, "TRF-3")
    assert {:ok, %{status: "Retired"}} = Reads.show(c, "UL-3")
  end

  # BR-304: No two UL terms of one bounded context are spelled alike
  test "refuses the acceptance of two UL terms of one proposal spelled alike", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, [term_in("?a", "Offer", "BC-1"), term_in("?b", "Bid", "BC-1")] ++ use_case_leading_to([term_in("?a", "Offer", "BC-1"), term_in("?b", "Bid", "BC-1")]))
    rows!(c, "MATCH (r:Record {id: 'UL-4'}) SET r.title = 'OFFER'")

    assert {:refused, [%{rule: @rule, rows: rows}]} = agree(w, "TRF-2")
    assert rows == [row("UL-3", "Offer", ["UL-4"]), row("UL-4", "OFFER", ["UL-3"])]
  end

  # BR-202: A proposal is accepted or abandoned once
  # UC-298 §2: Abandon a proposal
  test "abandons a proposal refused at acceptance", %{writer: w} do
    {:ok, %{proposal: "TRF-2"}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Ola's")
    {:ok, %{proposal: "TRF-3"}} = propose(w, [term_in("?offer", "Offer", "BC-1") | use_case_leading_to([term_in("?offer", "Offer", "BC-1")])], title: "Mara's")
    {:ok, _} = agree(w, "TRF-2")
    {:refused, _} = agree(w, "TRF-3")

    assert {:ok, _} = abandon(w, "TRF-3")
  end

  test "the rows come in the order of their records' identifiers, then of their bounded contexts', each listing the UL terms spelled alike in that order", %{conn: c} do
    seed_proposal(c, "TRF-9", ["UL-10", "UL-9"])
    for id <- ["UL-8", "UL-20"], do: seed_standing(c, id)

    for bc <- ["BC-10", "BC-9", "BC-11"] do
      seed_standing(c, bc)
      for id <- ["UL-8", "UL-10", "UL-20", "UL-9"], do: seed_edge(c, id, nil, "BELONGS_TO", bc)
    end

    rows = rule_rows(c, @rule, %{"op" => "propose", "proposal" => "TRF-9", "version" => stamp(9)})

    # DD-63: Identifier
    assert rows ==
             for({id, alike} <- [{"UL-9", ["UL-8", "UL-10", "UL-20"]}, {"UL-10", ["UL-8", "UL-9", "UL-20"]}], bc <- ["BC-9", "BC-10", "BC-11"], do: row(id, "t", alike, bc)),
           "the rows come by the UL term, UL-9 and UL-10, then by the bounded context, BC-9, BC-10 and BC-11, each listing the UL terms spelled alike by their identifiers"
  end
end
