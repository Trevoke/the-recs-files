defmodule RecsService.ReadsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, Writer}

  @term "UL-20261015-jvrn"
  @rule "BR-20261128-aaaa"
  @uc "UC-20261128-aaaa"
  @old "F-20261014-bhn8"
  @new "F-20261027-jtb9"

  defp seed(w) do
    :ok =
      standing!(
        w,
        record(@term, %{"title" => "Term", "text" => "A word defined within one bounded context."})
      )

    :ok =
      standing!(
        w,
        record(@rule, %{
          "title" => "A term is defined once",
          "parts" => [
            %{"kind" => "Example", "key" => "1", "text" => "The one where the word is taken"}
          ],
          "cites" => [%{"to" => @term, "rel" => "USES"}]
        })
      )

    :ok =
      standing!(
        w,
        record(@uc, %{
          "title" => "Rename a term",
          "parts" => [
            %{"kind" => "Step", "key" => "1", "text" => "Record keeper names the term"},
            %{"kind" => "Step", "key" => "2", "text" => "Agent checks the new spelling"}
          ],
          "cites" => [%{"to" => @rule, "from" => "2", "sections" => ["1"]}]
        })
      )
  end

  test "show gives a record with its status, history, parts and citations", %{writer: w, conn: c} do
    seed(w)
    {:ok, shown} = Reads.show(c, @uc)

    assert shown.record["title"] == "Rename a term"
    assert shown.status == "Accepted"
    assert Enum.map(shown.history, & &1["status"]) == ["Proposed", "Accepted"]
    assert Enum.map(shown.parts, & &1["key"]) == ["1", "2"]

    assert [
             %{
               "to" => @rule,
               "title" => "A term is defined once",
               "from" => "2",
               "sections" => ["1"],
               "rel" => "CITES"
             }
           ] = shown.cites
  end

  test "show of a record not in the store is not found", %{conn: c} do
    assert :not_found = Reads.show(c, "UC-20261128-zzzz")
  end

  test "cited_by gives what cites a record, from which part and which sections", %{
    writer: w,
    conn: c
  } do
    seed(w)

    assert [%{"from" => @uc, "title" => "Rename a term", "part" => "2", "sections" => ["1"]}] =
             Reads.cited_by(c, @rule)
  end

  test "uses gives the records that use a term", %{writer: w, conn: c} do
    seed(w)
    assert [%{"from" => @rule, "title" => "A term is defined once"}] = Reads.uses(c, @term)
  end

  test "search finds standing records by title, text and part", %{writer: w, conn: c} do
    seed(w)
    assert @uc in Enum.map(Reads.search(c, "rename"), & &1["id"])
    assert @term in Enum.map(Reads.search(c, "bounded"), & &1["id"])
    assert @uc in Enum.map(Reads.search(c, "spelling"), & &1["id"])
  end

  test "search leaves out records that are not standing unless asked", %{writer: w, conn: c} do
    {:ok, _} = propose(w, record("UL-20261015-3avc", %{"title" => "Category"}))
    assert [] == Reads.search(c, "category")
    assert ["UL-20261015-3avc"] == Enum.map(Reads.search(c, "category", all: true), & &1["id"])
  end

  test "lineage gives what a record superseded and what superseded it", %{writer: w, conn: c} do
    :ok = standing!(w, record(@old))
    :ok = standing!(w, record(@new, %{"supersedes" => [@old]}))

    assert %{predecessors: [%{"id" => @old}], successors: []} = Reads.lineage(c, @new)

    assert %{predecessors: [], successors: [%{"id" => @new, "status" => "Accepted"}]} =
             Reads.lineage(c, @old)
  end

  test "a read as of a stamp gives the records as they stood then", %{writer: w, conn: c} do
    :ok = standing!(w, record(@old))
    {:ok, shown} = Reads.show(c, @old)
    before = List.last(shown.history)["at"]
    :ok = standing!(w, record(@new, %{"supersedes" => [@old]}))

    assert {:ok, %{status: "Accepted"}} = Reads.show(c, @old, as_of: before)
    assert {:ok, %{status: "Superseded"}} = Reads.show(c, @old)
    assert :not_found = Reads.show(c, @new, as_of: before)
  end

  test "projection gives a kind's standing records by record name, in identifier order", %{
    writer: w,
    conn: c
  } do
    :ok = standing!(w, record(@new, %{"title" => "Newer"}))
    :ok = standing!(w, record(@old, %{"title" => "Older"}))
    :ok = standing!(w, record(@uc))
    {:ok, _} = propose(w, record("F-20261128-aaaa", %{"title" => "Not yet"}))

    assert [%{"id" => @old, "title" => "Older"}, %{"id" => @new, "title" => "Newer"}] ==
             Reads.projection(c, "F")
  end

  test "projection gives the proposed records of a kind when asked", %{writer: w, conn: c} do
    :ok = standing!(w, record(@old, %{"title" => "Older"}))
    {:ok, _} = propose(w, record("F-20261128-aaaa", %{"title" => "Not yet"}))

    assert [%{"id" => "F-20261128-aaaa", "title" => "Not yet"}] ==
             Reads.projection(c, "F", proposed: true)
  end

  test "projection as of a stamp gives the records as they stood then", %{writer: w, conn: c} do
    :ok = standing!(w, record(@old))
    {:ok, shown} = Reads.show(c, @old)
    before = List.last(shown.history)["at"]
    :ok = standing!(w, record(@new, %{"supersedes" => [@old]}))

    assert [@old] == Enum.map(Reads.projection(c, "F", as_of: before), & &1["id"])
    assert [@new] == Enum.map(Reads.projection(c, "F"), & &1["id"])
  end

  test "check_citations finds standing records that cite a record no longer standing", %{
    writer: w,
    conn: c
  } do
    :ok = standing!(w, record(@old))
    :ok = standing!(w, record(@uc, %{"cites" => [%{"to" => @old}]}))
    :ok = standing!(w, record(@new, %{"supersedes" => [@old]}))

    assert [%{"from" => @uc, "to" => @old, "status" => "Superseded", "successors" => [@new]}] =
             Reads.check_citations(c)
  end

  describe "check_citations on a use of a term" do
    @t1 "UL-20261101-aaaa"
    @t2 "UL-20261102-aaaa"
    @t3 "UL-20261103-aaaa"

    test "a use of a superseded term with a standing successor is stale", %{writer: w, conn: c} do
      :ok = standing!(w, record(@t1))
      :ok = standing!(w, record(@rule, %{"cites" => [%{"to" => @t1, "rel" => "USES"}]}))
      :ok = standing!(w, record(@t2, %{"supersedes" => [@t1]}))

      assert [%{"from" => @rule, "to" => @t1, "rel" => "USES", "status" => "Superseded"}] =
               Reads.check_citations(c)
    end

    test "a use of a term superseded twice is stale", %{writer: w, conn: c} do
      :ok = standing!(w, record(@t1))
      :ok = standing!(w, record(@rule, %{"cites" => [%{"to" => @t1, "rel" => "USES"}]}))
      :ok = standing!(w, record(@t2, %{"supersedes" => [@t1]}))
      :ok = standing!(w, record(@t3, %{"supersedes" => [@t2]}))

      assert [%{"from" => @rule, "to" => @t1, "rel" => "USES"}] = Reads.check_citations(c)
    end

    test "a use of a term whose successor is retired is stale", %{writer: w, conn: c} do
      :ok = standing!(w, record(@t1))
      :ok = standing!(w, record(@rule, %{"cites" => [%{"to" => @t1, "rel" => "USES"}]}))
      :ok = standing!(w, record(@t2, %{"supersedes" => [@t1]}))

      {:ok, _} =
        Writer.apply_change(w, [%{"op" => "retire", "id" => @t2, "reason" => "no longer needed"}])

      assert [%{"from" => @rule, "to" => @t1, "rel" => "USES"}] = Reads.check_citations(c)
    end

    test "a citation of a superseded term is still stale", %{writer: w, conn: c} do
      :ok = standing!(w, record(@t1))
      :ok = standing!(w, record(@rule, %{"cites" => [%{"to" => @t1, "rel" => "CITES"}]}))
      :ok = standing!(w, record(@t2, %{"supersedes" => [@t1]}))
      assert [%{"from" => @rule, "to" => @t1, "rel" => "CITES"}] = Reads.check_citations(c)
    end

    test "a use of a proposed term is stale as before", %{writer: w, conn: c} do
      {:ok, _} = propose(w, record(@t1))
      :ok = standing!(w, record(@rule, %{"cites" => [%{"to" => @t1, "rel" => "USES"}]}))
      assert [%{"to" => @t1, "status" => "Proposed"}] = Reads.check_citations(c)
    end
  end

  test "context gives a use case, its parts, and the records they cite with the sections cited",
       %{writer: w, conn: c} do
    seed(w)
    {:ok, ctx} = Reads.context(c, @uc)

    assert ctx.record["id"] == @uc
    assert Enum.map(ctx.parts, & &1["key"]) == ["1", "2"]

    assert [
             %{
               "id" => @rule,
               "sections" => [%{"key" => "1", "text" => "The one where the word is taken"}]
             } = cited
           ] = ctx.cited

    assert [%{"id" => @term}] = cited["uses"]
  end

  test "a Cypher read is never written", %{writer: w, conn: c} do
    seed(w)
    assert {:ok, [%{"n" => 3}]} = Reads.read(c, "MATCH (r:Record) RETURN count(r) AS n")
    assert {:ok, _} = Reads.read(c, "CREATE (:Record {id:'X'}) RETURN 1 AS one")
    assert [%{"n" => 3}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    assert {:error, _} = Reads.read(c, "THIS IS NOT CYPHER")
    _ = Writer
  end
end
