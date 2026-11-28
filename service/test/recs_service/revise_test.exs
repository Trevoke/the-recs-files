defmodule RecsService.ReviseTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @uw "UW-20261015-jvrn"
  @f "F-20261015-3avc"
  @f2 "F-20261015-3avd"
  @old "F-20261015-3ave"

  defp part(key, text), do: %{"kind" => "Requirement", "key" => key, "text" => text}

  test "a revision replaces title, text, fields, parts, citations and supersedes wholesale", %{
    writer: w,
    conn: c
  } do
    :ok = standing!(w, [record(@f, %{"parts" => [part("s1", "One")]}), record(@old)])

    first =
      record(@uw, %{
        "fields" => %{"goal" => "old goal"},
        "parts" => [%{"kind" => "Step", "key" => "step1", "text" => "old step"}],
        "cites" => [%{"to" => @f, "sections" => ["s1"]}],
        "supersedes" => []
      })

    {:ok, %{stamp: s1}} = propose(w, first)

    second =
      record(@uw, %{
        "title" => "New title",
        "text" => "New text",
        "fields" => %{"summary" => "new"},
        "parts" => [%{"kind" => "Step", "key" => "step9", "text" => "new step"}],
        "cites" => [],
        "supersedes" => []
      })

    assert {:ok, %{stamp: s2}} = revise(w, second)
    assert s2 > s1

    assert {:ok, shown} = Reads.show(c, @uw, [])
    assert shown.record["title"] == "New title"
    assert shown.record["text"] == "New text"
    assert shown.record["summary"] == "new"
    refute Map.has_key?(shown.record, "goal")
    assert shown.record["recorded_at"] == s2
    assert [%{"key" => "step9"}] = shown.parts
    assert shown.cites == []
    assert shown.status == "Proposed"
    assert [%{"status" => "Proposed"}] = shown.history
  end

  test "a revision can cite and supersede anew", %{writer: w, conn: c} do
    :ok = standing!(w, [record(@f, %{"parts" => [part("s1", "One")]}), record(@old)])
    {:ok, _} = propose(w, record(@f2))

    {:ok, _} =
      revise(
        w,
        record(@f2, %{"cites" => [%{"to" => @f, "sections" => ["s1"]}], "supersedes" => [@old]})
      )

    assert [%{"n" => 1}] =
             rows!(
               c,
               "MATCH (:Record {id:'#{@f2}'})-[e:CITES]->(:Record {id:'#{@f}'}) RETURN count(e) AS n"
             )

    assert [%{"n" => 1}] =
             rows!(
               c,
               "MATCH (:Record {id:'#{@f2}'})-[e:SUPERSEDES]->(:Record {id:'#{@old}'}) RETURN count(e) AS n"
             )

    {:ok, _} = revise(w, record(@f2))

    assert [%{"n" => 0}] =
             rows!(c, "MATCH (:Record {id:'#{@f2}'})-[e]->(:Record) RETURN count(e) AS n")
  end

  test "a revision is held to the rules a proposal is", %{writer: w} do
    :ok = standing!(w, record(@old))
    {:ok, _} = propose(w, record(@f))

    assert ["cited_section_exists"] ==
             broken_rules(
               revise(w, record(@f, %{"cites" => [%{"to" => @old, "sections" => ["s1"]}]}))
             )

    assert ["referenced_record_exists"] ==
             broken_rules(revise(w, record(@f, %{"cites" => [%{"to" => "F-20261015-zzzz"}]})))

    assert ["identifier_form"] == broken_rules(revise(w, record(@f, %{"kind" => "UW"})))
  end

  test "a refused revision leaves the proposal as it was", %{writer: w, conn: c} do
    {:ok, _} = propose(w, record(@f))

    {:refused, _} =
      revise(w, record(@f, %{"title" => "Lost", "cites" => [%{"to" => "F-20261015-zzzz"}]}))

    assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, @f, [])
  end

  test "a revision adds no status change", %{writer: w, conn: c} do
    {:ok, _} = propose(w, record(@f))
    {:ok, _} = revise(w, record(@f, %{"title" => "Again"}))

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id:'#{@f}'})-[:STATUS_CHANGE]->(s) RETURN count(s) AS n")
  end

  test "a revised proposal can be accepted", %{writer: w} do
    {:ok, _} = propose(w, record(@f))
    {:ok, _} = revise(w, record(@f, %{"title" => "Again"}))
    assert {:ok, _} = accept(w, @f)
  end

  test "a dry-run revision writes nothing", %{writer: w, conn: c} do
    {:ok, _} = propose(w, record(@f))
    assert {:ok, %{dry_run: true}} = revise(w, record(@f, %{"title" => "Dry"}), dry_run: true)
    assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, @f, [])
  end
end
