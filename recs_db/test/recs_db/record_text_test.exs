defmodule RecsDb.RecordTextTest do
  use ExUnit.Case, async: true

  import RecsDb.TestMatch

  alias RecsDb.RecordText

  defp form(kind, text, cites \\ []), do: RecordText.form(kind, String.split(text, "\n"), cites)

  @uc """
  ** Primary actor
  Record keeper

  ** Scope
  The recs files

  ** Level
  User goal

  ** Trigger
  A record keeper sends a proposal for review.

  ** Stakeholders and interests
  - i1. Record keeper – wants to read the proposal before it is agreed to.

  ** Main success scenario
  1. The record keeper asks the agent for a proposal.
  2. The agent shows the record keeper the proposal.

  ** Extensions
  2a. The proposal does not stand:
      2a1. The agent says so; the use case fails.
  """

  # IO-216: The text of a use case
  test "a use case's fields are the bodies of their sections" do
    assert {:ok, fields, _} = form("UC", @uc)

    assert fields == %{
             "actor" => "Record keeper",
             "scope" => "The recs files",
             "level" => "User goal",
             "trigger" => "A record keeper sends a proposal for review."
           }
  end

  # IO-216: The text of a use case
  test "a use case's interests, steps and extensions are its sections, an extension's text without its final colon" do
    assert {:ok, _, sections} = form("UC", @uc)

    assert sections == [
             %{
               "kind" => "Interest",
               "key" => "i1",
               "stakeholder" => "Record keeper",
               "text" => "wants to read the proposal before it is agreed to."
             },
             %{
               "kind" => "Step",
               "key" => "1",
               "text" => "The record keeper asks the agent for a proposal."
             },
             %{
               "kind" => "Step",
               "key" => "2",
               "text" => "The agent shows the record keeper the proposal."
             },
             %{"kind" => "Extension", "key" => "2a", "text" => "The proposal does not stand"},
             %{
               "kind" => "Step",
               "key" => "2a1",
               "text" => "The agent says so; the use case fails."
             }
           ]
  end

  # IO-216: The text of a use case
  test "an interest gives its key, its stakeholder and its text; a variation its key after var" do
    text =
      "** Primary actor\nA\n** Scope\nS\n** Level\nSummary\n** Stakeholders and interests\n- i1. Record keeper – wants the records to hold.\n" <>
        "** Main success scenario\n1. x\n** Technology and data variations\nvar 1a. Over HTTP.\n"

    assert {:ok, _, [interest, _step, variation]} = form("UC", text)

    assert interest == %{
             "kind" => "Interest",
             "key" => "i1",
             "stakeholder" => "Record keeper",
             "text" => "wants the records to hold."
           }

    assert variation == %{"kind" => "Variation", "key" => "var 1a", "text" => "Over HTTP."}
  end

  # IO-216: The text of a use case
  test "a field's lines are joined by a space, its backquotes taken out" do
    text =
      "** Primary actor\nRecord\nkeeper\n** Scope\n`The recs files`\n** Level\nSubfunction\n** Main success scenario\n1. x\n"

    assert {:ok, %{"actor" => "Record keeper", "scope" => "The recs files"}, _} = form("UC", text)
  end

  # BR-201 §1: recs-db reads no line of a block as a heading, edge or section
  test "no line of a block is read as a section" do
    text =
      "** Primary actor\nA\n** Scope\nS\n** Level\nSubfunction\n** Main success scenario\n1. x\n#+begin_example\n2. not a step\n#+end_example\n"

    assert {:ok, _, [%{"key" => "1"}]} = form("UC", text)
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a use case with no Primary actor, Scope, Level or Main success scenario is refused" do
    assert {:error, 0, "this use case has no Level"} =
             form("UC", "** Primary actor\nA\n** Scope\nS\n** Main success scenario\n1. x\n")
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a section of a name a use case does not have is refused at its heading" do
    assert {:error, 6, "Notes is no section of a use case"} =
             form(
               "UC",
               "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Notes\nx\n** Main success scenario\n1. x\n"
             )
  end

  # BR-316 §6: A file or object is read in any case or order only where this rule says
  test "a section written twice is refused at the second" do
    assert {:error, 4, "Scope is written twice"} =
             form(
               "UC",
               "** Primary actor\nA\n** Scope\nS\n** Scope\nT\n** Level\nL\n** Main success scenario\n1. x\n"
             )
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a line of the main success scenario that is no step is refused at its line" do
    assert {:error, 7, "this line is none of the lines its section holds"} =
             form(
               "UC",
               "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\nThe agent drafts.\n"
             )
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a line before the first section is refused" do
    assert {:error, 0, "this line is in no section"} =
             form(
               "UC",
               "Intro.\n** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\n1. x\n"
             )
  end

  @head "** Primary actor\nA\n** Scope\nS\n** Level\nL\n"

  # IO-216: The text of a use case
  test "the precondition, the minimal guarantee and the success guarantee are fields" do
    text =
      String.replace(@head, "\nL\n", "\nSummary\n") <>
        "** Stakeholders and interests\n- i1. A – wants it.\n** Precondition\nThe proposal stands.\n** Minimal guarantee\nNothing is sent.\n** Success guarantee\nThe record keeper has the proposal.\n** Main success scenario\n1. x\n"

    assert {:ok, fields, _} = form("UC", text)

    assert Map.take(fields, ["precondition", "minimal_guarantee", "success_guarantee"]) == %{
             "precondition" => "The proposal stands.",
             "minimal_guarantee" => "Nothing is sent.",
             "success_guarantee" => "The record keeper has the proposal."
           }
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a line of Extensions that is no step or extension is refused at its line" do
    assert {:error, 9, "this line is none of the lines its section holds"} =
             form("UC", @head <> "** Main success scenario\n1. x\n** Extensions\nIt fails.\n")
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a line of Stakeholders and interests that is no interest is refused at its line" do
    assert {:error, 7, "this line is none of the lines its section holds"} =
             form(
               "UC",
               @head <>
                 "** Stakeholders and interests\n- wants the records.\n** Main success scenario\n1. x\n"
             )
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a line of Technology and data variations that is no variation is refused at its line" do
    assert {:error, 9, "this line is none of the lines its section holds"} =
             form(
               "UC",
               @head <>
                 "** Main success scenario\n1. x\n** Technology and data variations\nOver HTTP.\n"
             )
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a use case whose level is User goal or Summary, with no interest, is refused, at the section that holds none where there is one" do
    scenario = "** Main success scenario\n1. x\n"

    for level <- ["User goal", "Summary"], head = String.replace(@head, "\nL\n", "\n#{level}\n") do
      why = "this use case has no interest, and its level is #{level}"
      assert form("UC", head <> scenario) == {:error, 0, why}, "a use case of level #{level} with no Stakeholders and interests is refused at its first line"
      assert form("UC", head <> "** Stakeholders and interests\n\n" <> scenario) == {:error, 6, why}, "one whose Stakeholders and interests is empty is refused at that heading"

      assert_match {:ok, _, [%{"kind" => "Interest"}, _]} = form("UC", head <> "** Stakeholders and interests\n- i1. Borrower – wants to keep the book.\n" <> scenario),
             "one with an interest is read"
    end
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a level that is none of Summary, User goal and Subfunction is refused at its line" do
    for level <- ["user goal", "Task"], head = String.replace(@head, ~r/\*\* Level\n.*\n/, "** Level\n#{level}\n") do
      assert form("UC", head <> "** Main success scenario\n1. x\n") == {:error, 5, "#{level} is no level: Summary, User goal or Subfunction"},
             "#{level} is refused at the line that gives it"
    end
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  test "a use case whose level is Subfunction is refused at the first section only the other levels hold" do
    head = String.replace(@head, "\nL\n", "\nSubfunction\n")
    scenario = "** Main success scenario\n1. x\n"
    assert_match {:ok, %{"level" => "Subfunction"}, [_]} = form("UC", head <> scenario), "a Subfunction with no interest is read"

    for {name, body} <- [
          {"Stakeholders and interests", "- i1. Borrower – wants to keep the book."},
          {"Trigger", "A borrower asks."},
          {"Minimal guarantee", "Nothing is lost."},
          {"Success guarantee", "The loan is found."}
        ] do
      assert form("UC", head <> "** #{name}\n#{body}\n" <> scenario) == {:error, 6, "a use case whose level is Subfunction holds no #{name}"},
             "a Subfunction with a #{name} is refused at its heading"
    end
  end

  @br "Rule: Each term belongs to exactly one bounded context.\n\n1. The one where Ola proposes a term in no bounded context\nGiven the bounded context \"Sales\" stands\nWhen Ola proposes the term \"Quote\" in no bounded context\nThen the recs files refuse the proposal, naming \"Quote\"\n"

  # IO-228: The text of a business rule
  test "a business rule's examples are its sections, from The one where to their last line" do
    assert {:ok, %{}, [%{"kind" => "Example", "key" => "1", "text" => text}]} = form("BR", @br)

    assert text ==
             "The one where Ola proposes a term in no bounded context\nGiven the bounded context \"Sales\" stands\nWhen Ola proposes the term \"Quote\" in no bounded context\nThen the recs files refuse the proposal, naming \"Quote\""
  end

  # IO-228: The text of a business rule
  # BR-309: A file or object not wholly in its form is refused whole
  test "a business rule whose text does not open with Rule is refused at its first line" do
    assert {:error, 0, "a business rule's text opens with \"Rule: \""} =
             form("BR", "Each term belongs.\n")
  end

  # IO-228: The text of a business rule
  # BR-309: A file or object not wholly in its form is refused whole
  test "two examples of one number are refused at the second" do
    assert {:error, 5, "example 1 is numbered twice"} =
             form("BR", "Rule: R.\n\n1. The one where a\nx\n\n1. The one where b\ny\n")
  end

  @adr "** Context\nOne shared queue lets one provider's outage hold up every other provider's retries.\n** Decision\nWe will retry each provider's failed jobs from one queue of its own.\n** Consequences\nA provider's outage holds up only its own retries.\n"

  # IO-204: The text of an architectural decision
  test "an architectural decision's three headings are its sections, keyed by their heading's word" do
    assert {:ok, %{}, sections} = form("ADR", @adr)

    assert sections == [
             %{
               "kind" => "Section",
               "key" => "Context",
               "text" =>
                 "One shared queue lets one provider's outage hold up every other provider's retries."
             },
             %{
               "kind" => "Section",
               "key" => "Decision",
               "text" => "We will retry each provider's failed jobs from one queue of its own."
             },
             %{
               "kind" => "Section",
               "key" => "Consequences",
               "text" => "A provider's outage holds up only its own retries."
             }
           ]
  end

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  test "a section missing is refused" do
    assert {:error, 0, "this architectural decision has no Decision"} =
             form("ADR", "** Context\nx\n** Consequences\ny\n")
  end

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  test "sections out of order are refused at the first out of place" do
    assert {:error, 0, "Decision is out of order: Context, Decision, Consequences"} =
             form("ADR", "** Decision\nx\n** Context\ny\n** Consequences\nz\n")
  end

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  test "a section of another name is refused at its heading" do
    assert {:error, 2, "Options is no section of an architectural decision"} =
             form("ADR", "** Context\nx\n** Options\ny\n** Decision\nz\n** Consequences\nw\n")
  end

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  test "an architectural decision's section written twice is refused at the second" do
    assert {:error, 2, "Context is written twice"} =
             form("ADR", "** Context\nx\n** Context\ny\n** Decision\nz\n** Consequences\nw\n")
  end

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  test "an architectural decision with nothing, or blank lines alone, under a heading is refused at the first such heading" do
    for {text, at, name} <- [
          {"** Context\n** Decision\ny\n** Consequences\nz\n", 0, "Context"},
          {"** Context\nx\n** Decision\n\n  \n** Consequences\nz\n", 2, "Decision"},
          {"** Context\nx\n** Decision\ny\n** Consequences\n", 4, "Consequences"},
          {"** Context\nx\n** Decision\n** Consequences\n", 2, "Decision"}
        ] do
      assert form("ADR", text) == {:error, at, "#{name} has nothing under it"}, "#{inspect(text)} is refused at #{name}"
    end
  end

  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "a business rule's example holding a block with a blank line and a numbered line stays whole" do
    text =
      "Rule: R.\n\n1. The one where a\n#+begin_example\n\n2. The one where b\n#+end_example\nz\n"

    assert {:ok, %{}, [%{"key" => "1", "text" => example}]} = form("BR", text)
    assert example == "The one where a\n#+begin_example\n\n2. The one where b\n#+end_example\nz"
  end

  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "a Decision heading inside a block of Context is no section" do
    text =
      "** Context\nx\n#+begin_example\n** Decision\n#+end_example\n** Decision\ny\n** Consequences\nz\n"

    assert {:ok, %{}, [%{"key" => "Context", "text" => context} | _]} = form("ADR", text)
    assert context == "x\n#+begin_example\n** Decision\n#+end_example"
  end

  test "an architectural decision's section text has no blank line before or after" do
    text = "** Context\n\nx\n\n** Decision\n\ny\n\n** Consequences\n\nz\n\n"

    assert {:ok, %{}, sections} = form("ADR", text)
    assert Enum.map(sections, & &1["text"]) == ["x", "y", "z"]
  end

  # IO-228: The text of a business rule
  test "a business rule's example followed by blank lines ends without them" do
    assert {:ok, %{}, [%{"text" => "The one where a\nx"}]} =
             form("BR", "Rule: R.\n\n1. The one where a\nx\n\n\n")
  end

  @dd "#+begin_src lean\n/-- A retirement is a record a proposal would retire, with the reason the proposal gives. -/\nstructure Retirement where\n  /-- The identifier of the record to retire. -/\n  record : Identifier\n  /-- Why the proposal retires the record. -/\n  reason : String\n  /-- The reason is not empty. -/\n  v1 : reason ≠ \"\"\n#+end_src\n"
  @imports [%{"to" => "?identifier", "rel" => "IMPORTS"}]

  # BR-201 §3: recs-db reads no line of a block as a heading, edge or section
  # IO-226 §violation: The text of a data description
  test "a data description's invariants are its sections, each keyed by its field" do
    assert {:ok, %{},
            [%{"kind" => "Violation", "key" => "v1", "text" => "The reason is not empty."}]} =
             form("DD", @dd, @imports)
  end

  test "blank lines outside the lean block are read as blank" do
    assert {:ok, %{}, [%{"key" => "v1"}]} = form("DD", "\n" <> @dd <> "\n\n", @imports)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "a data description with anything outside its lean block is refused at that line" do
    assert {:error, 0, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", "Retirement.\n" <> @dd, @imports)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "a data description with a second block is refused at its begin line" do
    assert {:error, 10, "a data description's text is one lean block"} =
             form("DD", @dd <> "#+begin_src lean\n#+end_src\n", @imports)
  end

  # IO-226: The text of a data description
  # BR-309: A file or object not wholly in its form is refused whole
  test "an import line in the block is refused at its line" do
    with_import = String.replace(@dd, "#+begin_src lean\n", "#+begin_src lean\nimport «DD-5»\n")

    assert {:error, 1, "a data description's block holds no import line"} =
             form("DD", with_import, @imports)

    assert {:error, 2, "a data description's block holds no import line"} =
             form("DD", "[[DD-5]]\n" <> with_import, @imports)
  end

  # BR-309 §5: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "invariants not numbered 1, 2, 3 in order are refused at the first out of order" do
    assert {:error, 8, "v2 is not numbered v1"} =
             form("DD", String.replace(@dd, "v1 : reason", "v2 : reason"), @imports)
  end

  # IO-226: The text of a data description
  test "a data description's line of citations before its block is accepted" do
    assert {:ok, %{}, [%{"key" => "v1"}]} =
             form("DD", "[[ADR-76 §Decision]]\n" <> @dd, @imports)

    assert {:ok, %{}, [%{"key" => "v1"}]} =
             form("DD", "[[ADR-76 §Decision]], [[IO-58]], [[EX-12 §1, §3]]\n" <> @dd, @imports)
  end

  # IO-226: The text of a data description
  test "a data description's line of citations accepts a described edge, its words holding a comma" do
    assert {:ok, %{}, [%{"key" => "v1"}]} =
             form("DD", "[[EX-31][proposal]], [[?identifier]]\n" <> @dd, @imports)

    assert {:ok, %{}, [%{"key" => "v1"}]} =
             form("DD", "[[EX-12 §Decision]], [[EX-31][a proposal, revised]], [[DD-25]]\n" <> @dd, @imports)
  end

  # IO-225: An edge in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  test "a described edge with sections in the line of citations is refused at that line" do
    assert {:error, 0, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", "[[EX-31 §1][proposal]]\n" <> @dd, @imports)
  end

  # BR-309 §5: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "a data description's invariant after a line of citations is refused at its own line" do
    assert {:error, 9, "v2 is not numbered v1"} =
             form(
               "DD",
               "[[ADR-76 §Decision]]\n" <> String.replace(@dd, "v1 : reason", "v2 : reason"),
               @imports
             )
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "a data description's line of citations after its block is refused at that line" do
    assert {:error, 10, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", @dd <> "[[ADR-76 §Decision]]\n", @imports)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "a data description's second line of citations is refused at that line" do
    assert {:error, 1, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", "[[ADR-76 §Decision]]\n[[IO-58]]\n" <> @dd, @imports)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-226: The text of a data description
  test "a data description's line before its block that is not citations is refused at that line" do
    assert {:error, 0, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", "[[ADR-76 §Decision]] and more\n" <> @dd, @imports)

    assert {:error, 0, "a data description's text holds nothing outside its lean block but one line of citations before it"} =
             form("DD", "[[ADR-76 §Decision]],[[IO-58]]\n" <> @dd, @imports)
  end

  # IO-226: The text of a data description
  test "a data description's line of citations holds its IMPORTS edges, handles among them" do
    assert {:ok, %{}, [%{"key" => "v1"}]} = form("DD", "[[ADR-76 §Decision]], [[DD-25]], [[?identifier]]\n" <> @dd, @imports)
  end

  @slip """
  Each loan slip is one line: the book's barcode, a space, and the day the book is due back.

  Format: ABNF (RFC 5234), for the slip printed when a book is lent. date-fullyear, date-month and date-mday are as RFC 3339 gives them.

      slip     = barcode SP due LF
      barcode  = 8DIGIT
      due      = date-fullyear "-" date-month "-" date-mday

  Each rule:
  - barcode: the book's barcode. It has no default.
  - due: the day the book is due back. It has no default.

  The writer writes one slip for each book lent.

  Example:

      31000417 2026-12-23

  The book 31000417 is due back on 23 December 2026.
  """

  defp io_sections(text) do
    result = form("IO", text)
    # IO-181: The text of an I/O record
    assert_match {:ok, %{}, sections} = result, "the text is read as an I/O record's text, not refused"
    sections
  end

  defp io_list(word, entries),
    do: "D.\n\nFormat: F.\n\nEach #{word}:\n" <> Enum.join(entries, "\n") <> "\n\nExample:\n\n    z\n\nz.\n"

  test "an I/O record's entries are its sections, each keyed by its entry-key, its text after the first colon" do
    # IO-181 §section: The text of an I/O record
    assert io_sections(@slip) == [
             %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default."},
             %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default."}
           ],
           "the sections are §barcode and §due, each with its entry's text after the first colon"
  end

  test "an entry of two entry-keys is two sections, each with the entry's text" do
    text = io_list("member", ["- from, to: the first and the last day of the loan. It has no default."])

    # IO-181 §section: The text of an I/O record
    assert io_sections(text) == [
             %{"kind" => "Section", "key" => "from", "text" => "the first and the last day of the loan. It has no default."},
             %{"kind" => "Section", "key" => "to", "text" => "the first and the last day of the loan. It has no default."}
           ],
           "the entry from, to is two sections, §from and §to, each with the entry's text"
  end

  test "an entry's text keeps a second colon and space" do
    sections = io_sections(io_list("member", ["- op: \"propose\": the operation. It has no default."]))
    # IO-181 §section: The text of an I/O record
    assert match?([%{"key" => "op", "text" => "\"propose\": the operation. It has no default."}], sections),
           "the one section is §op, its text everything after the first colon and space"
  end

  test "an entry-key holding a space or a uses edge is its words in lowercase, each run of spaces a hyphen" do
    text =
      io_list("rule", [
        "- [[EX-37][Due date]]: the day the book is due back. It has no default.",
        "- Shelf mark: where the book is shelved. It has no default.",
        "- first [[EX-37][due date]]: the day the book was first due back. It has no default."
      ])

    # IO-181 §section: The text of an I/O record
    assert Enum.map(io_sections(text), & &1["key"]) == ["due-date", "shelf-mark", "first-due-date"],
           "the keys are §due-date, §shelf-mark and §first-due-date"
  end

  test "only a run of spaces in an entry-key is one hyphen, and a tab stays in the key" do
    text = io_list("rule", ["- Shelf  mark\tA: x."])
    # IO-181 §section: The text of an I/O record
    assert Enum.map(io_sections(text), & &1["key"]) == ["shelf-mark\ta"],
           "the key is shelf-mark, a tab and a: two spaces one hyphen, the tab kept"
  end

  test "an entry-key with no space and no uses edge is its word in lowercase" do
    sections = io_sections(io_list("field", ["- KIND: the record's category."]))
    # IO-181 §section: The text of an I/O record
    assert match?([%{"key" => "kind"}], sections), "the one section is §kind, the entry-key in lowercase"
  end

  test "the entry-keys of the I/O record form's example of entry-keys lowercased are each in lowercase" do
    text =
      io_list("rule", [
        "- ISBN: the book's ISBN. It has no default.",
        "- [[EX-37][Due date]]: the day the book is due back. It has no default.",
        "- Shelf mark: where the book is shelved. It has no default.",
        "- first [[EX-37][due date]]: the day the book was first due back. It has no default."
      ])

    # IO-181 §section: The text of an I/O record
    assert Enum.map(io_sections(text), & &1["key"]) == ["isbn", "due-date", "shelf-mark", "first-due-date"],
           "the keys are §isbn, §due-date, §shelf-mark and §first-due-date"
  end

  test "each entry-key of an entry of two is in lowercase" do
    # IO-181 §section: The text of an I/O record
    assert Enum.map(io_sections(io_list("member", ["- From, TO: the loan's days."])), & &1["key"]) == ["from", "to"],
           "the entry From, TO is two sections, §from and §to"
  end

  test "an entry-key out of the grammar is refused at its entry, the list's first or after one" do
    for {entry, sentence} <- [
          {"- due [[EX-3 §2]]: the day the book is due back.", "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {"- due]: the day.", ~s(this entry's key holds a "]" outside a uses edge)},
          {"- [due: the day.", ~s(this entry's key holds a "[" outside a uses edge)},
          {"- [[EX-37][Due, date]]: the day.", ~s(this entry's key holds a uses edge whose words hold ",")},
          {"- [[EX-37][Due: date]]: the day.", ~s(this entry's key holds a uses edge whose words hold ":")},
          {"-  due: the day.", "this entry's key opens with a space"},
          {"- due : the day.", "this entry's key ends with a space"},
          {"- from,  to: the days.", "this entry's key opens with a space"},
          {"- first[[EX-37][due date]]: the day.", "this entry's key holds a uses edge with no space between it and the word beside it"},
          {"- x, : the day.", ~s(this entry gives no key before its ", " or ": ")},
          {"- due,date: the day.", ~s(this entry's key holds a "," with no space after it)},
          {"- [[EX-37][Due]],x: the day.", ~s(this entry's key holds a "," with no space after it)},
          {"- [[EX 37][x]]: the day.", ~s(this entry's key holds an edge whose name, "EX 37", is no handle and no identifier)},
          {"- [[EX,37][Due]]: the day.", ~s(this entry's key holds an edge whose name, "EX,37", is no handle and no identifier)},
          {"- [[EX:37][Due]]: the day.", ~s(this entry's key holds an edge whose name, "EX:37", is no handle and no identifier)},
          {"- due [[EX 37]]: the day.", ~s(this entry's key holds an edge whose name, "EX 37", is no handle and no identifier)},
          {"- due [[?slip]]: the day.", "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {"- [[EX-37 §2][Due]]: the day.", "this entry's key holds an edge with both sections and words, which no edge in a record's text holds"},
          {"- due:date: the day.", ~s(this entry's key holds a ":")},
          {"- due]: ", ~s(this entry's key holds a "]" outside a uses edge)},
          {"- due [[EX-3 §2]]: ", "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {"- due : ", "this entry's key ends with a space"}
        ],
        {entries, at} <- [{[entry], 5}, {["- x: y.", entry], 6}] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", io_list("rule", entries)) == {:error, at, sentence},
             "#{inspect(entry)} is refused at line #{at}, saying #{inspect(sentence)}"
    end
  end

  test "an entry whose keys hold more than one thing out of their form is refused at its entry with each sentence, each once, in the order they are checked" do
    for {entry, sentences} <- [
          {"- due [[EX-3 §2]] [[EX-37][ ]]: the day.",
           [
             "this entry's key holds a cites edge, where a key holds only a uses edge",
             "this entry's key holds a uses edge whose words open or end with a space"
           ]},
          {"- due [[EX-3 §2]], [[EX-4 §1]]: the day.",
           ["this entry's key holds a cites edge, where a key holds only a uses edge"]},
          {"- a], b[: the day.",
           [
             ~s(this entry's key holds a "[" outside a uses edge),
             ~s(this entry's key holds a "]" outside a uses edge)
           ]},
          {"- [[EX-37][ due]] , x: the day.",
           [
             "this entry's key holds a uses edge whose words open or end with a space",
             "this entry's key ends with a space"
           ]},
          {"- [[EX-3]]x: the day.", ["this entry's key holds a cites edge, where a key holds only a uses edge"]},
          {"- due[[EX-3 §2]]: the day.", ["this entry's key holds a cites edge, where a key holds only a uses edge"]},
          {"- due[[foo][x]]: the day.", [~s(this entry's key holds an edge whose name, "foo", is no handle and no identifier)]},
          {"- due[[EX-3 §2][x]]: the day.",
           ["this entry's key holds an edge with both sections and words, which no edge in a record's text holds"]},
          {"- [[EX-37]][x]: the day.",
           [
             "this entry's key holds a cites edge, where a key holds only a uses edge",
             ~s(this entry's key holds a "[" outside a uses edge),
             ~s(this entry's key holds a "]" outside a uses edge)
           ]},
          {"- [[foo][a]] [[bar][b]]: the day.",
           [
             ~s(this entry's key holds an edge whose name, "foo", is no handle and no identifier),
             ~s(this entry's key holds an edge whose name, "bar", is no handle and no identifier)
           ]},
          {"- [[EX-37][a]]]: y.", [~s(this entry's key holds a "]" outside a uses edge)]},
          {"- [[EX-3 §2]][[EX-37][a]]: x.", ["this entry's key holds a cites edge, where a key holds only a uses edge"]},
          {"- [[foo][a]][[EX-37][b]]: x.", [~s(this entry's key holds an edge whose name, "foo", is no handle and no identifier)]},
          {"- [[EX-37][a]][[EX-38][b]]: x.", ["this entry's key holds a uses edge with no space between it and the word beside it"]}
        ],
        {entries, at} <- [{[entry], 5}, {["- x: y.", entry], 6}] do
      refused = if match?([_], sentences), do: hd(sentences), else: sentences
      # IO-181: The text of an I/O record
      # UI-188: The reply recs-db gives when it refuses a file
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", io_list("rule", entries)) == {:error, at, refused},
             "#{inspect(entry)} is refused at line #{at}, saying #{inspect(sentences)}, each once"
    end
  end

  test "a key-edge whose words open or end with a space, or are only spaces, is refused at its entry, the list's first or after one" do
    for entry <- [
          "- [[EX-37][ due]]: the day.",
          "- [[EX-37][due ]]: the day.",
          "- first [[EX-37][due ]]: the day.",
          "- [[EX-37][ ]]: the day.",
          "- [[EX-37][   ]]: the day."
        ],
        {entries, at} <- [{[entry], 5}, {["- x: y.", entry], 6}] do
      sentence = "this entry's key holds a uses edge whose words open or end with a space"
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", io_list("rule", entries)) == {:error, at, sentence},
             "#{inspect(entry)} is refused at line #{at}, saying #{inspect(sentence)} once"
    end
  end

  test "a key-edge whose words hold a run of spaces between two words is in the form" do
    text = io_list("rule", ["- [[EX-37][due  date]]: the day."])
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert match?({:ok, _, _}, form("IO", text)),
           "the entry [[EX-37][due  date]] is in the form"

    # IO-181 §section: The text of an I/O record
    assert Enum.map(io_sections(text), & &1["key"]) == ["due-date"],
           "its key is due-date, the run of spaces one hyphen"
  end

  test "a second entry of one key in lowercase is refused at that entry" do
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert form("IO", io_list("rule", ["- ISBN: the book's ISBN.", "- isbn: the ISBN."])) ==
             {:error, 6, "isbn is the key of an earlier entry"},
           "the entry isbn, the key of the entry ISBN once lowercased, is refused at line 6"
  end

  test "each list-word opens a list of sections" do
    for word <- ["rule", "member", "section", "field", "exit status"] do
      sections = io_sections(io_list(word, ["- x: y."]))
      # IO-181: The text of an I/O record
      assert match?([%{"key" => "x"}], sections), "Each #{word} opens a list whose one section is §x"
    end
  end

  test "a word other than a list-word opens no list of sections" do
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert form("IO", io_list("part", ["- x: y."])) ==
             {:error, 4,
              ~s(this paragraph opens "Each " with no list-word: rule, member, section, field or exit status)},
           "the text is refused at its Each part: line, line 4, part being no list-word"
  end

  test "no section is read from a line inside a block" do
    text = "D.\n\nFormat: F.\n\n#+begin_example\nEach rule:\n- x: y.\n#+end_example\n\nExample:\n\n    z\n\nz.\n"
    # IO-181: The text of an I/O record
    # BR-201: recs-db reads no line of a block as a heading, edge or section
    # IO-107: A block in a record's text
    assert io_sections(text) == [], "no section is read from the Each line inside the example block"
  end

  test "an Each line that does not begin a paragraph opens no list of sections" do
    for text <- [
          "D.\n\nFormat: F.\nEach rule:\n- x: y.\n\nExample:\n\n    z\n\nz.\n",
          "D.\n\nFormat: F.\n\nSome prose.\nEach rule:\n- x: y.\n\nExample:\n\n    z\n\nz.\n"
        ] do
      # IO-181: The text of an I/O record
      assert_match {:ok, %{}, []} = form("IO", text), "the text is read with no section, from #{inspect(text)}"
    end
  end

  test "no section is read from an example's lines indented four spaces" do
    text = "D.\n\nFormat: F.\n\nExample, entries:\n\n    Each rule:\n    - x: y.\n\nTwo lines.\n"
    # IO-181: The text of an I/O record
    assert io_sections(text) == [], "no section is read from the example's indented Each line"
  end

  test "no section is read from a paragraph after an example begins" do
    for opener <- ["Example:", "Example, a list:"] do
      text = "D.\n\nFormat: F.\n\n#{opener}\n\n    z\n\nEach rule:\n- x: y.\n"
      # IO-181: The text of an I/O record
      assert io_sections(text) == [], "no section is read from an Each line after #{opener}"
    end
  end

  test "an I/O record's text with no list has no sections" do
    text = "D.\n\nFormat: F.\n\nThe writer writes it.\n\nExample:\n\n    z\n\nz.\n"
    # IO-181: The text of an I/O record
    assert io_sections(text) == [], "a text with no Each line has no sections"
  end

  @slip_refused """
  Example, refused:

      3100041 2026-12-23

  The barcode has seven digits; the slip is out of the form at barcode.
  """

  test "the loan slip of the I/O record form's first example, its refused example with it, is read whole" do
    # IO-181: The text of an I/O record
    assert Enum.map(io_sections(@slip <> "\n" <> @slip_refused), & &1["key"]) == ["barcode", "due"],
           "the slip with both its examples is in the form, its sections §barcode and §due"
  end

  defp io_refused(text) do
    case form("IO", text) do
      {:error, i, sentence} when is_integer(i) and is_binary(sentence) -> i
      other -> other
    end
  end

  test "a text whose form is given after Grammar, not Format, is refused at the grammar's line" do
    text = """
    Grammar (ABNF, RFC 5234), for the slip printed when a book is lent.

        slip     = barcode SP due LF

    Each part:
    - barcode: the book's barcode. It has no default.
    """

    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 2, "the text is refused at its third line, where \"Format: \" would open"
  end

  test "a decision whose next line is not blank is refused at that line" do
    text = "D.\nFormat: F.\n\nExample:\n\n    z\n\nz.\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 1, "the text is refused at its second line, which follows the decision with no blank line"
  end

  test "a paragraph opening Each with no list-word is refused at that line" do
    text = io_list("part", ["- x: y."])
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 4, "the text is refused at Each part:, part being no list-word"
  end

  test "a list whose next line is no entry is refused at that line" do
    for entry <- ["- x y.", "x: y.", "- x:", "- x, : y.", ""] do
      text = "D.\n\nFormat: F.\n\nEach rule:\n#{entry}\n\nExample:\n\n    z\n\nz.\n"
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert io_refused(text) == 5, "the text is refused at #{inspect(entry)}, the line after Each rule:, as no entry"
    end
  end

  test "a line opening \"- \" after an entry, out of an entry's form, is refused at that line" do
    for line <- ["- x y.", "- x:", "- [[EX-37][due: date]] the day the book is due back."] do
      text = io_list("rule", ["- barcode: the book's barcode. It has no default.", line])
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", text) ==
               {:error, 6, ~s(this line is no entry of the list "Each rule:" opens: "- ", an entry-key, ": " and its text)},
             "#{inspect(line)}, after an entry, is refused at line 6 as no entry of the list Each rule:"
    end
  end

  test "an entry after a line not opening \"- \" is refused at that entry" do
    text = io_list("rule", ["- x: a.", "the list goes on.", "- y: z."])
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert form("IO", text) ==
             {:error, 7, "this entry follows a line of the list that is no entry, where the entries come first"},
           "- y: z., after a line not opening \"- \", is refused at line 7 as an entry after a line of the list that is no entry"
  end

  test "a line not opening \"- \" after the list's entries, with no entry after it, is passed over" do
    text = io_list("rule", ["- x: a.", "the list goes on."])
    # IO-181 §section: The text of an I/O record
    assert io_sections(text) == [%{"kind" => "Section", "key" => "x", "text" => "a."}],
           "the one section is §x, the line after it passed over"
  end

  test "a line opening \"- \" after a line not opening it, out of an entry's form, is refused at that line" do
    text = io_list("rule", ["- x: a.", "the list goes on.", "- y z."])
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert form("IO", text) ==
             {:error, 7, ~s(this line is no entry of the list "Each rule:" opens: "- ", an entry-key, ": " and its text)},
           "- y z., after a line not opening \"- \", is refused at line 7 as no entry of the list Each rule:"
  end

  test "a list whose next line is no entry says what an entry holds, its entry-key among it" do
    text = "D.\n\nFormat: F.\n\nEach rule:\n- x y.\n\nExample:\n\n    z\n\nz.\n"
    # IO-181: The text of an I/O record
    # UI-188: The reply recs-db gives when it refuses a file
    # BR-309: A file or object not wholly in its form is refused whole
    assert form("IO", text) ==
             {:error, 5, ~s(this line is no entry of the list "Each rule:" opens: "- ", an entry-key, ": " and its text)},
           "the line after Each rule: is refused at line 5, saying an entry is \"- \", an entry-key, \": \" and its text"
  end

  test "a text with no example is refused" do
    text = "D.\n\nFormat: F.\n\nEach rule:\n- x: y.\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 0, "a text with no example is refused at its first line"
  end

  test "an example out of its form is refused where it is first out of it" do
    head = "D.\n\nFormat: F.\n\n"

    for {example, at} <- [
          {"Examples:\n\n    z\n\nz.\n", 4},
          {"Example of a slip:\n\n    z\n\nz.\n", 4},
          {"Example:\n    z\n\nz.\n", 5},
          {"Example:\n\nz\n\nz.\n", 6},
          {"Example:\n\n  z\n\nz.\n", 6},
          {"Example:\n\n    z\nz.\n", 7},
          {"Example:\n\n#+begin_example\nz\n#+end_example\nz.\n", 9},
          {"Example:\n\n    z\n", 4},
          {"Example:\n\n#+begin_example\nz\n#+end_example\n", 4},
          {"Example:\n", 4}
        ] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert io_refused(head <> example) == at, "#{inspect(example)} is refused at line #{at} of the text"
    end
  end

  test "an example's text shown in a block or indented with blank lines between is in the form" do
    for example <- [
          "Example:\n\n#+begin_example\n    Each rule:\n\n    - x: y.\n#+end_example\n\nz.\nz.\n",
          "Example, two lines:\n\n    z\n\n    z\n\nz.\n\nExample, refused:\n\n    y\n\ny.\n"
        ] do
      # IO-181: The text of an I/O record
      assert io_sections("D.\n\nFormat: F.\n\n" <> example) == [], "#{inspect(example)} is in the form, with no section"
    end
  end

  test "a paragraph after the first example that opens with no Example is refused at its first line" do
    text = "D.\n\nFormat: F.\n\nExample:\n\n    z\n\nz.\n\nEach rule:\n- x: y.\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 10, "the paragraph Each rule:, after the example, is refused at its first line"
  end

  test "a second entry of one key is refused at that entry" do
    text =
      io_list("rule", [
        "- barcode: the book's barcode. It has no default.",
        "- due: the day the book is due back. It has no default.",
        "- barcode: the copy's barcode. It has no default."
      ])

    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 7, "the third entry, the second to give the key barcode, is refused"
  end

  test "a second entry of one key is found after the key is normalized" do
    for entries <- [
          ["- Shelf mark: where the book is shelved.", "- shelf  mark: the shelf."],
          ["- [[EX-37][Due date]]: the day the book is due back.", "- due date: the day."]
        ] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert io_refused(io_list("rule", entries)) == 6, "#{inspect(entries)}: the second entry, of one key normalized, is refused"
    end
  end

  test "a second entry of one key in a second list is refused at that entry" do
    text = "D.\n\nFormat: F.\n\nEach rule:\n- x: y.\n\nEach member:\n- y: z.\n- x: w.\n\nExample:\n\n    z\n\nz.\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert io_refused(text) == 9, "the entry x of the second list, x being the key of the first list's entry, is refused"
  end

  test "an entry giving one key twice is refused at that entry" do
    for {entry, key} <- [{"- x, x: y.", "x"}, {"- Shelf mark, shelf  mark: y.", "shelf-mark"}] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", io_list("rule", [entry])) == {:error, 5, "this entry gives the key #{key} twice"},
             "#{inspect(entry)}, its second key the key of its first, is refused at its line as giving #{key} twice"
    end

    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert form("IO", io_list("rule", ["- x: y.", "- y, x: z."])) == {:error, 6, "x is the key of an earlier entry"},
           "an entry giving the key of an earlier entry is refused at its line as giving that entry's key"
  end

  @io_example_tail "\nExample:\n\n    z\n\nz.\n"

  test "a paragraph opening The writer out of the writer's form is refused at the line out of it" do
    for {writer, at} <- [
          {"The writer writes.\nMore.\n", 5},
          {"The writers say.\n", 4},
          {"The writer:\n- writes it;\nMore.\n", 6},
          {"The writer:\nwrites it.\n", 5},
          {"The writer:\n- writes it;\n- \n", 6}
        ] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert io_refused("D.\n\nFormat: F.\n\n" <> writer <> @io_example_tail) == at,
             "#{inspect(writer)} is refused at line #{at} of the text"
    end
  end

  test "a writer paragraph of one line, or of The writer: and its list, is in the form" do
    for writer <- ["The writer writes one slip.\n", "The writer:\n- writes it;\n- reads it.\n", "The writer:\n-  writes it.\n"] do
      # IO-181: The text of an I/O record
      assert io_sections("D.\n\nFormat: F.\n\n" <> writer <> @io_example_tail) == [], "#{inspect(writer)} is in the form"
    end
  end

  test "a second blank line where a paragraph or an example opens is refused at that line" do
    for {text, at} <- [
          {"D.\n\n\nFormat: F.\n" <> @io_example_tail, 2},
          {"D.\n\nFormat: F.\n\n\nEach rule:\n- x: y.\n" <> @io_example_tail, 4},
          {"D.\n\nFormat: F.\n\nExample:\n\n#+begin_example\nz\n#+end_example\n\n\nz.\n", 10},
          {"D.\n\nFormat: F.\n\nExample:\n\n    z\n\nz.\n\n\nExample:\n\n    y\n\ny.\n", 10}
        ] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert io_refused(text) == at, "#{inspect(text)} is refused at its second blank line, line #{at}"
    end
  end

  test "a block with a blank line in the paragraph that reads the example is read whole" do
    text = "D.\n\nFormat: F.\n\nExample:\n\n    z\n\nz reads:\n#+begin_example\na\n\nb\n#+end_example\n"
    # IO-181: The text of an I/O record
    # IO-107: A block in a record's text
    assert io_sections(text) == [], "the block in the paragraph that reads the example is read whole, the text in the form"
  end

  test "a line of spaces or a tab is a line, not a blank line" do
    for {text, at} <- [
          {"D.\n   \nFormat: F.\n" <> @io_example_tail, 1},
          {"D.\n\nFormat: F.\n\nExample:\n\n    z\n\nz.\n\t\nExample:\n\n    y\n\ny.\n", 12},
          {"D.\n\nFormat: F.\n\nEach rule:\n- x: y.\n \n\nExample:\n\n    z\n\nz.\n", nil}
        ] do
      result = form("IO", text)
      # IO-181: The text of an I/O record
      # IO-107: A block in a record's text
      # BR-309: A file or object not wholly in its form is refused whole
      if at,
        do: assert(match?({:error, ^at, _}, result), "#{inspect(text)} is refused at line #{at}"),
        else: assert(match?({:ok, _, [%{"key" => "x"}]}, result), "#{inspect(text)} is in the form, its line of a space part of the list's paragraph")

      # IO-181: The text of an I/O record
      refute match?({:error, _, "this line is blank" <> _}, result), "no line holding a space or a tab is called blank"
    end
  end

  test "a line of four spaces alone is no line of the text the example shows" do
    text = "D.\n\nFormat: F.\n\nExample:\n\n    z\n    \nz.\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert match?({:error, 7, _}, form("IO", text)), "the line of four spaces, holding no line after them, is refused at line 7"
  end

  test "a decision opening Example is a decision" do
    text = "Examples of a loan are kept a year.\n\nFormat: F.\n" <> @io_example_tail
    # IO-181: The text of an I/O record
    assert io_sections(text) == [], "the decision opening Examples is read as the decision, the text in the form"
  end

  test "a text out of the form at a line and with no example is refused at that line" do
    text = "D.\n\nFormat: F.\n\n\nEach rule:\n- x: y.\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert match?({:error, 4, _}, form("IO", text)), "the text is refused at its second blank line, not at its first line"
  end

  test "a refusal says what the line holds" do
    for {text, refusal} <- [
          {"D.\n\nFormat: F.\n\nEach rule: things\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds text after "Each rule:")}},
          {"D.\n\nFormat: \n" <> @io_example_tail, {:error, 2, ~s(this line gives no notation after "Format: ")}},
          {"\nD.\n\nFormat: F.\n" <> @io_example_tail, {:error, 0, "this line is blank where the decision opens the text"}},
          {"D.\n\nFormat: F.\n\nThe writers say.\n" <> @io_example_tail, {:error, 4, ~s(this line opens "The writer" with neither " " nor ":" after it)}},
          {"D.\n\nFormat: F.\n\nThe writer: writes it.\n" <> @io_example_tail, {:error, 4, ~s(this line holds text after "The writer:")}},
          {"D.\n\nFormat: F.\n\nThe writer \n" <> @io_example_tail, {:error, 4, ~s(this line holds no words after "The writer ")}},
          {"D.\n\nFormat: F.\n\nExamples:\n\n    z\n\nz.\n", {:error, 4, ~s(this line opens "Example" with neither ":" nor ", " after it)}},
          {"D.\n\nFormat: F.\n\nExample: a slip\n\n    z\n\nz.\n", {:error, 4, ~s(this line holds text after "Example:")}},
          {"D.\n\nFormat: F.\n\nExample, a slip\n\n    z\n\nz.\n", {:error, 4, ~s(this line holds no ":" after "Example, " and what it shows)}},
          {"D.\n\nFormat: F.\n\nExample, :\n\n    z\n\nz.\n", {:error, 4, ~s(this line gives no words of what the example shows after "Example, ")}},
          {"D.\n\nFormat: F.\n\nExample, refused: more\n\n    z\n\nz.\n", {:error, 4, ~s(this line holds text after its last ":")}},
          {"D.\n", {:error, 0, ~s(this I/O record's text has no "Format: " line)}},
          {"", {:error, 0, "this I/O record's text has no decision"}},
          {"\n\n", {:error, 0, "this I/O record's text has no decision"}},
          {"D.\n\nFormat: F.\n\nEach rule\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds no ":" after "Each rule")}},
          {"D.\n\nFormat: F.\n\nEach rule :\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds text after "Each rule" and before its ":")}},
          {"D.\n\nFormat: F.\n\nEach member  : x\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds text after "Each member" and before its ":")}},
          {"D.\n\nFormat: F.\n\nEach rule x\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds no ":" after "Each rule")}},
          {"D.\n\nFormat: F.\n\nEach rule-x: y\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this paragraph opens "Each " with no list-word: rule, member, section, field or exit status)}},
          {"D.\n\nFormat: F.\n\nEach exit status\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds no ":" after "Each exit status")}},
          {"D.\n\nFormat: F.\n\nEach rules:\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this paragraph opens "Each " with no list-word: rule, member, section, field or exit status)}},
          {"D.\n\nFormat: F.\n\nEach part:\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this paragraph opens "Each " with no list-word: rule, member, section, field or exit status)}}
        ] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", text) == refusal, "#{inspect(text)} is refused as #{inspect(refusal)}"
    end
  end

  test "a list or a writer's list opening the text's last line is refused at that line" do
    for {opener, sentence} <- [
          {"Each rule:", ~s(this line opens a list "Each rule:" with no entry under it)},
          {"The writer:", ~s(this line opens a list "The writer:" with no line of the list under it)}
        ] do
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("IO", "D.\n\nFormat: F.\n\n#{opener}\n") == {:error, 4, sentence},
             "#{opener}, the text's last line, is refused at its own line as having nothing under it"
    end
  end

  @renewal_refused """
  The reply the library's desk gives a borrower whose renewal it refuses names the book and the day it is due back. Say '[title of the book] cannot be renewed; it is due back on [due date].'

  1. Where another borrower has reserved the book, say 'Another borrower has reserved it.'
  2. Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'

  It then ends as [[EX-31 §2]] gives.

  Each due date in it is written as [[EX-20]] gives.

  Example:

      Dune cannot be renewed; it is due back on 4 June 2027. Ask at the desk for help.

  Example, where another borrower has reserved the book:

      Dune cannot be renewed; it is due back on 4 June 2027. Another borrower has reserved it. Ask at the desk for help.
  """

  test "a UI record's conditions are its sections, each keyed by its number, its text the rest of its line" do
    # IO-200: The text of a UI record
    assert form("UI", @renewal_refused) ==
             {:ok, %{},
              [
                %{"kind" => "Section", "key" => "1", "text" => "Where another borrower has reserved the book, say 'Another borrower has reserved it.'"},
                %{
                  "kind" => "Section",
                  "key" => "2",
                  "text" => "Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'"
                }
              ]},
           "the sections are §1 and §2, each with the text after its number"
  end

  defp ui(head, examples \\ "Example:\n\n    z\n"), do: form("UI", head <> "\n\n" <> examples)

  test "a UI record with no conditions has no sections" do
    # IO-200: The text of a UI record
    assert ui("The desk's reply. Say 'Yes.'\nIt is one line.\n\nIt is as [[EX-22]] gives.") == {:ok, %{}, []},
           "a text of an opening and prose is read with no section"
  end

  test "a UI record's conditions in two paragraphs are numbered on" do
    # IO-200: The text of a UI record
    assert_match {:ok, %{}, [%{"key" => "1"}, %{"key" => "2"}, %{"key" => "3"}]} = ui("R.\n\n1. a.\n2. b.\n\nProse.\n\n3. c."),
           "the condition after the prose is §3"
  end

  test "no section is read from a UI record's example or from a line inside a block" do
    # IO-200: The text of a UI record
    # BR-201: recs-db reads no line of a block as a heading, edge or section
    assert ui("R.\n#+begin_example\n1. x\n#+end_example", "Example:\n\n    1. y\n\n    2. z\n\nExample, in a block:\n\n#+begin_example\n1. x\n\nz\n#+end_example\n") ==
             {:ok, %{}, []},
           "no numbered line of a block or of an example is a section"
  end

  test "a UI record's example may show its reply after more than one blank line" do
    # IO-200: The text of a UI record
    assert ui("R.", "Example:\n\n\n    z\n\nExample, again:\n\n\n\n    y\n") == {:ok, %{}, []},
           "the blank lines before the text each example shows are taken"
  end

  test "a UI record's text out of its form is refused at the first line that is out of it" do
    example = "Example:\n\n    z"

    for {text, at, sentence} <- [
          {"", 0, "this UI record's text is empty"},
          {"\nR.\n\n" <> example, 0, "this line is blank where the text opens with who gives the reply and when"},
          {"1. a.\n\n" <> example, 0, "this line opens no text that says who gives the reply and when"},
          {example, 0, "this line opens no text that says who gives the reply and when"},
          {"R.\n1. a.\n\n" <> example, 1, "this condition follows a line that is none, with no blank line between"},
          {"R.\n\nProse.\n1. a.\n\n" <> example, 3, "this condition follows a line that is none, with no blank line between"},
          {"R.\n\n1. a.\n3. b.\n\n" <> example, 3, "this condition's key is 3 where the next number is 2"},
          {"R.\n\n1. a.\n1. b.\n\n" <> example, 3, "this condition's key is 1 where the next number is 2"},
          {"R.\n\n01. a.\n\n" <> example, 2, "this condition's key is 01 where the next number is 1"},
          {"R.\n\n1. a,\n   on two lines.\n\n" <> example, 3, ~s(this line is no condition: a number, ". " and its text, on one line)},
          {"R.\n\n1. \n\n" <> example, 2, ~s(this line is no condition: a number, ". " and its text, on one line)},
          {"R.\n\n\n1. a.\n\n" <> example, 2, "this line is blank where a paragraph opens: one blank line parts two paragraphs"},
          {"R.\n\n1. a.", 0, "this UI record's text has no example"},
          {"R.\n\nExample: z", 2, ~s(this line holds text after "Example:")},
          {"R.\n\nExample:", 2, "this example shows no reply"},
          {"R.\n\nExample:\n    z", 3, "this line follows the line opening the example with no blank line between"},
          {"R.\n\nExample:\n\nz", 4, "this line is no text the example shows: that is indented four spaces or in a block"},
          {"R.\n\nExample:\n\n    z\ny", 5, "this line follows the text the example shows with no blank line between"},
          {"R.\n\nExample:\n\n    z\n\n1. a.", 6, "this paragraph is no example, and the examples come last"},
          {"R.\n\nExample:\n\n#+begin_example\nz\n#+end_example\n\n\nExample:\n\n    z", 8,
           "this line is blank where a paragraph opens: one blank line parts two paragraphs"},
          {"R.\n\n1. a.\n3. b.\n\nExample: z", 3, "this condition's key is 3 where the next number is 2"}
        ] do
      # IO-200: The text of a UI record
      # UI-188: The reply recs-db gives when it refuses a file
      # BR-309: A file or object not wholly in its form is refused whole
      assert form("UI", text) == {:error, at, sentence}, "#{inspect(text)} is refused at line #{at}, saying #{inspect(sentence)}"
    end
  end
end
