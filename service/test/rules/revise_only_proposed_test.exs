defmodule RecsService.Rules.ReviseOnlyProposedTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  defp revised(id, extra \\ %{}) do
    Map.merge(
      %{"id" => id, "kind" => hd(String.split(id, "-")), "title" => "Title of #{id}", "text" => "Text of #{id}", "cites" => [%{"to" => "BC-99", "rel" => "BELONGS_TO"}]},
      extra
    )
  end

  # BR-214 §2: A record a revision removes from its proposal is abandoned
  test "a proposed record may be revised", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
    assert {:ok, _} = revise(w, "TRF-1", %{"records" => [revised("UL-1", %{"title" => "New title"})]})
  end

  # BR-202 §4: A proposal is accepted or abandoned once
  # ADR-176 §Decision: Every change to what an accepted record says supersedes it
  test "refuses revising an accepted record", %{writer: w} do
    %{"?term" => "UL-1"} = standing!(w, [term("?term") | use_case_leading_to([term("?term")])])

    assert {:refused,
            [
              %{rule: "a_proposal_is_accepted_or_abandoned_once", rows: [%{"proposal" => "TRF-1", "status" => "Accepted"}]},
              %{rule: "revise_only_proposed", title: "Every change to what an accepted record says supersedes it", rows: [%{"record" => "UL-1", "status" => "Accepted"}]}
            ]} =
             revise(w, "TRF-1", %{"records" => [revised("UL-1")]})
  end

  test "refuses revising an abandoned or retired record", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?abandoned") | use_case_leading_to([term("?abandoned")])])
    {:ok, _} = abandon(w, "TRF-1")
    # BR-202: A proposal is accepted or abandoned once
    # BR-213 §3: An abandoned record keeps its text and its identifier
    assert {:refused, [%{title: "A proposal is accepted or abandoned once"}, %{rule: "revise_only_proposed", title: "An abandoned record keeps its text and its identifier"}]} =
             revise(w, "TRF-1", %{"records" => [revised("UL-1")]})

    %{"?retired" => "UL-2"} = standing!(w, [term("?retired") | use_case_leading_to([term("?retired"), "BC-99"])])
    :ok = retire!(w, "UL-2", "Gone.")

    # BR-202 §4: A proposal is accepted or abandoned once
    # ADR-176 §Consequences: Every change to what an accepted record says supersedes it
    assert ["a_proposal_is_accepted_or_abandoned_once", "revise_only_proposed"] == broken_rules(revise(w, "TRF-2", %{"records" => [revised("UL-2")]}))
  end

  # BR-264 §3: A record change names only what the records store holds
  # IO-197: The service's answer to a record change
  test "refuses revising a record that does not exist", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])

    assert {:refused,
            [
              %{rule: "referenced_record_exists", rows: [%{"record" => "TRF-1", "referenced" => "UL-404"}]},
              %{rule: "revise_only_proposed", title: "A record change names only what the records store holds", rows: [%{"record" => "UL-404", "status" => nil}]}
            ]} = revise(w, "TRF-1", %{"records" => [revised("UL-404")]})
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)

    rows = rule_rows(c, "revise_only_proposed", %{"revised" => ~w(UL-10 BR-12 UL-9 UC-11)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end

  test "refuses revising a record that does not exist whose number is past 64 bits", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])

    # BR-264 §3: A record change names only what the records store holds
    # IO-197: The service's answer to a record change
    assert revise(w, "TRF-1", %{"records" => [revised("UL-9223372036854775808")]}) ==
             {:refused,
              [
                %{rule: "referenced_record_exists", title: "A record change names only what the records store holds", rows: [%{"record" => "TRF-1", "section" => nil, "referenced" => "UL-9223372036854775808", "rel" => nil}]},
                %{rule: "revise_only_proposed", title: "A record change names only what the records store holds", rows: [%{"record" => "UL-9223372036854775808", "status" => nil}]}
              ]},
           "the revision is refused by both rules, naming UL-9223372036854775808"
  end
end
