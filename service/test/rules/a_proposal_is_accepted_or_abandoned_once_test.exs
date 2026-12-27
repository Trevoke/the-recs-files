defmodule RecsService.Rules.AProposalIsAcceptedOrAbandonedOnceTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_is_accepted_or_abandoned_once"

  setup %{writer: w} do
    a = draft("ADR", "?a")
    {:ok, _} = propose(w, [a | use_case_leading_to([a])], title: "Serve the records service over MCP")
    :ok
  end

  # BR-202 §1: A proposal is accepted or abandoned once
  test "an open proposal is agreed to", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1"}} = agree(w, "TRF-1")
  end

  # BR-202 §2: A proposal is accepted or abandoned once
  test "abandoning an accepted proposal is refused, naming the change that accepted it", %{writer: w} do
    {:ok, %{version: v}} = agree(w, "TRF-1")

    assert {:refused,
            [
              %{
                rule: @rule,
                rows: [
                  %{
                    "proposal" => "TRF-1",
                    "title" => "Serve the records service over MCP",
                    "status" => "Accepted",
                    "version" => ^v
                  }
                ]
              }
            ]} = abandon(w, "TRF-1")
  end

  # BR-202 §3: A proposal is accepted or abandoned once
  test "agreeing to an abandoned proposal is refused, naming the change that abandoned it", %{writer: w} do
    {:ok, %{version: v}} = abandon(w, "TRF-1")
    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Abandoned", "version" => ^v}]}]} = agree(w, "TRF-1")
  end

  # BR-202 §4: A proposal is accepted or abandoned once
  test "revising an accepted proposal is refused", %{writer: w} do
    {:ok, _} = agree(w, "TRF-1")
    assert @rule in broken_rules(revise(w, "TRF-1", %{"title" => "Other"}))
  end

  # BR-202 §4: A proposal is accepted or abandoned once
  # IO-197 §refused: The service's answer to a record change
  test "a refused revision that gives a new title names the proposal by the title it keeps", %{writer: w} do
    a = draft("ADR", "?b")
    {:ok, _} = propose(w, [a | use_case_leading_to([a])], title: "Answer in JSON")
    {:ok, _} = agree(w, "TRF-1")
    {:ok, _} = abandon(w, "TRF-2")

    for {trf, kept} <- [{"TRF-1", "Serve the records service over MCP"}, {"TRF-2", "Answer in JSON"}] do
      assert {:refused, [%{rule: @rule, rows: [%{"proposal" => ^trf, "title" => given}]}]} = revise(w, trf, %{"title" => "Other"})
      assert given == kept, "the refusal names #{trf} by the title it keeps, '#{kept}', and not '#{given}'"
    end
  end
end
