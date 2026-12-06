defmodule RecsService.Rules.AProposalIsAcceptedOrAbandonedOnceTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposal_is_accepted_or_abandoned_once"

  setup %{writer: w} do
    {:ok, _} = propose(w, draft("ADR", "?a"), title: "Serve the records service over MCP")
    :ok
  end

  # BR-20261203-3nxp §1: A proposal is accepted or abandoned once
  test "an open proposal is agreed to", %{writer: w} do
    assert {:ok, %{proposal: "TRF-1"}} = agree(w, "TRF-1")
  end

  # BR-20261203-3nxp §2: A proposal is accepted or abandoned once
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

  # BR-20261203-3nxp §3: A proposal is accepted or abandoned once
  test "agreeing to an abandoned proposal is refused, naming the change that abandoned it", %{writer: w} do
    {:ok, %{version: v}} = abandon(w, "TRF-1")
    assert {:refused, [%{rule: @rule, rows: [%{"status" => "Abandoned", "version" => ^v}]}]} = agree(w, "TRF-1")
  end

  # BR-20261203-3nxp §4: A proposal is accepted or abandoned once
  test "revising an accepted proposal is refused", %{writer: w} do
    {:ok, _} = agree(w, "TRF-1")
    assert @rule in broken_rules(revise(w, "TRF-1", %{"title" => "Other"}))
  end
end
