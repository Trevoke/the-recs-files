---
carried-out: 08a2b0d21dff42c1ad5c669a6a961cbc3b6e579e
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-images, on the branch trf-2026-12-27-images, once trf-2026-12-27-search-model is merged into congruence and congruence into this branch, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T20:00:17.571217205Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the tests, for `IO-216: The text of a use case` and `BR-309: A file or object not wholly in its form is refused whole`: `block 1 >$P/tests.diff; git apply --3way $P/tests.diff; (cd recs_db && mix test test/recs_db/record_text_test.exs)` fails two tests: a use case whose level is User goal or Summary with no interest, and a Subfunction with a section only the other levels hold, are both read. The two fixtures take an interest each, so what stands under it is two lines further down.

       diff --git a/recs_db/test/fixtures/lend-a-book b/recs_db/test/fixtures/lend-a-book
       index 17c4fcbb..27a18195 100644
       --- a/recs_db/test/fixtures/lend-a-book
       +++ b/recs_db/test/fixtures/lend-a-book
       @@ -12,6 +12,8 @@ Librarian
        The library
        ** Level
        User goal
       +** Stakeholders and interests
       +- i1. Librarian – wants the book out on loan from the moment it is lent.
        ** Main success scenario
        1. The librarian lends a book.
        2. The library prints a loan slip, as [[?slip]] gives.
       diff --git a/recs_db/test/fixtures/move-proposal b/recs_db/test/fixtures/move-proposal
       index 8b72ba65..fb6d5f88 100644
       --- a/recs_db/test/fixtures/move-proposal
       +++ b/recs_db/test/fixtures/move-proposal
       @@ -12,6 +12,8 @@ Borrower
        The library
        ** Level
        User goal
       +** Stakeholders and interests
       +- i1. Borrower – wants to keep a book no one has reserved.
        ** Main success scenario
        5. The library refuses a reserved book.
        
       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 5bceac86..e72bb1cf 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -834,8 +834,8 @@ defmodule RecsDb.CLITest do
            # BR-229: A file or object not wholly in its form is refused whole
            # UC-278 §1a1: Send a proposal
            # UI-125: The reply recs-db gives when it refuses a file
       -    assert out == "#{given}:25: this line opens no \"Format: \", where the form is given after the decision and a blank line\n",
       -           "the file is refused at the grammar's line, 25, by its path as given, saying what that line holds"
       +    assert out == "#{given}:27: this line opens no \"Format: \", where the form is given after the decision and a blank line\n",
       +           "the file is refused at the grammar's line, 27, by its path as given, saying what that line holds"
        
            # UC-278 §1a1: Send a proposal
            # UI-125: The reply recs-db gives when it refuses a file
       @@ -848,9 +848,9 @@ defmodule RecsDb.CLITest do
        
          test "a proposal file whose I/O record is out of its form only in a list is refused at that list's line and not sent" do
            for {{from, to}, line, sentence} <- [
       -          {@each_part, 31, "this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status"},
       -          {@second_barcode, 34, "barcode is the key of an earlier entry"},
       -          {@shelf_marks, 35, "shelf-mark is the key of an earlier entry"}
       +          {@each_part, 33, "this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status"},
       +          {@second_barcode, 36, "barcode is the key of an earlier entry"},
       +          {@shelf_marks, 37, "shelf-mark is the key of an earlier entry"}
                ] do
              path = lending_with(from, to)
              written = File.read!(path)
       @@ -879,18 +879,18 @@ defmodule RecsDb.CLITest do
        
          test "a proposal file whose I/O record has an entry-key out of its grammar is refused at that entry's line and not sent" do
            for {{from, to}, line, sentence} <- [
       -          {{@due, "- due [[EX-3 §2]]: the day the book is due back. It has no default.\n"}, 33,
       +          {{@due, "- due [[EX-3 §2]]: the day the book is due back. It has no default.\n"}, 35,
                   "this entry's key holds a cites edge, where a key holds only a uses edge"},
       -          {{@barcode, "- due [[EX-3 §2]]: the book's barcode. It has no default.\n"}, 32,
       +          {{@barcode, "- due [[EX-3 §2]]: the book's barcode. It has no default.\n"}, 34,
                   "this entry's key holds a cites edge, where a key holds only a uses edge"},
       -          {{@due, "- due]: the day the book is due back. It has no default.\n"}, 33, "this entry's key holds a \"]\" outside a uses edge"},
       -          {{@due, "- [[EX-37][Due, date]]: the day the book is due back. It has no default.\n"}, 33,
       +          {{@due, "- due]: the day the book is due back. It has no default.\n"}, 35, "this entry's key holds a \"]\" outside a uses edge"},
       +          {{@due, "- [[EX-37][Due, date]]: the day the book is due back. It has no default.\n"}, 35,
                   "this entry's key holds a uses edge whose words hold \",\""},
       -          {{@due, "- [[EX-37][Due: date]]: the day the book is due back. It has no default.\n"}, 33,
       +          {{@due, "- [[EX-37][Due: date]]: the day the book is due back. It has no default.\n"}, 35,
                   "this entry's key holds a uses edge whose words hold \":\""},
       -          {{@due, "-  due: the day the book is due back. It has no default.\n"}, 33, "this entry's key opens with a space"},
       -          {{@due, "- due : the day the book is due back. It has no default.\n"}, 33, "this entry's key ends with a space"},
       -          {{@due, @due <> "- Due: the day the copy is due back. It has no default.\n"}, 34, "due is the key of an earlier entry"}
       +          {{@due, "-  due: the day the book is due back. It has no default.\n"}, 35, "this entry's key opens with a space"},
       +          {{@due, "- due : the day the book is due back. It has no default.\n"}, 35, "this entry's key ends with a space"},
       +          {{@due, @due <> "- Due: the day the copy is due back. It has no default.\n"}, 36, "due is the key of an earlier entry"}
                ] do
              path = lending_with(from, to)
              written = File.read!(path)
       @@ -922,8 +922,8 @@ defmodule RecsDb.CLITest do
            {checked_status, checked} = CLI.run(["check", "form", given], fake([]))
            # UI-125: The reply recs-db gives when it refuses a file
            # BR-229: A file or object not wholly in its form is refused whole
       -    assert checked == "#{given}:33: this entry's key holds a cites edge, where a key holds only a uses edge\n",
       -           "check form refuses the file at line 33, saying what that line holds"
       +    assert checked == "#{given}:35: this entry's key holds a cites edge, where a key holds only a uses edge\n",
       +           "check form refuses the file at line 35, saying what that line holds"
        
            # UC-278 §1a1: Send a proposal
            # UI-125: The reply recs-db gives when it refuses a file
       @@ -948,8 +948,8 @@ defmodule RecsDb.CLITest do
            given = as_given(path)
        
            refusal =
       -      "#{given}:33: this entry's key holds a cites edge, where a key holds only a uses edge\n" <>
       -        "#{given}:33: this entry's key holds a uses edge whose words open or end with a space\n"
       +      "#{given}:35: this entry's key holds a cites edge, where a key holds only a uses edge\n" <>
       +        "#{given}:35: this entry's key holds a uses edge whose words open or end with a space\n"
        
            for args <- [["propose", given], ["--json", "propose", given], ["check", "form", given], ["--json", "check", "form", given]] do
              err =
       @@ -960,7 +960,7 @@ defmodule RecsDb.CLITest do
                  # IO-181: The text of an I/O record
                  # UC-278 §1a1: Send a proposal
                  assert out == refusal,
       -                 "#{Enum.join(args, " ")} answers the two lines at line 33, one for each thing the entry's keys hold out of their form, each once, and none for line 34"
       +                 "#{Enum.join(args, " ")} answers the two lines at line 35, one for each thing the entry's keys hold out of their form, each once, and none for line 36"
        
                  # IO-182 §1: Exit statuses and streams of recs-db
                  assert status == 1, "#{Enum.join(args, " ")} ends with status 1"
       @@ -1016,13 +1016,13 @@ defmodule RecsDb.CLITest do
          test "a proposal file refused for its I/O record's form is refused alike by its absolute path, under --json and on check form" do
            {from, to} = @each_part
            path = lending_with(from, to)
       -    refusal = "#{path}:31: this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status\n"
       +    refusal = "#{path}:33: this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status\n"
        
            {status, out} = CLI.run(["propose", path], fake([]))
            # UI-125: The reply recs-db gives when it refuses a file
            # UC-278 §1a1: Send a proposal
            # BR-229: A file or object not wholly in its form is refused whole
       -    assert out == refusal, "the file named by its absolute path is refused at line 31 by that absolute path"
       +    assert out == refusal, "the file named by its absolute path is refused at line 33 by that absolute path"
        
            # UC-278 §1a1: Send a proposal
            # UI-125: The reply recs-db gives when it refuses a file
       @@ -2926,7 +2926,7 @@ defmodule RecsDb.CLITest do
        
              # BR-221 §1: recs-db writes the identifiers the service drew into the file
              assert File.read!(path) ==
       -               "#+TITLE: Renew loans for a fixed period\n#+SOURCE_RECORD: ?renew\n#+PROPOSAL: TRF-8\n\n* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UC\n:SUPERSEDES: EX-3\n:IDENTIFIER: UC-40\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Main success scenario\n5. The library refuses a reserved book.\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 §4 from 2 to ?renew §5\n:END:\n",
       +               "#+TITLE: Renew loans for a fixed period\n#+SOURCE_RECORD: ?renew\n#+PROPOSAL: TRF-8\n\n* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UC\n:SUPERSEDES: EX-3\n:IDENTIFIER: UC-40\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Stakeholders and interests\n- i1. Borrower – wants to keep a book no one has reserved.\n** Main success scenario\n5. The library refuses a reserved book.\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 §4 from 2 to ?renew §5\n:END:\n",
                     "recs-db writes #+PROPOSAL: TRF-8 under the source record's line and :IDENTIFIER: UC-40 into the edges of ?renew, and changes nothing else in the file"
            end
        
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index bf188036..a577aac9 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -235,7 +235,7 @@ defmodule RecsDb.MainTest do
              # UI-125: The reply recs-db gives when it refuses a file
              # IO-182 §1: Exit statuses and streams of recs-db
              # BR-229: A file or object not wholly in its form is refused whole
       -      assert {status, File.read!(out), errors} == {"1\n", "#{path}:16: [[EX-3 §2: Renew a loan]] is no edge recs-db reads\n", ""},
       +      assert {status, File.read!(out), errors} == {"1\n", "#{path}:18: [[EX-3 §2: Renew a loan]] is no edge recs-db reads\n", ""},
                     "propose of a file holding an edge out of its form ends 1, the one line pointing at the edge's line on standard output and nothing on standard error"
            end
        
       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index bf8f60dd..468ef06b 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -250,16 +250,16 @@ defmodule RecsDb.ProposalFileTest do
        
          test "a Move under an edge name it does not read is refused at the line" do
            p = moving(":SUPERSEDES: EX-3 to ?renew")
       -    assert {:error, "#{p}:20: SUPERSEDES is no edge a move moves"} == ProposalFile.read(p)
       +    assert {:error, "#{p}:22: SUPERSEDES is no edge a move moves"} == ProposalFile.read(p)
          end
        
          test "a Move to a name that heads no record of the file is refused at the line" do
            p = moving(":CITES: EX-3 §4 from 2 to ?absent §5")
       -    assert {:error, "#{p}:20: ?absent heads no record of this file"} == ProposalFile.read(p)
       +    assert {:error, "#{p}:22: ?absent heads no record of this file"} == ProposalFile.read(p)
          end
        
          test "a moved record's title is given for checking" do
       -    assert {:ok, %{titles: [%{id: "EX-5", title: "Return a book", line: 18}]}} =
       +    assert {:ok, %{titles: [%{id: "EX-5", title: "Return a book", line: 20}]}} =
                     ProposalFile.read("test/fixtures/move-proposal")
          end
        
       @@ -295,7 +295,7 @@ defmodule RecsDb.ProposalFileTest do
        
          test "a Move line that is no move of an edge is refused at the line" do
            p = moving(":CITES: EX-3 §4 from 2 ?renew §5")
       -    assert {:error, "#{p}:20: this line is no move of an edge"} == ProposalFile.read(p)
       +    assert {:error, "#{p}:22: this line is no move of an edge"} == ProposalFile.read(p)
          end
        
          @titles [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 10}]
       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index 360c72e9..42d00518 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -266,7 +266,7 @@ defmodule RecsDb.RecordInFileTest do
          test "a use case in a file is sent with the fields and sections read out of its text" do
            {:ok, r} =
              read(
       -        "* ?uc Renew a loan\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Main success scenario\n1. The borrower renews.\n"
       +        "* ?uc Renew a loan\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Stakeholders and interests\n- i1. Borrower – wants to keep the book.\n** Main success scenario\n1. The borrower renews.\n"
              )
        
            assert r["fields"] == %{
       @@ -275,7 +275,10 @@ defmodule RecsDb.RecordInFileTest do
                     "level" => "User goal"
                   }
        
       -    assert r["sections"] == [%{"kind" => "Step", "key" => "1", "text" => "The borrower renews."}]
       +    assert r["sections"] == [
       +             %{"kind" => "Interest", "key" => "i1", "stakeholder" => "Borrower", "text" => "wants to keep the book."},
       +             %{"kind" => "Step", "key" => "1", "text" => "The borrower renews."}
       +           ]
          end
        
          # IO-126: A record in a file
       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index 015a4a79..4ff9f2bf 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -18,6 +18,9 @@ defmodule RecsDb.RecordTextTest do
          ** Trigger
          A record keeper sends a proposal for review.
        
       +  ** Stakeholders and interests
       +  - i1. Record keeper – wants to read the proposal before it is agreed to.
       +
          ** Main success scenario
          1. The record keeper asks the agent for a proposal.
          2. The agent shows the record keeper the proposal.
       @@ -40,10 +43,16 @@ defmodule RecsDb.RecordTextTest do
          end
        
          # IO-162: The text of a use case
       -  test "a use case's steps and extensions are its sections, an extension's text without its final colon" do
       +  test "a use case's interests, steps and extensions are its sections, an extension's text without its final colon" do
            assert {:ok, _, sections} = form("UC", @uc)
        
            assert sections == [
       +             %{
       +               "kind" => "Interest",
       +               "key" => "i1",
       +               "stakeholder" => "Record keeper",
       +               "text" => "wants to read the proposal before it is agreed to."
       +             },
                     %{
                       "kind" => "Step",
                       "key" => "1",
       @@ -189,6 +198,39 @@ defmodule RecsDb.RecordTextTest do
                     )
          end
        
       +  # IO-216: The text of a use case
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  test "a use case whose level is User goal or Summary, with no interest, is refused, at the section that holds none where there is one" do
       +    scenario = "** Main success scenario\n1. x\n"
       +
       +    for level <- ["User goal", "Summary"], head = String.replace(@head, "\nL\n", "\n#{level}\n") do
       +      why = "this use case has no interest, and its level is #{level}"
       +      assert form("UC", head <> scenario) == {:error, 0, why}, "a use case of level #{level} with no Stakeholders and interests is refused at its first line"
       +      assert form("UC", head <> "** Stakeholders and interests\n\n" <> scenario) == {:error, 6, why}, "one whose Stakeholders and interests is empty is refused at that heading"
       +
       +      assert {:ok, _, [%{"kind" => "Interest"}, _]} = form("UC", head <> "** Stakeholders and interests\n- i1. Borrower – wants to keep the book.\n" <> scenario),
       +             "one with an interest is read"
       +    end
       +  end
       +
       +  # IO-216: The text of a use case
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  test "a use case whose level is Subfunction is refused at the first section only the other levels hold" do
       +    head = String.replace(@head, "\nL\n", "\nSubfunction\n")
       +    scenario = "** Main success scenario\n1. x\n"
       +    assert {:ok, %{"level" => "Subfunction"}, [_]} = form("UC", head <> scenario), "a Subfunction with no interest is read"
       +
       +    for {name, body} <- [
       +          {"Stakeholders and interests", "- i1. Borrower – wants to keep the book."},
       +          {"Trigger", "A borrower asks."},
       +          {"Minimal guarantee", "Nothing is lost."},
       +          {"Success guarantee", "The loan is found."}
       +        ] do
       +      assert form("UC", head <> "** #{name}\n#{body}\n" <> scenario) == {:error, 6, "a use case whose level is Subfunction holds no #{name}"},
       +             "a Subfunction with a #{name} is refused at its heading"
       +    end
       +  end
       +
          @br "Rule: Each term belongs to exactly one bounded context.\n\n1. The one where Ola proposes a term in no bounded context\nGiven the bounded context \"Sales\" stands\nWhen Ola proposes the term \"Quote\" in no bounded context\nThen the recs files refuse the proposal, naming \"Quote\"\n"
        
          # IO-169: The text of a business rule

2. Refuse them, for the same two records, and `UI-125: The reply recs-db gives when it refuses a file`: `block 2 >$P/code.diff; git apply --3way $P/code.diff; (cd recs_db && mix test)` fails none.

       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index ce8c5ef7..b4e8f152 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -163,7 +163,8 @@ defmodule RecsDb.RecordText do
            with {:ok, headings} <- h2_sections(lines),
                 :ok <- uc_names(headings),
                 :ok <- uc_required(headings),
       -         {:ok, sections} <- uc_sections(headings) do
       +         {:ok, sections} <- uc_sections(headings),
       +         :ok <- uc_level(headings, sections) do
              fields =
                @uc_fields
                |> Enum.flat_map(fn {heading, field} ->
       @@ -1004,6 +1005,29 @@ defmodule RecsDb.RecordText do
            end
          end
        
       +  @above_subfunction ["Summary", "User goal"]
       +  @above_subfunction_alone ["Stakeholders and interests", "Trigger", "Minimal guarantee", "Success guarantee"]
       +
       +  # IO-216: The text of a use case
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp uc_level(headings, sections) do
       +    level = headings |> Enum.find(&(&1.name == "Level")) |> Map.fetch!(:body) |> field_text()
       +
       +    case level do
       +      "Subfunction" ->
       +        with %{name: name, at: at} <- Enum.find(headings, &(&1.name in @above_subfunction_alone)),
       +             do: {:error, at, "a use case whose level is Subfunction holds no #{name}"},
       +             else: (nil -> :ok)
       +
       +      level when level in @above_subfunction ->
       +        interests = Enum.find(headings, %{at: 0}, &(&1.name == "Stakeholders and interests"))
       +        if Enum.any?(sections, &(&1["kind"] == "Interest")), do: :ok, else: {:error, interests.at, "this use case has no interest, and its level is #{level}"}
       +
       +      _ ->
       +        :ok
       +    end
       +  end
       +
          defp spans(lines) do
            case block_spans(lines) do
              {:ok, s} -> s

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add recs_db
       git commit -q -m "recs-db: a use case of level User goal or Summary holds an interest, and a Subfunction none (IO-216, BR-309)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: interests and examples, epic 1, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
