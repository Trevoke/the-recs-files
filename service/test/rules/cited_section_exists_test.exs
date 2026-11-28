defmodule RecsService.Rules.CitedSectionExistsTest do
  use RecsService.RelateCase, async: false

  setup %{writer: w} do
    :ok =
      standing!(
        w,
        record("BR-20261128-aaaa", %{
          "parts" => [%{"kind" => "Example", "key" => "1", "text" => "The one where"}]
        })
      )
  end

  test "takes a citation of a section the cited record has", %{writer: w} do
    assert {:ok, _} =
             propose(
               w,
               record("UC-20261128-aaaa", %{
                 "cites" => [%{"to" => "BR-20261128-aaaa", "sections" => ["1"]}]
               })
             )
  end

  test "refuses a citation of a section the cited record lacks", %{writer: w} do
    assert {:refused,
            [
              %{
                rule: "cited_section_exists",
                rows: [
                  %{
                    "record" => "UC-20261128-aaaa",
                    "referenced" => "BR-20261128-aaaa",
                    "section" => "2"
                  }
                ]
              }
            ]} =
             propose(
               w,
               record("UC-20261128-aaaa", %{
                 "cites" => [%{"to" => "BR-20261128-aaaa", "sections" => ["1", "2"]}]
               })
             )
  end

  test "refuses a citation from a part the citing record lacks", %{writer: w} do
    assert ["citing_part_exists"] ==
             broken_rules(
               propose(
                 w,
                 record("UC-20261128-aaaa", %{
                   "cites" => [%{"to" => "BR-20261128-aaaa", "from" => "4"}]
                 })
               )
             )
  end
end
