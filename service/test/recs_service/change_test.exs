defmodule RecsService.ChangeTest do
  use ExUnit.Case, async: true

  alias RecsService.Change

  defp draft(handle), do: %{"handle" => handle, "kind" => "UL", "title" => "Quote", "text" => "A price offered."}

  test "a proposal is parsed with its title, records by handle and retirements" do
    assert {:ok, %{op: :propose, title: "Define a quote", records: [r], retires: [%{"id" => "ADR-4", "reason" => "Gone."}]}} =
             Change.parse_op(%{"op" => "propose", "title" => "Define a quote", "records" => [draft("?q")],
                               "retires" => [%{"id" => "ADR-4", "reason" => "Gone."}]})

    assert r["handle"] == "?q"
    assert r["id"] == nil
  end

  test "a proposal under no title is malformed" do
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "records" => [draft("?q")]})
    assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "title" => "  ", "records" => [draft("?q")]})
  end

  test "a new record is named by a handle, not an identifier" do
    assert {:malformed, problems} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [Map.put(draft(nil), "id", "UL-3")]})

    assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    assert {:malformed, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("UL-3")]})
  end

  test "a handle is a question mark and lowercase letters, digits and hyphens" do
    assert {:ok, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft("?quote-2")]})

    for bad <- ["quote", "?", "?Quote", "?a_b", "?a b"] do
      assert {:malformed, problems} = Change.parse_op(%{"op" => "propose", "title" => "t", "records" => [draft(bad)]})
      assert Enum.any?(problems, &(&1.at == "change.records[0].handle"))
    end
  end

  test "a retirement gives a reason" do
    assert {:malformed, [%{at: "change.retires[0]"}]} =
             Change.parse_op(%{"op" => "propose", "title" => "t", "retires" => [%{"id" => "ADR-4"}]})
  end

  test "a proposal proposes or retires at least one record" do
    assert {:malformed, [%{at: "change"}]} = Change.parse_op(%{"op" => "propose", "title" => "t"})
  end

  test "an agreement and an abandonment name the proposal" do
    assert {:ok, %{op: :agree, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "agree", "proposal" => "TRF-2"})
    assert {:ok, %{op: :abandon, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "abandon", "proposal" => "TRF-2"})
    assert {:malformed, [%{at: "change.proposal"}]} = Change.parse_op(%{"op" => "agree"})
  end

  test "a revision names records by identifier or handle, and what it removes" do
    assert {:ok, %{op: :revise, proposal: "TRF-2", title: nil, records: [a, b], remove: ["UL-9"]}} =
             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2",
                               "records" => [Map.put(draft(nil), "id", "UL-3"), draft("?n")],
                               "remove" => ["UL-9"]})

    assert {a["id"], b["handle"]} == {"UL-3", "?n"}
    assert {:malformed, [%{at: "change.op"}]} = Change.parse_op(%{"op" => "accept", "id" => "UL-3"})
  end
end
