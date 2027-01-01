---
carried-out: e4c71ecb
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-file-forms in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:14:34.066710768Z/epic-1-story-1-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The tests: `block 2 >$P/tests.patch; git apply $P/tests.patch`. For `IO-197 §refused: The service's answer to a record change`, each rule of a refusal is given with its title, and recs-db shows that title, for `UI-170: The reply recs-db gives when the service refuses a record change`. Ten refusals the tests send have none. Each gets the title the service gives that rule in service/lib/recs_service/rules.ex.
   - Two tests read the rule's own name in the reply, which no record gives. They read its title: "a refusal gives a retirement's reason on one line, …", and "a refused record change names each broken rule and what broke it", which now checks the whole reply. No test checks less.
   - `(. $P/env.sh; tests t4 recs_db)` ends with `474 tests, 0 failures (11 excluded)`: recs-db shows a title where one is given, already.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 0cc0057a..860ffca5 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1205,7 +1205,7 @@ defmodule RecsDb.CLITest do
          # BR-306 §3: recs-db writes the identifiers the service drew into the file
          test "a refused proposal changes nothing in the file" do
            path = copy("define-a-quote")
       -    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
       +    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"retired" => "EX-4"}]}]}
            {1, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
            # BR-306 §3: recs-db writes the identifiers the service drew into the file
            assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
       @@ -1214,7 +1214,7 @@ defmodule RecsDb.CLITest do
          # BR-278 §2: recs-db points the service's refusal at the named record's heading
          test "a refusal that names a retired record points at its heading's line" do
            path = copy("define-a-quote")
       -    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record",
       +    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record",
                                        "rows" => [%{"proposal" => "TRF-7", "retired" => "EX-4", "status" => "Retired"}]}]}
            {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
            assert out =~ "    proposal: TRF-7, retired: EX-4: Use pub/sub for job notifications, status: Retired\n      #{path}:11\n"
       @@ -1223,10 +1223,10 @@ defmodule RecsDb.CLITest do
          # UI-170: The reply recs-db gives when the service refuses a record change
          test "a refusal gives a retirement's reason on one line, each line end in it as one space, and one that ends it left out" do
            for {reason, given} <- [{"Gone.\n", "Gone."}, {"Gone.", "Gone."}, {"Gone. \r\n\n", "Gone."}, {"Sent by email, \n\n  and by no broker.\n", "Sent by email, and by no broker."}] do
       -      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"reason" => reason, "retired" => "EX-4", "status" => "Retired"}]}]}
       +      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"reason" => reason, "retired" => "EX-4", "status" => "Retired"}]}]}
              {1, out} = CLI.run(["accept", "TRF-7"], fake([{{:post, "/changes"}, {409, refused}}]))
        
       -      assert out == "The service refused the change:\n  a_proposal_retires_only_a_standing_record\n    reason: #{given}, retired: EX-4, status: Retired\n",
       +      assert out == "The service refused the change:\n  A proposal retires only a standing record\n    reason: #{given}, retired: EX-4, status: Retired\n",
                     "the row goes on after the reason #{inspect(reason)}: #{inspect(out)}"
            end
          end
       @@ -1234,7 +1234,7 @@ defmodule RecsDb.CLITest do
          # BR-278 §1: recs-db points the service's refusal at the named record's heading
          test "a refusal that names a handle names it by its handle and title, and points at the line of its heading" do
            path = copy("define-a-quote")
       -    refused = %{"refused" => [%{"rule" => "cited_section_exists", "rows" => [%{"record" => "?quote", "referenced" => "EX-2"}]}]}
       +    refused = %{"refused" => [%{"rule" => "cited_section_exists", "title" => "No citation joins a missing record or section", "rows" => [%{"record" => "?quote", "referenced" => "EX-2"}]}]}
            {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
            assert out =~ "    record: ?quote: Quote, referenced: EX-2\n      #{path}:4\n"
          end
       @@ -1243,7 +1243,7 @@ defmodule RecsDb.CLITest do
          test "a refusal that names a section of a handle names it by the handle, the section and the title" do
            path = copy("move-proposal")
            ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
       -    refused = %{"refused" => [%{"rule" => "a_proposals_records_rest_only_on_standing_records_and_on_one_another",
       +    refused = %{"refused" => [%{"rule" => "a_proposals_records_rest_only_on_standing_records_and_on_one_another", "title" => "A proposal's records rest only on standing ones and one another",
                                        "rows" => [%{"record" => "?renew", "section" => "5", "rel" => "CITES", "cited" => "EX-12"}]}]}
            {1, out} = CLI.run(["propose", path], fake([ex5, {{:post, "/changes"}, {409, refused}}]))
            assert out =~ "    cited: EX-12, record: ?renew §5: Renew a loan, rel: CITES, section: 5\n      #{path}:4\n"
       @@ -1303,7 +1303,7 @@ defmodule RecsDb.CLITest do
          # BR-278 §1: recs-db points the service's refusal at the named record's heading
          test "a refusal that names a handle in a list points at the line of its heading" do
            path = copy("define-a-quote")
       -    refused = %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from",
       +    refused = %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from", "title" => "No chain of up to eleven edges leads back to its start",
                                        "rows" => [%{"record" => "EX-2", "chain" => ["?quote", "EX-2"]}]}]}
            {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
            assert out =~ "    chain: ?quote: Quote, EX-2, record: EX-2\n      #{path}:4\n"
       @@ -1601,10 +1601,9 @@ defmodule RecsDb.CLITest do
          # UI-170: The reply recs-db gives when the service refuses a record change
          # IO-182 §1: Exit statuses and streams of recs-db
          test "a refused record change names each broken rule and what broke it" do
       -    refused = %{"refused" => [%{"rule" => "identifier_form", "rows" => [%{"record" => "UL-bad", "kind" => "UL"}]}]}
       +    refused = %{"refused" => [%{"rule" => "identifier_form", "title" => "Number each category of record, and proposals, in its own sequence", "rows" => [%{"record" => "UL-bad", "kind" => "UL"}]}]}
            {1, out} = CLI.run(["accept", "UL-bad"], fake([]) |> always(409, refused))
       -    assert out =~ "identifier_form"
       -    assert out =~ "record: UL-bad"
       +    assert out == "The service refused the change:\n  Number each category of record, and proposals, in its own sequence\n    kind: UL, record: UL-bad\n"
          end
        
          @screen_cites %{"from" => "EX-53", "title" => "The loan screen", "section" => nil, "rel" => "CITES", "sections" => [], "to" => "EX-3", "to_title" => "Renew a loan",
       @@ -2183,7 +2182,7 @@ defmodule RecsDb.CLITest do
          end
        
          describe "an answer of no from the service, under --json" do
       -    @refused %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
       +    @refused %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"retired" => "EX-4"}]}]}
            @malformed %{"malformed" => [%{"at" => "records[0].kind", "problem" => "is no kind"}]}
            @no_trf99 %{"error" => "no proposal TRF-99"}
        
       @@ -3603,7 +3602,7 @@ defmodule RecsDb.CLITest do
          end
        
          describe "a dry run the service refuses" do
       -    @chain_refused %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from",
       +    @chain_refused %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from", "title" => "No chain of up to eleven edges leads back to its start",
                                             "rows" => [%{"record" => "EX-2", "chain" => ["?quote", "EX-2"]}]}]}
        
            defp refused_dry_runs do
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 9b99fe64..4bd61c15 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -245,7 +245,7 @@ defmodule RecsDb.MainTest do
            end
        
            test "a dry run the service refuses, answered 409, ends 1, the reply given to the same refusal sent without --dry-run on standard output alone" do
       -      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
       +      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"retired" => "EX-4"}]}]}
              port = serve_bytes([answer(JSON.encode!(refused), "409 Conflict"), answer(~s({"error":"no record EX-4"}), "404 Not Found")])
              path = RecsDb.TestTmp.path("lend-a-book")
              File.cp!("test/fixtures/lend-a-book", path)

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`. The rule's name is no longer given in a title's place. No new check can be seen to fail for this, as the service gives no refusal without a title; what shows that no test still rests on it is the suite: `(. $P/env.sh; tests t4 recs_db)` ends with `474 tests, 0 failures (11 excluded)`, where with the tests as they were before step 2 it has 2 failures, those two.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index 6d19dbf4..30c6e2ef 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -863,7 +863,7 @@ defmodule RecsDb.CLI do
        
            "The service refused the change:\n" <>
              Enum.map_join(refusals, "", fn refusal ->
       -        "  #{refusal["title"] || refusal["rule"]}\n" <> Enum.map_join(refusal["rows"], "", &found(&1, file, headings, titles))
       +        "  #{refusal["title"]}\n" <> Enum.map_join(refusal["rows"], "", &found(&1, file, headings, titles))
              end)
          end
        

4. Commit: `git commit -q -m "recs-db gives a rule that refused by its title alone" -- recs_db`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. recs_db/recs-db is built anew only once the change is merged; the service needs no new start.
