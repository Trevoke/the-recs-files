defmodule RecsService.Rules.BelongsToRunsFromTermToBoundedContextTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @bc "BC-20261202-aaaa"
  @ul "UL-20261202-aaaa"

  defp belongs(to), do: %{"cites" => [%{"to" => to, "rel" => "BELONGS_TO"}]}

  test "takes a bounded context record and a term that belongs to it", %{writer: w} do
    assert {:ok, _} = propose(w, [record(@bc), record(@ul, belongs(@bc))])
  end

  test "shows a term's bounded context by its edge", %{writer: w, conn: c} do
    :ok = standing!(w, [record(@bc), record(@ul, belongs(@bc))])
    assert {:ok, %{cites: [%{"to" => @bc, "rel" => "BELONGS_TO"}]}} = Reads.show(c, @ul)
    assert [%{"from" => @ul, "rel" => "BELONGS_TO"}] = Reads.cited_by(c, @bc)
  end

  test "refuses a belongs-to edge from a record that is not a term", %{writer: w} do
    assert ["belongs_to_runs_from_term_to_bounded_context"] ==
             broken_rules(
               propose(w, [record(@bc), record("BR-20261202-aaaa", belongs(@bc))])
             )
  end

  test "refuses a belongs-to edge to a record that is not a bounded context", %{writer: w} do
    assert ["belongs_to_runs_from_term_to_bounded_context"] ==
             broken_rules(
               propose(w, [record("UL-20261202-bbbb"), record(@ul, belongs("UL-20261202-bbbb"))])
             )
  end

  test "revising a term replaces its belongs-to edge", %{writer: w, conn: c} do
    {:ok, _} = propose(w, [record(@bc), record("BC-20261202-bbbb"), record(@ul, belongs(@bc))])
    {:ok, _} = revise(w, record(@ul, belongs("BC-20261202-bbbb")))

    assert [%{"to" => "BC-20261202-bbbb"}] =
             rows!(c, "MATCH (:Record {id:'#{@ul}'})-[:BELONGS_TO]->(t) RETURN t.id AS to")
  end
end
