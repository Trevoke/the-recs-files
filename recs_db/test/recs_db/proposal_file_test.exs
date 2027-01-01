defmodule RecsDb.ProposalFileTest do
  use ExUnit.Case, async: true

  import RecsDb.TestMatch

  alias RecsDb.ProposalFile

  defp file(text) do
    path = RecsDb.TestTmp.path("proposal")
    File.write!(path, text)
    path
  end

  # IO-224: A proposal file
  # IO-230: A proposal as sent to the service
  test "a proposal file is read as the propose payload: its title, each record and each retirement, in order" do
    assert {:ok, %{payload: payload}} = ProposalFile.read("test/fixtures/define-a-quote")

    assert payload == %{
             "op" => "propose",
             "title" => "Define a quote",
             "source" => "?quote",
             "records" => [
               %{
                 "handle" => "?quote",
                 "kind" => "UL",
                 "title" => "Quote",
                 "text" =>
                   "The price offered for a set of line items, valid until its expiry date.\n",
                 "fields" => %{},
                 "sections" => [],
                 "cites" => [%{"to" => "EX-2", "rel" => "BELONGS_TO"}],
                 "supersedes" => []
               }
             ],
             "retires" => [
               %{
                 "id" => "EX-4",
                 "reason" => "Job notifications are sent by email,\nand no broker carries them.\n"
               }
             ],
             "moves" => []
           }
  end

  test "an I/O record is sent with the sections its lists give" do
    p =
      file(
        "#+TITLE: Print a loan slip\n#+SOURCE_RECORD: ?slip\n\n* ?slip Loan slip\n:PROPERTIES:\n:KIND: IO\n:END:\n" <>
          "Each loan slip is one line: the book's barcode, a space, and the day the book is due back.\n\n" <>
          "Format: ABNF (RFC 5234), for the slip printed when a book is lent.\n\n" <>
          "    slip     = barcode SP due LF\n\n" <>
          "Each rule:\n- barcode: the book's barcode. It has no default.\n- due: the day the book is due back. It has no default.\n\n" <>
          "Example:\n\n    31000417 2026-12-23\n\nThe book 31000417 is due back on 23 December 2026.\n"
      )

    result = ProposalFile.read(p)
    # IO-230: A proposal as sent to the service
    assert_match {:ok, %{payload: %{"records" => [record]}}} = result, "the file is read as a proposal of one record"

    # IO-230: A proposal as sent to the service
    # IO-181 §section: The text of an I/O record
    assert record["sections"] == [
             %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default."},
             %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default."}
           ],
           "the record is sent with §barcode and §due, each with its entry's text"
  end

  test "a proposal or revision file whose I/O entry's keys hold two things out of their form is refused with a line for each, at that entry, and none for a later line" do
    record =
      "* ?slip Loan slip\n:PROPERTIES:\n:KIND: IO\n:END:\nD.\n\nFormat: F.\n\nEach rule:\n" <>
        "- due [[EX-3 §2]] [[EX-37][ ]]: the day.\n- due]: the day.\n\nExample:\n\n    z\n\nz.\n"

    p = file("#+TITLE: Print a loan slip\n#+SOURCE_RECORD: ?slip\n\n" <> record)

    # UI-188 §1: The reply recs-db gives when it refuses a file
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert ProposalFile.read(p) ==
             {:error,
              "#{p}:13: this entry's key holds a cites edge, where a key holds only a uses edge\n" <>
                "#{p}:13: this entry's key holds a uses edge whose words open or end with a space"},
           "the proposal file is refused with two lines at line 13, one for each thing the entry's keys hold out of their form, and none for line 14"

    r = file("#+REVISES: TRF-7\n\n" <> record)

    # UI-188 §1: The reply recs-db gives when it refuses a file
    # IO-181: The text of an I/O record
    # BR-309: A file or object not wholly in its form is refused whole
    assert ProposalFile.read_revision(r) ==
             {:error,
              "#{r}:12: this entry's key holds a cites edge, where a key holds only a uses edge\n" <>
                "#{r}:12: this entry's key holds a uses edge whose words open or end with a space"},
           "the revision file is refused with two lines at line 12, one for each thing the entry's keys hold out of their form, and none for line 13"
  end

  # UI-170 §4: The reply recs-db gives when the service refuses a record change
  test "each handle's title is given" do
    assert {:ok, %{handle_titles: %{"?quote" => "Quote"}}} = ProposalFile.read("test/fixtures/define-a-quote")
  end

  # UI-170 §4: The reply recs-db gives when the service refuses a record change
  test "each handle a revision file adds is given with its title" do
    p = file("#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:END:\nThe last day.\n")
    assert {:ok, %{handle_titles: %{"?expiry" => "Expiry date"}}} = ProposalFile.read_revision(p)
  end

  # BR-309 §6: A file or object not wholly in its form is refused whole
  # BR-278: recs-db points the service's refusal at the named record's heading
  test "each retired record's title is given for checking, and each heading's line" do
    assert {:ok, %{titles: titles, headings: headings}} =
             ProposalFile.read("test/fixtures/define-a-quote")

    assert titles == [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 11}]
    assert headings == %{"?quote" => 4, "EX-4" => 11}
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §title: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a file with no title is refused at its first line" do
    p = file("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: this file has no #+TITLE"} == ProposalFile.read(p)
  end

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  test "a file with no source record is refused at its first line" do
    p = file("#+TITLE: T\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: this file has no #+SOURCE_RECORD"} == ProposalFile.read(p)
  end

  # BR-324 §4: recs-db refuses a file that shows it would break an invariant
  test "a source record that heads no record of the file and is retired by none is refused at its line" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: ?renewal\n\n* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UC\n:SUPERSEDES: EX-3\n:END:\n")
    assert {:error, "#{p}:2: ?renewal is the handle of no record of this file, and the identifier of none it retires"} == ProposalFile.read(p)
  end

  # BR-324 §5: recs-db refuses a file that shows it would break an invariant
  # DD-68 §v4: Proposed record
  # BR-327 §8: A file or object is read in any case or order only where this rule says
  test "an edge given twice in one record is refused at its line, in a proposal file and in a revision file" do
    proposal = fn edges -> "#+TITLE: T\n#+SOURCE_RECORD: ?renew\n\n* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UC\n#{edges}\n:END:\n" end
    revision = fn edges -> "#+REVISES: TRF-7\n\n\n* EX-3 Renew a loan\n:PROPERTIES:\n:KIND: UC\n#{edges}\n:END:\n" end

    for {edges, line, twice} <- [
          {":CITES: EX-12 §1 from 2; EX-6 from 3; EX-12 §1 from 2", 7, "CITES gives EX-12 §1 from 2"},
          {":CITES: EX-12 §1, §2 from 2; EX-12 §2, §1 from 2", 7, "CITES gives EX-12 §2, §1 from 2"},
          {":CITES: EX-6\n:USES: EX-1; EX-1", 8, "USES gives EX-1"},
          {":SUPERSEDES: EX-3, EX-4, EX-3", 7, "SUPERSEDES gives EX-3"}
        ],
        {read, text} <- [{&ProposalFile.read/1, proposal.(edges)}, {&ProposalFile.read_revision/1, revision.(edges)}] do
      p = file(text)
      assert read.(p) == {:error, "#{p}:#{line}: #{twice} twice in this record"}
    end
  end

  # DD-67: Edge
  # BR-324: recs-db refuses a file that shows it would break an invariant
  test "edges of one record that differ in their name, the record they name, its sections or the section that holds them are read" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?renew\n\n* ?renew The renewal screen\n:PROPERTIES:\n:KIND: UI\n" <>
          ":CITES: EX-12; EX-12 §1; EX-12 §1, §2; EX-12 §1 from 2; EX-12 §1 from 3; EX-6\n:USES: EX-12\n:END:\nThe desk shows it.\n\nExample:\n\n    Renew\n" <>
          "* ?return The return screen\n:PROPERTIES:\n:KIND: UI\n:CITES: EX-12; EX-6\n:END:\nThe desk shows it.\n\nExample:\n\n    Return\n"
      )

    assert {:ok, _} = ProposalFile.read(p)
  end

  # IO-224: A proposal file
  test "a source record is the handle of a record of the file or the identifier of a record it retires, and is sent as source" do
    assert {:ok, %{payload: %{"source" => "?quote"}}} = ProposalFile.read("test/fixtures/define-a-quote")

    p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Use pub/sub for job notifications\nGone.\n")
    assert {:ok, %{payload: %{"source" => "EX-4"}}} = ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a keyword the file does not read is refused at its line" do
    p = file("#+AUTHOR: Ola\n#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: AUTHOR is no keyword this file reads"} == ProposalFile.read(p)
  end

  # BR-310 §1: recs-db does not send a file twice
  test "a file that carries a proposal keyword was sent already, and is refused at that line" do
    assert {:error,
            "test/fixtures/sent-twice:3: this file was sent already, as TRF-9; a change to TRF-9 goes in a revision file"} ==
             ProposalFile.read("test/fixtures/sent-twice")
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §record: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a record headed by an identifier is refused at its heading" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n\n* EX-36 Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")

    assert {:error, "#{p}:10: a record of a proposal file is headed by a handle"} ==
             ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §retirement: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a retirement with no reason is refused at its heading" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n\n* Retire EX-4 Use pub/sub for job notifications\n\n")
    assert {:error, "#{p}:10: the retirement of EX-4 gives no reason"} == ProposalFile.read(p)
  end

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  test "a retirement with no reason, of the source record, is refused at its heading, whatever else the file retires" do
    for {before, line} <- [{"", 4}, {"* Retire EX-5 Return a book\nGone.\n\n", 7}] do
      p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n#{before}* Retire EX-4 Use pub/sub for job notifications\n")

      assert ProposalFile.read(p) == {:error, "#{p}:#{line}: the retirement of EX-4 gives no reason"},
             "the refusal names the reason left out, at line #{line}, and not the source record"
    end
  end

  # BR-324 §2: recs-db refuses a file that shows it would break an invariant
  test "a handle that heads no record of the file is refused" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?expiry\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nx\n"
      )

    assert {:error, "#{p}:7: ?quote heads no record of this file"} == ProposalFile.read(p)
  end

  # BR-324 §2: recs-db refuses a file that shows it would break an invariant
  # UI-188: The reply recs-db gives when it refuses a file
  test "the fault on the lowest line of the file is the one given, whichever check finds it" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:USES: ?nowhere\n:END:\nx\n\n* ?b B\n:PROPERTIES:\n:KIND: ZZ\n:END:\nx\n"
      )

    assert {:error, "#{p}:7: ?nowhere heads no record of this file"} == ProposalFile.read(p)
  end

  # BR-309 §2: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  test "where a block has no end line, the first wrong line is the one given, before the block or its own" do
    head = "#+TITLE: T\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n"
    term = ":END:\nA borrowing.\n"
    open = "#+begin_src html\nx\n"
    use_case = String.replace(head, "UL", "UC") <> ":END:\n** Primary actor\nBorrower\n"

    for {said, read, text, given} <- [
          {"an edge name before it", :read, head <> ":USE: ?book\n" <> term <> "* ?book Book\n:PROPERTIES:\n:KIND: UI\n:END:\nThe book.\n\n" <> open, "7: USE is no edge name recs-db reads"},
          {"a source record of no record before it", :read, String.replace(head, "RECORD: ?loan", "RECORD: ?card") <> term <> open, "2: ?card is the handle of no record of this file, and the identifier of none it retires"},
          {"an edge name before it, in a revision file", :read_revision, "#+REVISES: TRF-1\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n:USE: ?book\n" <> term <> open, "6: USE is no edge name recs-db reads"},
          {"a heading before it, after a block that has one", :read, use_case <> "#+begin_src html\n** x\n#+end_src\n** Notes\nx\n" <> open, "13: Notes is no section of a use case"},
          {"an edge name after it", :read, head <> term <> open <> "* ?book Book\n:PROPERTIES:\n:KIND: UL\n:USE: ?loan\n" <> term, "9: this block has no end line"},
          {"the source record after it", :read, String.replace(head, "RECORD: ?loan", "RECORD: ?book") <> term <> open <> "* ?book Book\n:PROPERTIES:\n:KIND: UL\n" <> term, "9: this block has no end line"},
          {"the sections a use case must have after it", :read, use_case <> open <> "** Scope\nThe library\n** Level\nSubfunction\n** Main success scenario\n1. x\n", "10: this block has no end line"},
          {"a line citing its imports before it, in a data description", :read, String.replace(head, "UL", "DD") <> ":IMPORTS: DD-1\n:END:\n[[DD-1]]\n#+begin_src lean\nx\n", "10: this block has no end line"}
        ] do
      path = file(text)
      assert apply(ProposalFile, read, [path]) == {:error, "#{path}:#{given}"}, "with #{said}, the line given is #{given}"
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  test "of two wrong lines of one record, the first is the one given, whatever is wrong with each" do
    head = "#+TITLE: T\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n"
    use_case = head <> ":KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n"

    for {said, text, given} <- [
          {"an edge's value, then an edge name", head <> ":KIND: UL\n:USES: book?\n:USE: ?book\n:END:\nA borrowing.\n", "7: book? is no handle and no identifier"},
          {"a level, then a section's name", use_case <> "** Level\nTask\n** Notes\nx\n** Main success scenario\n1. x\n", "13: Task is no level: Summary, User goal or Subfunction"},
          {"a level, then a step", use_case <> "** Level\nTask\n** Main success scenario\nx\n", "13: Task is no level: Summary, User goal or Subfunction"},
          {"a step, then a section's name", use_case <> "** Level\nSubfunction\n** Main success scenario\nx\n** Notes\nx\n", "15: this line is none of the lines its section holds"},
          {"a section with nothing under it, then a section's name", head <> ":KIND: ADR\n:END:\n** Context\n** Decision\nx\n** Consequences\nx\n** Notes\nx\n", "8: Context has nothing under it"},
          {"a section with nothing under it, then sections out of order", head <> ":KIND: ADR\n:END:\n** Context\n** Consequences\nx\n** Decision\nx\n", "8: Context has nothing under it"},
          {"an invariant's number, then a line after the block", head <> ":KIND: DD\n:END:\n#+begin_src lean\n  /-- P. -/\n  v2 : n > 0\n#+end_src\nx\n", "10: v2 is not numbered v1"},
          {"a line before the block, then a second block", head <> ":KIND: DD\n:END:\nx\n#+begin_src lean\n#+end_src\n#+begin_src lean\n#+end_src\n", "8: a data description's text holds nothing outside its lean block but one line of citations before it"},
          {"an invariant's number, then an import line", head <> ":KIND: DD\n:END:\n#+begin_src lean\n  /-- P. -/\n  v2 : n > 0\nimport «DD-1»\n#+end_src\n", "10: v2 is not numbered v1"}
        ] do
      path = file(text)
      assert ProposalFile.read(path) == {:error, "#{path}:#{given}"}, "of #{said}, the line given is #{given}"
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  test "a wrong line is the one given whatever line after it is wrong, in its record or in its move" do
    head = "#+TITLE: T\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n:END:\nA borrowing.\n\n"
    revision = "#+REVISES: TRF-1\n\n* UL-3 Loan\n:PROPERTIES:\n:KIND: UL\n:END:\nA borrowing.\n\n"
    term = ":PROPERTIES:\n:KIND: UL\n"
    use_case = "** Primary actor\nBorrower\n** Scope\nThe library\n** Level\n"
    decision = ":PROPERTIES:\n:KIND: ADR\n:END:\n** Context\n"

    for {said, read, text, given} <- [
          {"a heading that is an identifier, then an edge name", :read, head <> "* UL-3 Fine\n" <> term <> ":USE: ?loan\n:END:\nx\n", "10: a record of a proposal file is headed by a handle"},
          {"a heading that is an identifier, then a level", :read, head <> "* UC-3 Renew\n:PROPERTIES:\n:KIND: UC\n:END:\n" <> use_case <> "Task\n** Main success scenario\n1. x\n", "10: a record of a proposal file is headed by a handle"},
          {"a heading that is no name, then an edge name, in a revision file", :read_revision, revision <> "* fine Fine\n" <> term <> ":USE: UL-3\n:END:\nx\n", "9: fine is no handle and no identifier"},
          {"an attachment that is not there, then a section's name", :read, head <> "* ?screen Screen\n" <> decision <> "[[file:gone.png][it]]\n** Decision\nx\n** Consequences\nx\n** Notes\nx\n", "15: gone.png is no file recs-db can read: no such file or directory"},
          {"an identifier the file names already, then an edge name", :read_revision, revision <> "* UL-3 Loan\n" <> term <> ":USE: UL-4\n:END:\nx\n", "9: UL-3 is named twice in this file"},
          {"an identifier the file names already, then a removal with text under it", :read_revision, String.replace(revision, "A borrowing.\n\n", "A borrowing.\n\n* Remove UL-3\n") <> "x\n", "9: UL-3 is named twice in this file"},
          {"an identifier the file names already, then a line that is no move", :read_revision, revision <> "* Move UL-3 Loan\n:PROPERTIES:\n:CITES: UL-4\n:END:\n", "9: UL-3 is named twice in this file"},
          {"an identifier the record carries already, then an edge name", :read, head <> "* ?fine Fine\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-3\n:USE: ?loan\n:END:\nx\n", "13: ?fine carries an identifier already"},
          {"a move to a record the file does not hold, then a line that is no move", :read, head <> "* Move UL-3 Fine\n:PROPERTIES:\n:CITES: ADR-7 to ?card\n:USE: x\n:END:\n", "12: ?card heads no record of this file"},
          {"a line that says the file was sent, then another", :read, String.replace(head, "?loan\n\n", "?loan\n#+PROPOSAL: TRF-1\n#+PROPOSAL: TRF-2\n\n"), "3: this file was sent already, as TRF-1; a change to TRF-1 goes in a revision file"},
          {"an interest's section with nothing under it, then a step", :read, String.replace(head, "UL", "UC") |> String.replace("A borrowing.\n\n", use_case) |> Kernel.<>("User goal\n** Stakeholders and interests\n** Main success scenario\nx\n"), "14: this use case has no interest, and its level is User goal"}
        ] do
      path = file(text)
      assert apply(ProposalFile, read, [path]) == {:error, "#{path}:#{given}"}, "of #{said}, the line given is #{given}"
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  # IO-216: The text of a use case
  # BR-327 §6: A file or object is read in any case or order only where this rule says
  test "a use case's interests written under a second heading are refused at that heading, not as none" do
    head = "#+TITLE: T\n#+SOURCE_RECORD: ?lend\n\n* ?lend Lend\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Stakeholders and interests\n** Stakeholders and interests\n"
    scenario = "** Main success scenario\n1. x\n"
    p = file(head <> "- i1. Borrower – wants to keep the book.\n" <> scenario)
    assert ProposalFile.read(p) == {:error, "#{p}:15: Stakeholders and interests is written twice"}, "the second heading is the wrong line, as an interest stands under it"
    p = file(head <> scenario)
    assert ProposalFile.read(p) == {:error, "#{p}:14: this use case has no interest, and its level is User goal"}, "where neither holds an interest, the first heading is the wrong line"
  end

  # IO-224: A proposal file
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-188: The reply recs-db gives when it refuses a file
  test "a line of a move outside its edges is refused at that line, in a proposal file and in a revision file" do
    above = "this line stands between the move's heading and its :PROPERTIES:"
    below = "a move has no text under its edges"

    for {read, head, to} <- [{:read, "#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Use pub/sub\nGone.\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n\n", "?a"}, {:read_revision, "#+REVISES: TRF-1\n\n", "EX-9"}],
        edges = ":PROPERTIES:\n:CITES: EX-3 to #{to}\n:END:\n",
        {said, under, at, given} <- [
          {"words above the edges", "Stray words.\n" <> edges, 1, above},
          {"an empty line above the edges", "\n" <> edges, 1, above},
          {"words under the edges", edges <> "Stray words.\n", 4, below},
          {"words under the edges, after an empty line", edges <> "\nStray words.\n", 5, below},
          {"edges a second time", edges <> edges, 4, below},
          {"words above the edges and a wrong edge", "Stray words.\n" <> String.replace(edges, "CITES", "KIND"), 1, above},
          {"words under a wrong edge", String.replace(edges, "CITES", "KIND") <> "Stray words.\n", 2, "KIND is no edge a move moves"}
        ] do
      p = file(head <> "* Move EX-5 Return a book\n" <> under)
      line = length(String.split(head, "\n")) + at
      assert apply(ProposalFile, read, [p]) == {:error, "#{p}:#{line}: #{given}"}, "#{read} of a move with #{said} points at line #{line}"
    end
  end

  # IO-224: A proposal file
  # IO-203: A revision file
  test "empty lines after a move's edges are read" do
    move = "* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:END:\n"
    assert_match {:ok, %{payload: %{"moves" => [_, _]}}} = ProposalFile.read_revision(file("#+REVISES: TRF-1\n\n" <> move <> "\n\n" <> String.replace(move, "EX-5", "EX-6") <> "\n")), "both moves are read"
  end

  # BR-327 §10: A file or object is read in any case or order only where this rule says
  test "a proposal file whose source record keyword comes before its title keyword is read whole" do
    p = file("#+SOURCE_RECORD: ?a\n#+TITLE: Define a loan\n\n* ?a Loan\n:PROPERTIES:\n:KIND: UL\n:END:\nA book lent.\n")
    assert_match {:ok, %{payload: payload}} = ProposalFile.read(p), "the file is read, not refused"

    assert payload == %{
             "op" => "propose",
             "title" => "Define a loan",
             "source" => "?a",
             "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "Loan", "text" => "A book lent.\n", "fields" => %{}, "sections" => [], "cites" => [], "supersedes" => []}],
             "retires" => [],
             "moves" => []
           },
           "the title, the source record and the record are each read"
  end

  # BR-327: A file or object is read in any case or order only where this rule says
  test "a revision file whose title keyword comes before its revises keyword is read whole" do
    p = file("#+TITLE: Define a loan\n#+REVISES: TRF-7\n\n* Remove EX-4\n")
    assert_match {:ok, %{payload: payload}} = ProposalFile.read_revision(p), "the file is read, not refused"

    assert payload == %{"op" => "revise", "proposal" => "TRF-7", "title" => "Define a loan", "records" => [], "retires" => [], "moves" => [], "remove" => ["EX-4"]},
           "the title, the proposal revised and the removal are each read"
  end

  # IO-224: A proposal file
  # IO-203: A revision file
  # BR-309: A file or object not wholly in its form is refused whole
  # BR-327 §2: A file or object is read in any case or order only where this rule says
  # UI-188: The reply recs-db gives when it refuses a file
  test "a keyword written twice is refused at the second, in a proposal file and in a revision file, whatever its case" do
    record = "\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n"

    for {read, keywords, given} <- [
          {:read, "#+TITLE: U\n#+TITLE: T\n#+SOURCE_RECORD: ?a\n", "2: TITLE is written twice in this file"},
          {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+title: T\n", "3: TITLE is written twice in this file"},
          {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+SOURCE_RECORD: ?a\n", "3: SOURCE_RECORD is written twice in this file"},
          {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?b\n#+SOURCE_RECORD: ?a\n", "2: ?b is the handle of no record of this file, and the identifier of none it retires"},
          {:read_revision, "#+REVISES: TRF-1\n#+REVISES: TRF-2\n", "2: REVISES is written twice in this file"},
          {:read_revision, "#+REVISES: first\n#+REVISES: TRF-2\n", "1: first is no identifier"},
          {:read_revision, "#+REVISES: TRF-1\n#+TITLE: U\n#+TITLE: T\n", "3: TITLE is written twice in this file"},
          {:read, "#+TITLE:\n#+TITLE: T\n#+SOURCE_RECORD: ?a\n", "2: TITLE is written twice in this file"},
          {:read, "#+SOURCE_RECORD: ?a\n#+TITLE:\n#+TITLE: T\n", "3: TITLE is written twice in this file"},
          {:read, "#+TITLE: T\n#+SOURCE_RECORD:\n#+SOURCE_RECORD: ?a\n", "3: SOURCE_RECORD is written twice in this file"},
          {:read, "#+TITLE:\n#+TITLE:\n#+SOURCE_RECORD: ?a\n", "1: this file has no #+TITLE"},
          {:read_revision, "#+REVISES:\n#+REVISES: TRF-1\n", "2: REVISES is written twice in this file"}
        ] do
      p = file(keywords <> record)
      assert apply(ProposalFile, read, [p]) == {:error, "#{p}:#{given}"}, "#{read} of #{inspect(keywords)} gives #{given}"
    end
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232 §kind: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a handle headed by a record that cannot be read is not reported as heading nothing" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:USES: ?b\n:END:\nx\n\n* ?b B\n:PROPERTIES:\n:KIND: ZZ\n:END:\nx\n"
      )

    assert {:error, "#{p}:13: ZZ is no category's prefix"} == ProposalFile.read(p)
  end

  # BR-310 §1: recs-db does not send a file twice
  test "a proposal keyword on line 3 is refused ahead of a bad keyword on line 4" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+PROPOSAL: TRF-1\n#+AUTHOR: Ola\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")

    assert {:error,
            "#{p}:3: this file was sent already, as TRF-1; a change to TRF-1 goes in a revision file"} ==
             ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §title: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a missing title is refused at line 1 ahead of a bad keyword on line 3" do
    p = file("\n\n#+AUTHOR: Ola\n")
    assert {:error, "#{p}:1: this file has no #+TITLE"} == ProposalFile.read(p)
  end

  # BR-324 §2: recs-db refuses a file that shows it would break an invariant
  # UI-188: The reply recs-db gives when it refuses a file
  test "an unheaded handle in the edges of a record that cannot be read is refused ahead of its bad KIND" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:USES: ?nowhere\n:KIND: ZZ\n:END:\nx\n")
    assert {:error, "#{p}:6: ?nowhere heads no record of this file"} == ProposalFile.read(p)
  end

  defp moving(line),
    do:
      file(
        String.replace(
          File.read!("test/fixtures/move-proposal"),
          ":CITES: EX-3 §4 from 2 to ?renew §5",
          line
        )
      )

  # IO-224 §move: A proposal file
  # IO-230 §moves: A proposal as sent to the service
  test "a Move heading is sent as the moves of its record's edges" do
    assert {:ok, %{payload: %{"moves" => moves}}} =
             ProposalFile.read("test/fixtures/move-proposal")

    assert moves == [
             %{
               "record" => "EX-5",
               "edge" => %{"to" => "EX-3", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
               "successor" => "?renew",
               "sections" => ["5"]
             }
           ]
  end

  # IO-224 §move: A proposal file
  # IO-230 §moves: A proposal as sent to the service
  test "several edges of one kind under one Move are each a move" do
    assert {:ok, %{payload: %{"moves" => [a, b]}}} =
             ProposalFile.read(moving(":USES: EX-2 to ?renew; EX-4 to ?renew"))

    assert {a["edge"], b["edge"]} ==
             {%{"to" => "EX-2", "rel" => "USES"}, %{"to" => "EX-4", "rel" => "USES"}}

    assert {a["sections"], b["sections"]} == {[], []}
  end

  # BR-309 §3: A file or object not wholly in its form is refused whole
  # IO-224 §move: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move under an edge name it does not read is refused at the line" do
    p = moving(":SUPERSEDES: EX-3 to ?renew")
    assert {:error, "#{p}:22: SUPERSEDES is no edge a move moves"} == ProposalFile.read(p)
  end

  # BR-324: recs-db refuses a file that shows it would break an invariant
  # DD-64 §v6: Proposal
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move to a name that heads no record of the file is refused at the line" do
    p = moving(":CITES: EX-3 §4 from 2 to ?absent §5")
    assert {:error, "#{p}:22: ?absent heads no record of this file"} == ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224: A proposal file
  test "a moved record's title is given for checking" do
    assert {:ok, %{titles: [%{id: "EX-5", title: "Return a book", line: 20}]}} =
             ProposalFile.read("test/fixtures/move-proposal")
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-232 §kind: A record in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move fault on a later line yields to an earlier record fault" do
    p =
      file(
        File.read!("test/fixtures/move-proposal")
        |> String.replace(":KIND: UC", ":KIND: ZZ")
        |> String.replace("to ?renew §5", "to ?absent §5")
      )

    assert {:error, "#{p}:6: ZZ is no category's prefix"} == ProposalFile.read(p)
  end

  # BR-324: recs-db refuses a file that shows it would break an invariant
  # DD-64 §v6: Proposal
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move fault on an earlier line is given ahead of a later record fault" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to ?nowhere\n:END:\n\n* ?a A\n:PROPERTIES:\n:KIND: ZZ\n:END:\nx\n"
      )

    assert {:error, "#{p}:6: ?nowhere heads no record of this file"} == ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §move: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move with no drawer is refused at its heading line" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Use pub/sub\nGone.\n\n* Move EX-5 Return a book\nx\n")
    assert {:error, "#{p}:7: the move of EX-5 gives no edge"} == ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §move: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move with a drawer of no edge line is refused at its heading line" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Use pub/sub\nGone.\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:END:\n")
    assert {:error, "#{p}:7: the move of EX-5 gives no edge"} == ProposalFile.read(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §move: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move line that is no move of an edge is refused at the line" do
    p = moving(":CITES: EX-3 §4 from 2 ?renew §5")
    assert {:error, "#{p}:22: this line is no move of an edge"} == ProposalFile.read(p)
  end

  @titles [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 10}]

  # BR-309 §1, §6: A file or object not wholly in its form is refused whole
  test "a title the records database holds passes" do
    assert :ok =
             ProposalFile.check_titles(@titles, "f.org", fn "EX-4" ->
               {:ok, "Use pub/sub for job notifications"}
             end)
  end

  # BR-309 §6: A file or object not wholly in its form is refused whole
  test "a title the records database does not hold for its identifier is refused at its heading" do
    assert {:error, "f.org:10: the records database holds EX-4 as Serve over HTTP"} =
             ProposalFile.check_titles(@titles, "f.org", fn "EX-4" -> {:ok, "Serve over HTTP"} end)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-224 §retirement: A proposal file
  # UI-188: The reply recs-db gives when it refuses a file
  test "an identifier the records database does not hold is refused at its heading" do
    assert {:error, "f.org:10: the records database holds no EX-4"} =
             ProposalFile.check_titles(@titles, "f.org", fn _ -> :none end)
  end

  # BR-306 §1: recs-db writes the identifiers the service drew into the file
  test "write_pairs writes the proposal keyword under the source record" do
    p = file("#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\nx\n")
    assert :ok = ProposalFile.write_pairs(p, "TRF-2", %{})
    assert File.read!(p) |> String.starts_with?("#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+PROPOSAL: TRF-2\n\n")
  end

  # BR-306 §1: recs-db writes the identifiers the service drew into the file
  # BR-201: recs-db reads no line of a block as a heading, edge or section
  test "write_pairs writes nothing into a block or into a Move's edges" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\n#+begin_src org\n* ?a inside\n:END:\n#+end_src\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to ?a\n:END:\n"
      )

    assert :ok = ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "UI-4"})

    assert File.read!(p) ==
             "#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+PROPOSAL: TRF-2\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:IDENTIFIER: UI-4\n:END:\n#+begin_src org\n* ?a inside\n:END:\n#+end_src\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to ?a\n:END:\n"
  end

  # BR-306 §5: recs-db writes the identifiers the service drew into the file
  # UI-123 §1: The reply recs-db gives when a proposal is made
  test "write_pairs leaves the file as it was when it cannot write a temporary file beside it" do
    dir = RecsDb.TestTmp.dir()
    p = Path.join(dir, "f.org")
    File.write!(p, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\nx\n")
    File.chmod!(dir, 0o555)
    on_exit(fn -> File.chmod!(dir, 0o755) end)

    assert {:error, "cannot write " <> _} =
             ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "UI-4"})

    assert File.read!(p) == "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\nx\n"
  end

  test "write_pairs leaves a read-only file in a writable folder as it was, its contents and its mode" do
    text = "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\nx\n"
    p = file(text)
    File.chmod!(p, 0o444)
    on_exit(fn -> File.chmod(p, 0o644) end)

    # UI-123 §1: The reply recs-db gives when a proposal is made
    # IO-182 §0: Exit statuses and streams of recs-db
    assert_match {:error, "cannot write " <> ^p <> ": " <> _} = ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "UI-4"}),
           "write_pairs of a read-only file gives the error that it cannot write it, naming its path"

    # UI-123 §1: The reply recs-db gives when a proposal is made
    assert File.read!(p) == text, "the read-only file's contents are as they were"
    # UI-123 §1: The reply recs-db gives when a proposal is made
    assert Bitwise.band(File.stat!(p).mode, 0o777) == 0o444, "the read-only file's mode is as it was"
  end

  test "write_pairs keeps the mode of the file it writes into" do
    for mode <- [0o600, 0o664, 0o755] do
      p = file("#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: SG\n:END:\nx\n")
      File.chmod!(p, mode)
      assert :ok = ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "SG-4"})

      # BR-306 §1: recs-db writes the identifiers the service drew into the file
      assert {File.read!(p) =~ ":IDENTIFIER: SG-4\n", Bitwise.band(File.stat!(p).mode, 0o777)} == {true, mode},
             "the file holds the identifier, and its mode is #{Integer.to_string(mode, 8)} still"
    end
  end

  # BR-306: recs-db writes the identifiers the service drew into the file
  test "write_pairs gives no IDENTIFIER to a record whose handle the ids do not hold" do
    p =
      file(
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\nx\n\n* ?b B\n:PROPERTIES:\n:KIND: UI\n:END:\ny\n"
      )

    assert :ok = ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "UI-4"})
    assert File.read!(p) =~ ":KIND: UI\n:IDENTIFIER: UI-4\n:END:\nx\n"
    assert File.read!(p) =~ "* ?b B\n:PROPERTIES:\n:KIND: UI\n:END:\ny\n"
  end

  defp review(p) do
    path = RecsDb.TestTmp.path("review")
    :ok = ProposalFile.write_review(path, Map.merge(%{"records" => [], "retires" => [], "moves" => []}, p))
    File.read!(path)
  end

  # IO-220 §proposal-identifier, §proposal-title, §status, §entry, §retired: A review file
  test "an open proposal shows each record's text and each retirement's reason" do
    assert review(%{
             "id" => "TRF-7",
             "title" => "Define a quote",
             "status" => nil,
             "records" => [%{"id" => "EX-36", "title" => "Quote", "text" => "The price offered for a set of line items, valid until its expiry date.\n", "cites" => []}],
             "retires" => [%{"id" => "EX-4", "title" => "Use pub/sub for job notifications", "reason" => "Job notifications are sent by email,\nand no broker carries them.\n"}]
           }) ==
             "#+TITLE: TRF-7: Define a quote\n#+STATUS: open\n\n* EX-36 Quote\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n"
  end

  # IO-220: A review file
  test "an accepted proposal that only retires has no entry" do
    assert review(%{"id" => "TRF-8", "title" => "Stop promising nightly backups", "status" => "Accepted",
                    "retires" => [%{"id" => "EX-9", "title" => "Back up the records every night", "reason" => "The records database is copied on every write.\n"}]}) ==
             "#+TITLE: TRF-8: Stop promising nightly backups\n#+STATUS: Accepted\n\n* Retire EX-9 Back up the records every night\nThe records database is copied on every write.\n"
  end

  # IO-220 §status, §entry: A review file
  test "an abandoned proposal still shows what it proposed" do
    assert review(%{"id" => "TRF-10", "title" => "Renew loans for a fixed period", "status" => "Abandoned",
                    "records" => [%{"id" => "EX-13", "title" => "Renew a loan", "text" => "** Primary actor\nBorrower\n", "cites" => []}]}) ==
             "#+TITLE: TRF-10: Renew loans for a fixed period\n#+STATUS: Abandoned\n\n* EX-13 Renew a loan\n** Primary actor\nBorrower\n"
  end

  describe "the review file of a proposal a revision removed a record from" do
    @proposed_at "2026-12-01T00:00:00.000000000Z"
    @revised_at "2026-12-02T00:00:00.000000000Z"
    @closed_at "2026-12-03T00:00:00.000000000Z"

    defp review_after_removal(status) do
      closed = if status, do: [%{"status" => status, "at" => @closed_at}], else: []
      changed = fn changes -> [%{"status" => "Proposed", "at" => @proposed_at, "reason" => nil} | Enum.map(changes, &Map.put(&1, "reason", nil))] end

      review(%{"id" => "TRF-7", "title" => "Define a loan", "status" => status, "history" => closed,
               "records" => [%{"id" => "EX-36", "title" => "Loan", "text" => "A book lent.\n", "cites" => [], "history" => changed.(closed)},
                             %{"id" => "EX-37", "title" => "Shelf", "text" => "Where a book stands.\n", "cites" => [],
                               "history" => changed.([%{"status" => "Abandoned", "at" => @revised_at}])}]})
    end

    test "has no entry for the removed record while the proposal is open" do
      # IO-220 §entry: A review file
      # BR-303 §1: A record a revision removes from its proposal is abandoned
      assert review_after_removal(nil) == "#+TITLE: TRF-7: Define a loan\n#+STATUS: open\n\n* EX-36 Loan\nA book lent.\n",
             "the review file has an entry for the record still proposed alone"
    end

    test "has no entry for the removed record once the proposal is accepted" do
      # IO-220 §entry: A review file
      # BR-303 §1: A record a revision removes from its proposal is abandoned
      assert review_after_removal("Accepted") == "#+TITLE: TRF-7: Define a loan\n#+STATUS: Accepted\n\n* EX-36 Loan\nA book lent.\n",
             "the review file has an entry for the accepted record alone"
    end

    test "has an entry for each record abandoned with the proposal, and none for the removed record" do
      # IO-220 §entry: A review file
      # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
      assert review_after_removal("Abandoned") == "#+TITLE: TRF-7: Define a loan\n#+STATUS: Abandoned\n\n* EX-36 Loan\nA book lent.\n",
             "the review file has an entry for the record abandoned with the proposal alone"
    end
  end

  # IO-220 §entry: A review file
  # IO-225: An edge in a record's text
  test "each entry's text shows each edge with the citation of the record it names" do
    out = review(%{"id" => "TRF-9", "title" => "T", "status" => nil,
                   "records" => [%{"id" => "EX-5", "title" => "Return a book", "text" => "A reserved book is refused, as [[EX-12 §2]] says.\n",
                                   "cites" => [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}]}]})

    assert out =~ "A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says.\n"
  end

  @move5 %{"record" => "EX-5", "title" => "Return a book", "rel" => "CITES", "from" => "2", "to" => "EX-3", "to_title" => "Renew a loan",
           "edge_sections" => ["4"], "successor" => "EX-13", "successor_title" => "Renew a loan", "sections" => ["5"]}

  # IO-220 §moved: A review file
  test "the review file gives each edge the proposal moves, under the record that holds it" do
    assert review(%{"id" => "TRF-9", "title" => "Renew loans for a fixed period", "status" => nil,
                    "records" => [%{"id" => "EX-13", "title" => "Renew a loan", "text" => "** Primary actor\nBorrower\n", "cites" => []}],
                    "moves" => [@move5]}) ==
             "#+TITLE: TRF-9: Renew loans for a fixed period\n#+STATUS: open\n\n* EX-13 Renew a loan\n** Primary actor\nBorrower\n\n* Move EX-5 Return a book\n- CITES EX-3 §4 from 2 to EX-13 §5\n"
  end

  # IO-220: A review file
  # DD-63: Identifier
  test "the records whose edges move come after the retirements, in identifier order" do
    move12 = %{@move5 | "record" => "EX-12", "title" => "Lend a book", "rel" => "USES", "from" => nil, "edge_sections" => [], "sections" => []}

    out = review(%{"id" => "TRF-9", "title" => "T", "status" => nil,
                   "retires" => [%{"id" => "EX-4", "title" => "Old", "reason" => "Gone.\n"}],
                   "moves" => [move12, @move5]})

    assert out =~ "* Retire EX-4 Old\nGone.\n\n* Move EX-5 Return a book\n- CITES EX-3 §4 from 2 to EX-13 §5\n\n* Move EX-12 Lend a book\n- USES EX-3 to EX-13\n"
  end

  defp review_moving(ids),
    do: review(%{"id" => "TRF-9", "title" => "T", "status" => nil, "moves" => Enum.map(ids, &%{@move5 | "record" => &1})})

  defp moves_in_order(ids),
    do: "#+TITLE: TRF-9: T\n#+STATUS: open\n" <> Enum.map_join(ids, "", &"\n* Move #{&1} Return a book\n- CITES EX-3 §4 from 2 to EX-13 §5\n")

  test "the records whose edges move come by their category's prefix, BC first and PERF last, then by number" do
    # IO-220 §moved: A review file
    # DD-63: Identifier
    assert review_moving(~w(PERF-1 BR-10 ADR-7 UL-1 DD-6 BR-9 IO-5 BC-2 SG-4 UC-10 UI-3)) ==
             moves_in_order(~w(BC-2 UL-1 UC-10 BR-9 BR-10 UI-3 SG-4 IO-5 DD-6 ADR-7 PERF-1)),
           "the review file lists the moves of records of the ten categories by prefix, BC first and PERF last, then by number"
  end

  # IO-203 §title, §record-headed-by-an-identifier, §removal: A revision file
  # IO-191: A revision as sent to the service
  test "a revision replaces a record by its identifier and removes a retirement, and keeps the title" do
    assert {:ok, %{payload: payload}} = ProposalFile.read_revision("test/fixtures/revision-replace")

    assert payload == %{
             "op" => "revise",
             "proposal" => "TRF-7",
             "records" => [
               %{"id" => "EX-36", "kind" => "UL", "title" => "Quote",
                 "text" => "The price offered for a set of line items, valid for thirty days.\n",
                 "fields" => %{}, "sections" => [], "cites" => [%{"to" => "EX-2", "rel" => "BELONGS_TO"}], "supersedes" => []}
             ],
             "retires" => [],
             "moves" => [],
             "remove" => ["EX-4"]
           }
  end

  # IO-203 §title, §retirement: A revision file
  # IO-191 §title, §retires: A revision as sent to the service
  test "a revision gives a new title and rewords a retirement's reason" do
    assert {:ok, %{payload: payload, titles: titles}} = ProposalFile.read_revision("test/fixtures/revision-retitle")
    assert payload["title"] == "Define a quote and stop the broker"
    assert payload["retires"] == [%{"id" => "EX-4", "reason" => "Job notifications are sent by email.\nThe broker is switched off on 1 March.\n"}]
    assert titles == [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 4}]
  end

  # IO-203 §move: A revision file
  # IO-191 §moves: A revision as sent to the service
  test "a revision's Move names its successor by identifier" do
    assert {:ok, %{payload: %{"proposal" => "TRF-9", "moves" => [move]}}} = ProposalFile.read_revision("test/fixtures/move-revision")
    assert move == %{"record" => "EX-5", "edge" => %{"to" => "EX-3", "rel" => "CITES", "sections" => ["4"], "from" => "2"}, "successor" => "EX-13", "sections" => ["6"]}
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203 §revises: A revision file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a revision file with no revises is refused at its first line" do
    p = file("#+TITLE: T\n\n* Remove EX-4\n")
    assert {:error, "#{p}:1: this file has no #+REVISES"} == ProposalFile.read_revision(p)
  end

  # BR-309 §4: A file or object not wholly in its form is refused whole
  test "a removal with text under it is refused at that line" do
    p = file("#+REVISES: TRF-7\n\n* Remove EX-4 Use pub/sub for job notifications\nBecause.\n")
    assert {:error, "#{p}:4: a removal has no text under it"} == ProposalFile.read_revision(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203: A revision file
  # UI-188: The reply recs-db gives when it refuses a file
  test "one identifier named twice is refused at the second" do
    p = file("#+REVISES: TRF-7\n\n* Remove EX-4\n* Retire EX-4 Use pub/sub for job notifications\nGone.\n")
    assert {:error, "#{p}:4: EX-4 is named twice in this file"} == ProposalFile.read_revision(p)
  end

  # BR-324: recs-db refuses a file that shows it would break an invariant
  # IO-203 §move: A revision file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a Move to a handle the file does not add is refused at the line" do
    p = file(String.replace(File.read!("test/fixtures/move-revision"), "EX-13 §6", "?absent §6"))
    assert {:error, "#{p}:5: ?absent heads no record of this file"} == ProposalFile.read_revision(p)
  end

  # BR-310 §2: recs-db does not send a file twice
  test "a record the file adds that already carries an identifier is refused at its line" do
    p = file("#+REVISES: TRF-7\n\n* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-36\n:END:\nx\n")
    assert {:error, "#{p}:6: ?quote carries an identifier already"} == ProposalFile.read_revision(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203: A revision file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a keyword the revision file does not read is refused at its line" do
    p = file("#+REVISES: TRF-7\n#+PROPOSAL: TRF-7\n\n* Remove EX-4\n")
    assert {:error, "#{p}:2: PROPOSAL is no keyword this file reads"} == ProposalFile.read_revision(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203 §revises: A revision file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a revises that is no identifier is refused at its line" do
    p = file("#+TITLE: T\n#+REVISES: quote\n\n* Remove EX-4\n")
    assert {:error, "#{p}:2: quote is no identifier"} == ProposalFile.read_revision(p)
  end

  # IO-231: A handle or an identifier in a file
  # BR-309: A file or object not wholly in its form is refused whole
  test "a retirement, a move or a replaced record named by a dated identifier is refused at its line" do
    proposal = fn item -> "#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n\n#{item}" end
    move = fn id, moved -> "* Move #{id} Lend a book\n:PROPERTIES:\n:CITES: #{moved}\n:END:\n" end

    for {item, line, fault} <- [
          {"* Retire UL-20261015-jvrn Term\nGone.\n", 10, "UL-20261015-jvrn is no identifier"},
          {move.("UC-20261205-h9yd", "EX-3 §1 to ?q"), 10, "UC-20261205-h9yd is no identifier"},
          {move.("UC-1", "EX-20261205-h9yd §1 to ?q"), 12, "EX-20261205-h9yd is no handle and no identifier"}
        ] do
      p = file(proposal.(item))
      assert {:error, "#{p}:#{line}: #{fault}"} == ProposalFile.read(p)
    end

    p = file("#+REVISES: TRF-7\n\n* UL-20261015-jvrn Term\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:3: UL-20261015-jvrn is no handle and no identifier"} == ProposalFile.read_revision(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203 §removal: A revision file
  # IO-231 §identifier: A handle or an identifier in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a removal of a name that is no identifier is refused at its line" do
    p = file("#+REVISES: TRF-7\n\n* Remove ?x\n")
    assert {:error, "#{p}:3: ?x is no identifier"} == ProposalFile.read_revision(p)
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-203 §removal: A revision file
  # IO-231 §identifier: A handle or an identifier in a file
  # UI-188: The reply recs-db gives when it refuses a file
  test "a removal of a non-identifier with text under it is refused at its heading" do
    p = file("#+REVISES: TRF-7\n\n* Remove ?x\nBecause.\n")
    assert {:error, "#{p}:3: ?x is no identifier"} == ProposalFile.read_revision(p)
  end
  describe "what a record, a move or a revision file must hold and does not" do
    @drawer ":PROPERTIES:\n:KIND: UL\n:END:\n"

    defp refused(text) do
      p = file(text)
      {:error, message} = ProposalFile.read_revision(p)
      String.replace_prefix(message, p <> ":", "")
    end

    # IO-232 §title: A record in a file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a record with no title is refused at its heading, in a proposal file and in a revision file" do
      for heading <- ["* ?q", "* ?q ", "* ?q  "], do: assert refused("#+REVISES: TRF-7\n\n#{heading}\n#{@drawer}x\n") == "3: this record has no title"
      p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q\n#{@drawer}x\n")
      assert ProposalFile.read(p) == {:error, "#{p}:4: this record has no title"}
    end

    # IO-232 §text: A record in a file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a record with no text is refused where its text would open, at the last line where the file ends with its edges, else at its heading" do
      for {after_edges, line} <- [{"", 6}, {"\n", 7}, {"\n\n\n", 7}, {"\n* ?b B\n#{@drawer}x\n", 7}, {"* ?b B\n#{@drawer}x\n", 3}],
          do: assert refused("#+REVISES: TRF-7\n\n* ?q Q\n#{@drawer}#{after_edges}") == "#{line}: this record has no text"

      assert refused("#+REVISES: TRF-7\n\n* ?q Q\n" <> String.trim(@drawer)) == "6: this record has no text"
      p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n#{@drawer}")
      assert ProposalFile.read(p) == {:error, "#{p}:7: this record has no text"}
    end

    # IO-232: A record in a file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a record whose edges have no :END: is refused at the last line under its :PROPERTIES:, unless a line above it is wrong" do
      edges = "#+REVISES: TRF-7\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2"
      assert refused(edges) == "6: this record has no :END:"
      assert refused(edges <> "\n* ?b B\n#{@drawer}x\n") == "6: this record has no :END:"
      assert refused(edges <> "\nA price.\n") == "7: this line is no edge"
      assert refused(String.replace(edges, ":KIND:", ":KIN:")) == "3: this record has no KIND"
      assert refused("#+REVISES: TRF-7\n\n* ?q Q\n:PROPERTIES:\n:KIND: UC") == "5: this record has no :END:", "what the text of a use case lacks is not said where its edges have no end"
    end

    # IO-224: A proposal file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a move whose edges have no :END: is refused at the last line under its :PROPERTIES:, unless a line above it is wrong" do
      move = "#+REVISES: TRF-7\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:USES: EX-4 to EX-9"
      assert refused(move) == "6: this move has no :END:"
      assert refused(move <> "\n* Remove EX-8\n") == "6: this move has no :END:"
      assert refused(move <> "\nx\n") == "7: this line is no move of an edge"
      assert refused(String.replace(move, "EX-4 to EX-9", "EX-4 to ?x")) == "6: ?x heads no record of this file"
    end

    # IO-203: A revision file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a revision file that gives no title, and no record, retirement, move or removal, is refused at its last keyword" do
      assert refused("#+REVISES: TRF-7\n") == "1: this revision changes no record"
      assert refused("\n#+REVISES: TRF-7\n\n") == "2: this revision changes no record"
      assert refused("#+TITLE:\n") == "1: this file has no #+REVISES"
    end

    # IO-203: A revision file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a revision file that gives a new title and no record, retirement, move or removal is refused at its last keyword" do
      assert refused("#+REVISES: TRF-7\n#+TITLE: Define a loan\n") == "2: this revision changes no record"
      assert refused("#+REVISES: TRF-7\n\n#+TITLE: Define a loan\n\n") == "3: this revision changes no record"
    end

    # IO-224 §retirement: A proposal file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a retirement whose heading gives no title is refused at its heading, in a proposal file and in a revision file" do
      for heading <- ["* Retire EX-4", "* Retire EX-4 ", "* Retire EX-4  "],
          do: assert refused("#+REVISES: TRF-7\n\n#{heading}\nGone.\n") == "3: this retirement has no title"

      p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4\nGone.\n")
      assert ProposalFile.read(p) == {:error, "#{p}:4: this retirement has no title"}
    end

    # IO-224 §move: A proposal file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a move whose heading gives no title is refused at its heading, ahead of a wrong line under it, in a proposal file and in a revision file" do
      drawer = ":PROPERTIES:\n:CITES: EX-3 to EX-9\n:END:\n"

      for heading <- ["* Move EX-5", "* Move EX-5 ", "* Move EX-5  "],
          do: assert refused("#+REVISES: TRF-7\n\n#{heading}\n#{drawer}") == "3: this move has no title"

      assert refused("#+REVISES: TRF-7\n\n* Move EX-5\n:PROPERTIES:\nx\n:END:\n") == "3: this move has no title"
      p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Old\nGone.\n\n* Move EX-5\n#{drawer}")
      assert ProposalFile.read(p) == {:error, "#{p}:7: this move has no title"}
    end

    @endings ["", "\n", "\n\n\n"]

    # IO-232: A record in a file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a record whose edges have no :END: is refused at its last edge, however the file ends and whatever empty lines follow it" do
      edges = "* ?q Q\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2"

      for ending <- @endings do
        assert refused("#+REVISES: TRF-7\n\n" <> edges <> ending) == "6: this record has no :END:", "the file ends #{inspect(ending)}"
        assert refused("#+REVISES: TRF-7\n\n" <> edges <> ending <> "\n\n* ?b B\n#{@drawer}x\n") == "6: this record has no :END:", "empty lines #{inspect(ending)} stand before the next record"
        p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n" <> edges <> ending)
        assert ProposalFile.read(p) == {:error, "#{p}:7: this record has no :END:"}, "the proposal file ends #{inspect(ending)}"
      end
    end

    # IO-224: A proposal file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a move whose edges have no :END: is refused at its last edge, however the file ends and whatever empty lines follow it" do
      move = "* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:USES: EX-4 to EX-9"

      for ending <- @endings do
        assert refused("#+REVISES: TRF-7\n\n" <> move <> ending) == "6: this move has no :END:", "the file ends #{inspect(ending)}"
        assert refused("#+REVISES: TRF-7\n\n" <> move <> ending <> "\n\n* Remove EX-8\n") == "6: this move has no :END:", "empty lines #{inspect(ending)} stand before the next heading"
        p = file("#+TITLE: T\n#+SOURCE_RECORD: ?n\n\n* ?n N\n#{@drawer}x\n\n" <> String.replace(move, "EX-9", "?n") <> ending)
        assert ProposalFile.read(p) == {:error, "#{p}:13: this move has no :END:"}, "the proposal file ends #{inspect(ending)}"
      end
    end

    # IO-203: A revision file
    # IO-224 §title: A proposal file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "a revision file whose title keyword gives no title is refused at that line, whatever else the file holds" do
      for ending <- @endings do
        assert refused("#+REVISES: TRF-7\n#+TITLE:\n\n* Remove EX-4" <> ending) == "2: this file has no #+TITLE"
        assert refused("#+TITLE:  \n#+REVISES: TRF-7\n\n* Remove EX-4" <> ending) == "1: this file has no #+TITLE"
        assert refused("#+REVISES: TRF-7\n#+TITLE:" <> ending) == "2: this file has no #+TITLE"
      end
    end

    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "no refusal names a line past the file's last" do
      files = [
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nA",
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: ADR\n:END:\n** Context\nc",
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: IO\n:END:\nD.\n\nFormat: F.\n\nEach rule:",
        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: DD\n:END:\n#+begin_src lean\nx\n#+end_src",
        "#+REVISES: TRF-7\n\n* ?a A\n:PROPERTIES:\n:KIND: BR\n:END:\nRule: R.\n\n* Retire EX-4 Old\nGone.\n\n* Move EX-5 T\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:END:\nx",
        "#+REVISES: TRF-7\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\n* Move EX-5 T\n* Retire EX-4 Old\n* Remove EX-8"
      ]

      past =
        for text <- files, kept <- 1..length(String.split(text, "\n")), ending <- ["", "\n"], read <- [:read, :read_revision],
            cut = text |> String.split("\n") |> Enum.take(kept) |> Enum.join("\n"),
            p = file(cut <> ending),
            {:error, message} <- [apply(ProposalFile, read, [p])],
            [line] = Regex.run(~r/\A#{Regex.escape(p)}:(\d+):/, message, capture: :all_but_first),
            parts = String.split(cut <> ending, "\n"),
            lines = max(1, length(parts) - if(List.last(parts) == "", do: 1, else: 0)),
            String.to_integer(line) > lines,
            do: {read, cut <> ending, message}

      assert past == [], "each refusal names a line the file has"
    end

    # IO-224 §title, §source-record: A proposal file
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    test "an empty title or source record keyword is refused at the line it stands on, the first wrong line first" do
      record = "\n* ?a A\n#{@drawer}x\n"

      for {keywords, given} <- [
            {"#+SOURCE_RECORD: ?a\n#+TITLE:\n", "2: this file has no #+TITLE"},
            {"#+TITLE: T\n#+SOURCE_RECORD:\n", "2: this file has no #+SOURCE_RECORD"},
            {"\n#+TITLE:  \n#+SOURCE_RECORD: ?a\n", "2: this file has no #+TITLE"},
            {"#+TITLE:\n#+SOURCE_RECORD:\n", "1: this file has no #+TITLE"},
            {"#+SOURCE_RECORD:\n#+TITLE:\n", "1: this file has no #+SOURCE_RECORD"},
            {"#+AUTHOR: Ola\n#+TITLE:\n#+SOURCE_RECORD: ?a\n", "1: AUTHOR is no keyword this file reads"}
          ] do
        p = file(keywords <> record)
        assert ProposalFile.read(p) == {:error, "#{p}:#{given}"}, "#{inspect(keywords)} gives #{given}"
      end
    end
  end
end
