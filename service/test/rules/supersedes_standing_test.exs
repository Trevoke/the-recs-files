defmodule RecsService.Rules.SupersedesStandingTest do
  use RecsService.RelateCase, async: false

  # BR-209 §4: A successor replaces only a standing record
  test "refuses superseding a record that is not Accepted", %{writer: w} do
    old = draft("ADR", "?old")
    {:ok, %{ids: %{"?old" => "ADR-1"}}} = propose(w, [old | use_case_leading_to([old])])
    new = draft("ADR", "?new", %{"supersedes" => ["ADR-1"]})

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "?new", "superseded" => "ADR-1", "status" => "Proposed"}]
              }
            ]} =
             propose(w, [new | use_case_leading_to([new])])
  end

  # BR-227: A record has edges only to its category and those it points to
  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a dissolved architectural decision may be superseded by records of other categories", %{writer: w} do
    old = draft("ADR", "?old")
    %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])

    assert {:ok, _} =
             propose(w, [
               draft("BR", "?br", %{"supersedes" => ["ADR-1"]}),
               draft("UC", "?uc", %{"supersedes" => ["ADR-1"]})
             ], moves: [leading_move("UC-1", "ADR-1", "?br")])
  end

  # BR-209 §3: A successor replaces only a standing record
  test "refuses accepting a successor whose predecessor another successor has superseded", %{
    writer: w,
    conn: conn
  } do
    old = draft("ADR", "?old")
    %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])
    first = draft("ADR", "?first", %{"supersedes" => ["ADR-1"]})
    {:ok, %{proposal: "TRF-2", ids: %{"?first" => "ADR-2"}}} = propose(w, [first | use_case_leading_to([first])])
    %{"?second" => "ADR-3"} = standing!(w, draft("ADR", "?second", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?second")])
    before = rows!(conn, "MATCH (n) RETURN count(n) AS n")

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "ADR-2", "superseded" => "ADR-1", "status" => "Superseded"}]
              }
            ]} = agree(w, "TRF-2")

    # UC-246 §i1: Agree to a proposal
    assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
  end

  # BR-209 §5: A successor replaces only a standing record
  test "refuses accepting a successor whose predecessor has been retired", %{
    writer: w,
    conn: conn
  } do
    old = draft("ADR", "?old")
    %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])
    {:ok, %{proposal: "TRF-2"}} = propose(w, draft("ADR", "?first", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?first")])
    :ok = retire!(w, "ADR-1", "no longer wanted")
    before = rows!(conn, "MATCH (n) RETURN count(n) AS n")

    assert {:refused,
            [
              %{
                rule: "supersedes_standing",
                rows: [%{"record" => "ADR-2", "status" => "Retired"}]
              }
            ]} = agree(w, "TRF-2")

    # UC-246 §i1: Agree to a proposal
    assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
  end

  # BR-209 §5: A successor replaces only a standing record
  test "Mara's retirement agreed first: Ola's successor is refused at agreement, naming the retirement and its reason", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    {:ok, %{proposal: ola}} = propose(w, draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?ola")])
    :ok = retire!(w, "ADR-1", "Every service is reached over MCP.")

    assert {:refused, refusals} = agree(w, ola)
    assert %{rows: [%{"superseded" => "ADR-1", "status" => "Retired", "reason" => "Every service is reached over MCP."}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end

  # BR-209: A successor replaces only a standing record
  test "a successor itself superseded since still counts as the successor", %{writer: w} do
    _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
    _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
    _ = standing!(w, draft("ADR", "?next", %{"supersedes" => ["ADR-2"]}), moves: [leading_move("UC-1", "ADR-2", "?next")])

    assert {:refused, refusals} = propose(w, [draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}) | use_case_leading_to([draft("ADR", "?ola")])])
    assert %{rows: [%{"superseded" => "ADR-1", "status" => "Superseded", "successors" => ["ADR-2"]}]} =
             Enum.find(refusals, &(&1.rule == "supersedes_standing"))
  end

  test "the rows come in the order of their records' identifiers, then of the superseded records'", %{conn: c} do
    for {id, n} <- Enum.with_index(~w(UL-20 BR-14 UL-8 UC-13), 1), do: seed_record(c, id, id |> String.split("-") |> hd(), n)

    rows = rule_rows(c, "supersedes_standing", %{"supersedes" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"new" => r, "old" => t}), "stamp" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["superseded"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the superseded record, UL-8, UL-20, UC-13 and BR-14"
  end

  test "a row lists the successors in the order of their identifiers", %{conn: c} do
    seed_record(c, "ADR-9", "ADR", 1)
    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

    rows = rule_rows(c, "supersedes_standing", %{"supersedes" => [%{"new" => "ADR-10", "old" => "ADR-9"}], "stamp" => stamp(9)})

    # DD-63: Identifier
    assert Enum.map(rows, & &1["successors"]) == [~w(UL-9 UL-10 UC-11 BR-12)],
           "the row lists the successors UL-9, UL-10, UC-11 and BR-12 in the order of their identifiers"
  end
end
