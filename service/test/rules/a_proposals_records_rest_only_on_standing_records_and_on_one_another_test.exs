defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAnotherTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  @rule "a_proposals_records_rest_only_on_standing_records_and_on_one_another"

  defp rule_rows_of(result), do: Enum.find(elem(result, 1), &(&1.rule == @rule)).rows

  defp uc_citing(id, rel \\ "CITES", key \\ "3") do
    step = if rel == "CITES", do: "x", else: "The [[#{id}][record]] is named."
    draft("UC", "?uc", %{"text" => "#{key}. #{step}\n", "sections" => [%{"kind" => "Step", "key" => key, "text" => step}],
                         "cites" => [%{"to" => id, "from" => key, "rel" => rel}]})
  end

  # BR-305 §1: A proposal's records rest only on standing ones and one another
  test "the one where the cited record stands", %{writer: w} do
    standing = draft("BR", "?standing")
    _ = standing!(w, [standing | use_case_leading_to([standing])])
    assert {:ok, _} = propose(w, uc_citing("BR-1"))
  end

  # BR-305 §2: A proposal's records rest only on standing ones and one another
  test "the one where the cited record is in another proposal", %{writer: w} do
    quote = draft("BR", "?quote")
    {:ok, _} = propose(w, [quote | use_case_leading_to([quote])], title: "Ola's")
    assert [%{"record" => "?uc", "section" => "3", "cited" => "BR-1", "status" => "Proposed", "proposal" => "TRF-1"}] =
             rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  # BR-305 §7: A proposal's records rest only on standing ones and one another
  test "the one where the called use case is in another proposal", %{writer: w} do
    {:ok, _} = propose(w, draft("UC", "?pay"), title: "Ola's")
    assert [%{"record" => "?uc", "section" => "3", "rel" => "CALLS", "cited" => "UC-1", "status" => "Proposed", "proposal" => "TRF-1"}] =
             rule_rows_of(propose(w, uc_citing("UC-1", "CALLS")))
  end

  # BR-305 §3: A proposal's records rest only on standing ones and one another
  test "the one where the cited record was superseded before Mara proposed", %{writer: w} do
    standing = draft("BR", "?standing")
    _ = standing!(w, [standing | use_case_leading_to([standing])])
    _ = standing!(w, draft("BR", "?accepted", %{"supersedes" => ["BR-1"]}), moves: [leading_move("UC-1", "BR-1", "?accepted")])
    assert [%{"cited" => "BR-1", "status" => "Superseded", "successors" => ["BR-2"]}] = rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  # BR-305 §4: A proposal's records rest only on standing ones and one another
  test "the one where Ola's successor is agreed to before Mara's use case", %{writer: w} do
    standing = draft("BR", "?standing")
    _ = standing!(w, [standing | use_case_leading_to([standing])])
    {:ok, %{proposal: mara}} = propose(w, uc_citing("BR-1"))
    _ = standing!(w, draft("BR", "?accepted", %{"supersedes" => ["BR-1"]}), moves: [leading_move("UC-1", "BR-1", "?accepted")])
    assert [%{"record" => "UC-2", "section" => "3", "cited" => "BR-1", "successors" => ["BR-2"]}] = rule_rows_of(agree(w, mara))
  end

  # BR-305 §5: A proposal's records rest only on standing ones and one another
  test "the one where a UL term Mara's use case uses is superseded first", %{writer: w} do
    proposal = term("?proposal")
    _ = standing!(w, [proposal | use_case_leading_to([proposal])])
    {:ok, %{proposal: mara}} = propose(w, uc_citing("UL-1", "USES", "2"))
    _ = standing!(w, term("?successor", %{"supersedes" => ["UL-1"]}), moves: [leading_move("UC-1", "UL-1", "?successor")])
    assert [%{"section" => "2", "rel" => "USES", "cited" => "UL-1", "successors" => ["UL-2"]}] = rule_rows_of(agree(w, mara))
  end

  # BR-305 §6: A proposal's records rest only on standing ones and one another
  test "the one where the cited record is retired first", %{writer: w} do
    standing = draft("BR", "?standing")
    _ = standing!(w, [standing | use_case_leading_to([standing])])
    {:ok, %{proposal: mara}} = propose(w, uc_citing("BR-1"))
    :ok = retire!(w, "BR-1", "Every decision rests on the standing records by their definition")
    assert [%{"cited" => "BR-1", "status" => "Retired", "reason" => "Every decision rests on the standing records by their definition"}] =
             rule_rows_of(agree(w, mara))
  end

  # BR-305: A proposal's records rest only on standing ones and one another
  test "the one where the successor is itself superseded since", %{writer: w} do
    first = draft("BR", "?first")
    _ = standing!(w, [first | use_case_leading_to([first])])
    _ = standing!(w, draft("BR", "?second", %{"supersedes" => ["BR-1"]}), moves: [leading_move("UC-1", "BR-1", "?second")])
    _ = standing!(w, draft("BR", "?third", %{"supersedes" => ["BR-2"]}), moves: [leading_move("UC-1", "BR-2", "?third")])
    assert [%{"cited" => "BR-1", "status" => "Superseded", "successors" => ["BR-2"]}] = rule_rows_of(propose(w, uc_citing("BR-1")))
  end

  # BR-305: A proposal's records rest only on standing ones and one another
  test "the one where a record cites another record of its own proposal", %{writer: w} do
    assert {:ok, _} = propose(w, [draft("BR", "?rule"), draft("UC", "?uc", %{"sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}], "cites" => [%{"to" => "?rule", "from" => "3", "rel" => "CITES"}]})])
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    seed_proposal(c, "TRF-9", ~w(UL-10 BR-12 UL-9 UC-11))
    for {id, n} <- Enum.with_index(~w(UL-20 BR-14 UL-8 UC-13), 1), do: seed_record(c, id, id |> String.split("-") |> hd(), n)
    for r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_edge(c, r, nil, "CITES", t)

    rows = rule_rows(c, @rule, %{"op" => "propose", "proposal" => "TRF-9", "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end

  test "a row lists the successors in the order of their identifiers", %{conn: c} do
    seed_proposal(c, "TRF-9", ["UC-20"])
    seed_record(c, "ADR-9", "ADR", 1)
    seed_edge(c, "UC-20", nil, "CITES", "ADR-9")
    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

    rows = rule_rows(c, @rule, %{"op" => "propose", "proposal" => "TRF-9", "version" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["successors"]) == [~w(UL-9 UL-10 UC-11 BR-12)],
           "the row lists the successors UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
