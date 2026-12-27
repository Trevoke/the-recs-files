---
carried-out: 2288d3c369fcdb1bb7e631a7885a0be730843b24
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-two-faults in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, or copied to .claude/skills/. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`, so that none reaches port 4790 of the machine or the record keeper's folders. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-4-story-1-task-1.md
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

2. The tests, for `BR-209 §2: A successor replaces only a standing record`, `UC-243 §2a, §2a1: Send a proposal`, `UC-199 §4a: Revise a proposal`, `ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence` and `IO-190 §proposal, §refused: The service's answer to a record change`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see the six new ones and one changed one fail, each for the reason it is there, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/edge_moves_propose_test.exs test/recs_service/edge_moves_revise_test.exs test/rules/a_proposal_retires_only_a_standing_record_test.exs test/rules/referenced_record_exists_test.exs)` gives 40 tests, 7 failures. Five say "is refused, and not malformed", with "the record does not hold the edge" or "a move of an edge is an edge of a standing record the proposal does not withdraw"; one says "gives no proposal, and not "TRF-4""; and the changed one, which had the row of a proposal that was not made hold TRF-1, a number never drawn by `ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence`, says "no number of its own".

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/test/recs_service/edge_moves_propose_test.exs', [('''  # BR-223: No citation joins a missing record or section
         # IO-190: The service's answer to a record change
         test "a move to a section its successor lacks is refused"''', '''  # BR-209 §2: A successor replaces only a standing record
         # UC-243 §2a, §2a1: Send a proposal
         # IO-190 §refused: The service's answer to a record change
         test "a proposal is refused where another superseded its record and moved the edge it moves, naming that successor", %{writer: w} do
           _ = library!(w)
           %{"?renew2" => mara} = standing!(w, renew_successor(), moves: [return_move()])

           {answer, refusals} = propose(w, renew_successor(), moves: [return_move()])
           assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"

           assert %{rows: [%{"record" => "?renew2", "superseded" => "UC-1", "status" => "Superseded", "successors" => [^mara]}]} =
                    Enum.find(refusals, &(&1.rule == "supersedes_standing"))
         end

         # BR-209 §2: A successor replaces only a standing record
         # UC-243 §2a, §2a1: Send a proposal
         test "a proposal is refused where another superseded its record and the one whose edge it moves", %{writer: w} do
           _ = library!(w)
           return = draft("UC", "?return2", %{"supersedes" => ["UC-2"]})
           _ = standing!(w, [renew_successor(), return])

           {answer, refusals} = propose(w, renew_successor(), moves: [return_move()])
           assert answer == :refused, "the proposal is refused, and not #{answer}: #{inspect(refusals)}"
           assert Enum.any?(refusals, &(&1.rule == "supersedes_standing")), "the refusal names the rule on a record that no longer stands"
         end

         # BR-223: No citation joins a missing record or section
         # IO-190: The service's answer to a record change
         test "a move to a section its successor lacks is refused"''')])

       swap('service/test/recs_service/edge_moves_revise_test.exs', [('''  # IO-160: A revision file
         test "a revision of the title alone keeps the moves"''', '''  # UC-199 §4a: Revise a proposal
         # BR-209: A successor replaces only a standing record
         # IO-190 §refused: The service's answer to a record change
         test "a revision is refused where another superseded the record and moved the edge the proposal moves", %{writer: w} do
           %{"?renew2" => mara} = standing!(w, renew_successor(), moves: [return_move()])
           revised = renew_successor(%{"id" => "UC-3"}) |> Map.delete("handle")

           {answer, refusals} = revise(w, "TRF-2", %{"records" => [revised]})
           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"

           assert %{rows: [%{"record" => "UC-3", "superseded" => "UC-1", "status" => "Superseded", "successors" => [^mara]}]} =
                    Enum.find(refusals, &(&1.rule == "supersedes_standing"))
         end

         # UC-199 §4a: Revise a proposal
         # BR-209: A successor replaces only a standing record
         test "a revision of the title alone is refused so too, and one that takes the successor out is not", %{writer: w} do
           %{"?renew2" => mara} = standing!(w, renew_successor(), moves: [return_move()])

           {answer, refusals} = revise(w, "TRF-2", %{"title" => "Renew for a week"})
           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"

           assert [%{rule: "supersedes_standing", rows: [%{"record" => "UC-3", "superseded" => "UC-1", "successors" => [^mara]}]}] = refusals

           {answer, errors} = revise(w, "TRF-2", %{"remove" => ["UC-3"]})
           assert answer == :malformed, "the move of the record taken out is told, and not #{answer}: #{inspect(errors)}"
         end

         # UC-199 §4a: Revise a proposal
         # BR-210: A proposal retires only a standing record
         test "a revision of the title alone is refused where a record the proposal retires no longer stands", %{writer: w} do
           _ = standing!(w, use_case_leading_to([draft("ADR", "?http")], "?lend") ++ [draft("ADR", "?http")])
           {:ok, _} = revise(w, "TRF-2", %{"retires" => [%{"id" => "ADR-1", "reason" => "Gone."}]})
           :ok = retire!(w, "ADR-1", "Mara's reason.")
           _ = standing!(w, draft("UC", "?return2", %{"supersedes" => ["UC-2"]}))

           {answer, refusals} = revise(w, "TRF-2", %{"title" => "Renew for a week"})
           assert answer == :refused, "the revision is refused, and not #{answer}: #{inspect(refusals)}"

           assert [%{rule: "a_proposal_retires_only_a_standing_record", rows: [%{"proposal" => "TRF-2", "retired" => "ADR-1", "reason" => "Mara's reason."}]}] =
                    refusals
         end

         # IO-160: A revision file
         test "a revision of the title alone keeps the moves"''')])

       swap('service/test/rules/a_proposal_retires_only_a_standing_record_test.exs', [('''  # BR-210: A proposal retires only a standing record
         test "a successor itself superseded since still counts as the successor"''', '''  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
         # IO-190 §proposal, §refused: The service's answer to a record change
         # BR-210: A proposal retires only a standing record
         test "a refused proposal gives no number of its own, and a refused agreement gives the proposal's", %{writer: w} do
           _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
           {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
           :ok = retire!(w, "ADR-1", "Mara's reason.")

           assert {:refused, [%{rule: @rule, rows: [%{"proposal" => made}]}]} = propose(w, [], retiring("ADR-1"))
           assert made == nil, "the answer to a proposal that was not made gives no proposal, and not #{inspect(made)}"
           assert {:refused, [%{rule: @rule, rows: [%{"proposal" => ^ola}]}]} = agree(w, ola)
         end

         # BR-210: A proposal retires only a standing record
         test "a successor itself superseded since still counts as the successor"''')])

       swap('service/test/rules/referenced_record_exists_test.exs', [('''    # IO-190: The service's answer to a record change
           assert propose(w, [], retires: [%{"id" => "UL-9223372036854775808", "reason" => "Gone."}]) ==
                    {:refused, [%{rule: "referenced_record_exists", rows: [%{"record" => "TRF-1", "referenced" => "UL-9223372036854775808"}]}]},
                  "the proposal is refused, naming TRF-1 and UL-9223372036854775808"
       ''', '''    # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
           # IO-190: The service's answer to a record change
           assert propose(w, [], retires: [%{"id" => "UL-9223372036854775808", "reason" => "Gone."}]) ==
                    {:refused, [%{rule: "referenced_record_exists", rows: [%{"record" => nil, "referenced" => "UL-9223372036854775808"}]}]},
                  "the proposal is refused, naming UL-9223372036854775808 and no number of its own"
       ''')])

3. The code, for the records step 2 names and `BR-210 §2, §3: A proposal retires only a standing record`: `block 3 >$P/code.py; python3 $P/code.py`. A move that cannot be made no longer ends the record change before the write rules are asked: its fault is held, and the answer gives it unless a rule finds that a record superseded or retired no longer stands. A revision with such a move asks the rules of all the open proposal supersedes and retires, and not only of what was sent. Any other refusal beside such a move is still answered as malformed, as today. A row of a refused proposal holds null where it held the number drawn for it; one of a revision or an agreement keeps the proposal's identifier.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/lib/recs_service/proposals/moves.ex', [
       ('''    hold(tx, id, moves, next_order(tx, id))
           check_held(tx, id, length(moves))
           unmoved
         end''', '''    hold(tx, id, moves, next_order(tx, id))
           {unmoved, check_held(tx, id, length(moves))}
         end'''),
       ('def check(_tx, [], _withdrawn, _place), do: :ok\n\n', ''),
       ('''    errors =
             moves
             |> Enum.with_index(offset)
             |> Enum.flat_map(fn {m, i} ->
               cond do
                 not standing?(tx, m["record"]) or m["record"] in withdrawn ->
                   [%{at: "#{label}[#{i}].record", problem: "a move of an edge is an edge of a standing record the proposal does not withdraw"}]

                 not holds_edge?(tx, m) ->
                   [%{at: "#{label}[#{i}].edge", problem: "the record does not hold the edge"}]

                 true ->
                   []
               end
             end)

           if errors != [], do: Relate.rollback(tx, {:malformed, errors}), else: :ok
         end
       ''', '''    moves
           |> Enum.with_index(offset)
           |> Enum.flat_map(fn {m, i} ->
             cond do
               not standing?(tx, m["record"]) or m["record"] in withdrawn ->
                 [%{at: "#{label}[#{i}].record", problem: "a move of an edge is an edge of a standing record the proposal does not withdraw"}]

               not holds_edge?(tx, m) ->
                 [%{at: "#{label}[#{i}].edge", problem: "the record does not hold the edge"}]

               true ->
                 []
             end
           end)
         end
       '''),
       ('''    case held(tx, id) do
             [] ->
               :ok

             held ->
               withdrawn = withdrawn(tx, id)
               {unsent, sent} = Enum.split(held, length(held) - sent)

               check(tx, unsent, withdrawn, {"proposal.moves", 0})
               check(tx, sent, withdrawn, {"change.moves", 0})

               errors =
                 successor_errors(tx, id, unsent, {"proposal.moves", 0}) ++ successor_errors(tx, id, sent, {"change.moves", 0})

               if errors != [], do: Relate.rollback(tx, {:malformed, errors}), else: :ok
           end
       ''', '''    held = held(tx, id)
           withdrawn = withdrawn(tx, id)
           {unsent, sent} = Enum.split(held, length(held) - sent)

           with [] <- check(tx, unsent, withdrawn, {"proposal.moves", 0}),
                [] <- check(tx, sent, withdrawn, {"change.moves", 0}),
                do: successor_errors(tx, id, unsent, {"proposal.moves", 0}) ++ successor_errors(tx, id, sent, {"change.moves", 0})
       ''')])

       swap('service/lib/recs_service/proposals.ex', [
       ('    Moves.check(tx, moves,', '    malformed = Moves.check(tx, moves,'),
       ('''      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
       ''', '''      answer: %{proposal: trf, title: c.title, ids: ids, abandoned: []},
             malformed: malformed,
       '''),
       ('    unmoved = Moves.revise(', '    {unmoved, malformed} = Moves.revise('),
       ('''    title =
             case Relate.query!(tx, "MATCH (p:Proposal {id: $id}) RETURN p.title AS title", %{id: id}) do
       ''', '''    # UC-199 §4a: Revise a proposal
           {retires, whole} = if malformed == [], do: {c.retires, []}, else: whole(tx, id)

           title =
             case Relate.query!(tx, "MATCH (p:Proposal {id: $id}) RETURN p.title AS title", %{id: id}) do
       '''),
       ('''      answer: %{proposal: id, title: title, ids: ids, abandoned: abandoned},
       ''', '''      answer: %{proposal: id, title: title, ids: ids, abandoned: abandoned},
             malformed: malformed,
       '''),
       ('''c.remove -- (unretired ++ unmoved), c.retires,
                 unretired: unretired,
                 moves: moves
               )
           }
         end
       ''', '''c.remove -- (unretired ++ unmoved), retires,
                 [unretired: unretired, moves: moves] ++ whole
               )
           }
         end
       '''),
       ('  defp abandon_records(', '''  # UC-199 §4a: Revise a proposal
         # BR-202 §4: A proposal is accepted or abandoned once
         defp whole(tx, id) do
           retires =
             Relate.query!(
               tx,
               """
               MATCH (p:Proposal {id: $id})-[e:RETIRES]->(r:Record)
               WHERE NOT EXISTS { MATCH (p)-[:STATUS_CHANGE]->(:StatusChange) }
               RETURN r.id AS id, e.reason AS reason ORDER BY #{RecsService.Ordering.cypher("r.id")}
               """,
               %{id: id}
             )

           supersedes =
             Relate.query!(
               tx,
               """
               MATCH (:Proposal {id: $id})-[:PROPOSES]->(n:Record)-[:SUPERSEDES]->(o:Record)
               WHERE NOT EXISTS { MATCH (n)-[:STATUS_CHANGE]->(x:StatusChange) WHERE x.status <> 'Proposed' }
               RETURN n.id AS new, o.id AS old
               """,
               %{id: id}
             )

           {retires, [supersedes: supersedes]}
         end

         defp abandon_records(''')])

       swap('service/lib/recs_service/writer.ex', [
       ('''  def start_link(opts) do''', '''  # BR-209 §2, §3: A successor replaces only a standing record
         # BR-210 §2, §3: A proposal retires only a standing record
         @no_longer_stands ["supersedes_standing", "a_proposal_retires_only_a_standing_record"]

         def start_link(opts) do'''),
       ('''        unmatched = Map.get(done, :unmatched, [])
       ''', '''        malformed = Map.get(done, :malformed, [])
               unmatched = Map.get(done, :unmatched, [])
       '''),
       ('''        case Rules.check(tx, state.rules, params, handles) do
                 [] when unmatched != [] -> Relate.rollback(tx, {:malformed, RecsService.Proposals.Moves.unmatched(unmatched)})
                 [] when dry_run -> Relate.rollback(tx, {:dry_run, version})
                 [] -> Map.put(done.answer, :version, version)
                 refusals -> Relate.rollback(tx, {:refused, refusals})
               end
       ''', '''        # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
               # IO-190 §proposal, §refused: The service's answer to a record change
               handles = if change.op == :propose, do: Map.put(handles, done.answer.proposal, nil), else: handles

               refusals = Rules.check(tx, state.rules, params, handles)

               cond do
                 # UC-243 §2a, §2a1: Send a proposal
                 # UC-199 §4a: Revise a proposal
                 malformed != [] and not Enum.any?(refusals, &(&1.rule in @no_longer_stands)) -> Relate.rollback(tx, {:malformed, malformed})
                 refusals != [] -> Relate.rollback(tx, {:refused, refusals})
                 unmatched != [] -> Relate.rollback(tx, {:malformed, RecsService.Proposals.Moves.unmatched(unmatched)})
                 dry_run -> Relate.rollback(tx, {:dry_run, version})
                 true -> Map.put(done.answer, :version, version)
               end
       '''),
       ])

4. See the same command as in step 2 give 40 tests, 0 failures, and the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing.

       052d4a01a8ee384bb4fbe6445c3c16b90888361e45653773a51b6611a53f2c55  service/lib/recs_service/proposals.ex
       27e8bea42f404ae12db0a9e3c5aca6d8d204127080b3330017ecb8ce3f37c6e5  service/lib/recs_service/proposals/moves.ex
       714a93df0a760465ecc42eab4d90431be546fa16acac92b5b125084302b7c4ca  service/lib/recs_service/writer.ex
       fbee8b2eb931c80e2f84e6b59baff628bfd4e807d03c6799e7396a0907dcec34  service/test/recs_service/edge_moves_propose_test.exs
       efb4235fc8532b03cb9019d7284ce4b736d370d061229a87b0a1a674402447a0  service/test/recs_service/edge_moves_revise_test.exs
       09c1a88ccdbd8f0f4da6839329692d481dd7f695300e039b5bd8388ad5857c16  service/test/rules/a_proposal_retires_only_a_standing_record_test.exs
       075b2cd9c2a00447fc8728f15a0e5f567095980a89cbf77030cd14471d889aa3  service/test/rules/referenced_record_exists_test.exs

5. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "763 tests, 0 failures (6 excluded)" and twice "36 tests, 0 failures (36 excluded)", in some minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure. recs-db changes in nothing: it prints "proposal: none" where the service gives no proposal.

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^  [0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "service: a proposal is refused for a record that no longer stands before a move that cannot be made, and one not made gives no number (BR-209, BR-210, UC-243, UC-199, ADR-186, IO-190)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- service/lib/recs_service/proposals.ex service/lib/recs_service/proposals/moves.ex service/lib/recs_service/writer.ex service/test/recs_service/edge_moves_propose_test.exs service/test/recs_service/edge_moves_revise_test.exs service/test/rules/a_proposal_retires_only_a_standing_record_test.exs service/test/rules/referenced_record_exists_test.exs
