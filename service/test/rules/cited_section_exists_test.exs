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

  test "takes a citation of a section the cited record has", %{writer: w} do
    assert {:ok, _} =
             propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))
  end

  test "refuses a citation of a section the cited record lacks", %{writer: w} do
    assert {:refused,
            [
              %{
                rule: "cited_section_exists",
                rows: [%{"record" => "?uc", "referenced" => "BR-1", "section" => "2"}]
              }
            ]} =
             propose(
               w,
               draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1", "2"]}]})
             )
  end

  test "refuses a citation from a section the citing record lacks", %{writer: w} do
    assert ["citing_section_exists"] ==
             broken_rules(
               propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "from" => "4"}]}))
             )
  end

  test "a revision refused for a record it adds names that record by its handle", %{writer: w} do
    {:ok, %{proposal: trf}} = propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))

    assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "?more", "referenced" => "BR-1", "section" => "2"}]}]} =
             revise(w, trf, %{"records" => [draft("UC", "?more", %{"cites" => [%{"to" => "BR-1", "sections" => ["2"]}]})]})
  end
end
