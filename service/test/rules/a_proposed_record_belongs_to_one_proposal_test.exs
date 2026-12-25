defmodule RecsService.Rules.AProposedRecordBelongsToOneProposalTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  @rule "a_proposed_record_belongs_to_one_proposal"

  # BR-205 §1: A proposed record belongs to one proposal
  test "Ola's own record is proposed by her proposal", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
    assert [%{"p" => "TRF-1"}] = rows!(c, "MATCH (p:Proposal)-[:PROPOSES]->(:Record {id: 'UL-1'}) RETURN p.id AS p")
  end

  # BR-205 §2: A proposed record belongs to one proposal
  test "revising Mara's proposed record from Ola's proposal is refused, naming Mara's proposal", %{writer: w} do
    {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])], title: "Mara's")
    {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])], title: "Ola's")

    assert {:refused, refusals} =
             revise(w, "TRF-2", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "Mine."}]})

    assert %{rows: [%{"record" => "UL-1", "proposal" => "TRF-1", "title" => "Mara's"}]} = Enum.find(refusals, &(&1.rule == @rule))
  end

  # BR-205: A proposed record belongs to one proposal
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "removing a record of another proposal is refused", %{writer: w} do
    {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
    {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
    assert @rule in broken_rules(revise(w, "TRF-2", %{"remove" => ["UL-1"]}))
  end

  # BR-205: A proposed record belongs to one proposal
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "removing a record an abandoned proposal proposes, and this one does not retire, is refused", %{writer: w} do
    {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
    {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
    {:ok, _} = abandon(w, "TRF-1")
    assert {:refused, refusals} = revise(w, "TRF-2", %{"remove" => ["UL-1"]})
    assert %{rows: [%{"record" => "UL-1"}]} = Enum.find(refusals, &(&1.rule == @rule))
  end

  test "the rows come in the order of their records' identifiers", %{conn: c} do
    for {id, n} <- Enum.with_index(~w(UL-10 BR-12 UL-9 UC-11), 1), do: seed_record(c, id, id |> String.split("-") |> hd(), n)

    rows = rule_rows(c, @rule, %{"proposal" => "TRF-9", "revised" => ~w(UL-10 BR-12 UL-9 UC-11), "removed" => []})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["record"]) == ~w(UL-9 UL-10 UC-11 BR-12),
           "the rows name UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
