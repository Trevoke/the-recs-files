---
carried-out: 8d08311b02fc5bdc313a4d7ab01cae82381a235b
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-refusals-owed in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published or pushed. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-5-story-1-task-1.md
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

2. The tests, for `UC-199 §4a: Revise a proposal`, `BR-202 §4: A proposal is accepted or abandoned once`, `BR-225 §9, §10: A proposal moves each standing record's edge to what it supersedes` and `UI-106 §2: The reply that says why a write rule refused a record change`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/edge_moves_propose_test.exs test/recs_service/edge_moves_revise_test.exs test/recs_service/edge_moves_agree_test.exs)` gives 51 tests, 7 failures. Three say "is refused, and not malformed", two say "is refused, and not ok", and two say "match (=) failed", since the row does not name the edge and the move. Two new ones pass before the change and are to go on passing: a revision that names records the store lacks is refused for each, by `BR-264 §4: A record change names only what the records store holds`, and a move whose record the store lacks is malformed.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/test/recs_service/edge_moves_propose_test.exs', [
       ('''  # BR-225: A proposal moves each standing record's edge to what it supersedes
         # IO-190: The service's answer to a record change
         test "a move of an edge of a record that does not stand is malformed", %{writer: w} do
       ''', '''  # BR-225: A proposal moves each standing record's edge to what it supersedes
         # UI-106 §2: The reply that says why a write rule refused a record change
         # IO-190 §refused: The service's answer to a record change
         test "a move of an edge of a record of an open proposal is refused, naming the edge and the move", %{writer: w} do
       '''),
       ('''    assert {:malformed, [%{at: "change.moves[0].record"}]} =
                    propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "1"}})])
         end
       ''', '''    {answer, refusals} = propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "1"}})])
           assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"

           assert [%{rule: @rule, rows: [%{"record" => "UC-3", "section" => "1", "rel" => "CITES", "to" => "UC-1", "edge_sections" => ["4"],
                                           "successor" => "?renew2", "sections" => ["5"], "status" => "Proposed"}]}] = refusals
         end

         # BR-225 §10: A proposal moves each standing record's edge to what it supersedes
         # UI-106 §2: The reply that says why a write rule refused a record change
         test "a move of an edge of a withdrawn use case is refused, naming the edge and the move", %{writer: w} do
           _ = library!(w)
           %{"?return2" => mara} = standing!(w, draft("UC", "?return2", %{"supersedes" => ["UC-2"]}))

           {answer, refusals} = propose(w, renew_successor(), moves: [return_move()])
           assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"

           assert [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "rel" => "CITES", "to" => "UC-1", "edge_sections" => ["4"],
                                           "successor" => "?renew2", "sections" => ["5"], "status" => "Superseded", "successors" => [^mara]}]}] = refusals
         end
       '''),
       ('''             propose(w, [renew_successor(), draft("UC", "?return2", %{"supersedes" => ["UC-2"]})], moves: [return_move()])
         end
       ''', '''             propose(w, [renew_successor(), draft("UC", "?return2", %{"supersedes" => ["UC-2"]})], moves: [return_move()])
         end

         # BR-229: A file or object not wholly in its form is refused whole
         # IO-190 §malformed: The service's answer to a record change
         test "a move of an edge of a record the store lacks is malformed", %{writer: w} do
           _ = library!(w)
           assert {:malformed, [%{at: "change.moves[0].record"}]} = propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-99"})])
         end
       ''')])

       swap('service/test/recs_service/edge_moves_revise_test.exs', [
       ('''             revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-2"]})]})
         end
       ''', '''             revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-2"]})]})
         end

         # UC-199 §4a: Revise a proposal
         # BR-209: A successor replaces only a standing record
         test "a revision of the title alone is refused where the record superseded has fallen and the proposal holds no move", %{writer: w} do
           {:ok, %{proposal: ola}} = propose(w, renew_successor())
           %{"?mara" => mara} = standing!(w, renew_successor(%{"handle" => "?mara"}), moves: [return_move(%{"successor" => "?mara"})])

           {answer, refusals} = revise(w, ola, %{"title" => "Renew for a week"})
           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"
           assert [%{rule: "supersedes_standing", rows: [%{"record" => "UC-4", "superseded" => "UC-1", "successors" => [^mara]}]}] = refusals

           {answer, made} = revise(w, ola, %{"records" => [draft("UC", "?lend")], "remove" => ["UC-4"]})
           assert answer == :ok, "a revision that takes the successor out is made, and not #{answer}: #{inspect(made)}"
         end

         # UC-199 §4a: Revise a proposal
         # BR-210: A proposal retires only a standing record
         test "a revision of the title alone is refused where the record retired has fallen and the proposal holds no move", %{writer: w} do
           _ = standing!(w, use_case_leading_to([draft("ADR", "?http")], "?lend") ++ [draft("ADR", "?http")])
           {:ok, %{proposal: ola}} = propose(w, draft("UC", "?fine"), retires: [%{"id" => "ADR-1", "reason" => "Gone."}])
           :ok = retire!(w, "ADR-1", "Mara's reason.")

           {answer, refusals} = revise(w, ola, %{"title" => "Fine a late book"})
           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"

           assert [%{rule: "a_proposal_retires_only_a_standing_record", rows: [%{"proposal" => ^ola, "retired" => "ADR-1", "reason" => "Mara's reason."}]}] =
                    refusals

           {answer, made} = revise(w, ola, %{"remove" => ["ADR-1"]})
           assert answer == :ok, "a revision that takes the retirement out is made, and not #{answer}: #{inspect(made)}"
         end

         # BR-202 §4: A proposal is accepted or abandoned once
         test "a revision of an accepted proposal that holds a move is refused, naming the agreement", %{writer: w} do
           {:ok, %{version: v}} = agree(w, "TRF-2")

           {answer, refusals} = revise(w, "TRF-2", %{"title" => "Renew for a week"})
           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"

           assert [%{rule: "a_proposal_is_accepted_or_abandoned_once", rows: [%{"proposal" => "TRF-2", "status" => "Accepted", "version" => ^v}]}] = refusals
         end

         # BR-264 §4: A record change names only what the records store holds
         test "a revision that supersedes and retires records the store lacks is refused, naming each", %{writer: w} do
           {answer, refusals} =
             revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-98"]})], "retires" => [%{"id" => "UC-99", "reason" => "Gone."}]})

           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"

           assert %{rows: [%{"record" => "?r", "referenced" => "UC-98"}, %{"record" => "TRF-2", "referenced" => "UC-99"}]} =
                    Enum.find(refusals, &(&1.rule == "referenced_record_exists"))
         end
       '''),
       ('''    assert [%{rule: "a_proposal_retires_only_a_standing_record", rows: [%{"proposal" => "TRF-2", "retired" => "ADR-1", "reason" => "Mara's reason."}]}] =
                    refusals
       ''', '''    assert [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "status" => "Superseded"}]},
                   %{rule: "a_proposal_retires_only_a_standing_record", rows: [%{"proposal" => "TRF-2", "retired" => "ADR-1", "reason" => "Mara's reason."}]}] =
                    refusals
       '''),
       ('''  use RecsService.RelateCase, async: false
       ''', '''  use RecsService.RelateCase, async: false

         @rule "a_move_of_an_edge_acts_on_a_standing_record"
       ''')])

       swap('service/test/recs_service/edge_moves_propose_test.exs', [
       ('''  use RecsService.RelateCase, async: false
       ''', '''  use RecsService.RelateCase, async: false

         @rule "a_move_of_an_edge_acts_on_a_standing_record"
       ''')])

       swap('service/test/recs_service/edge_moves_agree_test.exs', [
       ('''  # BR-225 §9: A proposal moves each standing record's edge to what it supersedes
         test''', '''  # BR-225 §9: A proposal moves each standing record's edge to what it supersedes
         # UI-106 §2: The reply that says why a write rule refused a record change
         test'''),
       ('''rows: [%{"record" => "UC-2", "status" => "Superseded", "version" => ^v, "successors" => [_]}]},
       ''', '''rows: [%{"record" => "UC-2", "section" => "2", "rel" => "CITES", "to" => "UC-1", "edge_sections" => ["4"], "successor" => "UC-3",
                                             "sections" => ["5"], "status" => "Superseded", "version" => ^v, "successors" => [_]}]},
       '''),
       ('''do: %{"record" => id}), "version" => stamp(9)})''', '''do: move.(id)), "version" => stamp(9)})'''),
       ('''%{"moves" => [%{"record" => "ADR-9"}], "version" => stamp(9)})''', '''%{"moves" => [move], "version" => stamp(9)})'''),
       ('''    rows = rule_rows(c, @rule, %{"moves" => for(''', '''    move = &%{"record" => &1, "section" => nil, "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-2", "sections" => []}
           rows = rule_rows(c, @rule, %{"moves" => for('''),
       ('''    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

           rows = rule_rows(c, @rule''', '''    seed_successors(c, "ADR-9", ~w(UL-10 BR-12 UL-9 UC-11))

           move = %{"record" => "ADR-9", "section" => nil, "rel" => "CITES", "to" => "UC-1", "edge_sections" => [], "successor" => "UC-2", "sections" => []}
           rows = rule_rows(c, @rule''')])

3. The code, for the records step 2 names: `block 3 >$P/code.py; python3 $P/code.py`. A revision asks the write rules of what it sends and of all the open proposal supersedes, retires and moves; what it sends is kept beside the rest, since a record the store lacks is only there. A proposal already accepted or abandoned is asked of nothing more, so that the refusal names that alone, and the refusal comes before a move that cannot be made. The rule on the record a move acts on is asked when a proposal is made and revised too; its row gives the edge as `DD-58: Edge move` has it: record and section hold it, rel is its name, to and edge_sections what it names, successor and sections where it would move.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/lib/recs_service/proposals/moves.ex', [
       ('''        not standing?(tx, m["record"]) or m["record"] in withdrawn ->
       ''', '''        not in_store?(tx, m["record"]) or m["record"] in withdrawn ->
       '''),
       ('''  defp standing?(tx, id) do
           tx
           |> Relate.query!("MATCH (r:Record {id: $id})\\n#{status("r")}RETURN now", %{id: id})
           |> Enum.any?(&(&1["now"] == "Accepted"))
         end
       ''', '''  defp in_store?(tx, id), do: Relate.query!(tx, "MATCH (r:Record {id: $id}) RETURN r.id AS id", %{id: id}) != []
       '''),
       ('''  def records(tx, id) do
           tx
           |> Relate.query!("MATCH (:Proposal {id: $id})-[:MOVES]->(m:EdgeMove) RETURN DISTINCT m.record AS record", %{id: id})
           |> Enum.map(& &1["record"])
         end

         defp held(tx, id) do
       ''', '''  def held(tx, id) do
       '''),
       ('''m.edge_sections AS sections, m.successor AS successor
       ''', '''m.edge_sections AS edge_sections, m.successor AS successor,
                    m.sections AS sections
       '''),
       ('''"rel" => m["rel"], "sections" => m["sections"], "from" => m["from"]},
               "successor" => m["successor"]
             }
       ''', '''"rel" => m["rel"], "sections" => m["edge_sections"], "from" => m["from"]},
               "successor" => m["successor"],
               "sections" => m["sections"]
             }
       ''')])

       swap('service/lib/recs_service/proposals.ex', [
       ('''      params: params(trf, "propose", records, [], [], c.retires, moves: moves)
       ''', '''      params: params(trf, "propose", records, [], [], c.retires, moves: moves, held: moves)
       '''),
       ('''    {retires, whole} = if malformed == [], do: {c.retires, []}, else: whole(tx, id)
       ''', '''    whole = whole(tx, id)
           sent = Enum.map(c.retires, & &1["id"])
           retires = c.retires ++ Enum.reject(whole.retires, &(&1["id"] in sent))
           supersedes = Enum.uniq(supersedes(added ++ replaced) ++ whole.supersedes)
       '''),
       ('''          [unretired: unretired, moves: moves] ++ whole
       ''', '''          unretired: unretired,
                 moves: moves,
                 supersedes: supersedes,
                 held: whole.held
       '''),
       ('''    held = Moves.records(tx, id)
       ''', '''    held = Moves.held(tx, id)
       '''),
       ('''  defp whole(tx, id) do
           retires =
             Relate.query!(
               tx,
               """
               MATCH (p:Proposal {id: $id})-[e:RETIRES]->(r:Record)
               WHERE NOT EXISTS { MATCH (p)-[:STATUS_CHANGE]->(:StatusChange) }
               RETURN''', '''  defp whole(tx, id) do
           case Relate.query!(tx, "MATCH (:Proposal {id: $id})-[:STATUS_CHANGE]->(x:StatusChange) RETURN x.status AS status", %{id: id}) do
             [] -> open(tx, id)
             _ -> %{retires: [], supersedes: [], held: []}
           end
         end

         defp open(tx, id) do
           retires =
             Relate.query!(
               tx,
               """
               MATCH (:Proposal {id: $id})-[e:RETIRES]->(r:Record)
               RETURN'''),
       ('''    {retires, [supersedes: supersedes]}
         end
       ''', '''    %{retires: retires, supersedes: supersedes, held: Moves.held(tx, id)}
         end

         defp supersedes(written), do: for(r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old})
       '''),
       ('''    supersedes = supersedes || for r <- written, old <- r["supersedes"], do: %{"new" => r["id"], "old" => old}
       ''', '''    supersedes = supersedes || supersedes(written)
       '''),
       ('''      "moves" => Enum.map(held, &%{"record" => &1}),
       ''', '''      "moves" =>
               for(%{"edge" => edge} = m <- held,
                   do: %{"record" => m["record"], "section" => edge["from"], "rel" => edge["rel"], "to" => edge["to"],
                         "edge_sections" => edge["sections"], "successor" => m["successor"], "sections" => m["sections"]}),
       ''')])

       swap('service/lib/recs_service/writer.ex', [
       ('''  # BR-209 §2, §3: A successor replaces only a standing record
         # BR-210 §2, §3: A proposal retires only a standing record
         @no_longer_stands ["supersedes_standing", "a_proposal_retires_only_a_standing_record"]
       ''', '''  # BR-202 §4: A proposal is accepted or abandoned once
         # BR-209 §2, §3: A successor replaces only a standing record
         # BR-210 §2, §3: A proposal retires only a standing record
         @before_a_move ["a_proposal_is_accepted_or_abandoned_once", "supersedes_standing", "a_proposal_retires_only_a_standing_record"]
       '''),
       ('''&(&1.rule in @no_longer_stands)''', '''&(&1.rule in @before_a_move)''')])

       swap('service/priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher', [
       ('''// BR-225 §9: A proposal moves each standing record's edge to what it supersedes
       ''', '''// BR-225 §9, §10: A proposal moves each standing record's edge to what it supersedes
       // UI-106 §2: The reply that says why a write rule refused a record change
       '''),
       ('''WITH r, status, at, reason WHERE status IS NULL''', '''WITH m, r, status, at, reason WHERE status IS NULL'''),
       ('''WITH r, status, at, reason, n.id AS successor ORDER BY Ordering.cypher(successor)
       RETURN r.id AS record, status,''', '''WITH m, r, status, at, reason, n.id AS successor ORDER BY Ordering.cypher(successor)
       RETURN r.id AS record, m.section AS section, m.rel AS rel, m.to AS to, m.edge_sections AS edge_sections,
              m.successor AS successor, m.sections AS sections, status,'''),
       ('''ORDER BY Ordering.cypher(record)''', '''ORDER BY Ordering.cypher(record), section, Ordering.cypher(to)''')])

4. See the command of step 2 give 51 tests, 0 failures, and the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing.

       814bf46d1ab425bf8a65385938a7cfa1ee5f497faec6f4dd38be306d52d41f82  service/lib/recs_service/proposals.ex
       934d628a3f00e4e3e4a2e23d9cff959805ea7ce0fbb0b47062272e62ca1e1da8  service/lib/recs_service/proposals/moves.ex
       d5ab82dced50e51a7d31ac59a1f8f0bdbf279bf4bb8746b9bea76e41759a8e3a  service/lib/recs_service/writer.ex
       7ad51feb2545da362189c3eb0ae148c421d639eff7f38f45c79bc629f713d790  service/priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher
       134093bc5b96964e4f73866ffcda76feb9a93e1a0b2c5469596e88ed97da69d9  service/test/recs_service/edge_moves_propose_test.exs
       b8dc94cb75f14b8c369fbd961c2ad1fa4845f7e4a6ecf3143f09f05e58cfadb7  service/test/recs_service/edge_moves_revise_test.exs
       9aa393ff395b9d59346c430359953cf96d9cdcafbbb3d1940f17ab0c546ff5a8  service/test/recs_service/edge_moves_agree_test.exs

5. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "769 tests, 0 failures (6 excluded)" and twice "36 tests, 0 failures (36 excluded)", in some minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^  [0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "service: a proposal whose record has fallen, that is accepted, or that moves the edge of a withdrawn record is refused, and not malformed (UC-199, BR-202, BR-209, BR-210, BR-225, UI-106)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- service/lib/recs_service/proposals.ex service/lib/recs_service/proposals/moves.ex service/lib/recs_service/writer.ex service/priv/rules/a_move_of_an_edge_acts_on_a_standing_record.cypher service/test/recs_service/edge_moves_propose_test.exs service/test/recs_service/edge_moves_revise_test.exs service/test/recs_service/edge_moves_agree_test.exs
