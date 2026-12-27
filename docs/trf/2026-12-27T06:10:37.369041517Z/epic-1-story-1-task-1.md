---
carried-out: 34aa839545c7a412ba4eb8b4e4d441a8c85be5bb
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-retired-record in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published or pushed. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:10:37.369041517Z/epic-1-story-1-task-1.md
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

2. The tests, for `BR-274 §4, §7, §8: A use case leads to each record a proposal adds or would cut off`: `block 2 >$P/tests.py; python3 $P/tests.py`. The tests of §4 and of the agreement to such a proposal are turned round, those of §7 and §8 are new, and each citation of BR-245 in the tests becomes one of BR-274, whose other sections say the same under the same keys. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs)` gives 18 tests, 4 failures: those of §4, §7 and §8, and the agreement.

       def swap(path, pairs, cited=0):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           assert text.count('BR-245') == cited, (path, text.count('BR-245'))
           open(path, 'w', encoding='utf-8').write(text.replace('BR-245', 'BR-274'))

       swap('service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs', [
       ('''    assert propose(w, [], retires: [%{"id" => "UC-1", "reason" => "Loans are no longer renewed."},
                                           %{"id" => "BR-1", "reason" => "Loans are no longer renewed."}]) ==
                    {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
                  "the proposal is refused for BR-1 alone, to which no use case would lead"
         end
       ''', '''    assert match?({:ok, %{proposal: "TRF-2"}},
                         propose(w, [], retires: [%{"id" => "UC-1", "reason" => "Loans are no longer renewed."},
                                                  %{"id" => "BR-1", "reason" => "Loans are no longer renewed."}])),
                  "the proposal is made, BR-1, which it retires, needing no use case that leads to it"
         end
       '''),
       ('''  test "a proposal of a use case of level Subfunction that no use case calls is refused, naming it", %{writer: w} do
       ''', '''  test "the one where a rule is retired with a successor of the use case that cites it", %{writer: w} do
           lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
           %{"?14" => "BR-1", "?lend" => "UC-1"} = standing!(w, [lasts | use_case_leading_to([lasts], "?lend")])

           # BR-245 §7: A use case leads to each record a proposal adds or would cut off
           assert match?({:ok, %{proposal: "TRF-2", ids: %{"?lend2" => "UC-2"}}},
                         propose(w, draft("UC", "?lend2", %{"title" => "Lend a book", "supersedes" => ["UC-1"]}),
                           retires: [%{"id" => "BR-1", "reason" => "A loan has no set length."}])),
                  "the proposal is made, BR-1, which it retires, needing no use case that leads to it"
         end

         test "the one where the retired rule has the only edge to a term", %{writer: w, conn: c} do
           seed_bounded_context(c)
           fined = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "A book kept [[?overdue][overdue]] is fined.",
                                          "cites" => [%{"to" => "?overdue", "rel" => "USES"}]})
           %{"?late" => "BR-1", "?overdue" => "UL-1", "?fine" => "UC-1"} =
             standing!(w, [fined, term("?overdue", %{"title" => "Overdue"}) | use_case_leading_to([fined], "?fine")])

           # BR-245 §8: A use case leads to each record a proposal adds or would cut off
           assert propose(w, draft("UC", "?fine2", %{"title" => "Fine a late book", "supersedes" => ["UC-1"]}),
                    retires: [%{"id" => "BR-1", "reason" => "Late books are no longer fined."}]) ==
                    {:refused, [%{rule: @rule, rows: [%{"record" => "UL-1"}]}]},
                  "the proposal is refused for UL-1 alone, to which no use case would lead"
         end

         test "a proposal of a use case of level Subfunction that no use case calls is refused, naming it", %{writer: w} do
       '''),
       ('''  test "agreeing to a proposal retiring a use case with a rule a second use case no longer leads to is refused and leaves the proposal open", %{writer: w, conn: c} do
       ''', '''  test "agreeing to a proposal retiring a use case with a rule a second use case no longer leads to is accepted", %{writer: w, conn: c} do
       '''),
       ('''    assert agree(w, "TRF-2") == {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
                  "agreeing to the proposal is refused for BR-1 alone, to which no use case would lead"

           # UC-268 §i1: Agree to a proposal
           assert match?({:ok, %{"history" => [], "records" => [], "moves" => [],
                                 "retires" => [%{"id" => "UC-1"}, %{"id" => "BR-1"}]}},
                         Reads.proposal(c, "TRF-2")),
                  "the proposal is still open, retiring UC-1 and BR-1 alone, with no record and no move"

           # UC-268 §i1: Agree to a proposal
           assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-1")) and match?({:ok, %{status: "Accepted"}}, Reads.show(c, "BR-1")),
                  "UC-1 and BR-1, which the proposal retires, still stand"
       ''', '''    assert match?({:ok, %{proposal: "TRF-2"}}, agree(w, "TRF-2")),
                  "the proposal is accepted, BR-1, which it retires, needing no use case that leads to it"

           # UC-268 §5: Agree to a proposal
           assert match?({:ok, %{status: "Retired"}}, Reads.show(c, "UC-1")) and match?({:ok, %{status: "Retired"}}, Reads.show(c, "BR-1")),
                  "UC-1 and BR-1, which the proposal retires, are retired"
       '''),
       ], 18)

       swap('service/test/recs_service/web_test.exs', [
       ('''  test "a proposal BR-245's rule refuses, sent as''', '''  test "a proposal of a rule no use case leads to, sent as'''),
       ('''  test "a revision BR-245's rule refuses, sent as''', '''  test "a revision adding a rule no use case leads to, sent as'''),
       ], 5)

       swap('service/test/support/relate_case.ex', [], 2)

3. The code, for the sections step 2 names, and the other places that cite BR-245: `block 3 >$P/code.py; python3 $P/code.py`. Of what a superseded or retired record has an edge to, the write rule looks only at what would stand were the proposal accepted, and its walk from the use cases goes only to such records: a record the proposal retires is not among them.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher', [
       ('// BR-245: ', '// BR-274: '),
       ('CALL (standing, superseded, retired) {', 'CALL (would, superseded, retired) {'),
       ('''(t.id IN standing OR ($op = 'agree' AND t.id IN retired)) AND NOT t.id IN superseded
           AND NOT (o)-[:SUPERSEDES]->(t)
       ''', '''t.id IN would AND NOT (o)-[:SUPERSEDES]->(t)
       '''),
       ('WITH p, would, retired, proposed + ', 'WITH p, would, proposed + '),
       ('WHERE (n.id IN would OR n.id IN retired) AND NOT (r)', 'WHERE n.id IN would AND NOT (r)'),
       ])

       swap('docs/reification-skills-map.csv', [
       ('BR-245,,skills/recs-writing-records/SKILL.md,33,33', 'BR-274,,skills/recs-writing-records/SKILL.md,33,33'),
       ('BR-245,,skills/recs-kickstart/SKILL.md,32,33', 'BR-274,,skills/recs-kickstart/SKILL.md,32,33'),
       ])
       swap('skills/skill-flow.dot', [('§10 (BR-245)', '§10 (BR-274)')])

4. See the command of step 2 give 18 tests, 0 failures; the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing; and no citation of the withdrawn record left: `git grep -n BR-245 -- service recs_db skills docs/reification-skills-map.csv README.md AGENTS.md` says nothing.

       612e81f5129dca0b8ec1ebd5e1c8909b3feb98bfc29c1fa67ec76b914651e8fa  service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       e5ae3ef754063e342e501ab424512e2cb0a362f33bc734c637d33b7180146a30  service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       96af95f36ac9f6ce904665c91c631c8beb52d071aab53a5e40995771acb653c2  service/test/recs_service/web_test.exs
       1bd3519ed9bc92bab9d1fdfdf846b9161ada3eebe17de78cefbadbad9b983193  service/test/support/relate_case.ex
       3db22158afc8c89752d460c71ed0474ef5e15a513b3aba524890da96943544b3  docs/reification-skills-map.csv
       c2122036c7165586805cd4a5fa66752de9b5ca7567da427798152221d7e155c3  skills/skill-flow.dot

5. The service's whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "772 tests, 0 failures (6 excluded)" and twice "36 tests, 0 failures (36 excluded)", in some minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^  [0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "service: a record a proposal retires needs no use case leading to it (BR-274)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs service/test/recs_service/web_test.exs service/test/support/relate_case.ex docs/reification-skills-map.csv skills/skill-flow.dot
