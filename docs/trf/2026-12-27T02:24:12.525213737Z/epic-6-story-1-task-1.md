---
carried-out: ebcd4fa868ac5e1c58af8925f1a3cf3db7ac7e79
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-refusal-rows in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published or pushed. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-6-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The tools. `block 1 >$P/env.sh` once; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there, and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }

2. The tests, for `BR-202 §4: A proposal is accepted or abandoned once`, `IO-190 §refused: The service's answer to a record change`, `IO-158: A proposal file` and `UI-119 §2: The reply that shows a record`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs)` gives 5 tests, 1 failure, "and not 'Other'"; `(. $P/env.sh; cd recs_db && own_network mix test)` gives 425 tests, 3 failures (11 excluded), one for each reply that prints a reason: a refusal, show and proposal.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs', [
       ('''    assert @rule in broken_rules(revise(w, "TRF-1", %{"title" => "Other"}))
         end
       ''', '''    assert @rule in broken_rules(revise(w, "TRF-1", %{"title" => "Other"}))
         end

         # BR-202 §4: A proposal is accepted or abandoned once
         # IO-190 §refused: The service's answer to a record change
         test "a refused revision that gives a new title names the proposal by the title it keeps", %{writer: w} do
           a = draft("ADR", "?b")
           {:ok, _} = propose(w, [a | use_case_leading_to([a])], title: "Answer in JSON")
           {:ok, _} = agree(w, "TRF-1")
           {:ok, _} = abandon(w, "TRF-2")

           for {trf, kept} <- [{"TRF-1", "Serve the records service over MCP"}, {"TRF-2", "Answer in JSON"}] do
             assert {:refused, [%{rule: @rule, rows: [%{"proposal" => ^trf, "title" => given}]}]} = revise(w, trf, %{"title" => "Other"})
             assert given == kept, "the refusal names #{trf} by the title it keeps, '#{kept}', and not '#{given}'"
           end
         end
       ''')])

       swap('recs_db/test/recs_db/cli_test.exs', [
       ('''    assert out =~ "    proposal: TRF-7, retired: EX-4, status: Retired\\n      #{path}:11\\n"
         end
       ''', '''    assert out =~ "    proposal: TRF-7, retired: EX-4, status: Retired\\n      #{path}:11\\n"
         end

         # IO-158: A proposal file
         # IO-190 §refused: The service's answer to a record change
         test "a refusal gives a retirement's reason without the line end that ends it, and its other line ends as they are" do
           for {reason, given} <- [{"Gone.\\n", "Gone."}, {"Gone.", "Gone."}, {"Sent by email,\\n\\nand by no broker.\\n", "Sent by email,\\n\\nand by no broker."}] do
             refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"reason" => reason, "retired" => "EX-4", "status" => "Retired"}]}]}
             {1, out} = CLI.run(["accept", "TRF-7"], fake([{{:post, "/changes"}, {409, refused}}]))

             assert out == "The service refused the change:\\n  a_proposal_retires_only_a_standing_record\\n    reason: #{given}, retired: EX-4, status: Retired\\n",
                    "the row goes on after the reason #{inspect(reason)}: #{inspect(out)}"
           end
         end
       '''),
       ('''    assert out == "TRF-14: Define a quote\\nOpen\\nProposes:\\n  UL-36: Quote\\nRetires:\\n  ADR-4: Serve over HTTP, because Gone.\\n"
         end
       ''', '''    assert out == "TRF-14: Define a quote\\nOpen\\nProposes:\\n  UL-36: Quote\\nRetires:\\n  ADR-4: Serve over HTTP, because Gone.\\n"
         end

         # IO-158: A proposal file
         test "proposal gives each retirement's reason without the line end that ends it" do
           p = %{"id" => "TRF-14", "title" => "Serve over MCP", "status" => nil, "history" => [], "records" => [],
                 "retires" => [%{"id" => "ADR-4", "title" => "Serve over HTTP", "reason" => "Sent by email,\\nand by no broker.\\n"}, %{"id" => "ADR-5", "title" => "Serve over gRPC", "reason" => "Gone.\\n"}]}

           {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))

           assert out == "TRF-14: Serve over MCP\\nOpen\\nRetires:\\n  ADR-4: Serve over HTTP, because Sent by email,\\nand by no broker.\\n  ADR-5: Serve over gRPC, because Gone.\\n",
                  "no empty line follows a reason: #{inspect(out)}"
         end
       '''),
       ('''    test "show of a retired record says the reason it was retired on its status line" do
       ''', '''    test "show of a retired record gives the reason without the line end that ends it" do
             retired = put_in(@backups_retired, ["history", Access.at(2), "reason"], "Nightly backups are no longer promised,\\nand none is made.\\n")
             {0, out} = CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, retired}}]))

             # UI-119 §2: The reply that shows a record
             assert out =~ "Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised,\\nand none is made.\\n\\n** Context\\n",
                    "one empty line, the one before the text, follows the reason: #{inspect(out)}"
           end

           test "show of a retired record says the reason it was retired on its status line" do
       ''')])

3. The code, for the records step 2 names: `block 3 >$P/code.py; python3 $P/code.py`. The service writes a new title only to an open proposal, so the rule that refuses the revision reads the title the proposal keeps. recs-db prints a reason as it prints a record's text, without the line ends that end it; those within it stay. What is sent, what the records store holds, the review file and the answer under --json do not change, so the reasons already in a records store come out right too.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/lib/recs_service/proposals.ex', [
       ('''    if c.title,
             do: Relate.query!(tx, "MATCH (p:Proposal {id: $id}) SET p.title = $title", %{id: id, title: c.title})
       ''', '''    # BR-202 §4: A proposal is accepted or abandoned once
           if c.title,
             do:
               Relate.query!(
                 tx,
                 "MATCH (p:Proposal {id: $id}) WHERE NOT EXISTS { MATCH (p)-[:STATUS_CHANGE]->(:StatusChange) } SET p.title = $title",
                 %{id: id, title: c.title}
               )
       ''')])

       swap('recs_db/lib/recs_db/cli.ex', [
       ('''", because " <> r["reason"])''', '''", because " <> unended(r["reason"]))'''),
       ('''": " <> last["reason"], else''', '''": " <> unended(last["reason"]), else'''),
       ('''      text.(String.replace(r["text"], ~r/[\\r\\n]+\\z/, "")),
       ''', '''      text.(unended(r["text"])),
       '''),
       ('''  defp field(v) when is_list(v), do: Enum.join(v, ", ")
       ''', '''  # UI-119: The reply that shows a record
         # IO-158: A proposal file
         defp unended(text), do: String.replace(text, ~r/[\\r\\n]+\\z/, "")

         defp field(v) when is_list(v), do: Enum.join(v, ", ")
       '''),
       ('''  defp titled(k, v, row, titles) when is_binary(v) and is_map_key(titles, v) do
       ''', '''  defp titled("reason", v, _row, _titles) when is_binary(v), do: unended(v)

         defp titled(k, v, row, titles) when is_binary(v) and is_map_key(titles, v) do
       ''')])

4. See the two commands of step 2 give 5 tests and 425 tests, 0 failures (11 excluded), and the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing.

       d7c1b6b356d54d2fa7b784f9555ad30d9fa71f1e36336b1756f57d8fe0b178e8  service/lib/recs_service/proposals.ex
       8caa5ab900c22dbaf1c04f0be91de7281b73ade9580b6f7721d146f7f3237f2c  recs_db/lib/recs_db/cli.ex
       c8c3c466f26adab2788e21612a9582c86c7f1212b173bde201b7bfd3a3368c50  service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs
       6299f01289bb3087939d9585da0e44d9d986eb6f9b386f00c45e669a35ed9543  recs_db/test/recs_db/cli_test.exs

5. The service's whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "770 tests, 0 failures (6 excluded)" and twice "36 tests, 0 failures (36 excluded)", in some minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure. recs-db's whole suite is the second command of step 4.

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^  [0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "service, recs-db: a refused revision names the proposal by the title it keeps, and a retirement's reason is printed without the line end that ends it (BR-202, IO-158, UI-119, IO-190)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- service/lib/recs_service/proposals.ex recs_db/lib/recs_db/cli.ex service/test/rules/a_proposal_is_accepted_or_abandoned_once_test.exs recs_db/test/recs_db/cli_test.exs
