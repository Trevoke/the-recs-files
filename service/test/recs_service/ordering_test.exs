defmodule RecsService.OrderingTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Ordering, Reads}

  test "key of a dated identifier is its kind, its number and its suffix" do
    assert Ordering.key("UC-20261205-h9yd") == {"UC", 20261205, "h9yd"}
  end

  test "key of an undated identifier has an empty suffix" do
    assert Ordering.key("EX-12") == {"EX", 12, ""}
  end

  test "uses lists the citing dated identifiers in order", %{conn: c} do
    for id <- ["UL-20261205-aaaa", "UL-20261205-cccc", "UL-20261205-bbbb"],
        do: seed_chain(c, id, ["Proposed", "Accepted"])

    for s <- ["UL-20261205-cccc", "UL-20261205-bbbb"],
        do:
          rows!(
            c,
            "MATCH (a:Record {id: $s}), (b:Record {id: 'UL-20261205-aaaa'}) CREATE (a)-[:USES]->(b)",
            %{"s" => s}
          )

    assert Enum.map(Reads.uses(c, "UL-20261205-aaaa", all: true), & &1["from"]) ==
             ["UL-20261205-bbbb", "UL-20261205-cccc"]
  end

  test "a projection orders dated identifiers of one kind and date by suffix", %{conn: c} do
    for id <- ["UL-20261205-bbbb", "UL-20261205-aaaa"], do: seed_chain(c, id, ["Proposed", "Accepted"])

    assert Enum.map(Reads.projection(c, "UL", all: true), & &1["id"]) ==
             ["UL-20261205-aaaa", "UL-20261205-bbbb"]
  end
end
