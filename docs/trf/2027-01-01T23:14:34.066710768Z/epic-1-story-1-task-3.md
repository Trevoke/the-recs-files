---
carried-out: 789efc8a
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-file-forms in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:14:34.066710768Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`. The record keeper decided on 2027-01-01 that the command goes; no record names it. Every proposal is sent with `propose`, as `UC-314 §1: Send a proposal` and `IO-224: A proposal file` give, and what a record supersedes is its own edge in the file, so `supersede` is a command recs-db does not read, for `UI-183 §2: The reply recs-db gives when it is called wrongly`.
   - Two checks are new: the list gives `propose` and no `supersede`, and `supersede FILE`, with and without `--dry-run`, ends 2 with "supersede is no command recs-db reads.", then the list.
   - One test goes, as no standing record gives what it checks and the record keeper agreed that the command goes, for `BR-326 §3: A test is removed or loosened only where no standing record gives what it checks`: "supersede refuses a record that names nothing it supersedes, before sending". With it goes the line for `supersede` in "are each listed with the command".
   - These only use the command to send a file whose record supersedes another, test/fixtures/move-proposal. They send it with `propose`, and check what they checked:
     - "recs-db sends a proposal file whose use case gives words for a use case one of its steps calls"
     - "supersede of a file not written back ends 0, …"
     - "propose and supersede --dry-run send the proposal file as a dry run and leave it as it was"
     - "propose and supersede end with status 0, the value the service answered with on one line then the words given without --json, …"
     - "supersede ends 0 with the one line naming the proposal and its version, and writes the identifiers into the file"
     - "under --json, propose, supersede and retire each end 0 with the value the service answered with, on one line"
     - the two of "a dry run nothing refuses", by `dry_runs`, and the two of "a dry run the service refuses", by `refused_dry_runs`
     - the calls with options a command does not take, by the list that holds `superseding`
   - These gave one file to `propose` and to `supersede` alike. They keep `propose`:
     - "propose, supersede and check form refuse a proposal file holding its proposal keyword with status 1 …"
     - "check form, propose and supersede end with status 1, the file's path and the refused line's number, then a sentence"
     - "check form, propose, supersede and revise of a file that does not exist end with status 2 …"
   - See two fail: `(. $P/env.sh; tests t3 recs_db test/recs_db/cli_test.exs)` says `200 tests, 2 failures`, the two new checks; each test that moved to `propose` passes on the code as it is.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 0b1c6328..0cc0057a 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -781,7 +781,7 @@ defmodule RecsDb.CLITest do
              ])
        
            # BR-309 §1: A file or object not wholly in its form is refused whole
       -    assert_match {0, _} = CLI.run(["supersede", path], fake([ex5, {{:post, "/changes"}, {200, answer}}])),
       +    assert_match {0, _} = CLI.run(["propose", path], fake([ex5, {{:post, "/changes"}, {200, answer}}])),
                   "recs-db sends the proposal file holding #{edge}"
        
            # BR-302: recs-db sends a file's records as the file holds them
       @@ -870,8 +870,8 @@ defmodule RecsDb.CLITest do
            refute_received {:request, :post, _, _}, "recs-db sends nothing the second time"
          end
        
       -  test "propose, supersede and check form refuse a proposal file holding its proposal keyword with status 1 and the one line at the keyword's line, with and without --json and --dry-run, sending nothing and leaving the file as it was" do
       -    for cmd <- [["propose"], ["propose", "--dry-run"], ["supersede"], ["supersede", "--dry-run"], ["check", "form"]], json <- [[], ["--json"]] do
       +  test "propose and check form refuse a proposal file holding its proposal keyword with status 1 and the one line at the keyword's line, with and without --json and --dry-run, sending nothing and leaving the file as it was" do
       +    for cmd <- [["propose"], ["propose", "--dry-run"], ["check", "form"]], json <- [[], ["--json"]] do
              path = copy("sent-twice")
              [verb | flags] = cmd
              args = json ++ if(verb == "check", do: cmd ++ [path], else: [verb, path | flags])
       @@ -1363,16 +1363,16 @@ defmodule RecsDb.CLITest do
            assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
          end
        
       -  test "supersede of a file not written back ends 0, says the proposal was made and the file was left as it was" do
       +  test "propose of a file whose record supersedes another, not written back, ends 0, says the proposal was made and the file was left as it was" do
            path = copy("move-proposal")
        
            # UC-314 §2: Send a proposal
            # UI-123 §1: The reply recs-db gives when a proposal is made
            # IO-182 §0: Exit statuses and streams of recs-db
       -    assert CLI.run(["supersede", path], unwritable_after_post(path, @renew, [@ex5])) ==
       +    assert CLI.run(["propose", path], unwritable_after_post(path, @renew, [@ex5])) ==
                     {0,
                      "TRF-8: Renew loans for a fixed period proposed at V\nTRF-8: Renew loans for a fixed period was proposed, and #{path} was left as it was\n"},
       -           "supersede ends 0, says that TRF-8 was proposed at V, then that it was proposed and the file was left as it was"
       +           "propose ends 0, says that TRF-8 was proposed at V, then that it was proposed and the file was left as it was"
        
            # UI-123 §1: The reply recs-db gives when a proposal is made
            assert File.read!(path) == File.read!("test/fixtures/move-proposal"), "the proposal file is as it was"
       @@ -1486,19 +1486,12 @@ defmodule RecsDb.CLITest do
            assert File.read!(path) == sent, "the revision file is as it was"
          end
        
       -  test "supersede refuses a record that names nothing it supersedes, before sending" do
       -    path = copy("define-a-quote")
       -    # IO-182 §1: Exit statuses and streams of recs-db
       -    assert {1, "#{path}:4: ?quote names nothing it supersedes\n"} == CLI.run(["supersede", path], fake([@ex4]))
       -    refute_received {:request, :post, _, _}
       -  end
       -
          # UC-314 §var 2: Send a proposal
          # BR-306 §2: recs-db writes the identifiers the service drew into the file
       -  test "propose and supersede --dry-run send the proposal file as a dry run and leave it as it was" do
       +  test "propose --dry-run sends the proposal file as a dry run and leaves it as it was, whether or not its record supersedes another" do
            ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
        
       -    for {command, fixture, routes} <- [{"propose", "define-a-quote", [@ex4]}, {"supersede", "move-proposal", [ex5]}] do
       +    for {command, fixture, routes} <- [{"propose", "define-a-quote", [@ex4]}, {"propose", "move-proposal", [ex5]}] do
              path = copy(fixture)
              text = File.read!(path)
              {0, _} = CLI.run([command, path, "--dry-run"], fake(routes ++ [{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
       @@ -1867,6 +1860,13 @@ defmodule RecsDb.CLITest do
                   "frobnicate ends 2 with 'frobnicate is no command recs-db reads.', then the list"
          end
        
       +  test "the list of commands gives propose and no supersede" do
       +    # UI-183 §7: The reply recs-db gives when it is called wrongly
       +    # IO-224: A proposal file
       +    assert for(command <- ~w(propose supersede), CLI.usage() =~ ~r/^ *#{command} /m, do: command) == ["propose"],
       +           "a proposal is sent with propose, whether or not its records supersede others"
       +  end
       +
          test "the list of commands ends with where the service is" do
            # UI-183: The reply recs-db gives when it is called wrongly
            # BR-258: Every system's service is at one usual place by default
       @@ -2019,10 +2019,10 @@ defmodule RecsDb.CLITest do
              path
            end
        
       -    test "check form, propose and supersede end with status 1, the file's path and the refused line's number, then a sentence" do
       +    test "check form and propose end with status 1, the file's path and the refused line's number, then a sentence" do
              path = out_of_form("define-a-quote")
        
       -      for cmd <- [["check", "form"], ["propose"], ["supersede"]] do
       +      for cmd <- [["check", "form"], ["propose"]] do
                {code, out} = CLI.run(cmd ++ [path], fake([@ex4]))
                # IO-182 §1: Exit statuses and streams of recs-db
                # UI-188: The reply recs-db gives when it refuses a file
       @@ -2047,10 +2047,10 @@ defmodule RecsDb.CLITest do
              refute_received {:request, :post, _, _}
            end
        
       -    test "check form, propose, supersede and revise of a file that does not exist end with status 2 and the one line saying it cannot be read and why" do
       +    test "check form, propose and revise of a file that does not exist end with status 2 and the one line saying it cannot be read and why" do
              path = RecsDb.TestTmp.path("no-such-file")
        
       -      for cmd <- [["check", "form"], ["propose"], ["supersede"], ["revise"]] do
       +      for cmd <- [["check", "form"], ["propose"], ["revise"]] do
                # UI-183 §6: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(cmd ++ [path], fake([])) == {2, "cannot read #{path}: no such file or directory\n"},
       @@ -2231,10 +2231,10 @@ defmodule RecsDb.CLITest do
              assert File.read!(path) == File.read!("test/fixtures/revision-add"), "the revision file is as it was"
            end
        
       -    test "propose and supersede end with status 0, the value the service answered with on one line then the words given without --json, on standard output alone" do
       +    test "propose ends with status 0, whether or not the file's record supersedes another, the value the service answered with on one line then the words given without --json, on standard output alone" do
              for {cmd, fixture, answer, routes, named} <- [
                    {"propose", "define-a-quote", @made, [@ex4], "TRF-7: Define a quote"},
       -            {"supersede", "move-proposal", @renew, [@ex5], "TRF-8: Renew loans for a fixed period"}
       +            {"propose", "move-proposal", @renew, [@ex5], "TRF-8: Renew loans for a fixed period"}
                  ] do
                path = copy(fixture)
                words = "#{named} was proposed, and #{path} was left as it was\n"
       @@ -3014,6 +3014,8 @@ defmodule RecsDb.CLITest do
              calls = [
                {["frob"], "frob is no command recs-db reads.\n"},
                {["reject", "UL-20261015-jvrn"], "reject is no command recs-db reads.\n"},
       +        {["supersede", copy("move-proposal")], "supersede is no command recs-db reads.\n"},
       +        {["supersede", copy("move-proposal"), "--dry-run"], "supersede is no command recs-db reads.\n"},
                {["show"], "show was given the wrong arguments.\n"},
                {["show", "EX-4", "EX-5"], "show was given the wrong arguments.\n"},
                {["proposals", "TRF-14"], "proposals was given the wrong arguments.\n"},
       @@ -3071,14 +3073,14 @@ defmodule RecsDb.CLITest do
                     "recs-db writes #+PROPOSAL: TRF-7 under the source record's line and :IDENTIFIER: UL-36 into the edges of ?quote, and changes nothing else in the file"
            end
        
       -    test "supersede ends 0 with the one line naming the proposal and its version, and writes the identifiers into the file" do
       +    test "propose of a file whose record supersedes another ends 0 with the one line naming the proposal and its version, and writes the identifiers into the file" do
              path = copy("move-proposal")
        
              # UC-314 §2: Send a proposal
              # UI-123: The reply recs-db gives when a proposal is made
              # IO-182 §0: Exit statuses and streams of recs-db
       -      assert CLI.run(["supersede", path], fake([@ex5, {{:post, "/changes"}, {200, @renew}}])) == {0, "TRF-8: Renew loans for a fixed period proposed at V\n"},
       -             "supersede ends 0 with the one line 'TRF-8: Renew loans for a fixed period proposed at V'"
       +      assert CLI.run(["propose", path], fake([@ex5, {{:post, "/changes"}, {200, @renew}}])) == {0, "TRF-8: Renew loans for a fixed period proposed at V\n"},
       +             "propose ends 0 with the one line 'TRF-8: Renew loans for a fixed period proposed at V'"
        
              # BR-306 §1: recs-db writes the identifiers the service drew into the file
              assert File.read!(path) ==
       @@ -3094,11 +3096,11 @@ defmodule RecsDb.CLITest do
                     "retire ends 0 with the one line 'TRF-15: Stop serving over HTTP proposed at V'"
            end
        
       -    test "under --json, propose, supersede and retire each end 0 with the value the service answered with, on one line" do
       +    test "under --json, propose, of a file whose record supersedes another too, and retire each end 0 with the value the service answered with, on one line" do
              calls = [
                {["propose", copy("define-a-quote")], [@ex4], @made,
                 ~s({"ids":{"?quote":"UL-36"},"proposal":"TRF-7","title":"Define a quote","version":"V"}\n)},
       -        {["supersede", copy("move-proposal")], [@ex5], @renew,
       +        {["propose", copy("move-proposal")], [@ex5], @renew,
                 ~s({"ids":{"?renew":"UC-40"},"proposal":"TRF-8","title":"Renew loans for a fixed period","version":"V"}\n)},
                {@retire, [], @retired, ~s({"ids":{},"proposal":"TRF-15","title":"Stop serving over HTTP","version":"V"}\n)}
              ]
       @@ -3119,13 +3121,13 @@ defmodule RecsDb.CLITest do
            defp dry_runs do
              [
                {"propose --dry-run", "define-a-quote", &["propose", &1, "--dry-run"], [@ex4]},
       -        {"supersede --dry-run", "move-proposal", &["supersede", &1, "--dry-run"], [@ex5]},
       +        {"propose --dry-run of a file whose record supersedes another", "move-proposal", &["propose", &1, "--dry-run"], [@ex5]},
                {"revise --dry-run", "revision-replace", &["revise", &1, "--dry-run"], [@ex4]},
                {"check form", "define-a-quote", &["check", "form", &1], [@ex4]}
              ]
            end
        
       -    test "propose, supersede and revise with --dry-run, and check form, each end 0 with the one line that the change would be applied, and leave the file as it was" do
       +    test "propose and revise with --dry-run, and check form, each end 0 with the one line that the change would be applied, and leave the file as it was" do
              for {said, fixture, args, routes} <- dry_runs() do
                path = copy(fixture)
        
       @@ -3141,7 +3143,7 @@ defmodule RecsDb.CLITest do
              end
            end
        
       -    test "under --json, propose, supersede and revise with --dry-run, and check form, each end 0 with the value the service answered with, on one line" do
       +    test "under --json, propose and revise with --dry-run, and check form, each end 0 with the value the service answered with, on one line" do
              for {said, fixture, args, routes} <- dry_runs() do
                # UI-124: The reply recs-db gives to a dry run nothing refuses
                # IO-215: recs-db's answer under --json
       @@ -3335,7 +3337,7 @@ defmodule RecsDb.CLITest do
                {["projection", "UL", "EX-2"], ["--proposed", "--as-of"]},
                {["read", "RETURN 1"], ["--all", "--as-of"]},
                {["propose", proposing], ["--dry-run"]},
       -        {["supersede", superseding], ["--dry-run"]},
       +        {["propose", superseding], ["--dry-run"]},
                {["revise", revising], ["--dry-run"]},
                {["accept", "TRF-7"], []},
                {["abandon", "TRF-7"], []},
       @@ -3381,7 +3383,6 @@ defmodule RecsDb.CLITest do
                    {"proposal", ["TRF-N", "[--file PATH]"]},
                    {"read", ["CYPHER", "[--all]", "[--as-of STAMP]"]},
                    {"propose", ["FILE", "[--dry-run]"]},
       -            {"supersede", ["FILE", "[--dry-run]"]},
                    {"revise", ["FILE", "[--dry-run]"]},
                    {"accept", ["TRF-N"]},
                    {"abandon", ["TRF-N"]},
       @@ -3608,13 +3609,13 @@ defmodule RecsDb.CLITest do
            defp refused_dry_runs do
              [
                {"propose --dry-run", "define-a-quote", &["propose", &1, "--dry-run"], &["propose", &1], [@ex4]},
       -        {"supersede --dry-run", "move-proposal", &["supersede", &1, "--dry-run"], &["supersede", &1], [@ex5]},
       +        {"propose --dry-run of a file whose record supersedes another", "move-proposal", &["propose", &1, "--dry-run"], &["propose", &1], [@ex5]},
                {"revise --dry-run", "revision-replace", &["revise", &1, "--dry-run"], &["revise", &1], [@ex4]},
                {"check form", "define-a-quote", &["check", "form", &1], &["propose", &1], [@ex4]}
              ]
            end
        
       -    test "propose, supersede and revise with --dry-run, and check form, answered 409 or 400, end 1 with the reply given to the same refusal sent without --dry-run, and leave the file as it was" do
       +    test "propose and revise with --dry-run, and check form, answered 409 or 400, end 1 with the reply given to the same refusal sent without --dry-run, and leave the file as it was" do
              for {said, fixture, dry, sent, routes} <- refused_dry_runs() do
                refused = fake(routes ++ [{{:post, "/changes"}, {409, @refused}}])
                path = copy(fixture)
       @@ -3669,7 +3670,7 @@ defmodule RecsDb.CLITest do
              end
            end
        
       -    test "under --json, propose, supersede and revise with --dry-run, and check form, answered 409 or 400, end 1 with the value the service answered with, on one line, and leave the file as it was" do
       +    test "under --json, propose and revise with --dry-run, and check form, answered 409 or 400, end 1 with the value the service answered with, on one line, and leave the file as it was" do
              for {said, fixture, dry, _sent, routes} <- refused_dry_runs() do
                path = copy(fixture)
        

3. The code and README.md: `block 3 >$P/code.patch; git apply $P/code.patch`. In cli.ex the command leaves the list, the table of options and the dispatch, and `names_what_it_supersedes` goes; what `propose` does with a file is untouched. README.md no longer names it. `(. $P/env.sh; tests t3 recs_db)` ends with `474 tests, 0 failures (11 excluded)`, and `git grep -nE 'supersede FILE|"supersede"|names_what_it' -- recs_db README.md` gives the new check's lines in cli_test.exs alone.

       diff --git a/README.md b/README.md
       index beb133aa..64fbe2ee 100644
       --- a/README.md
       +++ b/README.md
       @@ -169,7 +169,7 @@ so there, and where: "the service answers at http://127.0.0.1:4790".
        `recs-db` reads with `show`, `search`, `uses`, `cites`, `cited-by`,
        `lineage`, `projection`, `context`, `proposals`, `proposal`, and `read`, which
        takes a query in Cypher and finds the standing records alone. It writes
       -with `propose`, `supersede`, `revise`, `accept`, `abandon` and `retire`. It
       +with `propose`, `revise`, `accept`, `abandon` and `retire`. It
        checks with `check form FILE`, `check citations`, `check compile` and
        `check copy`.
        
       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index 569ef65b..6d19dbf4 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -30,8 +30,6 @@ defmodule RecsDb.CLI do
          write (one record change each):
            propose FILE [--dry-run]
                                a proposal file
       -    supersede FILE [--dry-run]
       -                        as propose; each record names what it supersedes
            revise FILE [--dry-run]
                                a revision file
            accept TRF-N | abandon TRF-N
       @@ -78,7 +76,6 @@ defmodule RecsDb.CLI do
            "proposal" => [:file],
            "read" => [:all, :as_of],
            "propose" => [:dry_run],
       -    "supersede" => [:dry_run],
            "revise" => [:dry_run],
            "accept" => [],
            "abandon" => [],
       @@ -301,8 +298,7 @@ defmodule RecsDb.CLI do
        
          # UC-314 §var 2: Send a proposal
          # BR-306 §2: recs-db writes the identifiers the service drew into the file
       -  defp command([cmd, file], f, http) when cmd in ~w(propose supersede),
       -    do: send_proposal_file(file, f, http, Map.get(f, :dry_run, false), cmd == "supersede")
       +  defp command(["propose", file], f, http), do: send_proposal_file(file, f, http, Map.get(f, :dry_run, false))
        
          # IO-203: A revision file
          # IO-191: A revision as sent to the service
       @@ -328,7 +324,7 @@ defmodule RecsDb.CLI do
            end
          end
        
       -  defp command(["check", "form", file], f, http), do: send_proposal_file(file, f, http, true, false)
       +  defp command(["check", "form", file], f, http), do: send_proposal_file(file, f, http, true)
        
          # UC-311 §5, §6: Agree to a proposal
          # UC-298 §2: Abandon a proposal
       @@ -469,9 +465,8 @@ defmodule RecsDb.CLI do
          # UC-314 §1: Send a proposal
          # BR-302: recs-db sends a file's records as the file holds them
          # BR-309: A file or object not wholly in its form is refused whole
       -  defp send_proposal_file(file, f, http, dry_run, superseding) do
       +  defp send_proposal_file(file, f, http, dry_run) do
            with {:ok, read} <- ProposalFile.read(file),
       -         :ok <- names_what_it_supersedes(read, file, superseding),
                 :ok <- ProposalFile.check_titles(read.titles, file, lookup(http)) do
              send_op(http, read.payload, f, dry_run, &proposed/1, done: &write_back(file, &1), file: file, headings: read.headings, handle_titles: read.handle_titles)
            else
       @@ -498,15 +493,6 @@ defmodule RecsDb.CLI do
            end
          end
        
       -  defp names_what_it_supersedes(_read, _file, false), do: :ok
       -
       -  defp names_what_it_supersedes(read, file, true) do
       -    case Enum.find(read.payload["records"], &(&1["supersedes"] == [])) do
       -      nil -> :ok
       -      r -> {:error, "#{file}:#{read.headings[r["handle"]]}: #{r["handle"]} names nothing it supersedes"}
       -    end
       -  end
       -
          defp lookup(http) do
            fn id ->
              case http.(:get, "/records/#{seg(id)}", nil) do

4. Commit: `git commit -q -m "recs-db has no supersede: propose sends every proposal" -- recs_db README.md`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. recs_db/recs-db is built anew only once the change is merged; the service needs no new start.
