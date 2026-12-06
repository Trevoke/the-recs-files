defmodule RecsService.EdgeMovesTest do
  use ExUnit.Case, async: true

  alias RecsService.EdgeMoves

  @move %{"from" => "2", "to" => "UC-1", "edge_sections" => ["4"], "successor" => "UC-3", "sections" => ["5"]}
  defp rec(parts, fields \\ %{}), do: %{text: Enum.map_join(parts, "", fn {k, s} -> "#{k}. #{s}\n" end),
                                        parts: Enum.map(parts, fn {k, s} -> %{"key" => k, "text" => s} end), fields: fields}

  test "the edge is rewritten where the part that holds it cites it, in the text and the part" do
    {r, [%{key: "", offset: 34, cited: "[[UC-1 §4]]"}, %{key: "part:2", offset: 31, cited: "[[UC-1 §4]]"}]} =
      EdgeMoves.rewrite(rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}]), @move, ["2"])
    assert r.text == "2. A reserved book is refused, as [[UC-3 §5]] says.\n"
    assert [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}] = r.parts
  end

  test "each place the part cites it is rewritten" do
    {r, places} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]] and again [[UC-1 §4]]"}]), @move, ["2"])
    assert r.text == "2. [[UC-3 §5]] and again [[UC-3 §5]]\n"
    assert length(places) == 4
  end

  test "another part's edge to the same record is left" do
    {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), @move, ["2", "3"])
    assert r.text == "2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
  end

  test "an edge the whole record holds is rewritten outside the parts that hold their own" do
    {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), %{@move | "from" => nil}, ["2"])
    assert r.text == "2. [[UC-1 §4]]\n3. [[UC-3 §5]]\n"
  end

  test "an edge inside a block is no edge, and is left" do
    text = "#+begin_src lean\n[[UC-1 §4]]\n#+end_src\n"
    {r, []} = EdgeMoves.rewrite(%{text: text, parts: [], fields: %{}}, %{@move | "from" => nil}, [])
    assert r.text == text
  end

  test "the edge is matched by its sections, in any order, and only by them" do
    move = %{@move | "edge_sections" => ["4", "5"], "from" => nil}
    {r, _} = EdgeMoves.rewrite(%{text: "[[UC-1 §5, §4]] [[UC-1 §4]]", parts: [], fields: %{}}, move, [])
    assert r.text == "[[UC-3 §5]] [[UC-1 §4]]"
  end

  test "a field whose text holds the rewritten edge is rewritten with it" do
    text = "** Success guarantee\nAs [[UC-1 §4]] says.\n"
    {r, places} = EdgeMoves.rewrite(%{text: text, parts: [], fields: %{"success_guarantee" => "As [[UC-1 §4]] says."}}, %{@move | "from" => nil}, [])
    assert r.fields["success_guarantee"] == "As [[UC-3 §5]] says."
    assert Enum.any?(places, &(&1.key == "field:success_guarantee"))
  end

  test "a text that does not cite the edge is unchanged, with no place" do
    r = rec([{"2", "Nothing cited."}])
    assert {^r, []} = EdgeMoves.rewrite(r, @move, ["2"])
  end

  test "a field spanning two parts has only the citation the text rewrites rewritten" do
    base = rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}])
    {r, _} = EdgeMoves.rewrite(%{base | fields: %{"both" => base.text}}, @move, ["2", "3"])
    assert r.text == "2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
    assert r.fields["both"] == r.text
  end

  test "a field that is no span of the text raises" do
    assert_raise ArgumentError, fn ->
      EdgeMoves.rewrite(%{text: "[[UC-1 §4]]", parts: [], fields: %{"stray" => "[[UC-1 §4]] elsewhere"}}, %{@move | "from" => nil}, [])
    end
  end

  test "an offset counts characters, not bytes, of the text after the rewrite" do
    {r, [%{offset: 3, cited: "[[UC-1 §4]]"}]} =
      EdgeMoves.rewrite(%{text: "§§ [[UC-1 §4]]", parts: [], fields: %{}}, %{@move | "from" => nil}, [])
    assert r.text == "§§ [[UC-3 §5]]"
  end

  test "a field's citations are judged by the blocks of the text, not of the field" do
    text = "#+begin_src x\n[[UC-1 §4]]\n#+end_src\n"
    record = %{text: text, parts: [], fields: %{"cut" => "[[UC-1 §4]]\n#+end_src"}}
    assert {^record, []} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
  end

  test "a field that occurs twice in the text, decided differently, raises" do
    base = rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}])
    assert_raise ArgumentError, fn -> EdgeMoves.rewrite(%{base | fields: %{"twice" => "[[UC-1 §4]]"}}, @move, ["2", "3"]) end
  end

  test "a field that occurs twice in the text, decided alike, is rewritten" do
    record = %{text: "[[UC-1 §4]] [[UC-1 §4]]", parts: [], fields: %{"twice" => "[[UC-1 §4]]"}}
    {r, _} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
    assert r.fields["twice"] == "[[UC-3 §5]]"
  end

  test "an offset counts codepoints, a carriage return and line feed being two" do
    {_, [%{offset: 5}]} = EdgeMoves.rewrite(%{text: "a\r\nb [[UC-1 §4]]", parts: [], fields: %{}}, %{@move | "from" => nil}, [])
  end

  test "a part that is no span of the text raises" do
    assert_raise ArgumentError, fn ->
      EdgeMoves.rewrite(%{text: "x", parts: [%{"key" => "2", "text" => "absent"}], fields: %{}}, @move, ["2"])
    end
  end
end
