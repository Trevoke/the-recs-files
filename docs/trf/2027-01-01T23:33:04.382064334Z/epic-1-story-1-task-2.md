---
carried-out: f3825c9b
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-file-forms in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:33:04.382064334Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The test, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`. For `UI-189: The reply that shows a use case and the records it has edges to`, which has the UL terms each record uses come each once, in the order of their identifiers, and `DD-63: Identifier`, which gives that order: a business rule uses UL-10, UL-2 and, from its example, UL-10 again, and its `uses` are UL-2 and then UL-10. See it fail: `(. $P/env.sh; tests t2 service test/recs_service/reads_test.exs)` has one failure, "context gives each UL term a cited record uses once, in the order of the identifiers", and it gives UL-10 twice. Where it fails in another way, as by the service refusing what it proposes, stop and say so: this test was written and not run.

       diff --git a/service/test/recs_service/reads_test.exs b/service/test/recs_service/reads_test.exs
       index 927ea22e..ec50775a 100644
       --- a/service/test/recs_service/reads_test.exs
       +++ b/service/test/recs_service/reads_test.exs
       @@ -246,6 +246,27 @@ defmodule RecsService.ReadsTest do
            assert ["UI-2", "UI-10"] == Enum.map(cited, & &1["id"])
          end
        
       +  # UI-189: The reply that shows a use case and the records it has edges to
       +  # DD-63: Identifier
       +  test "context gives each UL term a cited record uses once, in the order of the identifiers", %{writer: w, conn: c} do
       +    for n <- 1..10 do
       +      term = term("?term#{n}", %{"title" => "Term #{n}"})
       +      standing!(w, [term | use_case_leading_to([term])])
       +    end
       +
       +    rule =
       +      draft("BR", "?rule", %{
       +        "text" => "A [[UL-10][late]] [[UL-2][loan]].\n\n1. The [[UL-10][late]] one\n",
       +        "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The [[UL-10][late]] one"}],
       +        "cites" => [%{"to" => "UL-10", "rel" => "USES"}, %{"to" => "UL-2", "rel" => "USES"}, %{"to" => "UL-10", "rel" => "USES", "from" => "1"}]
       +      })
       +
       +    standing!(w, [rule | use_case_leading_to([rule])])
       +
       +    assert {:ok, %{cited: [%{"id" => "BR-1", "uses" => uses}]}} = Reads.context(c, "UC-11")
       +    assert uses == [%{"id" => "UL-2", "title" => "Term 2"}, %{"id" => "UL-10", "title" => "Term 10"}]
       +  end
       +
          # UI-180: The reply that lists a projection's records
          test "projection gives the proposed records of a kind when asked", %{writer: w, conn: c} do
            old = draft("ADR", "?old", %{"title" => "Older"})

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`. The service gives `uses` once for each edge, in the order of the edges; it now gives each UL term once and orders them by `Ordering.key`, as it orders the records themselves, which come each once already. recs_db writes what it is given, with and without `--json`, and is not changed. `(. $P/env.sh; tests t2 service test/recs_service/reads_test.exs test/recs_service/web_test.exs)` has no failure.

       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index 5e9efc70..e1acf747 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -701,12 +701,11 @@ defmodule RecsService.Reads do
                    "cites" => target.cites,
                    "cited_from" => Enum.map(edges, &Map.take(&1, ["from", "rel", "sections"])),
                    "sections" => Enum.filter(target.sections, &MapSet.member?(wanted, &1["key"])),
       +            # UI-189: The reply that shows a use case and the records it has edges to
       +            # DD-63: Identifier
                    "uses" =>
       -              for(
       -                c <- target.cites,
       -                c["rel"] == "USES",
       -                do: %{"id" => c["to"], "title" => c["title"]}
       -              )
       +              for(c <- target.cites, c["rel"] == "USES", uniq: true, do: %{"id" => c["to"], "title" => c["title"]})
       +              |> Enum.sort_by(&Ordering.key(&1["id"]))
                  }
                end)
                |> Enum.sort_by(&Ordering.key(&1["id"]))

4. Commit: `git commit -q -m "context gives each UL term a record uses once, in the order of the identifiers" -- service`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. The running service gives this only once it is started again from the merged code.
