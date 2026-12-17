defmodule RecsService.ProposalReadsTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)
  import Plug.Test

  alias RecsService.{Reads, Web}

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  test "the open proposals, each with how many records it proposes and retires", %{writer: w, conn: c} do
    http = draft("ADR", "?http")
    _ = standing!(w, [http | use_case_leading_to([http])])
    terms = [term("?a"), term("?b")]
    {:ok, _} = propose(w, terms ++ use_case_leading_to(terms), retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Define a quote")
    assert [%{"id" => "TRF-2", "title" => "Define a quote", "records" => 3, "retires" => 1}] = Reads.proposals(c)
  end

  # IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves
  test "the open proposals give each its source record's identifier, a handle as the identifier drawn, with its title", %{writer: w, conn: c} do
    http = draft("ADR", "?http", %{"title" => "Serve over HTTP"})
    _ = standing!(w, [http | use_case_leading_to([http])])
    a = term("?a", %{"title" => "Quote"})
    {:ok, _} = propose(w, [a | use_case_leading_to([a])], source: "?a", title: "Define a quote")
    {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], source: "ADR-1", title: "Stop serving over HTTP")

    assert [%{"id" => "TRF-2", "source" => "UL-1", "source_title" => "Quote"},
            %{"id" => "TRF-3", "source" => "ADR-1", "source_title" => "Serve over HTTP"}] = Reads.proposals(c)
  end

  test "one proposal: its status, its records by record name, its retirements with reasons", %{writer: w, conn: c} do
    http = draft("ADR", "?http")
    _ = standing!(w, [http | use_case_leading_to([http])])
    a = term("?a", %{"title" => "Quote"})
    {:ok, _} = propose(w, [a | use_case_leading_to([a])], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Define a quote")

    assert {:ok, %{"id" => "TRF-2", "title" => "Define a quote", "status" => nil,
                   "records" => [%{"id" => "UL-1", "title" => "Quote", "status" => "Proposed"}, %{"id" => "UC-2", "title" => "Title of ?use-case", "status" => "Proposed"}],
                   "retires" => [%{"id" => "ADR-1", "reason" => "Gone."}]}} = Reads.proposal(c, "TRF-2")
  end

  test "one proposal gives the records it proposes and those it retires in the order of their identifiers", %{writer: w, conn: c} do
    for id <- ~w(UL-90 PERF-90 ADR-90 BR-90 DD-90 IO-90 BR-100 UI-90), do: seed_standing(c, id)
    records = [draft("PERF", "?perf"), draft("ADR", "?adr"), draft("DD", "?dd"), draft("IO", "?io"), draft("UI", "?ui"), draft("BR", "?br"), term("?ul")]
    retires = for id <- ~w(UI-90 ADR-90 BR-100 UL-90 PERF-90 IO-90 DD-90 BR-90), do: %{"id" => id, "reason" => "Gone."}
    {:ok, %{proposal: p}} = propose(w, records ++ use_case_leading_to(records), retires: retires)
    assert {:ok, shown} = Reads.proposal(c, p)

    # IO-183 §entry: A review file
    assert Enum.map(shown["records"], & &1["id"]) == ~w(UL-1 UC-1 BR-1 UI-1 IO-1 DD-1 ADR-1 PERF-1),
           "a proposal gives the records it proposes by their category's prefix"

    # IO-183 §retired: A review file
    assert shown["retires"] == for(id <- ~w(UL-90 BR-90 BR-100 UI-90 IO-90 DD-90 ADR-90 PERF-90), do: %{"id" => id, "title" => "t", "reason" => "Gone."}),
           "a proposal gives the records it retires by their category's prefix, then by number"
  end

  test "one proposal with each record's text, for review", %{writer: w, conn: c} do
    a = term("?a", %{"text" => "A price offered."})
    {:ok, _} = propose(w, [a | use_case_leading_to([a])])
    assert {:ok, %{"records" => [%{"id" => "UL-1", "text" => "A price offered.", "sections" => [], "cites" => [_]}, %{"id" => "UC-1"}]}} = Reads.proposal(c, "TRF-1", text: true)
  end

  test "a read of proposals as of a version is refused, and so is the proposed projection's", ctx do
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/proposals?as_of=2026-12-01T00:00:00.000000000Z")
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/proposals/TRF-1?as_of=2026-12-01T00:00:00.000000000Z")
    assert {400, %{"error" => "proposals are read only as they are now"}} = get(ctx, "/projections/UL?proposed=true&as_of=2026-12-01T00:00:00.000000000Z")
  end

  test "a proposal that does not exist is not found", ctx do
    assert {404, %{"error" => "no proposal TRF-99"}} = get(ctx, "/proposals/TRF-99")
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "an agreed proposal leaves the open proposals and stays readable, Accepted, with its history", %{writer: w, conn: c} do
    a = term("?a", %{"title" => "Quote"})
    {:ok, _} = propose(w, [a | use_case_leading_to([a])], title: "Define a quote")
    {:ok, _} = agree(w, "TRF-1")

    assert [] = Reads.proposals(c)

    assert {:ok, %{"status" => "Accepted", "history" => [_ | _], "records" => [%{"id" => "UL-1", "status" => "Accepted"}, %{"id" => "UC-1", "status" => "Accepted"}]}} =
             Reads.proposal(c, "TRF-1")
  end

  # UI-37: The reply that shows a proposal
  test "one proposal gives each edge it moves, by the records' names", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    assert {:ok, %{"moves" => [%{"record" => "UC-2", "title" => "Return a book", "rel" => "CITES", "from" => "2",
                                 "to" => "UC-1", "to_title" => "Renew a loan", "edge_sections" => ["4"],
                                 "successor" => "UC-3", "successor_title" => "Renew a loan", "sections" => ["5"]}]}} = Reads.proposal(c, "TRF-2")
    assert [%{"id" => "TRF-2", "moves" => 1}] = Reads.proposals(c)
    assert {:ok, %{"moves" => []}} = Reads.proposal(c, "TRF-1")
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "an accepted proposal still gives the edges it moved", %{writer: w, conn: c} do
    _ = library!(w)
    {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
    {:ok, _} = agree(w, "TRF-2")
    assert {:ok, %{"moves" => [%{"record" => "UC-2", "to" => "UC-1"}]}} = Reads.proposal(c, "TRF-2")
  end
end
