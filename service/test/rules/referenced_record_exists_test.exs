defmodule RecsService.Rules.ReferencedRecordExistsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer

  test "refuses a citation of a record not in the store", %{writer: w} do
    assert {:refused,
            [
              %{
                rule: "referenced_record_exists",
                rows: [%{"record" => "UC-20261128-aaaa", "referenced" => "BR-20261128-zzzz"}]
              }
            ]} =
             propose(w, record("UC-20261128-aaaa", %{"cites" => [%{"to" => "BR-20261128-zzzz"}]}))
  end

  test "refuses superseding a record not in the store", %{writer: w} do
    assert "referenced_record_exists" in broken_rules(
             propose(w, record("BR-20261128-aaaa", %{"supersedes" => ["F-20261014-zzzz"]}))
           )
  end

  test "refuses a status change of a record not in the store", %{writer: w} do
    assert ["referenced_record_exists"] ==
             broken_rules(
               Writer.apply_change(w, [%{"op" => "accept", "id" => "UL-20261015-zzzz"}])
             )
  end

  test "takes a citation of a record proposed in the same change", %{writer: w} do
    assert {:ok, _} =
             propose(w, [
               record("BR-20261128-aaaa"),
               record("UC-20261128-aaaa", %{"cites" => [%{"to" => "BR-20261128-aaaa"}]})
             ])
  end
end
