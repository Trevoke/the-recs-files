defmodule RecsService.UiSectionsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @reserved "Where another borrower has reserved the book, say as [[?catalogue]] gives."
  @three_times "Where the loan was renewed three times already, say 'It was renewed three times already.'"

  defp catalogue, do: draft("ADR", "?catalogue", %{"title" => "Serve the catalogue over HTTP"})

  defp refusal(overrides \\ %{}) do
    draft(
      "UI",
      "?refusal",
      Map.merge(
        %{
          "title" => "The reply that tells a borrower a renewal is refused",
          "text" => "The library's desk refuses a renewal. Say 'No.'\n\n1. #{@reserved}\n2. #{@three_times}\n\nExample:\n\n    No.\n",
          "sections" => [
            %{"kind" => "Section", "key" => "1", "text" => @reserved},
            %{"kind" => "Section", "key" => "2", "text" => @three_times}
          ],
          "cites" => [%{"to" => "?catalogue", "from" => "1"}]
        },
        overrides
      )
    )
  end

  defp desk(sections) do
    named = Enum.map_join(sections, ", ", &"§#{&1}")
    draft("UI", "?desk", %{"title" => "The reply of the desk", "text" => "It ends as [[?refusal #{named}]] gives.", "cites" => [%{"to" => "?refusal", "sections" => sections}]})
  end

  defp proposed(w, records), do: propose(w, records ++ use_case_leading_to(records), source: "?refusal")

  test "the service keeps a UI record's sections, one of them holding an edge, and gives them with the record", %{writer: w, conn: c} do
    assert {:ok, %{ids: %{"?refusal" => id, "?catalogue" => cited}}} = proposed(w, [refusal(), catalogue()])
    {:ok, shown} = Reads.show(c, id)

    # IO-200: The text of a UI record
    # UI-185: The reply that shows a record
    assert_match [%{"kind" => "Section", "key" => "1"}, %{"kind" => "Section", "key" => "2", "text" => @three_times}] = shown.sections,
           "the record is shown with its two conditions, in its order"

    # IO-229: A record in a file
    assert_match [%{"to" => ^cited, "from" => "1"}] = shown.cites, "§1 holds the edge"
  end

  test "a record cites a UI record's condition by its key, and is refused one the record lacks", %{writer: w} do
    # BR-223 §1: No citation joins a missing record or section
    assert_match {:ok, _} = proposed(w, [refusal(), catalogue(), desk(["2"])]), "a citation of §2 is proposed"

    # BR-223 §2: No citation joins a missing record or section
    assert {:refused, refusals} = proposed(w, [refusal(), catalogue(), desk(["3"])])

    # BR-223 §2: No citation joins a missing record or section
    assert Enum.any?(refusals, &(&1.rule == "cited_section_exists")), "a citation of §3, which the record lacks, is refused"
  end

  test "a citation in a UI record's condition is held to the edge of that condition", %{writer: w} do
    decision = %{"kind" => "Section", "key" => "Decision", "text" => "We will serve it over HTTP."}
    screen = refusal(%{"cites" => [%{"to" => "?catalogue", "sections" => ["Decision"], "from" => "1"}]})

    # BR-279 §2: A proposed record's text cites the sections its edges mean
    # IO-200: The text of a UI record
    assert {:refused, refusals} = proposed(w, [screen, Map.put(catalogue(), "sections", [decision])])

    # BR-279 §2: A proposed record's text cites the sections its edges mean
    assert_match [%{"record" => "?refusal", "section" => "1"}] =
             for(%{rule: "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean", rows: rows} <- refusals, row <- rows, do: Map.take(row, ["record", "section"])),
           "§1, which cites the whole record where its edge means Decision, is the one refused"
  end

  test "an edge a condition holds is rewritten, as it moves, in that condition and in the record's text", %{writer: w, conn: c} do
    assert %{"?refusal" => id, "?catalogue" => old} = standing!(w, [refusal(), catalogue()] ++ use_case_leading_to([refusal(), catalogue()]))
    new = draft("ADR", "?new", %{"title" => "Serve the catalogue over HTTPS", "supersedes" => [old]})
    moves = [
      %{"record" => id, "edge" => %{"to" => old, "rel" => "CITES", "from" => "1"}, "successor" => "?new", "sections" => []},
      leading_move("UC-1", old, "?new", "2")
    ]

    assert %{"?new" => moved} = standing!(w, [new], moves: moves)
    {:ok, shown} = Reads.show(c, id)

    # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
    assert_match [%{"to" => ^moved, "from" => "1"}] = shown.cites, "§1 holds the edge to the successor"

    # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
    assert hd(shown.sections)["text"] == String.replace(@reserved, "?catalogue", moved), "§1 names the successor"

    # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
    assert shown.record["text"] =~ "1. " <> String.replace(@reserved, "?catalogue", moved), "the record's text names it too"
  end
end
