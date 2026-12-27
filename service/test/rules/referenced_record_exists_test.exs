defmodule RecsService.Rules.ReferencedRecordExistsTest do
  use RecsService.RelateCase, async: false

  # BR-223 §3: No citation joins a missing record or section
  test "refuses a citation of a record not in the store", %{writer: w} do
    assert {:refused,
            [
              %{
                rule: "referenced_record_exists",
                title: "No citation joins a missing record or section",
                rows: [%{"record" => "?uc", "section" => nil, "referenced" => "BR-404", "rel" => "CITES"}]
              }
            ]} =
             propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-404"}]}))
  end

  # BR-223 §3: No citation joins a missing record or section
  # UI-156 §5: The reply recs-db gives when the service refuses a record change
  # IO-197 §refused: The service's answer to a record change
  test "a refused edge to a missing record names the section that holds it", %{writer: w} do
    uc =
      draft("UC", "?uc", %{
        "sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}, %{"kind" => "Step", "key" => "2", "text" => "y"}],
        "cites" => [%{"to" => "BR-404"}, %{"to" => "BR-404", "from" => "2"}, %{"to" => "UC-404", "rel" => "CALLS", "from" => "1"}]
      })

    assert {:refused, [%{rule: "referenced_record_exists", rows: rows}]} = propose(w, uc)

    assert Enum.sort_by(rows, &{&1["referenced"], to_string(&1["section"])}) == [
             %{"record" => "?uc", "section" => nil, "referenced" => "BR-404", "rel" => "CITES"},
             %{"record" => "?uc", "section" => "2", "referenced" => "BR-404", "rel" => "CITES"},
             %{"record" => "?uc", "section" => "1", "referenced" => "UC-404", "rel" => "CALLS"}
           ],
           "each edge to a missing record is given with the section that holds it, and with none where the whole record does"
  end

  # BR-209: A successor replaces only a standing record
  test "refuses superseding a record not in the store", %{writer: w} do
    br = draft("BR", "?br", %{"supersedes" => ["F-404"]})

    assert "referenced_record_exists" in broken_rules(propose(w, [br | use_case_leading_to([br])]))
  end

  # BR-210: A proposal retires only a standing record
  test "refuses retiring a record not in the store", %{writer: w} do
    assert ["referenced_record_exists"] ==
             broken_rules(propose(w, [], retires: [%{"id" => "UL-404", "reason" => "Gone."}]))
  end

  # IO-197 §refused: The service's answer to a record change
  # BR-223 §3: No citation joins a missing record or section
  # BR-210: A proposal retires only a standing record
  test "a proposal that cites and retires records not in the store is refused once for each business rule", %{writer: w} do
    uc = draft("UC", "?uc", %{"cites" => [%{"to" => "BR-404"}]})

    assert propose(w, uc, retires: [%{"id" => "UL-404", "reason" => "Gone."}]) ==
             {:refused,
              [
                %{rule: "referenced_record_exists", title: "No citation joins a missing record or section", rows: [%{"record" => "?uc", "section" => nil, "referenced" => "BR-404", "rel" => "CITES"}]},
                %{rule: "referenced_record_exists", title: "A proposal retires only a standing record", rows: [%{"record" => nil, "section" => nil, "referenced" => "UL-404", "rel" => "RETIRES"}]}
              ]},
           "the write rule is given twice, each time with the title of one business rule and what breaks that one"
  end

  # BR-220: A proposal's records rest only on standing ones and one another
  test "takes a citation of a record proposed in the same change", %{writer: w} do
    assert {:ok, _} =
             propose(w, [
               draft("BR", "?br"),
               draft("UC", "?uc", %{"cites" => [%{"to" => "?br"}]})
             ])
  end

  test "the rows come in the order of their records' identifiers, then of the referenced records'", %{conn: c} do
    rows = rule_rows(c, "referenced_record_exists", %{"references" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"record" => r, "referenced" => t})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["referenced"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the referenced record, UL-8, UL-20, UC-13 and BR-14"
  end

  test "refuses a citation of a record not in the store whose number is past 64 bits", %{writer: w} do
    # BR-223 §3: No citation joins a missing record or section
    assert propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "UL-9223372036854775808"}]})) ==
             {:refused, [%{rule: "referenced_record_exists", title: "No citation joins a missing record or section", rows: [%{"record" => "?uc", "section" => nil, "referenced" => "UL-9223372036854775808", "rel" => "CITES"}]}]},
           "the proposal is refused, naming ?uc and UL-9223372036854775808"
  end

  test "refuses superseding a record not in the store whose number is past 64 bits", %{writer: w} do
    # IO-197: The service's answer to a record change
    assert propose(w, draft("UC", "?uc", %{"supersedes" => ["UL-9223372036854775808"]})) ==
             {:refused, [%{rule: "referenced_record_exists", title: "A successor replaces only a standing record", rows: [%{"record" => "?uc", "section" => nil, "referenced" => "UL-9223372036854775808", "rel" => "SUPERSEDES"}]}]},
           "the proposal is refused, naming ?uc and UL-9223372036854775808"
  end

  test "refuses retiring a record not in the store whose number is past 64 bits", %{writer: w} do
    # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
    # IO-197: The service's answer to a record change
    assert propose(w, [], retires: [%{"id" => "UL-9223372036854775808", "reason" => "Gone."}]) ==
             {:refused, [%{rule: "referenced_record_exists", title: "A proposal retires only a standing record", rows: [%{"record" => nil, "section" => nil, "referenced" => "UL-9223372036854775808", "rel" => "RETIRES"}]}]},
           "the proposal is refused, naming UL-9223372036854775808 and no number of its own"
  end

  test "refuses a revision removing a record not in the store whose number is past 64 bits", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UC", "?uc"))

    # BR-264 §4: A record change names only what the records store holds
    # IO-197: The service's answer to a record change
    assert revise(w, "TRF-1", %{"remove" => ["UL-9223372036854775808"]}) ==
             {:refused, [%{rule: "referenced_record_exists", title: "A record change names only what the records store holds", rows: [%{"record" => "TRF-1", "section" => nil, "referenced" => "UL-9223372036854775808", "rel" => nil}]}]},
           "the revision is refused, naming TRF-1 and UL-9223372036854775808"
  end
end
