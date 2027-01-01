defmodule RecsService.FormerIdTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)
  import Plug.Test

  alias RecsService.{Reads, Web}

  defp get(ctx, path) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  setup %{writer: w, conn: c} do
    a = term("?a", %{"title" => "Term"})
    _ = standing!(w, [a | use_case_leading_to([a])])

    _ =
      standing!(w, term("?b", %{"supersedes" => ["UL-1"]}),
        moves: [leading_move("UC-1", "UL-1", "?b")]
      )
    rows!(c, "MATCH (r:Record {id: 'UL-1'}) SET r.former_id = 'UL-20261015-jvrn'")
    :ok
  end

  # UI-185 §5: The reply that shows a record
  test "show of an old identifier answers for the renumbered record, saying so", ctx do
    assert {200, %{"record" => %{"id" => "UL-1"}, "renumbered_from" => "UL-20261015-jvrn"}} = get(ctx, "/records/UL-20261015-jvrn")
  end

  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "lineage of an old identifier answers for the renumbered record", ctx do
    assert {200, %{"successors" => [%{"id" => "UL-2"}]}} = get(ctx, "/records/UL-20261015-jvrn/lineage")
  end

  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "search matches an old identifier", %{conn: c} do
    assert [%{"id" => "UL-1"} | _] = Reads.search(c, "UL-20261015-jvrn", all: true)
  end

  # UI-185 §5: The reply that shows a record
  test "show of a current identifier carries no renumbered_from", ctx do
    {200, body} = get(ctx, "/records/UL-1")
    refute Map.has_key?(body, "renumbered_from")
  end

  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "search by an old identifier as of before the record was recorded finds nothing", %{conn: c} do
    assert [] = Reads.search(c, "UL-20261015-jvrn", all: true, as_of: "2000-01-01T00:00:00.000000000Z")
  end
end
