defmodule RecsService.HandlesTest do
  use ExUnit.Case, async: true

  alias RecsService.Handles

  test "a handle is replaced wherever it stands whole in a text" do
    ids = %{"?1" => "UL-4", "?10" => "BR-2"}
    assert "UL-4 and BR-2, then (UL-4)." == Handles.replace("?1 and ?10, then (?1).", ids)
    assert "x?1y" == Handles.replace("x?1y", ids)
    assert "?1-b" == Handles.replace("?1-b", ids)
  end

  test "a handle is replaced inside an edge outside a block, and a bare handle stays as written" do
    ids = %{"?quote" => "UL-36"}
    text = "A ?quote, see [[?quote §2, §3]] and [[?quote]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src"

    assert "A ?quote, see [[UL-36 §2, §3]] and [[UL-36]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src" ==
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
    assert bound["title"] == "Uses UL-3"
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
