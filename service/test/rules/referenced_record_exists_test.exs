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
end
