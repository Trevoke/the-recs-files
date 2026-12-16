# BR-245: A use case leads to each record a proposal adds or would cut off
defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off"

  # BR-245 §1: A use case leads to each record a proposal adds or would cut off
  test "the one where a new rule is cited from the use case that governs it", %{writer: w, conn: c} do
    seed_bounded_context(c)
    fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                   "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})
    %{"?fine" => "UC-1"} = standing!(w, draft("UC", "?fine", %{"title" => "Fine a late book"}))
    [successor] = use_case_leading_to([fined], "?fine2")

    assert {:ok, %{ids: %{"?late" => "BR-1", "?overdue" => "UL-1", "?fine2" => "UC-2"}}} =
             propose(w, [fined, term("?overdue", %{"title" => "Overdue"}), Map.put(successor, "supersedes", ["UC-1"])])
  end

  # BR-245 §2: A use case leads to each record a proposal adds or would cut off
  test "the one where no use case leads to a new rule", %{writer: w} do
    %{"?fine" => "UC-1"} = standing!(w, draft("UC", "?fine", %{"title" => "Fine a late book"}))

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?late"}]}]} =
             propose(w, draft("BR", "?late", %{"title" => "A late book is fined"}))
  end

  # BR-245 §3: A use case leads to each record a proposal adds or would cut off
  test "the one where a successor drops the last edge to a standing rule", %{writer: w} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1"} = standing!(w, [before | use_case_leading_to([before], "?renew")])

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]} =
             propose(w, draft("UC", "?renew2", %{"title" => "Renew a loan", "supersedes" => ["UC-1"]}))
  end

  # BR-245 §4: A use case leads to each record a proposal adds or would cut off
  test "the one where a use case is retired with the only rule it cites", %{writer: w} do
    before = draft("BR", "?before", %{"title" => "A loan is renewed only before it is due"})
    %{"?before" => "BR-1", "?renew" => "UC-1"} = standing!(w, [before | use_case_leading_to([before], "?renew")])

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]} =
             propose(w, [], retires: [%{"id" => "UC-1", "reason" => "Loans are no longer renewed."},
                                      %{"id" => "BR-1", "reason" => "Loans are no longer renewed."}])
  end

  # BR-245 §5: A use case leads to each record a proposal adds or would cut off
  test "the one where the proposal moves the edge to the successor of a cited rule", %{writer: w} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    %{"?14" => "BR-1", "?lend" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?lend")])

    assert {:ok, %{ids: %{"?21" => "BR-2"}}} =
             propose(w, draft("BR", "?21", %{"title" => "A loan lasts 21 days", "supersedes" => ["BR-1"]}),
               moves: [leading_move("UC-1", "BR-1", "?21")])
  end

  # BR-245 §6: A use case leads to each record a proposal adds or would cut off
  test "the one where the proposal holds no move of the edge to a cited rule", %{writer: w} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    %{"?14" => "BR-1", "?lend" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?lend")])

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?21"}]}]} =
             propose(w, draft("BR", "?21", %{"title" => "A loan lasts 21 days", "supersedes" => ["BR-1"]}))
  end

  # BR-245: A use case leads to each record a proposal adds or would cut off
  test "a use case of level Subfunction that no use case calls is refused, naming it", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?check"}]}]} =
             propose(w, draft("UC", "?check", %{"title" => "Check a loan", "fields" => %{"level" => "Subfunction"}}))
  end

  # BR-245: A use case leads to each record a proposal adds or would cut off
  test "a use case of level User goal leads to itself", %{writer: w} do
    assert {:ok, %{ids: %{"?lend" => "UC-1"}}} =
             propose(w, draft("UC", "?lend", %{"title" => "Lend a book", "fields" => %{"level" => "User goal"}}))
  end

  # BR-245: A use case leads to each record a proposal adds or would cut off
  test "a use case leads to each term that a record it leads to uses", %{writer: w, conn: c} do
    seed_bounded_context(c)
    fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                   "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})

    assert {:ok, %{ids: %{"?late" => "BR-1", "?overdue" => "UL-1", "?use-case" => "UC-1"}}} =
             propose(w, [fined, term("?overdue", %{"title" => "Overdue"}) | use_case_leading_to([fined])])
  end

  # BR-245: A use case leads to each record a proposal adds or would cut off
  # UC-221 §2b1: Send a proposal
  test "a revision adding a record no use case leads to is refused and leaves the proposal as it was", %{writer: w, conn: c} do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    {:ok, %{proposal: "TRF-1", ids: %{"?14" => "BR-1", "?lend" => "UC-1"}}} = propose(w, [lasts | use_case_leading_to([lasts], "?lend")])

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?late"}]}]} =
             revise(w, "TRF-1", %{"records" => [draft("BR", "?late", %{"title" => "A late book is fined"})]})

    assert {:ok, %{"history" => [], "retires" => [], "moves" => [], "records" => [%{"id" => "BR-1", "status" => "Proposed"}, %{"id" => "UC-1", "status" => "Proposed"}]}} =
             Reads.proposal(c, "TRF-1")
  end
end
