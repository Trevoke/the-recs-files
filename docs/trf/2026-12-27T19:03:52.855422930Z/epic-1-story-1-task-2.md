---
carried-out: 2823e00a0c469f5ecbe4d66cfd021c259135cd64
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. The tools, with the Lean 4.37.1 that is on this machine already: `first 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives, in a network, a home and stores of its own.

2. The tests, for `UI-179: The reply that shows a use case and the records it has edges to`: `block 2 >$P/tests.patch; git apply -C1 $P/tests.patch`.

       diff --git a/service/test/recs_service/reads_test.exs b/service/test/recs_service/reads_test.exs
       index 6d36dc98..ef34e7ae 100644
       --- a/service/test/recs_service/reads_test.exs
       +++ b/service/test/recs_service/reads_test.exs
       @@ -483,6 +483,17 @@ defmodule RecsService.ReadsTest do
            assert [%{"id" => @term}] = cited["uses"]
          end
        
       +  test "context gives a record an edge means as a whole by its text, whatever sections another edge means", %{writer: w, conn: c} do
       +    rule = draft("BR", "?rule", %{"title" => "A loan renews twice", "text" => "Rule: A loan renews twice.\n\n1. The one where Ola renews", "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where Ola renews"}]})
       +    step = fn n, sections -> %{"to" => "?rule", "from" => n, "sections" => sections} end
       +    renew = draft("UC", "?uc", %{"title" => "Renew a loan", "fields" => %{"level" => "User goal"}, "text" => "1. As [[?rule §1]] gives.\n2. As [[?rule]] gives.", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "As [[?rule §1]] gives."}, %{"kind" => "Step", "key" => "2", "text" => "As [[?rule]] gives."}], "cites" => [step.("1", ["1"]), step.("2", [])]})
       +    standing!(w, [rule, renew])
       +
       +    assert {:ok, %{cited: [cited]}} = Reads.context(c, "UC-1")
       +    # UI-179: The reply that shows a use case and the records it has edges to
       +    assert {cited["sections"], cited["text"]} == {[], "Rule: A loan renews twice.\n\n1. The one where Ola renews"}, "the rule is given by its text, and by no section apart from it"
       +  end
       +
          test "context gives each cited record the edges of its own, with their titles", %{writer: w, conn: c} do
            seed(w)
            {:ok, ctx} = Reads.context(c, @uc)

3. See them fail, for `BR-242: Code is written only after a failing test of it`: `block 3 >$P/run.sh; bash $P/run.sh` gives "1 failure" of 41.

       (. $P/env.sh; cd service && MIX_ENV=test own_network mix test test/recs_service/reads_test.exs >$P/out/run-service 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run-service)

4. The code, for `UI-179: The reply that shows a use case and the records it has edges to`: a record that one of the edges means as a whole is given by its text: `block 4 >$P/code.patch; git apply -C1 $P/code.patch`. Then `bash $P/run.sh` gives "41 tests, 0 failures"; the number of tests is higher where a merge brought more.

       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index 2afc5acf..66d8733b 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -632,7 +632,9 @@ defmodule RecsService.Reads do
                |> Enum.group_by(& &1["to"])
                |> Enum.map(fn {to, edges} ->
                  {:ok, target} = show(conn, to, opts)
       -          wanted = edges |> Enum.flat_map(&(&1["sections"] || [])) |> MapSet.new()
       +          meant = Enum.map(edges, &(&1["sections"] || []))
       +          # UI-179: The reply that shows a use case and the records it has edges to
       +          wanted = if [] in meant, do: MapSet.new(), else: meant |> List.flatten() |> MapSet.new()
        
                  %{
                    "id" => to,

5. The whole suite of the service, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` ends each part with "0 failures", in five minutes or more; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- 'service/lib/recs_service/reads.ex' 'service/test/recs_service/reads_test.exs'
       git commit -q -m "the context of a use case gives a record cited as a whole by its text (UI-179)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- 'service/lib/recs_service/reads.ex' 'service/test/recs_service/reads_test.exs'
