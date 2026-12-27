# BR-319: A use case leads to each record a proposal adds or would cut off
defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off"
  @title "A use case leads to each record a proposal adds or would cut off"

  test "the one where a new rule is cited from the use case that governs it", %{writer: w, conn: c} do
    seed_bounded_context(c)
    fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                   "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})
    %{"?fine" => "UC-1"} = standing!(w, draft("UC", "?fine", %{"title" => "Fine a late book"}))
    [successor] = use_case_leading_to([fined], "?fine2")

    # BR-319 §1: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{ids: %{"?late" => "BR-1", "?overdue" => "UL-1", "?fine2" => "UC-2"}}},
                  propose(w, [fined, term("?overdue", %{"title" => "Overdue"}), Map.put(successor, "supersedes", ["UC-1"])])),
           "the proposal of the rule, the UL term it uses and the successor citing the rule is made"
  end

  test "the one where no use case leads to a new rule", %{writer: w} do
    %{"?fine" => "UC-1"} = standing!(w, draft("UC", "?fine", %{"title" => "Fine a late book"}))

    # BR-319 §2: A use case leads to each record a proposal adds or would cut off
    assert propose(w, draft("BR", "?late", %{"title" => "A late book is fined"})) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?late"}]}]},
           "the proposal is refused for ?late alone, to which no use case would lead"
  end

  test "the one where a successor drops the last edge to a standing rule", %{writer: w} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1"} = standing!(w, [before | use_case_leading_to([before], "?renew")])

    # BR-319 §3: A use case leads to each record a proposal adds or would cut off
    assert propose(w, draft("UC", "?renew2", %{"title" => "Renew a loan", "supersedes" => ["UC-1"]})) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "BR-1"}]}]},
           "the proposal is refused for BR-1 alone, to which no use case would lead"
  end

  test "the one where a use case is retired with the only rule it cites", %{writer: w} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1"} = standing!(w, [before | use_case_leading_to([before], "?renew")])

    # BR-319 §4: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{proposal: "TRF-2"}},
                  propose(w, [], retires: [%{"id" => "UC-1", "reason" => "Loans are no longer renewed."},
                                           %{"id" => "BR-1", "reason" => "Loans are no longer renewed."}])),
           "the proposal is made, BR-1, which it retires, needing no use case that leads to it"
  end

  test "the one where the proposal moves the edge to the successor of a cited rule", %{writer: w} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    %{"?14" => "BR-1", "?lend" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?lend")])

    # BR-319 §5: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{ids: %{"?21" => "BR-2"}}},
                  propose(w, draft("BR", "?21", %{"title" => "A loan lasts 21 days", "supersedes" => ["BR-1"]}),
                    moves: [leading_move("UC-1", "BR-1", "?21")])),
           "the proposal of the successor moving the use case's edge to it is made"
  end

  test "the one where the proposal holds no move of the edge to a cited rule", %{writer: w} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    %{"?14" => "BR-1", "?lend" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?lend")])

    # BR-319 §6: A use case leads to each record a proposal adds or would cut off
    assert propose(w, draft("BR", "?21", %{"title" => "A loan lasts 21 days", "supersedes" => ["BR-1"]})) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?21"}]}]},
           "the proposal is refused for ?21 alone, to which no use case would lead"
  end

  test "the one where a rule is retired with a successor of the use case that cites it", %{writer: w} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    %{"?14" => "BR-1", "?lend" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?lend")])

    # BR-319 §7: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{proposal: "TRF-2", ids: %{"?lend2" => "UC-2"}}},
                  propose(w, draft("UC", "?lend2", %{"title" => "Lend a book", "supersedes" => ["UC-1"]}),
                    retires: [%{"id" => "BR-1", "reason" => "A loan has no set length."}])),
           "the proposal is made, BR-1, which it retires, needing no use case that leads to it"
  end

  test "the one where the retired rule has the only edge to a UL term", %{writer: w, conn: c} do
    seed_bounded_context(c)
    fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                   "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})
    %{"?late" => "BR-1", "?overdue" => "UL-1", "?fine" => "UC-1"} =
      standing!(w, [fined, term("?overdue", %{"title" => "Overdue"}) | use_case_leading_to([fined], "?fine")])

    # BR-319 §8: A use case leads to each record a proposal adds or would cut off
    assert propose(w, draft("UC", "?fine2", %{"title" => "Fine a late book", "supersedes" => ["UC-1"]}),
             retires: [%{"id" => "BR-1", "reason" => "Late books are no longer fined."}]) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "UL-1"}]}]},
           "the proposal is refused for UL-1 alone, to which no use case would lead"
  end

  test "a proposal of a use case of level Subfunction that no use case calls is refused, naming it", %{writer: w} do
    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert propose(w, draft("UC", "?check", %{"title" => "Check a loan", "fields" => %{"level" => "Subfunction"}})) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?check"}]}]},
           "the proposal is refused for ?check alone, to which no use case would lead"
  end

  test "a proposal of a use case of level User goal is made, the use case leading to itself", %{writer: w} do
    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{ids: %{"?lend" => "UC-1"}}},
                  propose(w, draft("UC", "?lend", %{"title" => "Lend a book", "fields" => %{"level" => "User goal"}}))),
           "the proposal of the use case alone is made"
  end

  test "a use case of level Subfunction that no use case calls leads to what it cites", %{writer: w, conn: c} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    %{"?14" => "BR-1", "?check" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?check")])
    [] = rows!(c, "MATCH (u:UC {id: 'UC-1'}) SET u.level = 'Subfunction'")

    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{ids: %{"?21" => "BR-2"}}},
                  propose(w, draft("BR", "?21", %{"title" => "A loan lasts 21 days", "supersedes" => ["BR-1"]}),
                    moves: [leading_move("UC-1", "BR-1", "?21")])),
           "the proposal of the successor moving the Subfunction use case's edge to it is made"
  end

  test "a use case leads to each UL term that a record it leads to uses", %{writer: w, conn: c} do
    seed_bounded_context(c)
    fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                   "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})

    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{ids: %{"?late" => "BR-1", "?overdue" => "UL-1", "?use-case" => "UC-1"}}},
                  propose(w, [fined, term("?overdue", %{"title" => "Overdue"}) | use_case_leading_to([fined])])),
           "the proposal of the rule, the UL term only it uses and the use case citing the rule is made"
  end

  test "a proposal retiring a rule alone is refused, naming the UL term only that rule uses", %{writer: w, conn: c} do
    seed_bounded_context(c)
    fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                   "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})
    %{"?late" => "BR-1", "?overdue" => "UL-1", "?use-case" => "UC-1"} =
      standing!(w, [fined, term("?overdue", %{"title" => "Overdue"}) | use_case_leading_to([fined])])

    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Late books are no longer fined."}]) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "UL-1"}]}]},
           "the proposal is refused for UL-1 alone, to which no use case would lead"
  end

  test "a revision adding a record no use case leads to is refused and leaves the proposal as it was", %{writer: w, conn: c} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    {:ok, %{proposal: "TRF-1", ids: %{"?14" => "BR-1", "?lend" => "UC-1"}}} = propose(w, [lasts | use_case_leading_to([lasts], "?lend")])

    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert revise(w, "TRF-1", %{"records" => [draft("BR", "?late", %{"title" => "A late book is fined"})]}) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?late"}]}]},
           "the revision is refused for ?late alone, to which no use case would lead"

    # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
    assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],
                          "records" => [%{"id" => "UC-1", "status" => "Proposed"}, %{"id" => "BR-1", "status" => "Proposed"}]}},
                  Reads.proposal(c, "TRF-1")),
           "the proposal is still open, proposing UC-1 and BR-1 alone, with no retirement and no move"
  end

  test "agreeing to a proposal whose successor drops a rule a second use case no longer leads to is refused and leaves the proposal open", %{writer: w, conn: c} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1", "?return" => "UC-2"} =
      standing!(w, [before | use_case_leading_to([before], "?renew")] ++ use_case_leading_to([before], "?return"))
    {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} =
      propose(w, draft("UC", "?renew2", %{"title" => "Renew a loan", "supersedes" => ["UC-1"]}))
    :ok = retire!(w, "UC-2", "Books are no longer returned.")

    # BR-319 §3: A use case leads to each record a proposal adds or would cut off
    assert agree(w, "TRF-2") == {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "BR-1"}]}]},
           "agreeing to the proposal is refused for BR-1 alone, to which no use case would lead"

    # UC-302 §i1: Agree to a proposal
    assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],
                          "records" => [%{"id" => "UC-3", "status" => "Proposed"}]}},
                  Reads.proposal(c, "TRF-2")),
           "the proposal is still open, proposing UC-3 alone, with no retirement and no move"

    # UC-302 §i1: Agree to a proposal
    assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-1")),
           "UC-1, which the proposal supersedes, still stands"
  end

  test "agreeing to a proposal retiring a use case with a rule a second use case no longer leads to is accepted", %{writer: w, conn: c} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1", "?return" => "UC-2"} =
      standing!(w, [before | use_case_leading_to([before], "?renew")] ++ use_case_leading_to([before], "?return"))
    {:ok, %{proposal: "TRF-2"}} =
      propose(w, [], retires: [%{"id" => "UC-1", "reason" => "Loans are no longer renewed."},
                               %{"id" => "BR-1", "reason" => "Loans are no longer renewed."}])
    :ok = retire!(w, "UC-2", "Books are no longer returned.")

    # BR-319 §4: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{proposal: "TRF-2"}}, agree(w, "TRF-2")),
           "the proposal is accepted, BR-1, which it retires, needing no use case that leads to it"

    # UC-302 §5: Agree to a proposal
    assert match?({:ok, %{status: "Retired"}}, Reads.show(c, "UC-1")) and match?({:ok, %{status: "Retired"}}, Reads.show(c, "BR-1")),
           "UC-1 and BR-1, which the proposal retires, are retired"
  end

  test "agreeing to a proposal whose successor drops a rule a second use case still leads to is accepted", %{writer: w, conn: c} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1", "?return" => "UC-2"} =
      standing!(w, [before | use_case_leading_to([before], "?renew")] ++ use_case_leading_to([before], "?return"))
    {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} =
      propose(w, draft("UC", "?renew2", %{"title" => "Renew a loan", "supersedes" => ["UC-1"]}))

    # BR-319: A use case leads to each record a proposal adds or would cut off
    assert match?({:ok, %{proposal: "TRF-2"}}, agree(w, "TRF-2")),
           "the proposal is accepted"

    # UC-302 §5: Agree to a proposal
    assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-3")),
           "UC-3, the successor the proposal proposes, stands"
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    seed_proposal(c, "TRF-9", ~w(UL-10 BR-12 UL-9 UC-11))

    rows = rule_rows(c, @rule, %{"op" => "propose", "proposal" => "TRF-9", "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
