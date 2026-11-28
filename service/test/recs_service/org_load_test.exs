defmodule RecsService.OrgLoadTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Org, OrgLoad, Reads}

  @docs Path.expand("../fixtures/org/docs", __DIR__)

  defp org(id, opts \\ []) do
    %{
      path: "#{id}.org",
      status: Keyword.get(opts, :status, "Accepted"),
      superseded_by: Keyword.get(opts, :superseded_by),
      record:
        record(id, %{
          "parts" => Keyword.get(opts, :parts, []),
          "cites" => Enum.map(Keyword.get(opts, :cites, []), &%{"to" => &1}),
          "supersedes" => Keyword.get(opts, :supersedes, [])
        })
    }
  end

  describe "the order of the replay" do
    test "records go in identifier order, by date first" do
      assert OrgLoad.plan([
               org("UL-20261015-aaaa"),
               org("UW-20261014-bbbb"),
               org("F-20261015-cccc")
             ]) ==
               {:ok, [["UW-20261014-bbbb"], ["F-20261015-cccc"], ["UL-20261015-aaaa"]]}
    end

    test "a successor goes after the records it supersedes" do
      assert OrgLoad.plan([
               org("F-20261020-bbbb", supersedes: ["F-20261021-aaaa"]),
               org("F-20261021-aaaa", status: "Superseded", superseded_by: "F-20261020-bbbb")
             ]) == {:ok, [["F-20261021-aaaa"], ["F-20261020-bbbb"]]}
    end

    test "a record waits for the records it cites" do
      assert OrgLoad.plan([
               org("ADR-20261016-aaaa", cites: ["ADR-20261017-bbbb"]),
               org("ADR-20261017-bbbb")
             ]) ==
               {:ok, [["ADR-20261017-bbbb"], ["ADR-20261016-aaaa"]]}
    end

    test "records that cite each other go in one change" do
      assert OrgLoad.plan([
               org("UW-20261014-aaaa", cites: ["UW-20261014-bbbb"]),
               org("UW-20261014-bbbb", cites: ["UW-20261014-aaaa"]),
               org("UL-20261015-cccc")
             ]) == {:ok, [["UL-20261015-cccc"], ["UW-20261014-aaaa", "UW-20261014-bbbb"]]}
    end

    test "a citation of a record not on disk does not hold a record back" do
      assert OrgLoad.plan([org("UL-20261015-aaaa", cites: ["UL-20261015-zzzz"])]) ==
               {:ok, [["UL-20261015-aaaa"]]}
    end

    test "a record whose drawer says Superseded with no successor on disk stops the load" do
      assert OrgLoad.plan([
               org("F-20261015-aaaa", status: "Superseded", superseded_by: "F-20261020-bbbb"),
               org("F-20261020-bbbb")
             ]) ==
               {:stop,
                [
                  %{
                    record: "F-20261015-aaaa",
                    path: "F-20261015-aaaa.org",
                    problem: :superseded_without_successor
                  }
                ]}
    end

    test "records that no order can replay stop the load" do
      assert OrgLoad.plan([
               org("F-20261015-aaaa", cites: ["F-20261020-cccc"]),
               org("F-20261016-bbbb",
                 status: "Superseded",
                 superseded_by: "F-20261020-cccc",
                 cites: ["F-20261015-aaaa"]
               ),
               org("F-20261020-cccc", supersedes: ["F-20261016-bbbb"])
             ]) ==
               {:stop,
                [
                  %{
                    records: ["F-20261015-aaaa", "F-20261016-bbbb", "F-20261020-cccc"],
                    problem: :no_order
                  }
                ]}
    end

    test "a status the load does not replay stops the load" do
      assert {:stop, [%{record: "F-20261015-aaaa", problem: {:status, "Retired"}}]} =
               OrgLoad.plan([org("F-20261015-aaaa", status: "Retired")])
    end
  end

  describe "the load" do
    test "every record stands as its drawer says, with its parts and its edges", %{
      writer: w,
      conn: c
    } do
      assert {:ok, %{changes: 12, refused: []}} = OrgLoad.load(w, Org.read_dir(@docs))

      statuses =
        rows!(c, "MATCH (r:Record) RETURN r.id AS id ORDER BY id") |> Enum.map(& &1["id"])

      assert length(statuses) == 7

      assert {:ok, %{status: "Superseded"}} = Reads.show(c, "F-20261015-dddd")

      assert {:ok, %{status: "Accepted", supersedes: [%{"id" => "F-20261015-dddd"}]}} =
               Reads.show(c, "F-20261020-eeee")

      for id <-
            ~w(UL-20261015-aaaa ADR-20261016-bbbb ADR-20261017-cccc UW-20261014-ffff UW-20261014-gggg) do
        assert {:ok, %{status: "Accepted"}} = Reads.show(c, id)
      end

      assert {:ok, %{cites: cites}} = Reads.show(c, "F-20261020-eeee")

      assert Enum.map(cites, &Map.take(&1, ~w(to rel from sections))) == [
               %{"to" => "UL-20261015-aaaa", "rel" => "USES", "from" => "1", "sections" => []},
               %{"to" => "F-20261015-dddd", "rel" => "CITES", "from" => "2", "sections" => ["2"]}
             ]

      assert [%{"n" => 7}] =
               rows!(
                 c,
                 "MATCH ()-[e]->(:Record) WHERE type(e) IN ['CITES','USES'] RETURN count(e) AS n"
               )
    end

    test "a citation of a section that is not a part is refused and collected", %{writer: w} do
      records = [
        org("F-20261015-aaaa", parts: [%{"kind" => "Requirement", "key" => "1"}]),
        put_in(org("F-20261016-bbbb").record["cites"], [
          %{"to" => "F-20261015-aaaa", "sections" => ["9"]}
        ])
      ]

      assert {:ok, %{refused: [%{ids: ["F-20261016-bbbb"], refusals: refusals}]}} =
               OrgLoad.load(w, records)

      assert Enum.any?(refusals, &(&1.rule == "cited_section_exists"))
    end

    test "a citation of a record not on disk is refused and collected", %{writer: w} do
      assert {:ok, %{refused: [%{ids: ["UL-20261015-aaaa"], refusals: refusals}]}} =
               OrgLoad.load(w, [org("UL-20261015-aaaa", cites: ["UL-20261015-zzzz"])])

      assert Enum.any?(refusals, &(&1.rule == "referenced_record_exists"))
    end

    test "a load that stops writes nothing", %{writer: w, conn: c} do
      assert {:stop, _} =
               OrgLoad.load(w, [
                 org("F-20261015-aaaa", status: "Superseded", superseded_by: "F-20261020-bbbb")
               ])

      assert [%{"n" => 0}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
    end
  end
end
