defmodule RecsService.Rules.ReferencedRecordExistsTest do
  use RecsService.RelateCase, async: false

  test "refuses a citation of a record not in the store", %{writer: w} do
    assert {:refused,
            [
              %{
                rule: "referenced_record_exists",
                rows: [%{"record" => "?uc", "referenced" => "BR-404"}]
              }
            ]} =
             propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-404"}]}))
  end

  test "refuses superseding a record not in the store", %{writer: w} do
    br = draft("BR", "?br", %{"supersedes" => ["F-404"]})

    assert "referenced_record_exists" in broken_rules(propose(w, [br | use_case_leading_to([br])]))
  end

  test "refuses retiring a record not in the store", %{writer: w} do
    assert ["referenced_record_exists"] ==
             broken_rules(propose(w, [], retires: [%{"id" => "UL-404", "reason" => "Gone."}]))
  end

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
end
