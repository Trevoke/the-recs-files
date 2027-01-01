---
carried-out: 4e83f4b4
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-file-forms in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:33:04.382064334Z/epic-1-story-1-task-6.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`.
2. Bring the branch up to congruence, which holds the copy of the records store after TRF-294 and service/test.sh: `git merge --no-edit congruence`. No conflict.
3. The citations: TRF-294 superseded BR-316 with `BR-327: A file or object is read in any case or order only where this rule says`, whose title is the same and whose examples 1 to 9 are the same under the same keys; confirm with `recs-db show BR-327`.

       git grep -lE 'BR-316' -- service recs_db skills README.md workflows | xargs sed -i -E 's/BR-316( §[0-9]+(, §[0-9]+)*)?: A file or object is read/BR-327\1: A file or object is read/g'
       git diff --shortstat
       git grep -n 'BR-316' -- service recs_db skills README.md workflows

   It says `12 files changed, 18 insertions(+), 18 deletions(-)`, and the last line says nothing.
4. The tests, for `BR-327 §10: A file or object is read in any case or order only where this rule says`: `block 4 >$P/tests.patch; git apply $P/tests.patch`. Both pass at once, as recs-db reads the keywords in any order already, so neither is seen to fail: `(. $P/env.sh; tests t6 recs_db)` ends with `484 tests, 0 failures (11 excluded)`. The test of a keyword written twice cites BR-327 §2 already, by step 3.

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -356,6 +356,31 @@ defmodule RecsDb.ProposalFileTest do
            assert_match {:ok, %{payload: %{"moves" => [_, _]}}} = ProposalFile.read_revision(file("#+REVISES: TRF-1\n\n" <> move <> "\n\n" <> String.replace(move, "EX-5", "EX-6") <> "\n")), "both moves are read"
          end
        
       +  # BR-327 §10: A file or object is read in any case or order only where this rule says
       +  test "a proposal file whose source record keyword comes before its title keyword is read whole" do
       +    p = file("#+SOURCE_RECORD: ?a\n#+TITLE: Define a loan\n\n* ?a Loan\n:PROPERTIES:\n:KIND: UL\n:END:\nA book lent.\n")
       +    assert_match {:ok, %{payload: payload}} = ProposalFile.read(p), "the file is read, not refused"
       +
       +    assert payload == %{
       +             "op" => "propose",
       +             "title" => "Define a loan",
       +             "source" => "?a",
       +             "records" => [%{"handle" => "?a", "kind" => "UL", "title" => "Loan", "text" => "A book lent.\n", "fields" => %{}, "sections" => [], "cites" => [], "supersedes" => []}],
       +             "retires" => [],
       +             "moves" => []
       +           },
       +           "the title, the source record and the record are each read"
       +  end
       +
       +  # BR-327: A file or object is read in any case or order only where this rule says
       +  test "a revision file whose title keyword comes before its revises keyword is read whole" do
       +    p = file("#+TITLE: Define a loan\n#+REVISES: TRF-7\n\n* Remove EX-4\n")
       +    assert_match {:ok, %{payload: payload}} = ProposalFile.read_revision(p), "the file is read, not refused"
       +
       +    assert payload == %{"op" => "revise", "proposal" => "TRF-7", "title" => "Define a loan", "records" => [], "retires" => [], "moves" => [], "remove" => ["EX-4"]},
       +           "the title, the proposal revised and the removal are each read"
       +  end
       +
          # IO-224: A proposal file
          # IO-203: A revision file
          # BR-309: A file or object not wholly in its form is refused whole

5. The change is now brought up to the version of TRF-294: `git mv docs/trf/2027-01-01T23:14:34.066710768Z docs/trf/2027-01-01T23:33:04.382064334Z`, and name that version where epics.md says what the reification is brought up to, with TRF-294 among what was accepted, and in the `plan=` line of each task's plan. Add reification checks 9 and 10 to epic-1-story-1-checks.md.
6. Commit: `git add -u && git add docs/trf && git commit -q -m "Every citation of the rule on case and order names BR-327, and a test reads keywords in another order" -- service recs_db docs/trf`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
7. The whole of both suites: `(. $P/env.sh; tests all recs_db)`, and from service/, with RECS_RELATE_BIN and RECS_LEAN_BIN as for mix test, `nice ./test.sh`. Each ends with 0 failures.
