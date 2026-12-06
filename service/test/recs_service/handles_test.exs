defmodule RecsService.HandlesTest do
  use ExUnit.Case, async: true

  alias RecsService.Handles

  test "a handle is replaced inside an edge outside a block, and a bare handle stays as written" do
    ids = %{"?quote" => "UL-36"}
    text = "A ?quote, see [[?quote §2, §3]] and [[?quote]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src"

    assert "A ?quote, see [[UL-36 §2, §3]] and [[UL-36]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src" ==
             Handles.replace_edges(text, ids)
  end

  # IO-31: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered
  test "a handle is replaced in an import line of a lean block, and nowhere else in a block" do
    ids = %{"?dd-17" => "DD-9"}
    text = "#+begin_src lean\nimport «?dd-17»\nimport «DD-5»\n/-- See ?dd-17 «?dd-17». -/\n#+end_src\nimport «?dd-17»\n#+begin_src json\nimport «?dd-17»\n#+end_src\n"

    assert "#+begin_src lean\nimport «DD-9»\nimport «DD-5»\n/-- See ?dd-17 «?dd-17». -/\n#+end_src\nimport «?dd-17»\n#+begin_src json\nimport «?dd-17»\n#+end_src\n" ==
             Handles.replace_edges(text, ids)
  end

  test "a record is bound: its identifier, text, fields, parts, citations and supersessions" do
    record = %{
      "handle" => "?r", "id" => nil, "kind" => "BR", "title" => "Uses ?t", "text" => "See [[?t]], not ?t.",
      "fields" => %{"used_by" => "[[?t §2]]", "list" => ["[[?t]]"]},
      "parts" => [%{"kind" => "Example", "key" => "1", "text" => "[[?t]] here", "order" => 0, "stakeholder" => nil}],
      "cites" => [%{"from" => nil, "to" => "?t", "part" => nil, "rel" => "USES", "sections" => []}],
      "supersedes" => ["?t", "BR-1"]
    }

    bound = Handles.bind(record, %{"?r" => "BR-7", "?t" => "UL-3"})
    assert bound["id"] == "BR-7"
    assert bound["title"] == "Uses ?t"
    assert bound["text"] == "See [[UL-3]], not ?t."
    assert bound["fields"] == %{"used_by" => "[[UL-3 §2]]", "list" => ["[[UL-3]]"]}
    assert [%{"text" => "[[UL-3]] here"}] = bound["parts"]
    assert [%{"from" => "BR-7", "to" => "UL-3"}] = bound["cites"]
    assert bound["supersedes"] == ["UL-3", "BR-1"]
  end

  test "a record named by its identifier keeps it" do
    record = %{"handle" => nil, "id" => "UL-3", "title" => "t", "text" => "[[?n]]", "fields" => %{}, "parts" => [],
               "cites" => [%{"from" => "UL-3", "to" => "?n", "part" => nil, "rel" => "CITES", "sections" => []}],
               "supersedes" => []}

    bound = Handles.bind(record, %{"?n" => "UL-4"})
    assert {bound["id"], bound["text"], hd(bound["cites"])["to"]} == {"UL-3", "[[UL-4]]", "UL-4"}
  end
end
