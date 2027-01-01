# BR-323: A proposal moves each standing record's edge to what it supersedes
defmodule RecsService.EdgeMovesTest do
  use ExUnit.Case, async: true

  alias RecsService.EdgeMoves

  @move %{"from" => "2", "to" => "UC-1", "edge_sections" => ["4"], "successor" => "UC-3", "sections" => ["5"]}
  defp rec(sections, fields \\ %{}), do: %{text: Enum.map_join(sections, "", fn {k, s} -> "#{k}. #{s}\n" end),
                                        sections: Enum.map(sections, fn {k, s} -> %{"key" => k, "text" => s} end), fields: fields}

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-191 §Decision: Keep a node for each move of an edge
  test "the edge is rewritten where the section that holds it cites it, in the text and the section" do
    {r, [%{key: "", offset: 34, cited: "[[UC-1 §4]]"}, %{key: "section:2", offset: 31, cited: "[[UC-1 §4]]"}]} =
      EdgeMoves.rewrite(rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}]), @move, ["2"])
    assert r.text == "2. A reserved book is refused, as [[UC-3 §5]] says.\n"
    assert [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}] = r.sections
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "each place the section cites it is rewritten" do
    {r, places} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]] and again [[UC-1 §4]]"}]), @move, ["2"])
    assert r.text == "2. [[UC-3 §5]] and again [[UC-3 §5]]\n"
    # ADR-191 §Decision: Keep a node for each move of an edge
    assert length(places) == 4
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-230: A proposal as sent to the service
  test "another section's edge to the same record is left" do
    {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), @move, ["2", "3"])
    assert r.text == "2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-230: A proposal as sent to the service
  test "an edge the whole record holds is rewritten outside the sections that hold their own" do
    {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), %{@move | "from" => nil}, ["2"])
    assert r.text == "2. [[UC-1 §4]]\n3. [[UC-3 §5]]\n"
  end

  # IO-107: A block in a record's text
  test "an edge inside a block is no edge, and is left" do
    text = "#+begin_src lean\n[[UC-1 §4]]\n#+end_src\n"
    {r, []} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{}}, %{@move | "from" => nil}, [])
    assert r.text == text
  end

  # BR-316: A file or object is read in any case or order only where this rule says
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-225: An edge in a record's text
  test "the edge is matched by its sections, in any order, and only by them" do
    move = %{@move | "edge_sections" => ["4", "5"], "from" => nil}
    {r, _} = EdgeMoves.rewrite(%{text: "[[UC-1 §5, §4]] [[UC-1 §4]]", sections: [], fields: %{}}, move, [])
    assert r.text == "[[UC-3 §5]] [[UC-1 §4]]"
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-216: The text of a use case
  test "a field whose text holds the rewritten edge is rewritten with it" do
    text = "** Success guarantee\nAs [[UC-1 §4]] says.\n"
    {r, places} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{"success_guarantee" => "As [[UC-1 §4]] says."}}, %{@move | "from" => nil}, [])
    assert r.fields["success_guarantee"] == "As [[UC-3 §5]] says."
    # ADR-191 §Decision: Keep a node for each move of an edge
    assert Enum.any?(places, &(&1.key == "field:success_guarantee"))
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "a text that does not cite the edge is unchanged, with no place" do
    r = rec([{"2", "Nothing cited."}])
    assert {^r, []} = EdgeMoves.rewrite(r, @move, ["2"])
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-216: The text of a use case
  test "a field spanning two sections has only the citation the text rewrites rewritten" do
    base = rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}])
    {r, _} = EdgeMoves.rewrite(%{base | text: "** Scope\n" <> base.text, fields: %{"scope" => "2. [[UC-1 §4]] 3. [[UC-1 §4]]"}}, @move, ["2", "3"])
    assert r.text == "** Scope\n2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
    assert r.fields["scope"] == "2. [[UC-3 §5]] 3. [[UC-1 §4]]"
  end

  test "an offset counts characters, not bytes, of the text after the rewrite" do
    {r, [%{offset: 3, cited: "[[UC-1 §4]]"}]} =
      EdgeMoves.rewrite(%{text: "§§ [[UC-1 §4]]", sections: [], fields: %{}}, %{@move | "from" => nil}, [])
    # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
    assert r.text == "§§ [[UC-3 §5]]"
  end

  # IO-107: A block in a record's text
  # IO-216: The text of a use case
  test "a field's citations are judged by the blocks of the text, not of the field" do
    text = "** Scope\n#+begin_src x\n[[UC-1 §4]]\n#+end_src\n"
    record = %{text: text, sections: [], fields: %{"scope" => "#+begin_src x [[UC-1 §4]] #+end_src"}}
    assert {^record, []} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
  end

  # IO-216: The text of a use case
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "a field that occurs twice in the text, decided differently, is rewritten as its own place in the text is" do
    step = rec([{"2", "As [[UC-1 §4]] says."}])

    for {text, place} <- [
          {"** Primary actor\n[[UC-1 §4]]\n** Main success scenario\n" <> step.text, "before"},
          {"** Main success scenario\n" <> step.text <> "** Primary actor\n[[UC-1 §4]]\n", "after"}
        ] do
      before = %{step | text: text, fields: %{"actor" => "[[UC-1 §4]]"}}

      {whole, _} = EdgeMoves.rewrite(before, %{@move | "from" => nil}, ["2"])
      assert {whole.fields, whole.sections} == {%{"actor" => "[[UC-3 §5]]"}, before.sections}, "the whole record's edge moved, the field #{place} the step is rewritten, and the step is not"
      assert whole.text == String.replace(text, "actor\n[[UC-1 §4]]", "actor\n[[UC-3 §5]]"), "the text is rewritten under the field's heading alone"

      {section, _} = EdgeMoves.rewrite(before, @move, ["2"], true)
      assert {section.fields, section.sections} == {before.fields, [%{"key" => "2", "text" => "As [[UC-3 §5]] says."}]}, "the step's edge moved, the step is rewritten, and the field #{place} it is not"
      assert section.text == String.replace(text, "2. As [[UC-1 §4]]", "2. As [[UC-3 §5]]"), "the text is rewritten in the step alone"
    end
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # IO-216: The text of a use case
  test "a field that occurs twice in the text, decided alike, is rewritten" do
    record = %{text: "** Scope\n[[UC-1 §4]]\n** Trigger\n[[UC-1 §4]]\n", sections: [], fields: %{"scope" => "[[UC-1 §4]]"}}
    {r, _} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
    assert r.fields["scope"] == "[[UC-3 §5]]"
  end

  # docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org: String.length counts a carriage return and line feed as one character, and String.to_charlist gives two
  test "an offset counts codepoints, a carriage return and line feed being two" do
    {_, [%{offset: 5}]} = EdgeMoves.rewrite(%{text: "a\r\nb [[UC-1 §4]]", sections: [], fields: %{}}, %{@move | "from" => nil}, [])
  end

  @whole %{@move | "from" => nil}

  # IO-216: The text of a use case
  test "a two-line field whose citation is on the second line is rewritten with the text" do
    before = %{text: "** Success guarantee\nIt is kept,\nas [[UC-1 §4]] says.\n", sections: [], fields: %{"success_guarantee" => "It is kept, as [[UC-1 §4]] says."}}
    {now, places} = EdgeMoves.rewrite(before, @whole, [])
    assert now.text == "** Success guarantee\nIt is kept,\nas [[UC-3 §5]] says.\n"
    assert now.fields["success_guarantee"] == "It is kept, as [[UC-3 §5]] says."
    assert Enum.any?(places, &(&1.key == "field:success_guarantee"))
  end

  # IO-216: The text of a use case
  test "a field whose text has backquotes taken out is rewritten with the text" do
    before = %{text: "** Scope\nThe `lib` as [[UC-1 §4]] says.\n", sections: [], fields: %{"scope" => "The lib as [[UC-1 §4]] says."}}
    {now, _} = EdgeMoves.rewrite(before, @whole, [])
    assert now.fields["scope"] == "The lib as [[UC-3 §5]] says."
    assert now.text == "** Scope\nThe `lib` as [[UC-3 §5]] says.\n"
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "a field that cites nothing of the edge and is not found is left alone" do
    record = %{text: "** Scope\nThe library.\n", sections: [], fields: %{"scope" => "somewhere else"}}
    assert {^record, []} = EdgeMoves.rewrite(record, @whole, [])
  end

  # IO-216: The text of a use case
  test "a field that cites the edge and is not found raises" do
    record = %{text: "** Scope\n[[UC-1 §4]]\n", sections: [], fields: %{"scope" => "elsewhere [[UC-1 §4]]"}}
    assert_raise ArgumentError, fn -> EdgeMoves.rewrite(record, @whole, []) end
  end

  # IO-216: The text of a use case
  test "a field whose citations of the edge are not those of its body in the text raises" do
    for {said, text, scope} <- [
          {"cites it once where its body does twice", "** Scope\n[[UC-1 §4]] and [[UC-1 §4]]\n", "[[UC-1 §4]]"},
          {"cites it twice where its body does once", "** Scope\n[[UC-1 §4]]\n", "[[UC-1 §4]] and [[UC-1 §4]]"},
          {"cites it where its body does not", "** Scope\nThe library.\n** Trigger\n[[UC-1 §4]]\n", "[[UC-1 §4]]"},
          {"does not cite it where its body does", "** Scope\n[[UC-1 §4]]\n", "The library."},
          {"cites it, its heading not in the text", "[[UC-1 §4]]\n", "[[UC-1 §4]]"},
          {"cites it, its heading only in a block of the text", "#+begin_example\n** Scope\n[[UC-1 §4]]\n#+end_example\n", "[[UC-1 §4]]"}
        ] do
      assert_raise ArgumentError, "a field is the body of its section in the record's text, as its form gives it", fn ->
        flunk("a field that #{said} is rewritten: #{inspect(EdgeMoves.rewrite(%{text: text, sections: [], fields: %{"scope" => scope}}, @whole, []))}")
      end
    end
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "the fields found through their form are turned back with the text" do
    before = %{
      text: "** Scope\nThe `lib`,\nas [[UC-1 §4]] says.\n",
      sections: [],
      fields: %{"scope" => "The lib, as [[UC-1 §4]] says."}
    }

    {now, places} = EdgeMoves.rewrite(before, @whole, [])
    move = %{hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], places) | "from" => nil}
    {_, back} = EdgeMoves.undo([%{"to" => "UC-3", "rel" => "CITES", "sections" => ["5"], "from" => nil}], now, [move], "2026-12-06T00:00:00Z")
    assert back == before
  end

  defp hist(at, order, to, es, succ, s, places \\ []),
    do: %{"at" => at, "order" => order, "rel" => "CITES", "from" => "2", "to" => to, "edge_sections" => es, "successor" => succ, "sections" => s,
          "keys" => Enum.map(places, & &1.key), "offsets" => Enum.map(places, & &1.offset), "cited" => Enum.map(places, & &1.cited)}
  @edge %{"to" => "UC-3", "rel" => "CITES", "sections" => ["5"], "from" => "2"}
  @plain %{text: "", sections: [], fields: %{}}

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "read as of before the move, the edge names what it named" do
    {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-06T00:00:00Z")
    assert %{"to" => "UC-1", "sections" => ["4"]} = e
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "a move at or before the version read is kept" do
    {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-07T10:00:00Z")
    assert e == @edge

    {[later], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-08T10:00:00Z")
    assert later == @edge, "read as of a version after the move, the edge names what the move gave it, and is not #{inspect(later)}"
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "two moves of one edge are undone latest first" do
    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"]), hist("2026-12-08T10:00:00Z", 0, "UC-3", ["5"], "UC-5", ["2"])]
    edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
    assert {[%{"to" => "UC-3"}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-07T12:00:00Z")
    assert {[%{"to" => "UC-1"}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-06T00:00:00Z")
  end

  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "edges that came to be one, and then one with another, are each as they stood at each version" do
    moves = [
      hist("2026-12-07T10:00:00Z", 0, "UC-1", ["3"], "UC-3", ["5", "6"]),
      hist("2026-12-07T10:00:00Z", 1, "UC-1", ["4"], "UC-3", ["6", "5"]),
      hist("2026-12-07T10:00:00Z", 2, "UC-1", ["7"], "UC-3", ["8"]),
      hist("2026-12-08T10:00:00Z", 0, "UC-3", ["5", "6"], "UC-5", ["2"]),
      hist("2026-12-08T10:00:00Z", 1, "UC-3", ["8"], "UC-5", ["2"])
    ]

    stood = fn at ->
      {edges, _} = EdgeMoves.undo([%{@edge | "to" => "UC-5", "sections" => ["2"]}], @plain, moves, at)
      edges |> Enum.map(&{&1["to"], &1["sections"]}) |> Enum.sort()
    end

    assert stood.("2026-12-08T10:00:00Z") == [{"UC-5", ["2"]}]
    assert stood.("2026-12-07T10:00:00Z") == [{"UC-3", ["5", "6"]}, {"UC-3", ["8"]}]
    assert stood.("2026-12-06T00:00:00Z") == [{"UC-1", ["3"]}, {"UC-1", ["4"]}, {"UC-1", ["7"]}]
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "the text is turned back where the move rewrote it" do
    before = rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}])
    {now, places} = EdgeMoves.rewrite(before, @move, ["2"])
    {_, back} = EdgeMoves.undo([@edge], now, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], places)], "2026-12-06T00:00:00Z")
    assert back == before
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "two moves at one version are undone in reverse order" do
    before = rec([{"2", "[[UC-1 §4]] [[UC-2 §1]]"}])
    m2 = %{@move | "to" => "UC-2", "edge_sections" => ["1"], "successor" => "UC-4", "sections" => []}
    {mid, p1} = EdgeMoves.rewrite(before, @move, ["2"])
    {now, p2} = EdgeMoves.rewrite(mid, m2, ["2"])
    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], p1), hist("2026-12-07T10:00:00Z", 1, "UC-2", ["1"], "UC-4", [], p2)]
    assert {_, ^before} = EdgeMoves.undo([], now, moves, "2026-12-06T00:00:00Z")

    before = rec([{"2", "[[UC-1 §4]] [[UC-1 §4]] [[UC-1 §4]] [[UC-4]] [[UC-2 §1]]"}])
    {mid, p1} = EdgeMoves.rewrite(before, %{@move | "sections" => []}, ["2"])
    {now, p2} = EdgeMoves.rewrite(mid, m2, ["2"])
    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", [], p1), hist("2026-12-07T10:00:00Z", 1, "UC-2", ["1"], "UC-4", [], p2)]
    {_, back} = EdgeMoves.undo([], now, moves, "2026-12-06T00:00:00Z")
    assert back == before, "the text is read back as it stood before two moves that change its length, and not as #{inspect(back.text)}"

    {_, back} = EdgeMoves.undo([], now, Enum.reverse(moves), "2026-12-06T00:00:00Z")
    assert back == before, "the text is read back as it stood, whichever of the two moves is given first, and not as #{inspect(back.text)}"
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "an edge no move touches is as it stands" do
    other = %{@edge | "to" => "UC-9"}
    assert {[^other], _} = EdgeMoves.undo([other], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-06T00:00:00Z")
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  test "versions whose fractions differ in width are compared as instants" do
    moves = [hist("2026-12-07T10:00:00.5Z", 0, "UC-1", ["4"], "UC-3", ["5"]), hist("2026-12-07T10:00:00.500000001Z", 0, "UC-3", ["5"], "UC-5", ["2"])]
    edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
    assert {[%{"to" => "UC-3", "sections" => ["5"]}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-07T10:00:00.5Z")
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "multibyte text, and a field spanning two sections, are restored exactly" do
    base = rec([{"2", "é§ [[UC-1 §4]] 日本"}, {"3", "😀 [[UC-1 §4]]"}])
    before = %{base | text: "** Scope\n" <> base.text, fields: %{"scope" => "2. é§ [[UC-1 §4]] 日本 3. 😀 [[UC-1 §4]]"}}
    {now, places} = EdgeMoves.rewrite(before, @move, ["2", "3"])
    # IO-216: The text of a use case
    assert now.fields["scope"] == "2. é§ [[UC-3 §5]] 日本 3. 😀 [[UC-1 §4]]"
    {_, back} = EdgeMoves.undo([@edge], now, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], places)], "2026-12-06T00:00:00Z")
    assert back == before
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "a chain of two moves across two versions is undone with the text, one version at a time" do
    before = rec([{"2", "as [[UC-1 §4]] says"}])
    m2 = %{@move | "to" => "UC-3", "edge_sections" => ["5"], "successor" => "UC-5", "sections" => ["2"]}
    {mid, p1} = EdgeMoves.rewrite(before, @move, ["2"])
    {now, p2} = EdgeMoves.rewrite(mid, m2, ["2"])
    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], p1), hist("2026-12-08T10:00:00Z", 0, "UC-3", ["5"], "UC-5", ["2"], p2)]
    edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
    assert {[%{"to" => "UC-3", "sections" => ["5"]}], ^mid} = EdgeMoves.undo([edge], now, moves, "2026-12-07T12:00:00Z")
    assert {[%{"to" => "UC-1", "sections" => ["4"]}], ^before} = EdgeMoves.undo([edge], now, moves, "2026-12-06T00:00:00Z")
  end

  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "an imports edge's citation in the line before the block is rewritten to the successor, and read as of before the move it is as it was" do
    text = "[[ADR-81 §Decision]], [[DD-1]], [[DD-4]]\n#+begin_src lean\n/-- A. -/\nstructure A where\n  x : Nat\n#+end_src\n"
    before = %{text: text, sections: [], fields: %{}}
    move = %{"from" => nil, "rel" => "IMPORTS", "to" => "DD-1", "edge_sections" => [], "successor" => "DD-3", "sections" => []}

    {now, places} = EdgeMoves.rewrite(before, move, [])
    assert now.text == String.replace(text, "[[DD-1]]", "[[DD-3]]")
    assert [%{key: "", offset: 22, cited: "[[DD-1]]"}] = places

    hist = %{"at" => "2026-12-07T10:00:00Z", "order" => 0, "rel" => "IMPORTS", "from" => nil, "to" => "DD-1", "edge_sections" => [], "successor" => "DD-3", "sections" => [],
             "keys" => [""], "offsets" => [22], "cited" => ["[[DD-1]]"]}
    edge = %{"to" => "DD-3", "rel" => "IMPORTS", "sections" => [], "from" => nil}
    assert {[%{"to" => "DD-1"}], ^before} = EdgeMoves.undo([edge], now, [hist], "2026-12-06T00:00:00Z")
  end

  # IO-107: A block in a record's text
  test "a citation inside a block is left as written" do
    text = "#+begin_src lean\n[[DD-1]]\n#+end_src\n"
    move = %{"from" => nil, "rel" => "IMPORTS", "to" => "DD-1", "edge_sections" => [], "successor" => "DD-3", "sections" => []}
    record = %{text: text, sections: [], fields: %{}}
    assert {^record, []} = EdgeMoves.rewrite(record, move, [])
  end

  @uses %{"from" => nil, "rel" => "USES", "to" => "UL-13", "edge_sections" => [], "successor" => "UL-130", "sections" => []}

  # IO-225: An edge in a record's text
  # ADR-221 §Consequences: Write each edge in a record's text with no record name
  test "a uses edge's described citation is rewritten to the successor, its words kept, and a cited edge to the same record is left" do
    text = "The library [[UL-13][lent]] the book; a [[UL-13][loan]] lasts as [[UL-13]] says.\n"
    {r, places} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{}}, @uses, [])
    assert r.text == "The library [[UL-130][lent]] the book; a [[UL-130][loan]] lasts as [[UL-13]] says.\n"
    assert [%{cited: "[[UL-13][lent]]", offset: 12}, %{cited: "[[UL-13][loan]]", offset: 41}] = places
  end

  # IO-225: An edge in a record's text
  test "a cites edge's move leaves a described citation of the same record, and a uses edge's move leaves a cited one" do
    text = "As [[UL-13]] says, the library [[UL-13][lent]] it.\n"
    record = %{text: text, sections: [], fields: %{}}
    cites = %{@uses | "rel" => "CITES"}
    {r, _} = EdgeMoves.rewrite(record, cites, [])
    assert r.text == "As [[UL-130]] says, the library [[UL-13][lent]] it.\n"
    {r, _} = EdgeMoves.rewrite(record, @uses, [])
    assert r.text == "As [[UL-13]] says, the library [[UL-130][lent]] it.\n"
  end

  # IO-225: An edge in a record's text
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "a section's edge moved beside a whole-record edge of the same record leaves the citation outside the sections" do
    record = rec([{"2", "see [[UC-1 §4]] here"}])
    record = %{record | text: "Intro [[UC-1 §4]].\n" <> record.text}
    move = Map.put(@move, "rel", "CITES")
    {r, _} = EdgeMoves.rewrite(record, move, ["2"], true)
    assert r.text == "Intro [[UC-1 §4]].\n2. see [[UC-3 §5]] here\n"
    {r, _} = EdgeMoves.rewrite(record, move, ["2"], false)
    assert r.text == "Intro [[UC-3 §5]].\n2. see [[UC-3 §5]] here\n"
  end

  # IO-107: A block in a record's text
  test "a note block is no block, and an edge in it is read; a quote block ends at its own end line" do
    move = %{"from" => nil, "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-3", "sections" => []}
    {r, _} = EdgeMoves.rewrite(%{text: "#+begin_note\n[[UC-1]]\n#+end_note\n", sections: [], fields: %{}}, move, [])
    assert r.text == "#+begin_note\n[[UC-3]]\n#+end_note\n"
    text = "#+begin_quote\n[[UC-1]]\n#+end_example\n[[UC-1]]\n#+end_quote\n[[UC-1]]\n"
    {r, _} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{}}, move, [])
    assert r.text == "#+begin_quote\n[[UC-1]]\n#+end_example\n[[UC-1]]\n#+end_quote\n[[UC-3]]\n"
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # IO-225: An edge in a record's text
  test "a uses edge's move rewrites a citation with no words where the record holds no edge of another kind to the UL term" do
    text = "As [[UL-13]] says, the library [[UL-13][lent]] it.\n"
    {r, places} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{}}, @uses, [], false, [])
    assert r.text == "As [[UL-130]] says, the library [[UL-130][lent]] it.\n"
    # ADR-191 §Consequences: Keep a node for each move of an edge
    assert Enum.map(places, & &1.cited) == ["[[UL-13]]", "[[UL-13][lent]]"]
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # IO-225: An edge in a record's text
  test "a cites edge's move rewrites a citation with words where the record holds no uses or calls edge to the UL term, and keeps its words" do
    text = "As [[UL-13]] says, the library [[UL-13][lent]] it.\n"
    {r, _} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{}}, %{@uses | "rel" => "CITES"}, [], false, [])
    assert r.text == "As [[UL-130]] says, the library [[UL-130][lent]] it.\n"
  end

  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  # BR-279: A proposed record's text cites the sections its edges mean
  test "a citation of the other form is left where an edge of the other kind is the one that place means" do
    text = "1. As [[UL-13]].\n2. As [[UL-13]].\nOutside [[UL-13]].\n"
    record = %{text: text, sections: [%{"key" => "1", "text" => "As [[UL-13]]."}, %{"key" => "2", "text" => "As [[UL-13]]."}], fields: %{}}
    {r, _} = EdgeMoves.rewrite(record, %{@uses | "from" => "2"}, ["1", "2"], false, ["1"])
    assert r.text == "1. As [[UL-13]].\n2. As [[UL-130]].\nOutside [[UL-13]].\n"
    {r, _} = EdgeMoves.rewrite(record, %{@uses | "from" => "2"}, ["1", "2"], false, [])
    assert r.text == "1. As [[UL-13]].\n2. As [[UL-130]].\nOutside [[UL-130]].\n"
  end

  # BR-279: A proposed record's text cites the sections its edges mean
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "a section's edge leaves a citation outside every section to the whole record's edge of the other kind, which takes it" do
    text = "See [[UC-1]].\n2. As [[UC-1]] says.\n"
    record = %{text: text, sections: [%{"key" => "2", "text" => "As [[UC-1]] says."}], fields: %{}}
    cites = %{"from" => "2", "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-3", "sections" => ["7"]}
    {r, _} = EdgeMoves.rewrite(record, cites, ["2"], false, [nil])
    assert r.text == "See [[UC-1]].\n2. As [[UC-3 §7]] says.\n"
    calls = %{"from" => nil, "rel" => "CALLS", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-3", "sections" => []}
    {r, _} = EdgeMoves.rewrite(record, calls, ["2"], true, ["2"])
    assert r.text == "See [[UC-3]].\n2. As [[UC-1]] says.\n"
  end

  # IO-181 §section: The text of an I/O record
  defp io(entries, sections),
    do: %{text: Enum.map_join(entries, &(&1 <> "\n")), sections: Enum.map(sections, fn {k, s} -> %{"key" => k, "text" => s} end), fields: %{}}

  @cites %{"from" => nil, "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-3", "sections" => []}

  # IO-181 §section: The text of an I/O record
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "the sections an entry of two or three keys gives, each with one text, are one place of the text, and each is rewritten" do
    for keys <- [~w(first last), ~w(handle kind text)] do
      record = io(["- #{Enum.join(keys, ", ")}: As [[UC-1]] gives."], Enum.map(keys, &{&1, "As [[UC-1]] gives."}))
      {r, places} = EdgeMoves.rewrite(record, @cites, [])
      assert r.text == "- #{Enum.join(keys, ", ")}: As [[UC-3]] gives.\n"
      assert Enum.map(r.sections, & &1["text"]) == Enum.map(keys, fn _ -> "As [[UC-3]] gives." end)
      # ADR-191 §Consequences: Keep a node for each move of an edge
      assert Enum.map(places, & &1.key) == ["" | Enum.map(keys, &("section:" <> &1))]
    end
  end

  # IO-181 §section: The text of an I/O record
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "a move held by one key of an entry rewrites the entry's one text, and the text of each of its sections" do
    record = io(["- first, last: As [[UC-1]] gives."], [{"first", "As [[UC-1]] gives."}, {"last", "As [[UC-1]] gives."}])
    {r, _} = EdgeMoves.rewrite(record, %{@cites | "from" => "last"}, ["last"])
    assert r.text == "- first, last: As [[UC-3]] gives.\n"
    assert Enum.map(r.sections, & &1["text"]) == ["As [[UC-3]] gives.", "As [[UC-3]] gives."]
  end

  # IO-181 §section: The text of an I/O record
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "two entries with one text are two places, and a section's move rewrites its own alone" do
    record = io(["- first: As [[UC-1]] gives.", "- last: As [[UC-1]] gives."], [{"first", "As [[UC-1]] gives."}, {"last", "As [[UC-1]] gives."}])
    {r, _} = EdgeMoves.rewrite(record, %{@cites | "from" => "last"}, ["first", "last"])
    assert r.text == "- first: As [[UC-1]] gives.\n- last: As [[UC-3]] gives.\n"
    assert Enum.map(r.sections, & &1["text"]) == ["As [[UC-1]] gives.", "As [[UC-3]] gives."]
  end

  # IO-181 §section: The text of an I/O record
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "an entry's second key keeps the entry's place where a later entry ends with the same words" do
    record = io(["- [[UL-9][due date]], day: As [[UC-1]] gives.", "- c: More. As [[UC-1]] gives."],
                [{"due-date", "As [[UC-1]] gives."}, {"day", "As [[UC-1]] gives."}, {"c", "More. As [[UC-1]] gives."}])
    {r, _} = EdgeMoves.rewrite(record, %{@cites | "from" => "c"}, ["c"])
    assert r.text == "- [[UL-9][due date]], day: As [[UC-1]] gives.\n- c: More. As [[UC-3]] gives.\n"
    assert Enum.map(r.sections, & &1["text"]) == ["As [[UC-1]] gives.", "As [[UC-1]] gives.", "More. As [[UC-3]] gives."]
  end

  # IO-181 §section: The text of an I/O record
  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
  test "an entry whose whole text stands in the prose before it too is found on its own line, and its move leaves the prose to the whole record's edge" do
    prose = "The day is written. As [[UC-1]] gives."

    for {line, keys} <- [{"- day: As [[UC-1]] gives.", ["day"]}, {"- [[UL-9][due date]], day: As [[UC-1]] gives.", ["due-date", "day"]}, {"- day:  As [[UC-1]] gives.", ["day"]}] do
      record = io([prose, "", line, "- last: As [[UC-1]] gives."], Enum.map(keys ++ ["last"], &{&1, "As [[UC-1]] gives."}))
      {r, _} = EdgeMoves.rewrite(record, %{@cites | "from" => "day"}, ["day"], true)

      assert r.text == "#{prose}\n\n#{String.replace(line, "UC-1", "UC-3")}\n- last: As [[UC-1]] gives.\n", "the move of day in #{inspect(line)} rewrites its own line"
    end
  end

  # BR-279: A proposed record's text cites the sections its edges mean
  # IO-181 §section: The text of an I/O record
  test "brackets gives no citation outside every section where an entry of two keys is followed by one ending with the same words" do
    text = "- first, last: As [[UC-1]] gives.\n- c: See [[UC-2]]. As [[UC-1]] gives.\n"
    sections = [%{"key" => "first", "text" => "As [[UC-1]] gives."}, %{"key" => "last", "text" => "As [[UC-1]] gives."}, %{"key" => "c", "text" => "See [[UC-2]]. As [[UC-1]] gives."}]

    assert %{"id" => "IO-2", "text" => text, "sections" => sections} |> EdgeMoves.brackets() |> Enum.map(& &1["section"]) == ["first", "last", "c", "c"],
           "each citation is given with its section, and none with no section"
  end

  # IO-225: An edge in a record's text
  test "a described citation is not the edge of a move that names sections" do
    text = "The library [[UL-13][lent]] it.\n"
    record = %{text: text, sections: [], fields: %{}}
    assert {^record, []} = EdgeMoves.rewrite(record, %{@uses | "edge_sections" => ["2"]}, [])
  end

  # IO-225: An edge in a record's text
  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
  test "a calls edge's described citation in a step is rewritten in the text and the section" do
    move = %{"from" => "3", "rel" => "CALLS", "to" => "UC-30", "edge_sections" => [], "successor" => "UC-31", "sections" => []}
    {r, _} = EdgeMoves.rewrite(rec([{"3", "The agent [[UC-30][validates the proposal against the standing records]]."}]), move, ["3"])
    assert r.text == "3. The agent [[UC-31][validates the proposal against the standing records]].\n"
    assert [%{"text" => "The agent [[UC-31][validates the proposal against the standing records]]."}] = r.sections
  end

  # ADR-191 §Consequences: Keep a node for each move of an edge
  # IO-225: An edge in a record's text
  test "a described citation rewritten by a move is read as of before it as it was" do
    text = "The library [[UL-9][lent]] the book, as [[UL-9][lent]] says.\n"
    before = %{text: text, sections: [], fields: %{}}
    move = %{@uses | "to" => "UL-9", "successor" => "UL-21"}
    {now, places} = EdgeMoves.rewrite(before, move, [])
    assert now.text == "The library [[UL-21][lent]] the book, as [[UL-21][lent]] says.\n"

    hist =
      Map.merge(move, %{
        "at" => "2026-12-07T10:00:00Z",
        "order" => 0,
        "keys" => Enum.map(places, & &1.key),
        "offsets" => Enum.map(places, & &1.offset),
        "cited" => Enum.map(places, & &1.cited)
      })

    edge = %{"to" => "UL-21", "rel" => "USES", "sections" => [], "from" => nil}
    assert {[%{"to" => "UL-9"}], ^before} = EdgeMoves.undo([edge], now, [hist], "2026-12-06T00:00:00Z")
  end

  # BR-307 §5: A proposed record's text cites only records it has an edge to
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  test "brackets gives the record each double bracket outside a block names, in either form, the first time it is named" do
    text = "A [[UL-36][quote]] and [[UC-84 §2b1]], [[UL-36]] again.\n#+begin_example\n[[UL-99][x]]\n#+end_example\n"
    record = %{"id" => "X-1", "text" => text, "sections" => []}
    assert ["UL-36", "UC-84"] == record |> EdgeMoves.brackets() |> Enum.map(& &1["cited"]) |> Enum.uniq()
  end

  # BR-316: A file or object is read in any case or order only where this rule says
  # IO-231: A handle or an identifier in a file
  test "brackets gives the record a bracket names by a handle in the form a file gives it or by an identifier, and no other" do
    text = "[[?expiry]] [[EX-20261203-tjhx]] [[ex-5]] [[?Expiry]] [[EXAMPL-5]] [[EX-20261203-TJHX]] [[EX-12]]\n"
    record = %{"id" => "X-1", "text" => text, "sections" => []}
    assert ["?expiry", "EX-12"] == record |> EdgeMoves.brackets() |> Enum.map(& &1["cited"]) |> Enum.uniq()
  end

  # BR-307 §5: A proposed record's text cites only records it has an edge to
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  test "each bracket outside a block is given once, with the section that holds it, whether it has words and the sections it cites" do
    record = %{"id" => "UC-5", "text" => "A [[UL-2][loan]] ends.\n1. Ola [[UC-1][renews the loan]].\n2. See [[UL-3]], as [[BR-4 §1][the rule]] says.\n#+begin_example\n[[UL-4][x]]\n#+end_example\n",
               "sections" => [%{"key" => "1", "text" => "Ola [[UC-1][renews the loan]]."}, %{"key" => "2", "text" => "See [[UL-3]], as [[BR-4 §1][the rule]] says."}]}

    # BR-315 §2: A proposed record's text cites a record with no words of its own
    # BR-315: A proposed record's text cites a record with no words of its own
    # IO-225: An edge in a record's text
    assert EdgeMoves.brackets(record) == [
             %{"record" => "UC-5", "cited" => "UL-2", "section" => nil, "described" => true, "cited_sections" => []},
             %{"record" => "UC-5", "cited" => "UC-1", "section" => "1", "described" => true, "cited_sections" => []},
             %{"record" => "UC-5", "cited" => "UL-3", "section" => "2", "described" => false, "cited_sections" => []},
             %{"record" => "UC-5", "cited" => "BR-4", "section" => "2", "described" => true, "cited_sections" => ["1"]}
           ],
           "each bracket outside a block is given once: outside every section with no section, in a section with its key, a citation of sections with words as having words and with the sections it cites"
  end

  # BR-279 §4: A proposed record's text cites the sections its edges mean
  # IO-225: An edge in a record's text
  test "a citation of two sections is given with both, and apart from a citation of one of them" do
    record = %{"id" => "UI-2", "text" => "See [[ADR-4 §Decision, §Consequences]] and [[ADR-4 §Decision]].\n", "sections" => []}

    assert record |> EdgeMoves.brackets() |> Enum.map(& &1["cited_sections"]) == [["Decision", "Consequences"], ["Decision"]],
           "the first citation is given with Decision and Consequences, the second with Decision alone"
  end

  # BR-307 §5: A proposed record's text cites only records it has an edge to
  # IO-107: A block in a record's text
  test "a bracket inside a section's block is not given for that section" do
    record = %{"id" => "UI-2", "text" => "t", "sections" => [%{"key" => "Context", "text" => "#+begin_src\n[[UL-4][x]]\n#+end_src\n"}]}
    assert EdgeMoves.brackets(record) == []
  end

  # BR-307: A proposed record's text cites only records it has an edge to
  # IO-225: An edge in a record's text
  test "a bracket naming no record or handle is not given" do
    record = %{"id" => "UL-9", "text" => "Read [[file:docs/x.org::*H][the heading]] and [[?quote][a quote]].\n", "sections" => []}
    assert [%{"cited" => "?quote", "described" => true}] = EdgeMoves.brackets(record)
  end
end
