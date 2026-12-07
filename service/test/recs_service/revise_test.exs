defmodule RecsService.ReviseTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  defp section(key, text), do: %{"kind" => "Requirement", "key" => key, "text" => text}

  defp replacement(id, extra \\ %{}) do
    kind = id |> String.split("-") |> hd()
    Map.merge(%{"id" => id, "kind" => kind, "title" => "Title of #{id}", "text" => "Text of #{id}"}, extra)
  end

  test "a revision replaces title, text, fields, sections, citations and supersedes wholesale", %{
    writer: w,
    conn: c
  } do
    %{"?f" => "F-1", "?old" => "F-2"} =
      standing!(w, [draft("F", "?f", %{"sections" => [section("s1", "One")]}), draft("F", "?old")])

    first =
      draft("UW", "?uw", %{
        "fields" => %{"goal" => "old goal"},
        "sections" => [%{"kind" => "Step", "key" => "step1", "text" => "old step"}],
        "cites" => [%{"to" => "F-1", "sections" => ["s1"]}],
        "supersedes" => []
      })

    {:ok, %{version: s1, proposal: "TRF-2"}} = propose(w, first)

    second =
      replacement("UW-1", %{
        "title" => "New title",
        "text" => "New text",
        "fields" => %{"summary" => "new"},
        "sections" => [%{"kind" => "Step", "key" => "step9", "text" => "new step"}],
        "cites" => [],
        "supersedes" => []
      })

    assert {:ok, %{version: s2}} = revise(w, "TRF-2", %{"records" => [second]})
    assert s2 > s1

    assert {:ok, shown} = Reads.show(c, "UW-1", [])
    assert shown.record["title"] == "New title"
    assert shown.record["text"] == "New text"
    assert shown.record["summary"] == "new"
    refute Map.has_key?(shown.record, "goal")
    assert shown.record["recorded_at"] == s2
    assert [%{"key" => "step9"}] = shown.sections
    assert shown.cites == []
    assert shown.status == "Proposed"
    assert [%{"status" => "Proposed"}] = shown.history
  end

  test "a revision can cite and supersede anew", %{writer: w, conn: c} do
    %{"?f" => "F-1", "?old" => "F-2"} =
      standing!(w, [draft("F", "?f", %{"sections" => [section("s1", "One")]}), draft("F", "?old")])

    {:ok, %{proposal: "TRF-2"}} = propose(w, draft("F", "?f2"))

    {:ok, _} =
      revise(w, "TRF-2", %{
        "records" => [replacement("F-3", %{"cites" => [%{"to" => "F-1", "sections" => ["s1"]}], "supersedes" => ["F-2"]})]
      })

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id: 'F-3'})-[e:CITES]->(:Record {id: 'F-1'}) RETURN count(e) AS n")

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id: 'F-3'})-[e:SUPERSEDES]->(:Record {id: 'F-2'}) RETURN count(e) AS n")

    {:ok, _} = revise(w, "TRF-2", %{"records" => [replacement("F-3")]})

    assert [%{"n" => 0}] =
             rows!(c, "MATCH (:Record {id: 'F-3'})-[e]->(:Record) RETURN count(e) AS n")
  end

  test "a revision is held to the rules a proposal is", %{writer: w} do
    %{"?old" => "F-1"} = standing!(w, draft("F", "?old"))
    {:ok, %{proposal: "TRF-2"}} = propose(w, draft("F", "?f"))

    assert ["cited_section_exists"] ==
             broken_rules(
               revise(w, "TRF-2", %{"records" => [replacement("F-2", %{"cites" => [%{"to" => "F-1", "sections" => ["s1"]}]})]})
             )

    assert ["referenced_record_exists"] ==
             broken_rules(revise(w, "TRF-2", %{"records" => [replacement("F-2", %{"cites" => [%{"to" => "F-404"}]})]}))

    assert ["identifier_form"] ==
             broken_rules(revise(w, "TRF-2", %{"records" => [replacement("F-2", %{"kind" => "UW"})]}))
  end

  test "a refused revision leaves the proposal as it was", %{writer: w, conn: c} do
    {:ok, _} = propose(w, draft("F", "?f"))

    {:refused, _} =
      revise(w, "TRF-1", %{
        "records" => [replacement("F-1", %{"title" => "Lost", "cites" => [%{"to" => "F-404"}]})]
      })

    assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, "F-1", [])
  end

  test "a revision adds no status change", %{writer: w, conn: c} do
    {:ok, _} = propose(w, draft("F", "?f"))
    {:ok, _} = revise(w, "TRF-1", %{"records" => [replacement("F-1", %{"title" => "Again"})]})

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id: 'F-1'})-[:STATUS_CHANGE]->(s) RETURN count(s) AS n")
  end

  test "a revised proposal can be accepted", %{writer: w} do
    {:ok, _} = propose(w, draft("F", "?f"))
    {:ok, _} = revise(w, "TRF-1", %{"records" => [replacement("F-1", %{"title" => "Again"})]})
    assert {:ok, _} = agree(w, "TRF-1")
  end

  test "a dry-run revision writes nothing", %{writer: w, conn: c} do
    {:ok, _} = propose(w, draft("F", "?f"))

    assert {:ok, %{dry_run: true}} =
             revise(w, "TRF-1", %{"records" => [replacement("F-1", %{"title" => "Dry"})]}, dry_run: true)

    assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, "F-1", [])
  end
end
