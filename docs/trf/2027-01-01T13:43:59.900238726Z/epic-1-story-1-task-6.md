---
carried-out: 373329c5
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-tests-records in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-6.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run of each suite compiles for some minutes, and that of the service gives two warnings of boltx's own code, which are as before.
2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `UI-188: The reply recs-db gives when it refuses a file`, whose several wrong lines have the first pointed at, alone: where a block has no end line, a wrong line before it is the one given, in a proposal file and in a revision file, and the block's own line is where only what it swallows is missing (`BR-309 §2: A file or object not wholly in its form is refused whole`); and of two wrong lines of one record, the first, whatever is wrong with each. In record_text_test.exs, samples of the level "L", itself a wrong line before the one the test is about, have a level; each asserts what it did. The same is done in record_in_file_test.exs by step 3, whose patch also follows split there.
   - For `UI-183 §3: The reply recs-db gives when it is called wrongly`: `since` given no version is among the calls made wrongly. It passes at once, as recs-db refuses it already; the record keeper's agreement that the service's own check for it goes leans on it.
   - For `IO-216: The text of a use case` and `IO-230 §fields: A proposal as sent to the service`: a use case's field names what its body in the text names, where a block in it shows a handle, as it is proposed, as a revision replaces it and as the edge moves; and it gives an attachment as the text does. The use case of io_sections_test.exs, whose step stood under "Level", has the heading "Main success scenario" above it, and its test asserts what it did.
   - "a field that cites the edge and is not found raises" stands again, as it was, for `IO-216: The text of a use case`: the record keeper did not agree that it goes. With it, a field whose citations of the edge are not those of its body, in their number or at all, or whose heading the text lacks; and that such an agreement writes nothing. "a field that is no span of the text raises" stays removed, as they agreed: it checks the same thing.

   `(. $P/env.sh; tests red-db recs_db test/recs_db/proposal_file_test.exs test/recs_db/record_text_test.exs test/recs_db/cli_test.exs)` ends with `2 failures`: "where a block has no end line, …" and "of two wrong lines of one record, …". `(. $P/env.sh; tests red service test/recs_service/edge_moves_test.exs test/recs_service/edge_moves_agree_test.exs test/recs_service/handles_test.exs)` ends with `9 failures`: two of edge_moves_test.exs, the one that stands again and the one after it; six of edge_moves_agree_test.exs, the four of "a use case whose precondition shows an edge in a block and cites it after", "a use case's field gives an attachment as its text does, …" and "an agreement that moves an edge a field cites and its body in the text does not fails, …"; and "a use case's field has the identifiers its body in the text has, and the handles" of handles_test.exs.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index bf77a49e..a2c2935d 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -3027,6 +3027,7 @@ defmodule RecsDb.CLITest do
                {["retire", "ADR-4"], "retire was given the wrong arguments.\n"},
                {["retire", "ADR-4", "--reason", "No longer holds."], "retire was given the wrong arguments.\n"},
                {["retire", "ADR-4", "--title", "Stop serving over HTTP"], "retire was given the wrong arguments.\n"},
       +        {["since"], "since was given the wrong arguments.\n"},
                {["search"], "search was given the wrong arguments.\n"},
                {["search", "loan", "--limit", "x"], "search was given the wrong arguments.\n"},
                {["show", "EX-5", "--as-of"], "show was given the wrong arguments.\n"},
       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 851ebecc..98e63265 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -243,6 +243,50 @@ defmodule RecsDb.ProposalFileTest do
            assert {:error, "#{p}:7: ?nowhere heads no record of this file"} == ProposalFile.read(p)
          end
        
       +  # BR-309 §2: A file or object not wholly in its form is refused whole
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  test "where a block has no end line, the first wrong line is the one given, before the block or its own" do
       +    head = "#+TITLE: T\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n"
       +    term = ":END:\nA borrowing.\n"
       +    open = "#+begin_src html\nx\n"
       +    use_case = String.replace(head, "UL", "UC") <> ":END:\n** Primary actor\nBorrower\n"
       +
       +    for {said, read, text, given} <- [
       +          {"an edge name before it", :read, head <> ":USE: ?book\n" <> term <> "* ?book Book\n:PROPERTIES:\n:KIND: UI\n:END:\nThe book.\n\n" <> open, "7: USE is no edge name recs-db reads"},
       +          {"a source record of no record before it", :read, String.replace(head, "RECORD: ?loan", "RECORD: ?card") <> term <> open, "2: ?card is the handle of no record of this file, and the identifier of none it retires"},
       +          {"an edge name before it, in a revision file", :read_revision, "#+REVISES: TRF-1\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n:USE: ?book\n" <> term <> open, "6: USE is no edge name recs-db reads"},
       +          {"a heading before it, after a block that has one", :read, use_case <> "#+begin_src html\n** x\n#+end_src\n** Notes\nx\n" <> open, "13: Notes is no section of a use case"},
       +          {"an edge name after it", :read, head <> term <> open <> "* ?book Book\n:PROPERTIES:\n:KIND: UL\n:USE: ?loan\n" <> term, "9: this block has no end line"},
       +          {"the source record after it", :read, String.replace(head, "RECORD: ?loan", "RECORD: ?book") <> term <> open <> "* ?book Book\n:PROPERTIES:\n:KIND: UL\n" <> term, "9: this block has no end line"},
       +          {"the sections a use case must have after it", :read, use_case <> open <> "** Scope\nThe library\n** Level\nSubfunction\n** Main success scenario\n1. x\n", "10: this block has no end line"},
       +          {"a line citing its imports before it, in a data description", :read, String.replace(head, "UL", "DD") <> ":IMPORTS: DD-1\n:END:\n[[DD-1]]\n#+begin_src lean\nx\n", "10: this block has no end line"}
       +        ] do
       +      path = file(text)
       +      assert apply(ProposalFile, read, [path]) == {:error, "#{path}:#{given}"}, "with #{said}, the line given is #{given}"
       +    end
       +  end
       +
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  test "of two wrong lines of one record, the first is the one given, whatever is wrong with each" do
       +    head = "#+TITLE: T\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n"
       +    use_case = head <> ":KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n"
       +
       +    for {said, text, given} <- [
       +          {"an edge's value, then an edge name", head <> ":KIND: UL\n:USES: book?\n:USE: ?book\n:END:\nA borrowing.\n", "7: book? is no handle and no identifier"},
       +          {"a level, then a section's name", use_case <> "** Level\nTask\n** Notes\nx\n** Main success scenario\n1. x\n", "13: Task is no level: Summary, User goal or Subfunction"},
       +          {"a level, then a step", use_case <> "** Level\nTask\n** Main success scenario\nx\n", "13: Task is no level: Summary, User goal or Subfunction"},
       +          {"a step, then a section's name", use_case <> "** Level\nSubfunction\n** Main success scenario\nx\n** Notes\nx\n", "15: this line is none of the lines its section holds"},
       +          {"a section with nothing under it, then a section's name", head <> ":KIND: ADR\n:END:\n** Context\n** Decision\nx\n** Consequences\nx\n** Notes\nx\n", "8: Context has nothing under it"},
       +          {"a section with nothing under it, then sections out of order", head <> ":KIND: ADR\n:END:\n** Context\n** Consequences\nx\n** Decision\nx\n", "8: Context has nothing under it"},
       +          {"an invariant's number, then a line after the block", head <> ":KIND: DD\n:END:\n#+begin_src lean\n  /-- P. -/\n  v2 : n > 0\n#+end_src\nx\n", "10: v2 is not numbered v1"},
       +          {"a line before the block, then a second block", head <> ":KIND: DD\n:END:\nx\n#+begin_src lean\n#+end_src\n#+begin_src lean\n#+end_src\n", "8: a data description's text holds nothing outside its lean block but one line of citations before it"},
       +          {"an invariant's number, then an import line", head <> ":KIND: DD\n:END:\n#+begin_src lean\n  /-- P. -/\n  v2 : n > 0\nimport «DD-1»\n#+end_src\n", "10: v2 is not numbered v1"}
       +        ] do
       +      path = file(text)
       +      assert ProposalFile.read(path) == {:error, "#{path}:#{given}"}, "of #{said}, the line given is #{given}"
       +    end
       +  end
       +
          # BR-309: A file or object not wholly in its form is refused whole
          # IO-232 §kind: A record in a file
          # UI-188: The reply recs-db gives when it refuses a file
       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index 92241a25..b5ef2709 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -121,7 +121,7 @@ defmodule RecsDb.RecordTextTest do
            assert {:error, 6, "Notes is no section of a use case"} =
                     form(
                       "UC",
       -               "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Notes\nx\n** Main success scenario\n1. x\n"
       +               "** Primary actor\nA\n** Scope\nS\n** Level\nSubfunction\n** Notes\nx\n** Main success scenario\n1. x\n"
                     )
          end
        
       @@ -130,7 +130,7 @@ defmodule RecsDb.RecordTextTest do
            assert {:error, 4, "Scope is written twice"} =
                     form(
                       "UC",
       -               "** Primary actor\nA\n** Scope\nS\n** Scope\nT\n** Level\nL\n** Main success scenario\n1. x\n"
       +               "** Primary actor\nA\n** Scope\nS\n** Scope\nT\n** Level\nSubfunction\n** Main success scenario\n1. x\n"
                     )
          end
        
       @@ -140,7 +140,7 @@ defmodule RecsDb.RecordTextTest do
            assert {:error, 7, "this line is none of the lines its section holds"} =
                     form(
                       "UC",
       -               "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\nThe agent drafts.\n"
       +               "** Primary actor\nA\n** Scope\nS\n** Level\nSubfunction\n** Main success scenario\nThe agent drafts.\n"
                     )
          end
        
       @@ -150,16 +150,16 @@ defmodule RecsDb.RecordTextTest do
            assert {:error, 0, "this line is in no section"} =
                     form(
                       "UC",
       -               "Intro.\n** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\n1. x\n"
       +               "Intro.\n** Primary actor\nA\n** Scope\nS\n** Level\nSubfunction\n** Main success scenario\n1. x\n"
                     )
          end
        
       -  @head "** Primary actor\nA\n** Scope\nS\n** Level\nL\n"
       +  @head "** Primary actor\nA\n** Scope\nS\n** Level\nUser goal\n"
        
          # IO-216: The text of a use case
          test "the precondition, the minimal guarantee and the success guarantee are fields" do
            text =
       -      String.replace(@head, "\nL\n", "\nSummary\n") <>
       +      String.replace(@head, "\nUser goal\n", "\nSummary\n") <>
                "** Stakeholders and interests\n- i1. A – wants it.\n** Precondition\nThe proposal stands.\n** Minimal guarantee\nNothing is sent.\n** Success guarantee\nThe record keeper has the proposal.\n** Main success scenario\n1. x\n"
        
            assert {:ok, fields, _} = form("UC", text)
       @@ -205,7 +205,7 @@ defmodule RecsDb.RecordTextTest do
          test "a use case whose level is User goal or Summary, with no interest, is refused, at the section that holds none where there is one" do
            scenario = "** Main success scenario\n1. x\n"
        
       -    for level <- ["User goal", "Summary"], head = String.replace(@head, "\nL\n", "\n#{level}\n") do
       +    for level <- ["User goal", "Summary"], head = String.replace(@head, "\nUser goal\n", "\n#{level}\n") do
              why = "this use case has no interest, and its level is #{level}"
              assert form("UC", head <> scenario) == {:error, 0, why}, "a use case of level #{level} with no Stakeholders and interests is refused at its first line"
              assert form("UC", head <> "** Stakeholders and interests\n\n" <> scenario) == {:error, 6, why}, "one whose Stakeholders and interests is empty is refused at that heading"
       @@ -227,7 +227,7 @@ defmodule RecsDb.RecordTextTest do
          # IO-216: The text of a use case
          # BR-309: A file or object not wholly in its form is refused whole
          test "a use case whose level is Subfunction is refused at the first section only the other levels hold" do
       -    head = String.replace(@head, "\nL\n", "\nSubfunction\n")
       +    head = String.replace(@head, "\nUser goal\n", "\nSubfunction\n")
            scenario = "** Main success scenario\n1. x\n"
            assert_match {:ok, %{"level" => "Subfunction"}, [_]} = form("UC", head <> scenario), "a Subfunction with no interest is read"
        
       diff --git a/service/test/recs_service/edge_moves_agree_test.exs b/service/test/recs_service/edge_moves_agree_test.exs
       index 56f3fdf6..adc915fd 100644
       --- a/service/test/recs_service/edge_moves_agree_test.exs
       +++ b/service/test/recs_service/edge_moves_agree_test.exs
       @@ -344,6 +344,83 @@ defmodule RecsService.EdgeMovesAgreeTest do
            assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-2")
          end
        
       +  describe "a use case whose precondition shows an edge in a block and cites it after" do
       +    @block "#+begin_example\n[[?card §Decision]]\n#+end_example\n"
       +
       +    defp decision(handle, overrides \\ %{}) do
       +      said = [{"Context", "Cards are read by hand."}, {"Decision", "Read each card by its chip."}, {"Consequences", "A desk needs a reader."}]
       +      sections = for {key, text} <- said, do: %{"kind" => "Section", "key" => key, "text" => text}
       +      draft("ADR", handle, Map.merge(%{"title" => "Read a card by its chip", "text" => Enum.map_join(said, fn {key, text} -> "** #{key}\n#{text}\n" end), "sections" => sections}, overrides))
       +    end
       +
       +    defp lend(name, opening) do
       +      body = opening <> @block <> "As [[?card §Decision]] gives."
       +      step = "Ola reads the card, as [[?card]] gives."
       +
       +      Map.merge(name, %{
       +        "kind" => "UC",
       +        "title" => "Lend a book",
       +        "text" => "** Precondition\n#{body}\n** Main success scenario\n1. #{step}\n",
       +        "fields" => %{"level" => "User goal", "precondition" => String.replace(body, "\n", " ")},
       +        "sections" => [%{"kind" => "Step", "key" => "1", "text" => step}],
       +        "cites" => [%{"to" => "?card", "sections" => ["Decision"]}, %{"to" => "?card", "from" => "1"}]
       +      })
       +    end
       +
       +    defp precondition(opening, id), do: String.replace(opening <> @block, "\n", " ") <> "As [[#{id} §Decision]] gives."
       +
       +    for {said, opening} <- [{"opens with the block", ""}, {"holds the block after a line", "Write:\n"}] do
       +      # IO-216: The text of a use case
       +      # BR-318: An identifier takes the place of a handle only inside an edge
       +      # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
       +      test "has its field name what its text names, as it is proposed and as the edge moves, where it #{said}", %{writer: w, conn: c} do
       +        opening = unquote(opening)
       +        %{"?card" => old, "?lend" => held} = standing!(w, [decision("?card"), lend(%{"handle" => "?lend"}, opening)])
       +        {:ok, %{record: proposed}} = Reads.show(c, held)
       +        assert proposed["precondition"] == precondition(opening, old), "the field cites #{old} where the text does, and shows the handle in the block"
       +
       +        moves = for {from, sections} <- [{nil, ["Decision"]}, {"1", []}], do: %{"record" => held, "edge" => %{"to" => old, "rel" => "CITES", "sections" => sections, "from" => from}, "successor" => "?chip", "sections" => sections}
       +        {:ok, %{proposal: p, ids: %{"?chip" => new}}} = propose(w, decision("?chip", %{"supersedes" => [old]}), moves: moves)
       +        {:ok, _} = agree(w, p)
       +        {:ok, %{record: moved}} = Reads.show(c, held)
       +        assert moved["precondition"] == precondition(opening, new), "the field cites #{new} where the text does"
       +        assert moved["text"] == String.replace(proposed["text"], old, new), "no citation of #{old} is left in the text"
       +      end
       +
       +      # IO-216: The text of a use case
       +      # IO-191: A revision as sent to the service
       +      # BR-318: An identifier takes the place of a handle only inside an edge
       +      test "has its field name what its text names, as a revision replaces it, where it #{said}", %{writer: w, conn: c} do
       +        opening = unquote(opening)
       +        {:ok, %{proposal: p, ids: %{"?first" => held}}} = propose(w, draft("UC", "?first", %{"title" => "Lend a book"}))
       +        {:ok, %{ids: %{"?card" => card}}} = revise(w, p, %{"records" => [decision("?card"), lend(%{"id" => held}, opening)]})
       +        {:ok, %{record: revised}} = Reads.show(c, held)
       +        assert revised["precondition"] == precondition(opening, card), "the field cites #{card} where the text does, and shows the handle in the block"
       +      end
       +    end
       +  end
       +
       +  # IO-216: The text of a use case
       +  # IO-218 §kept: An attachment in a record's text
       +  test "a use case's field gives an attachment as its text does, after a block that opens it", %{writer: w, conn: c} do
       +    body = "#+begin_example\nx\n#+end_example\nAs [[file:desk.png][the desk]] shows."
       +    lend = draft("UC", "?lend", %{"title" => "Lend a book", "text" => "** Precondition\n#{body}\n", "fields" => %{"precondition" => String.replace(body, "\n", " ")}, "attachments" => %{"desk.png" => Base.encode64("desk")}})
       +    {:ok, %{ids: %{"?lend" => held}}} = propose(w, lend)
       +    {:ok, %{record: record}} = Reads.show(c, held)
       +    kept = "As [[attachment:#{RecsService.Attachments.name("desk.png", "desk")}][the desk]] shows."
       +    assert {record["precondition"], record["text"]} == {"#+begin_example x #+end_example " <> kept, "** Precondition\n#+begin_example\nx\n#+end_example\n#{kept}\n"}, "the field and the text each give it by the name it is kept under"
       +  end
       +
       +  # IO-216: The text of a use case
       +  # UC-311 §i1: Agree to a proposal
       +  test "an agreement that moves an edge a field cites and its body in the text does not fails, and nothing is written", %{writer: w, conn: c} do
       +    rows!(c, "MATCH (r:Record {id: 'UC-2'}) SET r.scope = 'As [[UC-1 §4]] says.'")
       +    before = {Reads.show(c, "UC-2"), Reads.cites(c, "UC-2")}
       +    assert_match {:error, _} = agree(w, "TRF-2"), "the service does not accept the proposal"
       +    assert {Reads.show(c, "UC-2"), Reads.cites(c, "UC-2")} == before, "the use case, its edge and its text are as they were"
       +    assert [] = rows!(c, "MATCH (:Record)-[:EDGE_MOVE]->(m:EdgeMove) RETURN m")
       +  end
       +
          # UC-311 §i1, §5: Agree to a proposal
          test "an agreement whose held edge is gone is refused, and nothing is moved", %{writer: w, conn: c} do
            _ = rows!(c, "MATCH (:Record {id: 'UC-2'})-[:HAS_SECTION]->(:Section {key: '2'})-[e:CITES]->(:Record {id: 'UC-1'}) DELETE e")
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index 43278739..dd7528b7 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -154,6 +154,28 @@ defmodule RecsService.EdgeMovesTest do
            assert {^record, []} = EdgeMoves.rewrite(record, @whole, [])
          end
        
       +  # IO-216: The text of a use case
       +  test "a field that cites the edge and is not found raises" do
       +    record = %{text: "** Scope\n[[UC-1 §4]]\n", sections: [], fields: %{"scope" => "elsewhere [[UC-1 §4]]"}}
       +    assert_raise ArgumentError, fn -> EdgeMoves.rewrite(record, @whole, []) end
       +  end
       +
       +  # IO-216: The text of a use case
       +  test "a field whose citations of the edge are not those of its body in the text raises" do
       +    for {said, text, scope} <- [
       +          {"cites it once where its body does twice", "** Scope\n[[UC-1 §4]] and [[UC-1 §4]]\n", "[[UC-1 §4]]"},
       +          {"cites it twice where its body does once", "** Scope\n[[UC-1 §4]]\n", "[[UC-1 §4]] and [[UC-1 §4]]"},
       +          {"cites it where its body does not", "** Scope\nThe library.\n** Trigger\n[[UC-1 §4]]\n", "[[UC-1 §4]]"},
       +          {"does not cite it where its body does", "** Scope\n[[UC-1 §4]]\n", "The library."},
       +          {"cites it, its heading not in the text", "[[UC-1 §4]]\n", "[[UC-1 §4]]"},
       +          {"cites it, its heading only in a block of the text", "#+begin_example\n** Scope\n[[UC-1 §4]]\n#+end_example\n", "[[UC-1 §4]]"}
       +        ] do
       +      assert_raise ArgumentError, "a field is the body of its section in the record's text, as its form gives it", fn ->
       +        flunk("a field that #{said} is rewritten: #{inspect(EdgeMoves.rewrite(%{text: text, sections: [], fields: %{"scope" => scope}}, @whole, []))}")
       +      end
       +    end
       +  end
       +
          # ADR-191 §Consequences: Keep a node for each move of an edge
          test "the fields found through their form are turned back with the text" do
            before = %{
       diff --git a/service/test/recs_service/handles_test.exs b/service/test/recs_service/handles_test.exs
       index 40ea1d19..bf26a7d7 100644
       --- a/service/test/recs_service/handles_test.exs
       +++ b/service/test/recs_service/handles_test.exs
       @@ -54,6 +54,22 @@ defmodule RecsService.HandlesTest do
            assert bound["supersedes"] == ["UL-3", "BR-1"]
          end
        
       +  # IO-216: The text of a use case
       +  # IO-230 §fields: A proposal as sent to the service
       +  # BR-318: An identifier takes the place of a handle only inside an edge
       +  test "a use case's field has the identifiers its body in the text has, and the handles" do
       +    block = "#+begin_example\n[[?t §2]]\n#+end_example\n"
       +
       +    for {said, body, sent, bound} <- [
       +          {"a block after its first line", "Write:\n#{block}As [[?t §2]] gives.", "Write: #+begin_example [[?t §2]] #+end_example As [[?t §2]] gives.", "Write: #+begin_example [[?t §2]] #+end_example As [[ADR-3 §2]] gives."},
       +          {"a block that opens it", "#{block}As [[?t §2]] gives.", "#+begin_example [[?t §2]] #+end_example As [[?t §2]] gives.", "#+begin_example [[?t §2]] #+end_example As [[ADR-3 §2]] gives."},
       +          {"two lines, an empty one between, and backquotes", "\n  The `lib`,\n\nas [[?t §2]] gives.\n", "The lib, as [[?t §2]] gives.", "The lib, as [[ADR-3 §2]] gives."}
       +        ] do
       +      record = %{"handle" => "?r", "id" => nil, "text" => "** Precondition\n#{body}\n** Main success scenario\n1. x\n", "fields" => %{"precondition" => sent}, "sections" => [], "cites" => [], "supersedes" => []}
       +      assert Handles.bind(record, %{"?r" => "UC-7", "?t" => "ADR-3"})["fields"] == %{"precondition" => bound}, "a field with #{said} is its body in the text, its edges named alike"
       +    end
       +  end
       +
          # IO-203: A revision file
          # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a record named by its identifier keeps it" do
       diff --git a/service/test/recs_service/io_sections_test.exs b/service/test/recs_service/io_sections_test.exs
       index 37161b0c..53ff712a 100644
       --- a/service/test/recs_service/io_sections_test.exs
       +++ b/service/test/recs_service/io_sections_test.exs
       @@ -45,7 +45,7 @@ defmodule RecsService.IoSectionsTest do
          defp lend(step, cite) do
            draft("UC", "?lend", %{
              "title" => "Lend a book",
       -      "text" => "** Level\nUser goal\n\n1. #{step}\n",
       +      "text" => "** Level\nUser goal\n\n** Main success scenario\n1. #{step}\n",
              "fields" => %{"level" => "User goal"},
              "sections" => [%{"kind" => "Step", "key" => "1", "text" => step}],
              "cites" => [Map.merge(%{"to" => "?slip", "from" => "1"}, cite)]

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`.
   - recs-db: `spans` of record_text.ex reads a block with no end line as its begin line alone, and `split` of record_in_file.ex no longer refuses the file there: the block is one wrong line among the others, and proposal_file.ex gives the first of them. Within a record, the first of the wrong lines of its edges is given, and so of the text of a use case, an architectural decision and a data description. What a use case lacks is given as before, after a name of a section it does not have.
   - The service: `bind` of handles.ex writes each field of a use case from its body in the text, once the identifiers and the names of kept attachments stand there, for a proposal and for a revision, as both go through it. `rewrite` of edge_moves.ex raises "a field is the body of its section in the record's text, as its form gives it" where a field cites the edge, or its body does, and the two are not the same. The old words, "a field that cites the edge is a span of the record's text, as its form gives it", are left: a span is no longer what is checked, and the field may be the one of the two that does not cite the edge. rewrite writes nothing, and the transaction it is called in is undone.

   The two commands of step 2, with `green-db` and `green` for `red-db` and `red`, end with `0 failures`. Then both suites whole, side by side: `(. $P/env.sh; cores=0-7 tests all-db recs_db) & (. $P/env.sh; tests all service); wait` ends `469 tests, 0 failures (11 excluded)` and `949 tests, 0 failures (7 excluded)`, some 14 minutes. Where the one check "once the service says that it answers …" of start_copy_test.exs fails, do as step 28 of rework-material/plans/2027-01-01-test-tidying.md says.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index 87b62f5b..5cf77279 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -4,8 +4,8 @@ defmodule RecsDb.ProposalFile do
          # IO-224: A proposal file
          # BR-309: A file or object not wholly in its form is refused whole
          def read(path) do
       -    with {:ok, lines} <- lines(path),
       -         {:ok, preamble, chunks} <- RecordInFile.split(lines, path) do
       +    with {:ok, lines} <- lines(path) do
       +      {preamble, chunks} = RecordInFile.split(lines)
              kept = keywords(preamble, ~w(TITLE SOURCE_RECORD PROPOSAL))
              {items, item_faults} = items(chunks, :propose)
        
       @@ -14,7 +14,8 @@ defmodule RecsDb.ProposalFile do
              {items, unread} = with_attachments(items, path)
        
              faults =
       -        unread ++
       +        RecordInFile.unended(lines) ++
       +          unread ++
                  file_faults(kept) ++
                  errors([source_record(elem(kept, 0), chunks, outlines)]) ++
                  item_faults ++
       @@ -39,8 +40,8 @@ defmodule RecsDb.ProposalFile do
          # IO-191: A revision as sent to the service
          # BR-309: A file or object not wholly in its form is refused whole
          def read_revision(path) do
       -    with {:ok, lines} <- lines(path),
       -         {:ok, preamble, chunks} <- RecordInFile.split(lines, path) do
       +    with {:ok, lines} <- lines(path) do
       +      {preamble, chunks} = RecordInFile.split(lines)
              {kept, keyword_faults} = keywords(preamble, ~w(REVISES TITLE))
              {items, item_faults} = items(chunks, :revise)
              outlines = outlines(chunks)
       @@ -48,7 +49,8 @@ defmodule RecsDb.ProposalFile do
              {items, unread} = with_attachments(items, path)
        
              faults =
       -        unread ++
       +        RecordInFile.unended(lines) ++
       +          unread ++
                  keyword_faults ++
                  errors([revises(kept)]) ++
                  item_faults ++
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index f64209a0..5a23fcef 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -17,31 +17,35 @@ defmodule RecsDb.RecordInFile do
          def identifier_fault(name), do: if(not identifier?(name), do: "#{name} is no identifier")
        
          # BR-201: recs-db reads no line of a block as a heading, edge or section
       +  def split(lines) do
       +    spans = RecordText.spans(lines)
       +
       +    {preamble, chunks} =
       +      lines
       +      |> Enum.with_index()
       +      |> Enum.reduce({[], []}, fn {line, i}, {pre, chunks} ->
       +        cond do
       +          String.starts_with?(line, "* ") and not RecordText.in_block?(spans, i) ->
       +            {pre, [%{at: i, heading: line, lines: []} | chunks]}
       +
       +          chunks == [] ->
       +            {[{line, i} | pre], chunks}
       +
       +          true ->
       +            [c | rest] = chunks
       +            {pre, [%{c | lines: [{line, i} | c.lines]} | rest]}
       +        end
       +      end)
       +
       +    {Enum.reverse(preamble), chunks |> Enum.reverse() |> Enum.map(&%{&1 | lines: Enum.reverse(&1.lines)})}
       +  end
       +
          # BR-309 §2: A file or object not wholly in its form is refused whole
       -  def split(lines, path) do
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  def unended(lines) do
            case RecordText.block_spans(lines) do
       -      {:unclosed, i} ->
       -        {:error, "#{path}:#{i + 1}: this block has no end line"}
       -
       -      {:ok, spans} ->
       -        {preamble, chunks} =
       -          lines
       -          |> Enum.with_index()
       -          |> Enum.reduce({[], []}, fn {line, i}, {pre, chunks} ->
       -            cond do
       -              String.starts_with?(line, "* ") and not RecordText.in_block?(spans, i) ->
       -                {pre, [%{at: i, heading: line, lines: []} | chunks]}
       -
       -              chunks == [] ->
       -                {[{line, i} | pre], chunks}
       -
       -              true ->
       -                [c | rest] = chunks
       -                {pre, [%{c | lines: [{line, i} | c.lines]} | rest]}
       -            end
       -          end)
       -
       -        {:ok, Enum.reverse(preamble), chunks |> Enum.reverse() |> Enum.map(&%{&1 | lines: Enum.reverse(&1.lines)})}
       +      {:unclosed, i} -> [{i + 1, "this block has no end line"}]
       +      {:ok, _} -> []
            end
          end
        
       @@ -66,8 +70,7 @@ defmodule RecsDb.RecordInFile do
        
            {edges, fault, text_lines} = drawer(lines)
        
       -    with {:ok, kind} <- earliest(fault, kind(edges, at)),
       -         {:ok, cites, supersedes} <- cites(edges),
       +    with {:ok, kind, cites, supersedes} <- earliest(fault, kind(edges, at), cites(edges)),
                 {:ok, fields, sections} <- form(kind, text_lines, cites, at) do
              named = if handle?(name), do: %{"handle" => name}, else: %{"id" => name}
        
       @@ -194,7 +197,7 @@ defmodule RecsDb.RecordInFile do
              for %{name: n, value: v, line: line} <- r.edges, n in ~w(BELONGS_TO CITES USES CALLS IMPORTS),
                  [h] <- Regex.scan(@in_text, v), not MapSet.member?(headed, h), do: {line, "#{h} heads no record of this file"}
        
       -    {:ok, spans} = RecordText.block_spans(Enum.map(r.text_lines, &elem(&1, 0)))
       +    spans = RecordText.spans(Enum.map(r.text_lines, &elem(&1, 0)))
        
            in_text =
              for {{line, i}, j} <- Enum.with_index(r.text_lines), not RecordText.in_block?(spans, j),
       @@ -203,13 +206,18 @@ defmodule RecsDb.RecordInFile do
            Enum.min_by(in_edges ++ in_text, &elem(&1, 0), fn -> nil end)
          end
        
       -  defp earliest(fault, kind) do
       -    case {fault, kind} do
       -      {nil, {:ok, k}} -> {:ok, k}
       -      {{line, message}, {:ok, _}} -> {:error, {line, message}}
       -      {nil, {:error, line, message}} -> {:error, {line, message}}
       -      {{fl, _}, {:error, kl, message}} when kl <= fl -> {:error, {kl, message}}
       -      {{fl, message}, {:error, _, _}} -> {:error, {fl, message}}
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp earliest(fault, kind, cites) do
       +    faults = for({:error, line, message} <- [kind], do: {line, message}) ++ List.wrap(fault) ++ for({:error, held} <- [cites], do: held)
       +
       +    case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
       +      nil ->
       +        {:ok, kind} = kind
       +        {:ok, cites, supersedes} = cites
       +        {:ok, kind, cites, supersedes}
       +
       +      first ->
       +        {:error, first}
            end
          end
        
       @@ -324,11 +332,7 @@ defmodule RecsDb.RecordInFile do
          # BR-309: A file or object not wholly in its form is refused whole
          defp words_fault(lines, cites) do
            used_or_called = for %{"rel" => rel, "to" => to} <- cites, rel in ~w(USES CALLS), into: MapSet.new(), do: to
       -    spans =
       -      case RecordText.block_spans(lines) do
       -        {:ok, s} -> s
       -        {:unclosed, i} -> [{i, length(lines) - 1}]
       -      end
       +    spans = RecordText.spans(lines)
        
            lines
            |> Enum.with_index()
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index eb21989c..98cecc62 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -70,6 +70,20 @@ defmodule RecsDb.RecordText do
            end
          end
        
       +  # IO-107: A block in a record's text
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  def spans(lines) do
       +    case block_spans(lines) do
       +      {:ok, spans} ->
       +        spans
       +
       +      {:unclosed, b} ->
       +        {:ok, before} = lines |> Enum.take(b) |> block_spans()
       +        later = lines |> Enum.drop(b + 1) |> spans()
       +        before ++ [{b, b} | Enum.map(later, fn {from, to} -> {from + b + 1, to + b + 1} end)]
       +    end
       +  end
       +
          # IO-225: An edge in a record's text
          def edge_names(line) do
            for match <- Regex.scan(@edge, line) do
       @@ -195,10 +209,12 @@ defmodule RecsDb.RecordText do
          # BR-309: A file or object not wholly in its form is refused whole
          def form("UC", lines, _cites) do
            with {:ok, headings} <- h2_sections(lines),
       -         :ok <- uc_names(headings),
       -         :ok <- uc_required(headings),
       -         {:ok, sections} <- uc_sections(headings),
       -         :ok <- uc_level(headings, sections) do
       +         named = with(:ok <- uc_names(headings), do: uc_required(headings)),
       +         read = uc_sections(headings),
       +         level = uc_level(headings),
       +         nil <- first_fault([named, read, level]),
       +         {:ok, sections} = read,
       +         :ok <- uc_interests(headings, sections) do
              fields =
                @uc_fields
                |> Enum.flat_map(fn {heading, field} ->
       @@ -263,28 +279,10 @@ defmodule RecsDb.RecordText do
          # BR-309: A file or object not wholly in its form is refused whole
          def form("ADR", lines, _cites) do
            with {:ok, sections} <- h2_sections(lines),
       -         nil <- named_once(sections, @adr, "an architectural decision") do
       -      names = Enum.map(sections, & &1.name)
       -      empty = Enum.find(sections, &(body_text(&1.body) == ""))
       -
       -      cond do
       -        names == @adr and empty != nil ->
       -          {:error, empty.at, "#{empty.name} has nothing under it"}
       -
       -        names == @adr ->
       -          {:ok, %{},
       -           Enum.map(
       -             sections,
       -             &%{"kind" => "Section", "key" => &1.name, "text" => body_text(&1.body)}
       -           )}
       -
       -        missing = Enum.find(@adr, &(&1 not in names)) ->
       -          {:error, 0, "this architectural decision has no #{missing}"}
       -
       -        true ->
       -          {s, _} = Enum.find(Enum.zip(sections, @adr), fn {s, n} -> s.name != n end)
       -          {:error, s.at, "#{s.name} is out of order: Context, Decision, Consequences"}
       -      end
       +         named = named_once(sections, @adr, "an architectural decision") || adr_order(sections),
       +         empty = for(s <- sections, s.name in @adr, body_text(s.body) == "", do: {:error, s.at, "#{s.name} has nothing under it"}),
       +         nil <- first_fault([named | empty]) do
       +      {:ok, %{}, Enum.map(sections, &%{"kind" => "Section", "key" => &1.name, "text" => body_text(&1.body)})}
            end
          end
        
       @@ -299,24 +297,22 @@ defmodule RecsDb.RecordText do
                  String.trim(line) != "",
                  do: i
        
       -    case {spans, outside} do
       -      {[{b, e}], outside} ->
       -        case misplaced(lines, outside, b) do
       -          nil ->
       -            if String.downcase(String.trim(Enum.at(lines, b))) == "#+begin_src lean",
       -              do: lean(Enum.slice(lines, (b + 1)..(e - 1)//1), b),
       -              else: {:error, b, "a data description's text is one lean block"}
       +    case spans do
       +      [] ->
       +        {:error, 0, "a data description's text is one lean block"}
        
       -          i ->
       -            {:error, i,
       -             "a data description's text holds nothing outside its lean block but one line of citations before it"}
       -        end
       +      [{b, e} | more] ->
       +        read =
       +          if String.downcase(String.trim(Enum.at(lines, b))) == "#+begin_src lean",
       +            do: lean(Enum.slice(lines, (b + 1)..(e - 1)//1), b),
       +            else: {:error, b, "a data description's text is one lean block"}
        
       -      {[], _} ->
       -        {:error, 0, "a data description's text is one lean block"}
       +        beside =
       +          for i <- List.wrap(misplaced(lines, outside, b)),
       +              do: {:error, i, "a data description's text holds nothing outside its lean block but one line of citations before it"}
        
       -      {[_, {b2, _} | _], _} ->
       -        {:error, b2, "a data description's text is one lean block"}
       +        second = for {b2, _} <- Enum.take(more, 1), do: {:error, b2, "a data description's text is one lean block"}
       +        first_fault([read | beside ++ second]) || read
            end
          end
        
       @@ -935,24 +931,11 @@ defmodule RecsDb.RecordText do
                  [_, n] <- [Regex.run(~r/^  v(\d+) : /, line)],
                  do: {n, text, i}
        
       -    cond do
       -      import_line ->
       -        {:error, elem(import_line, 1), "a data description's block holds no import line"}
       -
       -      bad =
       -          Enum.find(Enum.with_index(invariants, 1), fn {{n, _, _}, k} ->
       -            n != Integer.to_string(k)
       -          end) ->
       -        {{n, _, i}, k} = bad
       -        {:error, i, "v#{n} is not numbered v#{k}"}
       +    imports = for {_, i} <- List.wrap(import_line), do: {:error, i, "a data description's block holds no import line"}
       +    misnumbered = for {{n, _, i}, k} <- Enum.with_index(invariants, 1), n != Integer.to_string(k), do: {:error, i, "v#{n} is not numbered v#{k}"}
        
       -      true ->
       -        {:ok, %{},
       -         for(
       -           {n, text, _} <- invariants,
       -           do: %{"kind" => "Violation", "key" => "v" <> n, "text" => text}
       -         )}
       -    end
       +    first_fault(imports ++ misnumbered) ||
       +      {:ok, %{}, for({n, text, _} <- invariants, do: %{"kind" => "Violation", "key" => "v" <> n, "text" => text})}
          end
        
          defp body_text(body) do
       @@ -1004,6 +987,23 @@ defmodule RecsDb.RecordText do
            end
          end
        
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp first_fault(read), do: for({:error, _, _} = fault <- read, do: fault) |> Enum.min_by(&elem(&1, 1), fn -> nil end)
       +
       +  # IO-204: The text of an architectural decision
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp adr_order(sections) do
       +    names = Enum.map(sections, & &1.name)
       +
       +    if missing = Enum.find(@adr, &(&1 not in names)) do
       +      {:error, 0, "this architectural decision has no #{missing}"}
       +    else
       +      Enum.find_value(Enum.zip(sections, @adr), fn {s, name} ->
       +        if s.name != name, do: {:error, s.at, "#{s.name} is out of order: Context, Decision, Consequences"}
       +      end)
       +    end
       +  end
       +
          defp uc_names(headings) do
            case named_once(headings, @uc_sections, "a use case") do
              nil -> :ok
       @@ -1042,34 +1042,35 @@ defmodule RecsDb.RecordText do
        
          # IO-216: The text of a use case
          # BR-309: A file or object not wholly in its form is refused whole
       -  defp uc_level(headings, sections) do
       -    body = headings |> Enum.find(&(&1.name == "Level")) |> Map.fetch!(:body)
       -    level = field_text(body)
       +  defp uc_level(headings) do
       +    body = uc_body(headings, "Level")
        
       -    case level do
       +    case field_text(body) do
              "Subfunction" ->
                with %{name: name, at: at} <- Enum.find(headings, &(&1.name in @above_subfunction_alone)),
                     do: {:error, at, "a use case whose level is Subfunction holds no #{name}"},
                     else: (nil -> :ok)
        
       -      level when level in @above_subfunction ->
       -        interests = Enum.find(headings, %{at: 0}, &(&1.name == "Stakeholders and interests"))
       -        if Enum.any?(sections, &(&1["kind"] == "Interest")), do: :ok, else: {:error, interests.at, "this use case has no interest, and its level is #{level}"}
       -
       -      "" ->
       +      level when level in ["" | @above_subfunction] ->
                :ok
        
       -      _ ->
       +      level ->
                {_, at, _} = Enum.find(body, &(String.trim(elem(&1, 0)) != ""))
                {:error, at, "#{level} is no level: Summary, User goal or Subfunction"}
            end
          end
        
       -  defp spans(lines) do
       -    case block_spans(lines) do
       -      {:ok, s} -> s
       -      {:unclosed, i} -> [{i, length(lines) - 1}]
       -    end
       +  defp uc_body(headings, name), do: Enum.find_value(headings, [], &(&1.name == name && &1.body))
       +
       +  # IO-216: The text of a use case
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp uc_interests(headings, sections) do
       +    level = headings |> uc_body("Level") |> field_text()
       +    interests = Enum.find(headings, %{at: 0}, &(&1.name == "Stakeholders and interests"))
       +
       +    if level in @above_subfunction and not Enum.any?(sections, &(&1["kind"] == "Interest")),
       +      do: {:error, interests.at, "this use case has no interest, and its level is #{level}"},
       +      else: :ok
          end
        
          defp uc_sections(headings) do
       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index a6b01c54..d926195c 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -6,7 +6,7 @@ defmodule RecsDb.RecordInFileTest do
          alias RecsDb.RecordInFile
        
          defp read(text) do
       -    {:ok, _preamble, [chunk]} = RecordInFile.split(String.split(text, "\n"), "f.org")
       +    {_preamble, [chunk]} = RecordInFile.split(String.split(text, "\n"))
            RecordInFile.read(chunk, "f.org")
          end
        
       @@ -76,7 +76,7 @@ defmodule RecsDb.RecordInFileTest do
              "* ?screen The review screen\n:PROPERTIES:\n:KIND: SG\n:END:\nIt lists:\n#+begin_src html\n* not a heading\n#+end_src\n\n" <>
                "* ?next Next\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n"
        
       -    {:ok, _, [first, _second]} = RecordInFile.split(String.split(text, "\n"), "f.org")
       +    {_, [first, _second]} = RecordInFile.split(String.split(text, "\n"))
            {:ok, r} = RecordInFile.read(first, "f.org")
            assert r["text"] == "It lists:\n#+begin_src html\n* not a heading\n#+end_src\n"
          end
       @@ -198,7 +198,7 @@ defmodule RecsDb.RecordInFileTest do
          end
        
          defp records(text) do
       -    {:ok, _, chunks} = RecordInFile.split(String.split(text, "\n"), "f.org")
       +    {_, chunks} = RecordInFile.split(String.split(text, "\n"))
        
            Enum.map(chunks, fn c ->
              {:ok, r} = RecordInFile.read(c, "f.org")
       @@ -357,7 +357,7 @@ defmodule RecsDb.RecordInFileTest do
          # BR-309: A file or object not wholly in its form is refused whole
          test "a refusal of the text's form points at its line in the file" do
            assert refused(
       -             "* ?uc U\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Notes\nx\n** Main success scenario\n1. x\n"
       +             "* ?uc U\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nA\n** Scope\nS\n** Level\nSubfunction\n** Notes\nx\n** Main success scenario\n1. x\n"
                   ) == "f.org:11: Notes is no section of a use case"
          end
        
       diff --git a/service/lib/recs_service/edge_moves.ex b/service/lib/recs_service/edge_moves.ex
       index dea6b011..c6b6c39b 100644
       --- a/service/lib/recs_service/edge_moves.ex
       +++ b/service/lib/recs_service/edge_moves.ex
       @@ -125,6 +125,7 @@ defmodule RecsService.EdgeMoves do
            held = held_spans(spans, move, holders, whole_edge?)
            text_blocks = blocks(record.text)
            bodies = field_bodies(record.text, text_blocks)
       +    read = fields(record.text)
            claimed = claimed_spans(spans, move, holders, others)
            left = left_to_whole(spans, move, others)
            found_in = fn s -> Enum.sort(citations(s, move, described?(move)) ++ other_form(s, move, others)) end
       @@ -155,7 +156,12 @@ defmodule RecsService.EdgeMoves do
              |> Enum.map(fn {name, s} ->
                {from, to} = Map.get(bodies, name, {0, 0})
                in_text = record.text |> binary_part(from, to - from) |> found_in.()
       -        found = for {cite, {at, _}} <- Enum.zip(found_in.(s), in_text), MapSet.member?(moved, from + at), do: cite
       +        in_field = found_in.(s)
       +
       +        if in_field ++ in_text != [] and read[name] != s,
       +          do: raise(ArgumentError, "a field is the body of its section in the record's text, as its form gives it")
       +
       +        found = for {cite, {at, _}} <- Enum.zip(in_field, in_text), MapSet.member?(moved, from + at), do: cite
                {s2, places} = apply_places(s, "field:" <> name, found, move)
                {{name, s2}, places}
              end)
       @@ -230,6 +236,14 @@ defmodule RecsService.EdgeMoves do
            "success_guarantee" => "Success guarantee"
          }
        
       +  # IO-216: The text of a use case
       +  def fields(text) do
       +    for {name, {from, to}} <- field_bodies(text, blocks(text)), into: %{} do
       +      lines = text |> binary_part(from, to - from) |> String.split("\n") |> Enum.map(&String.trim/1)
       +      {name, lines |> Enum.reject(&(&1 == "")) |> Enum.join(" ") |> String.replace("`", "")}
       +    end
       +  end
       +
          # IO-216: The text of a use case
          # IO-107: A block in a record's text
          defp field_bodies(text, text_blocks) do
       diff --git a/service/lib/recs_service/handles.ex b/service/lib/recs_service/handles.ex
       index 72b99b72..7326b2d2 100644
       --- a/service/lib/recs_service/handles.ex
       +++ b/service/lib/recs_service/handles.ex
       @@ -50,13 +50,17 @@ defmodule RecsService.Handles do
          end
        
          # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
       +  # IO-216: The text of a use case
       +  # IO-230 §fields: A proposal as sent to the service
          def bind(record, ids) do
            id = record["id"] || Map.fetch!(ids, record["handle"])
       +    text = replace_edges(record["text"], ids)
       +    read = RecsService.EdgeMoves.fields(text)
        
            record
            |> Map.put("id", id)
       -    |> Map.update!("text", &replace_edges(&1, ids))
       -    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, replace_edges(v, ids)} end))
       +    |> Map.put("text", text)
       +    |> Map.update!("fields", &Map.new(&1, fn {k, v} -> {k, read[k] || replace_edges(v, ids)} end))
            |> Map.update!("sections", &Enum.map(&1, fn p -> Map.update!(p, "text", fn t -> replace_edges(t, ids) end) end))
            |> Map.update!("cites", &Enum.map(&1, fn c -> %{c | "from" => id, "to" => Map.get(ids, c["to"], c["to"])} end))
            |> Map.update!("supersedes", &Enum.map(&1, fn o -> Map.get(ids, o, o) end))

4. Commit: `git commit -q -m "recs-db points at the first wrong line, whatever is wrong with it; a use case's field is its body in the text, and a move where it is not is refused" -- recs_db service`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. recs_db/recs-db is built anew, and the service started anew, only once the change is merged.
