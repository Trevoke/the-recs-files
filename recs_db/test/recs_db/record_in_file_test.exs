defmodule RecsDb.RecordInFileTest do
  use ExUnit.Case, async: true

  import RecsDb.TestMatch

  alias RecsDb.RecordInFile

  defp read(text) do
    {_preamble, [chunk]} = RecordInFile.split(String.split(text, "\n"))
    RecordInFile.read(chunk, "f.org")
  end

  defp refused(text) do
    assert {:error, message} = read(text)
    message
  end

  # IO-232: A record in a file
  test "a heading names the record by its handle, then its title" do
    {:ok, r} = read("* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:END:\nThe last day.\n")

    assert %{
             "handle" => "?expiry",
             "title" => "Expiry date",
             "kind" => "UL",
             "text" => "The last day.\n"
           } = r

    refute Map.has_key?(r, "id")
    assert r.line == 1
  end

  # IO-231: A handle or an identifier in a file
  test "a heading names a record the records database holds by its identifier" do
    {:ok, r} = read("* EX-36 Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n")
    assert %{"id" => "EX-36", "title" => "Quote"} = r
    refute Map.has_key?(r, "handle")
  end

  # IO-230: A proposal as sent to the service
  test "each edge becomes the record's cites and supersedes, sections without their §, the section after from" do
    {:ok, r} =
      read(
        "* ?renew Renew a loan\n:PROPERTIES:\n:KIND: SG\n:SUPERSEDES: EX-3, EX-4\n:CITES: EX-12 §1, §3 from 3a1\n:USES: EX-7; ?loan\n:END:\nIn a reminder, name the loan.\n\nRecommended:\n\n    Dune\n\nNot recommended:\n\n    A book, with no title\n"
      )

    assert r["supersedes"] == ["EX-3", "EX-4"]

    assert r["cites"] == [
             %{"to" => "EX-12", "rel" => "CITES", "sections" => ["1", "3"], "from" => "3a1"},
             %{"to" => "EX-7", "rel" => "USES"},
             %{"to" => "?loan", "rel" => "USES"}
           ]
  end

  # IO-232 §belongs_to: A record in a file
  test "a UL term's bounded context is a BELONGS_TO edge" do
    {:ok, r} =
      read("* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:END:\nA price.\n")

    assert r["cites"] == [%{"to" => "EX-2", "rel" => "BELONGS_TO"}]
  end

  # BR-316 §1: A file or object is read in any case or order only where this rule says
  # IO-232 §identifier: A record in a file
  test "edge names are read in any case, and the identifier drawn is kept but not as a member" do
    {:ok, r} = read("* ?q Quote\n:Properties:\n:Kind: UL\n:identifier: UL-36\n:end:\nA price.\n")
    assert r["kind"] == "UL"
    assert r.identifier == "UL-36"
    refute Map.has_key?(r, "identifier")
  end

  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "the text runs to the next heading outside a block, its trailing blank lines left out" do
    text =
      "* ?screen The review screen\n:PROPERTIES:\n:KIND: SG\n:END:\nIt lists:\n#+begin_src html\n* not a heading\n#+end_src\n\n" <>
        "* ?next Next\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n"

    {_, [first, _second]} = RecordInFile.split(String.split(text, "\n"))
    {:ok, r} = RecordInFile.read(first, "f.org")
    assert r["text"] == "It lists:\n#+begin_src html\n* not a heading\n#+end_src\n"
  end

  # IO-232 §text: A record in a file
  # BR-302: recs-db sends a file's records as the file holds them
  test "empty lines before a record's text are read as no part of its form, and the text is sent with them, as the file holds it" do
    for {kind, text} <- [
          {"UI", "R.\n\nExample:\n\n    z\n"},
          {"IO", "D.\n\nFormat: F.\n\nExample:\n\n    z\n\nz.\n"},
          {"BR", "Rule: R.\n\n1. The one where a\nx\n"},
          {"UL", "A price.\n"}
        ] do
      {:ok, as_given} = read("* ?r R\n:PROPERTIES:\n:KIND: #{kind}\n:END:\n" <> text)
      assert_match {:ok, opened} = read("* ?r R\n:PROPERTIES:\n:KIND: #{kind}\n:END:\n\n\n" <> text), "a #{kind} record with two empty lines before its text is read"
      assert RecordInFile.payload(opened) == %{RecordInFile.payload(as_given) | "text" => "\n\n" <> text}, "a #{kind} record is sent with the fields and sections it has with no empty line before its text, and its text as the file holds it"
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  # IO-232 §text: A record in a file
  test "a text after empty lines is refused at the line out of its form, counted in the file" do
    assert refused("* ?r R\n:PROPERTIES:\n:KIND: BR\n:END:\n\n\nNo rule.\n") == "f.org:7: a business rule's text opens with \"Rule: \""
    assert refused("* ?r R\n:PROPERTIES:\n:KIND: UI\n:END:\n\n1. a.\n\nExample:\n\n    z\n") == "f.org:6: this line opens no text that says who gives the reply and when"
    assert refused("* ?r R\n:PROPERTIES:\n:KIND: IO\n:END:\n\nD.\nFormat: F.\n") == "f.org:7: this line follows the decision with no blank line between"
  end

  # IO-232 §text: A record in a file
  # IO-230 §fields, §sections: A proposal as sent to the service
  test "a record of a category with no form for fields and sections has none" do
    {:ok, r} = read("* ?q Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n")
    assert {r["fields"], r["sections"]} == {%{}, []}
  end

  # IO-230: A proposal as sent to the service
  test "payload/1 gives only the members a record is sent with" do
    {:ok, r} = read("* ?q Quote\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-36\n:END:\nA price.\n")

    assert RecordInFile.payload(r) ==
             %{
               "handle" => "?q",
               "kind" => "UL",
               "title" => "Quote",
               "text" => "A price.\n",
               "fields" => %{},
               "sections" => [],
               "cites" => [],
               "supersedes" => []
             }
  end

  # IO-232: A record in a file
  # BR-309: A file or object not wholly in its form is refused whole
  test "an edge whose value is no citation is refused at its line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:USES: EX-1 2\n:END:\n") ==
             "f.org:4: USES holds a citation recs-db cannot read"
  end

  # IO-232: A record in a file
  # BR-309 §3: A file or object not wholly in its form is refused whole
  test "an edge name recs-db does not read is refused at its line" do
    assert refused("* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USE: ?quote\n:END:\n") ==
             "f.org:4: USE is no edge name recs-db reads"
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "an edge name written twice is refused at its second line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:USES: EX-1\n:uses: EX-2\n:END:\n") ==
             "f.org:5: USES is written twice in this record"
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a line in the edges that is no edge is refused at its line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: UL\nUSES EX-1\n:END:\n") ==
             "f.org:4: this line is no edge"
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232 §kind: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a record with no KIND is refused at its heading" do
    assert refused("* ?q Q\n:PROPERTIES:\n:USES: EX-1\n:END:\n") ==
             "f.org:1: this record has no KIND"

    assert refused("* ?q Q\nNo edges.\n") == "f.org:1: this record has no KIND"
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232 §kind: A record in a file
  # DD-54: Category
  # UI-188: The reply recs-db gives when it refuses a file
  test "a KIND that is no category's prefix is refused at its line" do
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: XX\n:END:\n") ==
             "f.org:3: XX is no category's prefix"
  end

  test "a KIND of MSG is refused at its line as a KIND that is no category's prefix" do
    # DD-54: Category
    # IO-232: A record in a file
    # BR-309: A file or object not wholly in its form is refused whole
    assert refused("* ?q Q\n:PROPERTIES:\n:KIND: MSG\n:END:\n") == "f.org:3: MSG is no category's prefix",
           "a record of KIND MSG is refused at its KIND line, MSG being no category's prefix"
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232 §kind: A record in a file
  # DD-54: Category
  # UI-188: The reply recs-db gives when it refuses a file
  test "a feature or a user workflow is refused at its KIND line" do
    assert refused("* ?export Export takes a saved filter\n:PROPERTIES:\n:KIND: F\n:END:\n") ==
             "f.org:3: a record of KIND F is no longer drafted"

    assert refused("* ?w W\n:PROPERTIES:\n:KIND: UW\n:END:\n") ==
             "f.org:3: a record of KIND UW is no longer drafted"
  end

  defp records(text) do
    {_, chunks} = RecordInFile.split(String.split(text, "\n"))

    Enum.map(chunks, fn c ->
      {:ok, r} = RecordInFile.read(c, "f.org")
      r
    end)
  end

  # BR-324 §1: recs-db refuses a file that shows it would break an invariant
  test "a handle in an edge or in the text that heads a record of the file is read" do
    rs =
      records(
        "* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nThe last day on which a ?quote can be accepted.\n"
      )

    assert :ok = RecordInFile.check_handles(rs, "f.org")
  end

  # BR-324 §2: recs-db refuses a file that shows it would break an invariant
  test "a handle in an edge that heads no record of the file is refused at the edge's line" do
    rs = records("* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nx\n")

    assert {:error, "f.org:4: ?quote heads no record of this file"} =
             RecordInFile.check_handles(rs, "f.org")
  end

  # BR-324: recs-db refuses a file that shows it would break an invariant
  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "a handle in the text that heads no record of the file is refused at its line, but not inside a block" do
    rs =
      records(
        "* ?e E\n:PROPERTIES:\n:KIND: SG\n:END:\n#+begin_src html\n<a href=\"?q\">\n#+end_src\nSee [[?quote]].\n"
      )

    assert {:error, "f.org:8: ?quote heads no record of this file"} =
             RecordInFile.check_handles(rs, "f.org")
  end

  # BR-324: recs-db refuses a file that shows it would break an invariant
  # BR-318 §2: An identifier takes the place of a handle only inside an edge
  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "a bare handle in the text, in prose or in a block, is plain text; a handle in an edge that heads no record is refused" do
    plain =
      records(
        "* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nA ?quote is a price.\n#+begin_src json\n{\"ids\": {\"?quote\": \"UL-36\"}}\n[[?quote]]\n#+end_src\n"
      )

    assert :ok = RecordInFile.check_handles(plain, "f.org")

    edge = records("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nA ?quote is a price, see [[?quote §2]].\n")

    assert {:error, "f.org:5: ?quote heads no record of this file"} =
             RecordInFile.check_handles(edge, "f.org")
  end

  # BR-324 §1: recs-db refuses a file that shows it would break an invariant
  # IO-225: An edge in a record's text
  test "a handle in a described edge that heads a record of the file is read" do
    rs =
      records(
        "* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nThe last day on which a [[?quote][quote]] can be accepted.\n"
      )

    assert :ok = RecordInFile.check_handles(rs, "f.org")
  end

  test "a handle in a described edge that heads no record of the file is refused at its line, and a described edge with sections is no edge" do
    rs = records("* ?e E\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nA price.\nThe last day on which a [[?quote][quote]] can be accepted.\n")

    # IO-231: A handle or an identifier in a file
    # BR-309: A file or object not wholly in its form is refused whole
    assert_match {:error, "f.org:4: ?quote heads no record of this file"} =
             RecordInFile.check_handles(rs, "f.org"),
           "a handle the record uses that heads no record of the file is refused at the first line naming it"

    # IO-225: An edge in a record's text
    # BR-309: A file or object not wholly in its form is refused whole
    assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nA price.\nThe last day on which a [[?quote][quote]] can be accepted.\n") ==
             "f.org:6: [[?quote][quote]] gives words for ?quote, which this record neither uses nor calls",
           "a described edge naming a handle the record neither uses nor calls is refused at its line"

    # IO-225: An edge in a record's text
    # BR-309: A file or object not wholly in its form is refused whole
    assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nSee [[?quote §2][quote]].\n") ==
             "f.org:5: [[?quote §2][quote]] is no edge recs-db reads",
           "a described edge with sections is refused at its line as no edge, not as a handle that heads no record"
  end

  # BR-324 §3: recs-db refuses a file that shows it would break an invariant
  test "two records headed by one handle are refused at the second" do
    rs =
      records(
        "* ?q A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n* ?q B\n:PROPERTIES:\n:KIND: UL\n:END:\ny\n"
      )

    assert {:error, "f.org:6: ?q already heads a record of this file"} =
             RecordInFile.check_handles(rs, "f.org")
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232 §kind: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a KIND fault on an earlier line is given before an edge-name fault on a later line" do
    assert refused("* ?e E\n:PROPERTIES:\n:KIND: F\n:USE: ?q\n:END:\n") ==
             "f.org:3: a record of KIND F is no longer drafted"
  end

  # BR-324 §2: recs-db refuses a file that shows it would break an invariant
  # UI-188: The reply recs-db gives when it refuses a file
  test "the earliest fault by line is given, a duplicate heading or an unheaded handle" do
    rs =
      records(
        "* ?a A\n:PROPERTIES:\n:KIND: UL\n:USES: ?nope\n:END:\nx\n* ?b B\n:PROPERTIES:\n:KIND: UL\n:END:\ny\n* ?b C\n:PROPERTIES:\n:KIND: UL\n:END:\nz\n"
      )

    assert {:error, "f.org:4: ?nope heads no record of this file"} =
             RecordInFile.check_handles(rs, "f.org")
  end

  # IO-231: A handle or an identifier in a file
  # BR-309: A file or object not wholly in its form is refused whole
  test "a name in an edge that is no handle and no identifier is refused at its line, and is not read as the handle it holds" do
    for {edge, name} <- [{":USES: x?quote", "x?quote"}, {":CITES: EX-2; UL-20261015-jvrn §1 from 2", "UL-20261015-jvrn"}, {":CALLS: ?Loan", "?Loan"}, {":BELONGS_TO: bc-1", "bc-1"}] do
      assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n#{edge}\n:END:\ny\n") == "f.org:4: #{name} is no handle and no identifier"
    end

    assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n:SUPERSEDES: EX-3, EX-20261015-jvrn\n:END:\ny\n") == "f.org:4: EX-20261015-jvrn is no identifier"
  end

  # IO-225: An edge in a record's text
  # IO-231: A handle or an identifier in a file
  # BR-309: A file or object not wholly in its form is refused whole
  test "an edge in the text that names a record by a dated identifier is refused at its line" do
    assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\ny\nAs [[UL-20261015-jvrn §1]] says.\n") == "f.org:6: [[UL-20261015-jvrn §1]] is no edge recs-db reads"
  end

  # IO-232: A record in a file
  test "a use case in a file is sent with the fields and sections read out of its text" do
    {:ok, r} =
      read(
        "* ?uc Renew a loan\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Stakeholders and interests\n- i1. Borrower – wants to keep the book.\n** Main success scenario\n1. The borrower renews.\n"
      )

    assert r["fields"] == %{
             "actor" => "Borrower",
             "scope" => "The library",
             "level" => "User goal"
           }

    assert r["sections"] == [
             %{"kind" => "Interest", "key" => "i1", "stakeholder" => "Borrower", "text" => "wants to keep the book."},
             %{"kind" => "Step", "key" => "1", "text" => "The borrower renews."}
           ]
  end

  # IO-232: A record in a file
  # BR-309: A file or object not wholly in its form is refused whole
  test "a refusal of the text's form points at its line in the file" do
    assert refused(
             "* ?uc U\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nA\n** Scope\nS\n** Level\nSubfunction\n** Notes\nx\n** Main success scenario\n1. x\n"
           ) == "f.org:11: Notes is no section of a use case"
  end

  # IO-226: The text of a data description
  # BR-324: recs-db refuses a file that shows it would break an invariant
  test "a handle in the line citing a data description's IMPORTS edges that heads no record of the file is refused at its line" do
    text = "* ?dd D\n:PROPERTIES:\n:KIND: DD\n:IMPORTS: ?base\n:END:\n[[?base]]\n#+begin_src lean\n/-- A. -/\nstructure A where\n  x : Nat\n#+end_src\n"

    assert {:error, "f.org:4: ?base heads no record of this file"} =
             RecordInFile.check_handles(records(text), "f.org")

    assert {6, "?base heads no record of this file"} =
             RecordInFile.handle_fault(Enum.map(records(text), &Map.put(&1, :edges, [])))

    assert :ok =
             RecordInFile.check_handles(records(text <> "* ?base B\n:PROPERTIES:\n:KIND: DD\n:END:\n#+begin_src lean\nstructure B where\n  x : Nat\n#+end_src\n"), "f.org")
  end

  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "a handle elsewhere in a lean block is plain text" do
    text = "* ?dd D\n:PROPERTIES:\n:KIND: DD\n:END:\n#+begin_src lean\n/-- About ?base. -/\nstructure A where\n  x : Nat\n#+end_src\n"
    assert :ok = RecordInFile.check_handles(records(text), "f.org")
  end

  # BR-324: recs-db refuses a file that shows it would break an invariant
  # UI-188: The reply recs-db gives when it refuses a file
  test "the fault given is the one at the lowest line of the text" do
    text = "* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\nSee [[?b]].\nAnd [[?a]].\n"
    assert {:error, "f.org:5: ?b heads no record of this file"} = RecordInFile.check_handles(records(text), "f.org")
  end

  test "an I/O record's text ending at a list's opening line is refused at that line, not at the heading" do
    text = "* ?slip Loan slip\n:PROPERTIES:\n:KIND: IO\n:END:\nD.\n\nFormat: F.\n\nEach rule:\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert refused(text) == ~s(f.org:9: this line opens a list "Each rule:" with no entry under it),
           "the record is refused at line 9 of the file, the line Each rule:, as opening a list with no entry"
  end

  test "an I/O record whose entry's keys hold two things out of their form is refused with a line for each, at that entry, and none for a later line" do
    text =
      "* ?slip Loan slip\n:PROPERTIES:\n:KIND: IO\n:END:\nD.\n\nFormat: F.\n\nEach rule:\n" <>
        "- due [[EX-3 §2]] [[EX-37][ ]]: the day.\n- due]: the day.\n\nExample:\n\n    z\n\nz.\n"

    # UI-188 §1: The reply recs-db gives when it refuses a file
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert refused(text) ==
             "f.org:10: this entry's key holds a cites edge, where a key holds only a uses edge\n" <>
               "f.org:10: this entry's key holds a uses edge whose words open or end with a space",
           "the record is refused with two lines at line 10, one for each thing its keys hold out of their form, and none for line 11"
  end

  test "an I/O record with no text is refused as having no decision" do
    text = "* ?slip Loan slip\n:PROPERTIES:\n:KIND: IO\n:END:\n"
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert refused(text) == "f.org:5: this I/O record's text has no decision",
           "the record with no text is refused at line 5, where its text would open, as having no decision"
  end

  test "a UI record's conditions are read as its sections, and one of them holds the edge that names it after from" do
    {:ok, r} =
      read(
        "* ?renewal-refused The reply that tells a borrower a renewal is refused\n:PROPERTIES:\n:KIND: UI\n:USES: EX-36 from 1\n:END:\n" <>
          "The library's desk refuses a renewal. Say 'No.'\n\n1. Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'\n\nExample:\n\n    No.\n"
      )

    # IO-232: A record in a file
    # IO-200: The text of a UI record
    # IO-230: A proposal as sent to the service
    assert {r["sections"], r["cites"]} ==
             {[%{"kind" => "Section", "key" => "1", "text" => "Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'"}],
              [%{"to" => "EX-36", "rel" => "USES", "from" => "1"}]},
           "the record is sent with §1, which holds the uses edge"
  end
end
