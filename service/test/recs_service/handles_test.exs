defmodule RecsService.HandlesTest do
  use ExUnit.Case, async: true

  alias RecsService.Handles

  # BR-318 §1, §2: An identifier takes the place of a handle only inside an edge
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a handle is replaced inside an edge outside a block, and a bare handle stays as written" do
    ids = %{"?quote" => "UL-36"}
    text = "A ?quote, see [[?quote §2, §3]] and [[?quote]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src"

    assert "A ?quote, see [[UL-36 §2, §3]] and [[UL-36]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src" ==
             Handles.replace_edges(text, ids)
  end

  # BR-318 §1, §2: An identifier takes the place of a handle only inside an edge
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # IO-232: A record in a file
  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a handle in a described edge is replaced and its description kept, a handle in the description and in a block left" do
    ids = %{"?quote" => "UL-36"}
    text = "A [[?quote][quote]] or [[?quote][the ?quote]], and [[?quote §2][quote]].\n#+begin_example\n[[?quote][quote]]\n#+end_example"

    assert "A [[UL-36][quote]] or [[UL-36][the ?quote]], and [[?quote §2][quote]].\n#+begin_example\n[[?quote][quote]]\n#+end_example" ==
             Handles.replace_edges(text, ids)
  end

  # IO-225: An edge in a record's text
  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a described edge naming an identifier is left as written" do
    assert "[[UL-3][quote]]" == Handles.replace_edges("[[UL-3][quote]]", %{"?quote" => "UL-36"})
  end

  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a record is bound: its identifier, text, fields, sections, citations and supersessions" do
    record = %{
      "handle" => "?r", "id" => nil, "kind" => "BR", "title" => "Uses ?t", "text" => "See [[?t]], not ?t.",
      "fields" => %{"used_by" => "[[?t §2]]", "list" => ["[[?t]]"]},
      "sections" => [%{"kind" => "Example", "key" => "1", "text" => "[[?t]] here", "order" => 0, "stakeholder" => nil}],
      "cites" => [%{"from" => nil, "to" => "?t", "section" => nil, "rel" => "USES", "sections" => []}],
      "supersedes" => ["?t", "BR-1"]
    }

    bound = Handles.bind(record, %{"?r" => "BR-7", "?t" => "UL-3"})
    assert bound["id"] == "BR-7"
    assert bound["title"] == "Uses ?t"
    assert bound["text"] == "See [[UL-3]], not ?t."
    assert bound["fields"] == %{"used_by" => "[[UL-3 §2]]", "list" => ["[[UL-3]]"]}
    assert [%{"text" => "[[UL-3]] here"}] = bound["sections"]
    assert [%{"from" => "BR-7", "to" => "UL-3"}] = bound["cites"]
    assert bound["supersedes"] == ["UL-3", "BR-1"]
  end

  # IO-216: The text of a use case
  # IO-230 §fields: A proposal as sent to the service
  # BR-318: An identifier takes the place of a handle only inside an edge
  test "a use case's field has the identifiers its body in the text has, and the handles" do
    block = "#+begin_example\n[[?t §2]]\n#+end_example\n"

    for {said, body, sent, bound} <- [
          {"a block after its first line", "Write:\n#{block}As [[?t §2]] gives.", "Write: #+begin_example [[?t §2]] #+end_example As [[?t §2]] gives.", "Write: #+begin_example [[?t §2]] #+end_example As [[ADR-3 §2]] gives."},
          {"a block that opens it", "#{block}As [[?t §2]] gives.", "#+begin_example [[?t §2]] #+end_example As [[?t §2]] gives.", "#+begin_example [[?t §2]] #+end_example As [[ADR-3 §2]] gives."},
          {"two lines, an empty one between, and backquotes", "\n  The `lib`,\n\nas [[?t §2]] gives.\n", "The lib, as [[?t §2]] gives.", "The lib, as [[ADR-3 §2]] gives."}
        ] do
      record = %{"handle" => "?r", "id" => nil, "text" => "** Precondition\n#{body}\n** Main success scenario\n1. x\n", "fields" => %{"precondition" => sent}, "sections" => [], "cites" => [], "supersedes" => []}
      assert Handles.bind(record, %{"?r" => "UC-7", "?t" => "ADR-3"})["fields"] == %{"precondition" => bound}, "a field with #{said} is its body in the text, its edges named alike"
    end
  end

  # IO-203: A revision file
  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  test "a record named by its identifier keeps it" do
    record = %{"handle" => nil, "id" => "UL-3", "title" => "t", "text" => "[[?n]]", "fields" => %{}, "sections" => [],
               "cites" => [%{"from" => "UL-3", "to" => "?n", "section" => nil, "rel" => "CITES", "sections" => []}],
               "supersedes" => []}

    bound = Handles.bind(record, %{"?n" => "UL-4"})
    assert {bound["id"], bound["text"], hd(bound["cites"])["to"]} == {"UL-3", "[[UL-4]]", "UL-4"}
  end
end
