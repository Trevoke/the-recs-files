---
carried-out: fb9dcc451828b12f70e30921e2ac344e8b86a9cb
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-retired-record in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published or pushed. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:10:37.369041517Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The tools. `block 1 >$P/env.sh` once; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }

2. The test, for `IO-158: A proposal file`, `BR-229: A file or object not wholly in its form is refused whole` and `UI-125: The reply recs-db gives when it refuses a file`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see it fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd recs_db && own_network mix test test/recs_db/proposal_file_test.exs)` gives 63 tests, 1 failure, "the refusal names the reason left out, at line 4, and not the source record".

       path = 'recs_db/test/recs_db/proposal_file_test.exs'
       text = open(path, encoding='utf-8').read()
       old = '''  test "a handle that heads no record of the file is refused" do
       '''
       assert text.count(old) == 1
       new = '''  # IO-158: A proposal file
         # BR-229: A file or object not wholly in its form is refused whole
         # UI-125: The reply recs-db gives when it refuses a file
         test "a retirement with no reason, of the source record, is refused at its heading, whatever else the file retires" do
           for {before, line} <- [{"", 4}, {"* Retire EX-5 Return a book\\nGone.\\n\\n", 7}] do
             p = file("#+TITLE: T\\n#+SOURCE_RECORD: EX-4\\n\\n#{before}* Retire EX-4 Use pub/sub for job notifications\\n")

             assert ProposalFile.read(p) == {:error, "#{p}:#{line}: the retirement of EX-4 gives no reason"},
                    "the refusal names the reason left out, at line #{line}, and not the source record"
           end
         end

       '''
       open(path, 'w', encoding='utf-8').write(text.replace(old, new + old))

3. The code, for the records step 2 names: `block 3 >$P/code.py; python3 $P/code.py`. Which records the file retires is read from the heading of each retirement, and no longer only from the retirements that give a reason; so the one that gives none is refused for that, at its heading.

       path = 'recs_db/lib/recs_db/proposal_file.ex'
       text = open(path, encoding='utf-8').read()
       for old, new in [
           ('errors([source_record(elem(kept, 0), items, outlines)])', 'errors([source_record(elem(kept, 0), chunks, outlines)])'),
           ('line: line}}, items, outlines) when s', 'line: line}}, chunks, outlines) when s'),
           ('    retired = for {:retire, r} <- items, do: r.id\n', '    retired = for %{heading: "* Retire " <> rest} <- chunks, do: hd(String.split(rest, " ", parts: 2))\n'),
           ('defp source_record(_, _items, _outlines)', 'defp source_record(_, _chunks, _outlines)'),
       ]:
           assert text.count(old) == 1, (text.count(old), old)
           text = text.replace(old, new)
       open(path, 'w', encoding='utf-8').write(text)

4. See the command of step 2 give 63 tests, 0 failures, and the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing.

       1d85b69bd1123f0a9fafb55366a66ad0afc8d91a096d73e8ce3ab81b8c5e4713  recs_db/lib/recs_db/proposal_file.ex
       ebbb9d89f99748981dcd0b11431200e8af8e92a3b1dc1c9903313151f456a416  recs_db/test/recs_db/proposal_file_test.exs

5. recs-db's whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(. $P/env.sh; cd recs_db && own_network mix test)` gives 426 tests, 0 failures (11 excluded).

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "recs-db: a retirement with no reason is refused for that, at the retirement, where it is the source record (IO-158, UI-125)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs
