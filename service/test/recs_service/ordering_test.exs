defmodule RecsService.OrderingTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Ordering, Reads, Relate, Rules}

  test "key of a dated identifier is the place of its prefix, its prefix, its number and its suffix" do
    assert Ordering.key("UC-20261205-h9yd") == {2, "UC", 20261205, "h9yd"}
  end

  test "key of an undated identifier is the place of its prefix, its prefix, its number and an empty suffix" do
    assert Ordering.key("EX-12") == {13, "EX", 12, ""}
  end

  @ordered ~w(BC-2 UL-1 UC-10 BR-9 BR-10 UI-3 SG-4 IO-5 DD-6 ADR-7 PERF-1)
  @shuffled ~w(PERF-1 BR-10 ADR-7 UL-1 DD-6 BR-9 IO-5 BC-2 SG-4 UC-10 UI-3)

  defp queried(conn, ids),
    do: conn |> rows!("UNWIND $ids AS id RETURN id ORDER BY #{Ordering.cypher("id")}", %{ids: ids}) |> Enum.map(& &1["id"])

  test "identifiers are ordered by their category's prefix, then by their number", %{conn: c} do
    # DD-63: Identifier
    assert Enum.sort_by(@shuffled, &Ordering.key/1) == @ordered,
           "the key sorts identifiers of the ten categories by prefix, BC first and PERF last, then by number"

    # DD-63: Identifier
    assert queried(c, @shuffled) == @ordered,
           "a query sorts identifiers of the ten categories by prefix, BC first and PERF last, then by number"
  end

  test "identifiers of any other prefix come after PERF, and dated ones by their suffix", %{conn: c} do
    ordered = ~w(PERF-2 F-1 F-2 UW-1 MSG-1 EX-2 TRF-1 TRF-20261205-aaaa TRF-20261205-bbbb)
    shuffled = ~w(TRF-20261205-bbbb EX-2 MSG-1 F-2 TRF-1 UW-1 TRF-20261205-aaaa PERF-2 F-1)

    assert Enum.sort_by(shuffled, &Ordering.key/1) == ordered,
           "the key sorts F, UW and MSG after PERF, then any other prefix, and dated identifiers by their suffix"

    assert queried(c, shuffled) == ordered,
           "a query sorts F, UW and MSG after PERF, then any other prefix, and dated identifiers by their suffix"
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

  test "no write rule's file orders by an identifier but as Ordering does" do
    keys =
      for path <- Path.wildcard(Path.join(Rules.dir(), "*.cypher")),
          [_, keys] <- Regex.scan(~r/ORDER\s+BY\s+([^\n]+)/i, String.replace(File.read!(path), ~r/\s*,\s*/, ",")),
          key <- String.split(keys, ","),
          do: {Path.basename(path), String.trim(key)}

    # DD-63: Identifier
    assert Enum.reject(keys, fn {_, key} -> key =~ ~r/^(Ordering\.cypher\([\w.]+\)|section|referenced_section|cited_sections|rel|\w+\.at DESC)$/ end) == [],
           "each key a write rule's file orders by is Ordering's order of an identifier, a section's key, an edge's name or a version"
  end

  test "identifiers of one prefix are ordered by their number, however long and whatever zeros it opens with", %{conn: c} do
    ordered = ~w(UL-9 UL-010 UL-11 UL-9223372036854775808 UL-9223372036854775809 UL-10000000000000000000000)
    shuffled = ~w(UL-9223372036854775809 UL-11 UL-10000000000000000000000 UL-9 UL-9223372036854775808 UL-010)

    # DD-63: Identifier
    assert Enum.sort_by(shuffled, &Ordering.key/1) == ordered,
           "the key sorts UL-010 between UL-9 and UL-11, and the numbers past 64 bits after them, by their value"

    # DD-63: Identifier
    assert Relate.query(c, "UNWIND $ids AS id RETURN id ORDER BY #{Ordering.cypher("id")}", %{ids: shuffled}) == {:ok, Enum.map(ordered, &%{"id" => &1})},
           "a query sorts UL-010 between UL-9 and UL-11, and the numbers past 64 bits after them, by their value"
  end
end
