defmodule RecsService.Rules.ReviseOnlyProposedTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Writer
  @id "UL-20261015-jvrn"

  test "a proposed record may be revised", %{writer: w} do
    {:ok, _} = propose(w, record(@id))
    assert {:ok, _} = revise(w, record(@id, %{"title" => "New title"}))
  end

  test "refuses revising an accepted record", %{writer: w} do
    :ok = standing!(w, record(@id))

    assert {:refused,
            [%{rule: "revise_only_proposed", rows: [%{"record" => @id, "status" => "Accepted"}]}]} =
             revise(w, record(@id))
  end

  test "refuses revising a rejected, withdrawn or retired record", %{writer: w} do
    for {op, n} <- [{"reject", "a"}, {"withdraw", "b"}] do
      id = "UL-20261015-jvr#{n}"
      {:ok, _} = propose(w, record(id))
      {:ok, _} = Writer.apply_change(w, [%{"op" => op, "id" => id}])
      assert ["revise_only_proposed"] == broken_rules(revise(w, record(id))), op
    end

    :ok = standing!(w, record("UL-20261015-jvrc"))

    {:ok, _} =
      Writer.apply_change(w, [
        %{"op" => "retire", "id" => "UL-20261015-jvrc", "reason" => "Gone."}
      ])

    assert ["revise_only_proposed"] == broken_rules(revise(w, record("UL-20261015-jvrc")))
  end

  test "refuses revising a record that does not exist", %{writer: w} do
    assert {:refused,
            [%{rule: "revise_only_proposed", rows: [%{"record" => @id, "status" => nil}]}]} =
             revise(w, record(@id))
  end
end
