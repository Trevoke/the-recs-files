defmodule RecsService.Rules.CitedSectionExistsTest do
  use RecsService.RelateCase, async: false

  setup %{writer: w} do
    %{"?br" => "BR-1"} =
      standing!(
        w,
        [
          draft("BR", "?br", %{
            "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where"}]
          })
          | use_case_leading_to([draft("BR", "?br")])
        ]
      )

    :ok
  end

  # BR-223 §1: No citation joins a missing record or section
  test "takes a citation of a section the cited record has", %{writer: w} do
    assert {:ok, _} =
             propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))
  end

  # BR-223 §2: No citation joins a missing record or section
  test "refuses a citation of a section the cited record lacks", %{writer: w} do
    assert {:refused,
            [
              %{
                rule: "cited_section_exists",
                title: "No citation joins a missing record or section",
                rows: [%{"record" => "?uc", "section" => nil, "referenced" => "BR-1", "referenced_section" => "2"}]
              }
            ]} =
             propose(
               w,
               draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1", "2"]}]})
             )
  end

  # BR-223 §2: No citation joins a missing record or section
  # UI-156 §5: The reply recs-db gives when the service refuses a record change
  # IO-197 §refused: The service's answer to a record change
  test "a refused citation of a missing section names the section that cites it", %{writer: w} do
    uc = draft("UC", "?uc", %{"sections" => [%{"kind" => "Step", "key" => "2", "text" => "x"}], "cites" => [%{"to" => "BR-1", "sections" => ["2"], "from" => "2"}]})

    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "?uc", "section" => "2", "referenced" => "BR-1", "referenced_section" => "2"}]}]} =
             propose(w, uc)
  end

  # BR-223 §4: No citation joins a missing record or section
  test "refuses a citation from a section the citing record lacks", %{writer: w} do
    assert ["citing_section_exists"] ==
             broken_rules(
               propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "from" => "4"}]}))
             )
  end

  # BR-223: No citation joins a missing record or section
  # IO-197: The service's answer to a record change
  test "a revision refused for a record it adds names that record by its handle", %{writer: w} do
    {:ok, %{proposal: trf}} = propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))

    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "?more", "referenced" => "BR-1", "referenced_section" => "2"}]}]} =
             revise(w, trf, %{"records" => [draft("UC", "?more", %{"cites" => [%{"to" => "BR-1", "sections" => ["2"]}]})]})
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_standing(c, id)

    rows = rule_rows(c, "cited_section_exists", %{"cites" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"from" => r, "to" => t, "sections" => ["9"]})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["referenced"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end
end
