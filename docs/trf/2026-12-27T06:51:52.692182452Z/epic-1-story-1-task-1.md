---
carried-out: 9157c6777242650c015310c81693dea571b3b026
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-lean-fetched in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

It changes citations, and adds one test; no behaviour of the code: step 3 shows it, as each file of code is the same before and after once Elixir has parsed it, which leaves out its comments. The one line of docs/knowledge-base/ that keeps BR-208 is the output of a run, a measurement on the records as they then were, and no citation.
1. The tools, with the Lean 4.37.1 that is on this machine already. `block 1 >$P/env.sh` once; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; `(. $P/env.sh; $RECS_LEAN_BIN --version)` says "Lean (version 4.37.1"; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(ls -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       export RECS_LEAN_BIN=$lean

2. See the check fail on the text as it is, for `UC-219 §Success guarantee: Bring the reification up to the standing records`: `block 2 >$P/checks.sh; bash $P/checks.sh` says "not so".

       count() { git grep -hE "$1" -- . ':!docs/trf' ':!rework.org' ':!rework-material' ':!records/store' ':!.claude' ':!docs/knowledge-base/twelve-of-thirteen-*' | wc -l; }
       if [ "$(count '(BR-208|BR-225|UC-244|ADR-209|UC-265|UI-152)\b')" = 0 ]; then echo "so: no place names a withdrawn record of the change"; else echo "not so: a place names a withdrawn record of the change"; fi

3. The citations of `BR-276: An updated edge names the successor sections its record rests on`, `BR-277: A proposal moves each standing record's edge to what it supersedes`, `UC-273: Find what a proposal changes`, `ADR-214: Carry Relate inside the service's binary`, `UC-274: Start the records service` and `UI-154: The reply the service gives when a start fails`, in which every section cited has the same key as in the record each supersedes and says what the citing line rests on: `block 3 >$P/edit.sh; bash $P/edit.sh` says nothing, and `bash $P/checks.sh` then says "so".

       git grep -lzE '(BR-208|BR-225|UC-244|ADR-209|UC-265|UI-152)\b' -- service packaging docs/knowledge-base docs/reification-skills-map.csv ':!docs/knowledge-base/twelve-of-thirteen-*' | xargs -0 sed -Ei 's/BR-208\b/BR-276/g; s/BR-225\b/BR-277/g; s/UC-244\b/UC-273/g; s/ADR-209\b/ADR-214/g; s/UC-265\b/UC-274/g; s/UI-152\b/UI-154/g'

4. See that nothing but the citation differs: `block 4 >$P/same.sh; (. $P/env.sh; bash $P/same.sh)` says "25 files of code compared", then "267 lines changed", and nothing else. Where a merge brought more places, the numbers are higher, and that is no fault.

       sed='s/BR-208\b/BR-276/g; s/BR-225\b/BR-277/g; s/UC-244\b/UC-273/g; s/ADR-209\b/ADR-214/g; s/UC-265\b/UC-274/g; s/UI-152\b/UI-154/g'
       git diff --name-only | while read -r file; do
         cmp -s <(git show "HEAD:$file" | sed -E "$sed") "$file" || echo "$file differs in more than the citation"
       done
       git diff --name-only -- '*.ex' '*.exs' >$P/files
       while read -r file; do mkdir -p "$P/before/$(dirname "$file")"; git show "HEAD:$file" >"$P/before/$file"; done <$P/files
       cat >$P/same.exs <<'END'
       [before, now, list] = System.argv()
       files = list |> File.read!() |> String.split()
       for file <- files do
         [one, other] = for root <- [before, now], do: Path.join(root, file) |> File.read!() |> Code.string_to_quoted!()
         if one != other, do: IO.puts("#{file} differs in code")
       end
       IO.puts("#{length(files)} files of code compared")
       END
       root=$PWD; (cd recs_db && elixir $P/same.exs $P/before $root $P/files)
       git diff -U0 -- packaging service/priv | grep '^+[^+]' | grep -vE '^\+ *(#|//) '
       git diff --numstat | awk '{ n += $1 } END { print n " lines changed" }'

5. The test of `BR-277 §11: A proposal moves each standing record's edge to what it supersedes`, which the service meets already, so it passes at once: `block 5 >$P/test.py; python3 $P/test.py`, then `(. $P/env.sh; cd service && own_network mix test test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs)` gives 9 tests, 0 failures. See that it can fail, for `BR-242: Code is written only after a failing test of it`: in service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher put `now <> 'Superseded'` in place of `now = 'Accepted'`, and the same command gives 9 tests, 1 failure, that of the new test; put the line back, and `git diff -- service/priv | grep -c "now "` gives 0, and the command 0 failures again.

       path = 'service/test/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes_test.exs'
       text = open(path, encoding='utf-8').read()
       after = '''    assert {:ok, %{status: "Superseded"}} = Reads.show(c, "UC-2")
         end
       '''
       assert text.count(after) == 1
       text = text.replace(after, after + '''
         # BR-277 §11: A proposal moves each standing record's edge to what it supersedes
         test "the one where the proposal retires the record that holds the edge", %{writer: w, conn: c} do
           {:ok, %{proposal: ola}} = propose(w, renew_successor(), retires: [%{"id" => "UC-2", "reason" => "The library has no returns."}])

           assert match?({:ok, _}, agree(w, ola)), "the proposal is accepted, holding no move"
           assert {:ok, %{status: "Retired"}} = Reads.show(c, "UC-2")
           assert [%{"to" => "UC-1", "sections" => ["4"], "from" => "2"}] = Reads.cites(c, "UC-2"), "step 2 still cites step 4"
         end
       ''')
       open(path, 'w', encoding='utf-8').write(text)

6. Commit by name what changed: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. No whole suite is run for this task: step 4 shows that no code changed, and epic 2's task 1 runs them, for `BR-241: Work is reported done only on checks run after its last change`.

       git diff --name-only -z -- service packaging docs/knowledge-base docs/reification-skills-map.csv | xargs -0 git commit -q -m "The records of TRF-260 and TRF-261 are cited as they stand, and a proposal that retires the record holding the edge is tested (BR-277)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
