defmodule RecsService.OrgTest do
  use ExUnit.Case, async: true

  alias RecsService.Org

  @docs Path.expand("../fixtures/org/docs", __DIR__)

  defp parsed(id), do: Enum.find(Org.read_dir(@docs), &(&1.record["id"] == id))

  test "only the records under the category directories are read" do
    assert Org.read_dir(@docs) |> Enum.map(& &1.record["id"]) |> Enum.sort() == [
             "ADR-20261016-bbbb",
             "ADR-20261017-cccc",
             "F-20261015-dddd",
             "F-20261020-eeee",
             "UL-20261015-aaaa",
             "UW-20261014-ffff",
             "UW-20261014-gggg"
           ]
  end

  test "a record carries its identifier, kind, title, and its body as text" do
    %{record: r} = parsed("UL-20261015-aaaa")
    assert r["id"] == "UL-20261015-aaaa"
    assert r["kind"] == "UL"
    assert r["title"] == "Widget"
    assert r["text"] == "A thing the shop sells.\n"
    assert r["parts"] == []
    assert r["cites"] == []
    assert r["supersedes"] == []
  end

  test "the drawer gives the status, and a successor where the record is superseded" do
    assert %{status: "Accepted", superseded_by: nil} = parsed("F-20261020-eeee")
    assert %{status: "Superseded", superseded_by: "F-20261020-eeee"} = parsed("F-20261015-dddd")
  end

  test "the drawer's other properties are fields" do
    %{record: r} = parsed("UW-20261014-ffff")
    assert r["fields"] == %{"actor" => "Buyer", "scope" => "The shop", "level" => "User goal"}
    assert parsed("UL-20261015-aaaa").record["fields"] == %{}
  end

  test "a successor names the records it supersedes" do
    assert parsed("F-20261020-eeee").record["supersedes"] == ["F-20261015-dddd"]
  end

  test "a feature's numbered requirements are its parts, keyed by number" do
    %{record: r} = parsed("F-20261020-eeee")

    assert Enum.map(r["parts"], &{&1["kind"], &1["key"]}) == [
             {"Requirement", "1"},
             {"Requirement", "2"}
           ]

    [one, _] = r["parts"]
    assert one["text"] =~ ~r/^When a buyer orders each\n/
    assert one["text"] =~ "2. The shop reserves both."
  end

  test "an architectural decision's sections are its parts, keyed by heading" do
    %{record: r} = parsed("ADR-20261016-bbbb")

    assert Enum.map(r["parts"], &{&1["kind"], &1["key"]}) == [
             {"Section", "Context"},
             {"Section", "Decision"},
             {"Section", "Consequences"}
           ]

    assert List.last(r["parts"])["text"] == "One migration moves them.\n"
  end

  test "a user workflow's steps and extensions are its parts, keyed as written" do
    %{record: r} = parsed("UW-20261014-ffff")

    assert Enum.map(r["parts"], &{&1["kind"], &1["key"]}) == [
             {"Step", "1"},
             {"Step", "2"},
             {"Extension", "2a"}
           ]

    [step, _, ext] = r["parts"]
    assert step["text"] == "Buyer picks widgets\n"
    assert ext["text"] =~ ~r/^A widget is sold out\n\*\*\*\* 2a1\. Buyer asks/
    assert ext["text"] =~ "**** 2a2. The use case ends"
  end

  test "a link to a term uses it, any other link cites, each from the part it sits in" do
    assert parsed("ADR-20261016-bbbb").record["cites"] == [
             %{
               "to" => "UL-20261015-aaaa",
               "rel" => "USES",
               "from" => "Context",
               "sections" => []
             },
             %{
               "to" => "ADR-20261017-cccc",
               "rel" => "CITES",
               "from" => "Decision",
               "sections" => []
             }
           ]

    assert parsed("UW-20261014-ffff").record["cites"] == [
             %{"to" => "F-20261020-eeee", "rel" => "CITES", "from" => "2", "sections" => []},
             %{"to" => "UW-20261014-gggg", "rel" => "CITES", "from" => "2a", "sections" => []}
           ]
  end

  test "a link written with sections names them" do
    assert %{"to" => "F-20261015-dddd", "from" => "2", "sections" => ["2"]} =
             Enum.find(
               parsed("F-20261020-eeee").record["cites"],
               &(&1["to"] == "F-20261015-dddd")
             )
  end

  test "a link outside every part cites from the record" do
    text = """
    * UL-20261015-hhhh Gadget
    :PROPERTIES:
    :STATUS: Accepted
    :END:
    A [[./ul-20261015-aaaa-widget.org][UL-20261015-aaaa: Widget]] with a battery.
    """

    assert %{record: %{"cites" => [%{"to" => "UL-20261015-aaaa", "from" => nil}]}} =
             Org.parse(text, "ul-20261015-hhhh-gadget.org")
  end

  test "one part citing one record twice draws one edge" do
    text = """
    * ADR-20261015-hhhh Gadgets
    :PROPERTIES:
    :STATUS: Accepted
    :END:
    ** Context
    [[./adr-20261017-cccc-x.org][ADR-20261017-cccc: X]] and
    [[./adr-20261017-cccc-x.org][ADR-20261017-cccc: X]] again.
    """

    assert %{record: %{"cites" => [%{"to" => "ADR-20261017-cccc", "from" => "Context"}]}} =
             Org.parse(text, "adr-20261015-hhhh-gadgets.org")
  end
end
