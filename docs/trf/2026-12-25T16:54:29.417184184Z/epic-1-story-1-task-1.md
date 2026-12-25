---
carried-out: bcbbb6c4cdcef9d209dec4a36859ae7972d943b1
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-edge-sections-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-25T16:54:29.417184184Z/epic-1-story-1-task-1.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-comments-epic-2/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }
       moves_tests() { (cd ${1:-.}/service && own_network mix test test/recs_service/edge_moves_propose_test.exs test/recs_service/edge_moves_test.exs); }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The tests, for `BR-262 §6, §8, §9: A file or object is read in any case or order only where this rule says`, `DD-62 §v7: Proposal`, `IO-159: The service's answer to a proposal` and `BR-239 §1, §2: A test uses the tests' own fixtures and setup before adding its own`; from inferences 219 and 225. `difference 1 | git apply` changes three files:
   - service/test/recs_service/edge_moves_propose_test.exs: a new test, of two moves of one edge that name its sections in two orders, which the service refuses, writing neither the proposal nor its record. The records the test above it makes, and its move, are held once for both; that test asserts what it did.
   - service/test/recs_service/edge_moves_test.exs and recs_db/test/recs_db/record_text_test.exs: citations alone.

       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index 57649c6..0caf6a4 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -114,7 +114,7 @@ defmodule RecsDb.RecordTextTest do
                     )
          end
        
       -  # BR-212 §6: A file or object is read in any case or order only where this rule says
       +  # BR-262 §6: A file or object is read in any case or order only where this rule says
          test "a section written twice is refused at the second" do
            assert {:error, 4, "Scope is written twice"} =
                     form(
       diff --git a/service/test/recs_service/edge_moves_propose_test.exs b/service/test/recs_service/edge_moves_propose_test.exs
       index 7fe809c..d15c0c7 100644
       --- a/service/test/recs_service/edge_moves_propose_test.exs
       +++ b/service/test/recs_service/edge_moves_propose_test.exs
       @@ -85,20 +85,38 @@ defmodule RecsService.EdgeMovesProposeTest do
            assert [%{"record" => "UC-2", "from" => nil, "to" => "UC-1"}] = held(c, "TRF-2")
          end
        
       -  # IO-167: A proposal as sent to the service
       -  test "a move names the held edge's sections in any order", %{writer: w, conn: c} do
       -    _ = standing!(w, [
       +  defp return_citing_two_steps!(w) do
       +    standing!(w, [
              draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "3. x\n4. y\n",
                                      "sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}, %{"kind" => "Step", "key" => "4", "text" => "y"}]}),
              draft("UC", "?return", %{"title" => "Return a book", "text" => "2. z\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => "z"}],
                                       "cites" => [%{"to" => "?renew", "sections" => ["3", "4"], "from" => "2"}]})
            ])
       +  end
        
       -    move = return_move(%{"edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4", "3"], "from" => "2"}, "sections" => ["5"]})
       -    assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [move])
       +  defp move_of_steps(sections),
       +    do: return_move(%{"edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => sections, "from" => "2"}})
       +
       +  # BR-262 §8: A file or object is read in any case or order only where this rule says
       +  test "a move names the held edge's sections in any order", %{writer: w, conn: c} do
       +    _ = return_citing_two_steps!(w)
       +    assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [move_of_steps(["4", "3"])])
            assert [%{"edge_sections" => ["4", "3"]}] = held(c, "TRF-2")
          end
        
       +  # BR-262 §9: A file or object is read in any case or order only where this rule says
       +  # DD-62 §v7: Proposal
       +  # IO-159: The service's answer to a proposal
       +  test "two moves of one edge that name its sections in two orders are malformed, and nothing is written", %{writer: w, conn: c} do
       +    _ = return_citing_two_steps!(w)
       +
       +    assert propose(w, renew_successor(), moves: [move_of_steps(["3", "4"]), move_of_steps(["4", "3"])]) ==
       +             {:malformed, [%{at: "change.moves[1]", problem: "no edge is moved twice"}]}
       +
       +    assert rows!(c, "MATCH (p:Proposal {id: 'TRF-2'}) RETURN p.id AS id", %{}) == []
       +    assert Reads.show(c, "UC-3") == :not_found
       +  end
       +
          # DD-62: Proposal
          test "two moves in one proposal are held in order", %{writer: w, conn: c} do
            _ = standing!(w, [
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index c846223..3971cb9 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -46,6 +46,7 @@ defmodule RecsService.EdgeMovesTest do
            assert r.text == text
          end
        
       +  # BR-262: A file or object is read in any case or order only where this rule says
          # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
          # IO-164: An edge in a record's text
          test "the edge is matched by its sections, in any order, and only by them" do
       @@ -378,7 +379,7 @@ defmodule RecsService.EdgeMovesTest do
            assert ["UL-36", "UC-84"] == record |> EdgeMoves.brackets() |> Enum.map(& &1["cited"]) |> Enum.uniq()
          end
        
       -  # BR-212: A file or object is read in any case or order only where this rule says
       +  # BR-262: A file or object is read in any case or order only where this rule says
          # IO-157: A handle or an identifier in a file
          test "brackets gives the record a bracket names by a handle in the form a file gives it or by either form of identifier, and no other" do
            text = "[[?expiry]] [[EX-20261203-tjhx]] [[ex-5]] [[?Expiry]] [[EXAMPL-5]] [[EX-20261203-TJHX]] [[EX-12]]\n"

2. See the new test fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `moves_tests` gives 55 tests, 1 failure: "two moves of one edge that name its sections in two orders are malformed, and nothing is written", whose left is {:ok, …} with proposal: "TRF-2", and right {:malformed, [%{at: "change.moves[1]", problem: "no edge is moved twice"}]}.
3. The code, in service/lib/recs_service/change.ex: two moves are of one edge where their edges name the same sections, whatever the order, for `BR-262 §9: A file or object is read in any case or order only where this rule says` and `DD-62 §v7: Proposal`; from inferences 220 and 221. The move is held with its sections as they were sent. `difference 3 | git apply`:

       diff --git a/service/lib/recs_service/change.ex b/service/lib/recs_service/change.ex
       index 043c5f9..0d6fce7 100644
       --- a/service/lib/recs_service/change.ex
       +++ b/service/lib/recs_service/change.ex
       @@ -288,6 +288,7 @@ defmodule RecsService.Change do
        
          defp check_move_edge(errors, _, at), do: [%{at: "#{at}.edge", problem: "an edge is an object"} | errors]
        
       +  # BR-262 §9: A file or object is read in any case or order only where this rule says
          # BR-229 §8: A file or object not wholly in its form is refused whole
          # DD-62 §v6, §v7: Proposal
          defp move_pairing_errors(moves, records, raw_records, tag) do
       @@ -296,7 +297,7 @@ defmodule RecsService.Change do
            moves
            |> Enum.reduce({[], MapSet.new()}, fn {i, m}, {errors, seen} ->
              at = "change.moves[#{i}]"
       -      key = {m["record"], m["edge"]}
       +      key = {m["record"], Map.update!(m["edge"], "sections", &Enum.sort/1)}
        
              cond do
                MapSet.member?(seen, key) ->

   `moves_tests` gives 55 tests, 0 failures, with no warning. `(cd service && own_network mix test test/recs_service/change_test.exs)` gives 38 tests, 0 failures, and `(cd recs_db && own_network mix test test/recs_db/record_text_test.exs)` 88 tests, 0 failures. `git grep -n 'BR-212' -- service recs_db` gives nothing.
4. See the two tests that passed at once, now citing BR-262, fail where the code reads the sections in one order alone, for `BR-242 §3: Code is written only after a failing test of it`. The code is changed in a clone, never here:

       git clone -q --no-hardlinks . $P/clone && cp -r service/deps $P/clone/service/
       git diff | git -C $P/clone apply
       on() { file=$P/clone/service/lib/recs_service/$1; cp $file $P/kept; sed -i "$2" $file; cmp -s $file $P/kept && echo unchanged; moves_tests $P/clone 2>&1 | grep -E '^ +[0-9]+\) |^[0-9]+ tests'; cp $P/kept $file; }
       on proposals/moves.ex '62s/.*/        AND coalesce(e.sections, []) = $sections/;63d'
       on edge_moves.ex 's/== wanted,/== wanted and sections(binary_part(s, sa, sl)) == move["edge_sections"],/'

   Each gives 55 tests, 1 failure, and neither says "unchanged": the first "a move names the held edge's sections in any order", the second "the edge is matched by its sections, in any order, and only by them".
5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `own_network mix test` from recs_db/, 416 tests, 0 failures, and from service/, about 10 minutes, 840 tests, 0 failures, one more than before. Then delete P, by its name, in a command of its own.
6. `git status --short` names four files alone, change.ex and the three of step 1. Commit them from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service, recs_db/test: an edge is the same edge whatever the order its sections are named in (BR-262), and one moved twice in two orders is refused when the proposal is made
