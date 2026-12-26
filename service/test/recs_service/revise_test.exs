defmodule RecsService.ReviseTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  defp section(key, text), do: %{"kind" => "Section", "key" => key, "text" => text}

  defp replacement(id, extra \\ %{}) do
    kind = id |> String.split("-") |> hd()
    Map.merge(%{"id" => id, "kind" => kind, "title" => "Title of #{id}", "text" => "Text of #{id}"}, extra)
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "a revision replaces title, text, fields, sections, citations and supersedes wholesale", %{
    writer: w,
    conn: c
  } do
    records = [draft("ADR", "?adr", %{"sections" => [section("s1", "One")]}), draft("ADR", "?old")]
    %{"?adr" => "ADR-1", "?old" => "ADR-2"} = standing!(w, records ++ use_case_leading_to(records))

    first =
      draft("UC", "?uc", %{
        "fields" => %{"goal" => "old goal"},
        "sections" => [%{"kind" => "Step", "key" => "step1", "text" => "old step"}],
        "cites" => [%{"to" => "ADR-1", "sections" => ["s1"]}],
        "supersedes" => []
      })

    {:ok, %{version: s1, proposal: "TRF-2"}} = propose(w, first)

    second =
      replacement("UC-2", %{
        "title" => "New title",
        "text" => "New text",
        "fields" => %{"summary" => "new", "level" => "User goal"},
        "sections" => [%{"kind" => "Step", "key" => "step9", "text" => "new step"}],
        "cites" => [],
        "supersedes" => []
      })

    assert {:ok, %{version: s2}} = revise(w, "TRF-2", %{"records" => [second]})
    # ADR-204 §Consequences: Write each record change under a version of its own
    assert s2 > s1

    assert {:ok, shown} = Reads.show(c, "UC-2", [])
    assert shown.record["title"] == "New title"
    assert shown.record["text"] == "New text"
    assert shown.record["summary"] == "new"
    refute Map.has_key?(shown.record, "goal")
    # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
    assert shown.record["recorded_at"] == s2
    assert [%{"key" => "step9"}] = shown.sections
    assert shown.cites == []
    # BR-214 §2: A record a revision removes from its proposal is abandoned
    assert shown.status == "Proposed"
    # ADR-196 §Decision: Keep the history of the records as times and status-change nodes
    assert [%{"status" => "Proposed"}] = shown.history
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  test "a revision can cite and supersede anew", %{writer: w, conn: c} do
    records = [draft("ADR", "?adr", %{"sections" => [section("s1", "One")]}), draft("ADR", "?old")]
    %{"?adr" => "ADR-1", "?old" => "ADR-2"} = standing!(w, records ++ use_case_leading_to(records))

    adr2 = draft("ADR", "?adr2")
    {:ok, %{proposal: "TRF-2"}} = propose(w, [adr2 | use_case_leading_to([adr2])])

    {:ok, _} =
      revise(w, "TRF-2", %{
        "records" => [replacement("ADR-3", %{"cites" => [%{"to" => "ADR-1", "sections" => ["s1"]}], "supersedes" => ["ADR-2"]})]
      })

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id: 'ADR-3'})-[e:CITES]->(:Record {id: 'ADR-1'}) RETURN count(e) AS n")

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id: 'ADR-3'})-[e:SUPERSEDES]->(:Record {id: 'ADR-2'}) RETURN count(e) AS n")

    {:ok, _} = revise(w, "TRF-2", %{"records" => [replacement("ADR-3")]})

    assert [%{"n" => 0}] =
             rows!(c, "MATCH (:Record {id: 'ADR-3'})-[e]->(:Record) RETURN count(e) AS n")
  end

  # ADR-169 §Decision, §Consequences: Hold the write rules in the records service
  test "a revision is held to the rules a proposal is", %{writer: w} do
    old = draft("ADR", "?old")
    %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])
    adr = draft("ADR", "?adr")
    {:ok, %{proposal: "TRF-2"}} = propose(w, [adr | use_case_leading_to([adr])])

    # BR-223: No citation joins a missing record or section
    assert ["cited_section_exists"] ==
             broken_rules(
               revise(w, "TRF-2", %{"records" => [replacement("ADR-2", %{"cites" => [%{"to" => "ADR-1", "sections" => ["s1"]}]})]})
             )

    # BR-223: No citation joins a missing record or section
    assert ["referenced_record_exists"] ==
             broken_rules(revise(w, "TRF-2", %{"records" => [replacement("ADR-2", %{"cites" => [%{"to" => "ADR-404"}]})]}))

    # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
    assert ["identifier_form"] ==
             broken_rules(revise(w, "TRF-2", %{"records" => [replacement("ADR-2", %{"kind" => "BR"})]}))
  end

  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
  test "a refused revision leaves the proposal as it was", %{writer: w, conn: c} do
    adr = draft("ADR", "?adr")
    {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])

    {:refused, _} =
      revise(w, "TRF-1", %{
        "records" => [replacement("ADR-1", %{"title" => "Lost", "cites" => [%{"to" => "ADR-404"}]})]
      })

    assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, "ADR-1", [])
  end

  # BR-214 §2: A record a revision removes from its proposal is abandoned
  # ADR-196 §Decision: Keep the history of the records as times and status-change nodes
  test "a revision adds no status change", %{writer: w, conn: c} do
    adr = draft("ADR", "?adr")
    {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])
    {:ok, _} = revise(w, "TRF-1", %{"records" => [replacement("ADR-1", %{"title" => "Again"})]})

    assert [%{"n" => 1}] =
             rows!(c, "MATCH (:Record {id: 'ADR-1'})-[:STATUS_CHANGE]->(s) RETURN count(s) AS n")
  end

  # UC-259 §3a, §5: Agree to a proposal
  test "a revised proposal can be accepted", %{writer: w} do
    adr = draft("ADR", "?adr")
    {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])
    {:ok, _} = revise(w, "TRF-1", %{"records" => [replacement("ADR-1", %{"title" => "Again"})]})
    assert {:ok, _} = agree(w, "TRF-1")
  end

  # UC-243 §var 2: Send a proposal
  test "a dry-run revision writes nothing", %{writer: w, conn: c} do
    adr = draft("ADR", "?adr")
    {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])

    # IO-190: The service's answer to a record change
    assert {:ok, %{dry_run: true}} =
             revise(w, "TRF-1", %{"records" => [replacement("ADR-1", %{"title" => "Dry"})]}, dry_run: true)

    assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, "ADR-1", [])
  end

  defp kept(conn, proposal) do
    [%{"kept" => kept}] =
      rows!(conn, "MATCH (p:Proposal {id: $id}) RETURN [v IN coalesce(p.revised_at, []) | toString(v)] AS kept", %{id: proposal})

    Enum.map(kept, &RecsService.Stamp.nine/1)
  end

  # ADR-204 §Decision, §Consequences: Write each record change under a version of its own
  test "a proposal keeps the version of each of its revisions, in their order, and once it is accepted", %{writer: w, conn: c} do
    _ = library!(w)
    %{"?lend" => "UC-3"} = standing!(w, draft("UC", "?lend"))
    {:ok, %{proposal: "TRF-3", ids: %{"?renew2" => "UC-4"}}} = propose(w, renew_successor(), moves: [return_move()])

    renewed = fn keys ->
      renew_successor(%{"id" => "UC-4", "sections" => for(key <- keys, do: %{"kind" => "Step", "key" => key, "text" => "Step #{key}"})})
      |> Map.delete("handle")
    end

    revisions = [
      %{"records" => [renewed.(["5"])]},
      %{"records" => [renewed.(["5", "6"])]},
      %{"title" => "Renew loans for a fixed period"},
      %{"retires" => [%{"id" => "UC-3", "reason" => "Books are lent by post"}]},
      %{"moves" => [return_move(%{"successor" => "UC-4", "sections" => ["6"]})]},
      %{"records" => [draft("UC", "?reserve")]},
      %{"remove" => ["UC-5"]}
    ]

    versions =
      for revision <- revisions do
        assert {:ok, %{version: version}} = revise(w, "TRF-3", revision)
        version
      end

    # ADR-204 §Decision, §Consequences: Write each record change under a version of its own
    assert kept(c, "TRF-3") == versions, "the proposal keeps the version of each revision, in their order"

    {:ok, _} = agree(w, "TRF-3")

    # ADR-204 §Decision, §Consequences: Write each record change under a version of its own
    assert kept(c, "TRF-3") == versions, "the accepted proposal keeps the version of each revision, and none more"
  end

  # ADR-151 §Decision: Pass each version as a string, to the nanosecond
  # ADR-205 §Consequences: Take each record change's version from Relate's clock
  test "a proposal keeps each version to its last digit, as a datetime, and not one a nanosecond off it", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UC", "?lend"))
    rows!(c, "MATCH (k:Clock {id: 'recs'}) SET k.last = datetime('2999-01-01T00:00:00.000000000Z')")

    {:ok, %{version: first}} = revise(w, "TRF-1", %{"title" => "Lend a book"})
    {:ok, %{version: second}} = revise(w, "TRF-1", %{"title" => "Lend a book for a fixed period"})

    for version <- [first, second] do
      # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
      assert [%{"n" => 2, "kept" => true, "before" => false, "after" => false}] ==
               rows!(c, """
               MATCH (p:Proposal {id: 'TRF-1'})
               RETURN size(coalesce(p.revised_at, [])) AS n,
                      datetime($version) IN coalesce(p.revised_at, []) AS kept,
                      datetime($version) - duration({nanoseconds: 1}) IN coalesce(p.revised_at, []) AS before,
                      datetime($version) + duration({nanoseconds: 1}) IN coalesce(p.revised_at, []) AS after
               """, %{version: version}),
             "the proposal keeps both versions, each found as a datetime, and none a nanosecond off #{version}"
    end
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  test "a revision refused, or sent as a dry run, leaves the versions a proposal keeps, and a proposal not revised keeps none", %{writer: w, conn: c} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UC", "?lend"))
    {:ok, %{proposal: "TRF-2"}} = propose(w, draft("UC", "?return"))
    {:ok, %{version: version}} = revise(w, "TRF-1", %{"title" => "Lend a book"})

    assert {:refused, _} = revise(w, "TRF-1", %{"records" => [replacement("UC-1", %{"fields" => %{"level" => "User goal"}, "cites" => [%{"to" => "ADR-404"}]})]})
    # ADR-204 §Consequences: Write each record change under a version of its own
    assert kept(c, "TRF-1") == [version], "a refused revision leaves the versions the proposal keeps"

    assert {:ok, %{dry_run: true}} = revise(w, "TRF-1", %{"title" => "Lend a book by post"}, dry_run: true)
    # ADR-204 §Consequences: Write each record change under a version of its own
    assert kept(c, "TRF-1") == [version], "a revision sent as a dry run leaves the versions the proposal keeps"

    # ADR-204 §Consequences: Write each record change under a version of its own
    assert kept(c, "TRF-2") == [], "a proposal not revised keeps no version of a revision"
  end
end
