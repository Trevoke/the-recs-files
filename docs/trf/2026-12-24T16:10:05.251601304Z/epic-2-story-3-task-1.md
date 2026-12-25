---
carried-out: e178644652d0984fe04ddc7bbd439fc36e3e858b
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-3-task-1.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       test_at() { echo test/recs_service/$1:$(grep -n "test \"$2" test/recs_service/$1 | cut -d: -f1); }
       cited_by() { test_at edge_moves_reads_test.exs "cited-by and uses of all"; }
       relative() { test_at start_test.exs "a records store that is a relative path"; }
       in_order() { test_at change_test.exs "a proposal's moves are parsed in order"; }
       by_handle() { test_at change_test.exs "a revision's moves name their successor"; }
       replaces() { test_at edge_moves_revise_test.exs "a move replaces every move"; }
       kept() { test_at edge_moves_test.exs "a move at or before the version read"; }
       undone() { test_at edge_moves_test.exs "two moves at one version"; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. Make two scratch clones, before, whose tests stay as they are at HEAD, and after, whose tests step 2 changes. No code of service/lib/ is changed anywhere but in these two:

       for at in before after; do git clone -q --no-hardlinks . $P/$at && cp -r service/deps $P/$at/service/; done

2. Have 7 tests, in 5 files of service/test/recs_service/, try what their name and the record they cite say, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`, each asserting all it did and more, and `BR-239 §1, §2: A test uses the tests' own fixtures and setup before adding its own`; from inferences 161, 163, 167, 194, 195, 198 and 200 to 203. None is added, removed or renamed. By file, with what each gains:
   - edge_moves_reads_test.exs, "cited-by and uses of all give each record with an edge with its own status…", for `UI-132: The reply that lists the records with an edge to a record`, `ADR-191 §Consequences: Keep a node for each move of an edge` and `ADR-196 §Consequences: Keep the history of the records as times and status-change nodes`: before cited-by of all is read as of the version before the move, UC-2, whose edge moved, and BR-13, whose edge no move touched, are retired, and that read still gives both as Accepted. The retirement of UC-2 moves up, and is not made twice.
   - start_test.exs, "a records store that is a relative path is refused…", for `BR-254 §5: RECS_STORE names another folder for the records store`: the start is made in the service/ of a worktree whose docs/records-store.name names a folder, by checkout! of the same file, with a HOME of its own. The words are the same and the folder it was started in is still empty; the worktree holds the files and folders it held, and HOME holds nothing.
   - change_test.exs, "a proposal's moves are parsed in order…", for `DD-62: Proposal`: a move of an edge of UC-5 and then one of UC-2 come in that order, which is not that of their identifiers.
   - change_test.exs, "a revision's moves name their successor by identifier or by a handle it adds", for `IO-160: A revision file`: a move whose successor is ?n, a record the revision adds, is parsed.
   - edge_moves_revise_test.exs, "a move replaces every move the proposal holds of that record's edges", for `IO-160: A revision file`: the proposal comes to hold a move of each of the two edges of UC-4, beside that of UC-2; a revision with one move of UC-4 leaves that one alone, and the move of UC-2 as it was.
   - edge_moves_test.exs, "a move at or before the version read is kept", for `ADR-191 §Consequences: Keep a node for each move of an edge`: a read as of a version a day after the move keeps it too.
   - edge_moves_test.exs, "two moves at one version are undone in reverse order", for the same section: beside the case there is, a second whose first move is made in 3 places and shortens each by 3 characters, and whose text cites [[UC-4]], as the second move writes it, 9 characters before the place of the second move. Undone in the order they were made, the first move shifts the text by those 9, and the second puts its citation back at the wrong [[UC-4]].

   `git apply` takes the difference once the 7 spaces before each line are gone. Apply it here and in after:

       difference() { sed -n '/^       diff --git/,/^3\. /p' $plan | sed -n 's/^       //p'; }
       difference | git apply && difference | git -C $P/after apply

   The difference:

       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index f66afa4..36fac90 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -134,6 +134,12 @@ defmodule RecsService.ChangeTest do
          test "a proposal's moves are parsed in order, the edge's kind CITES where absent" do
            assert {:ok, %{moves: [%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
                                     "successor" => "?n", "sections" => ["5"]}]}} = moving([mv()])
       +
       +    {:ok, %{moves: moves}} = moving([mv(%{"record" => "UC-5"}), mv()])
       +    records = Enum.map(moves, & &1["record"])
       +
       +    # DD-62: Proposal
       +    assert records == ["UC-5", "UC-2"], "the moves come in the order they were sent, of UC-5 and then of UC-2, and not of #{inspect(records)}"
          end
        
          # IO-167: A proposal as sent to the service
       @@ -190,6 +196,11 @@ defmodule RecsService.ChangeTest do
          test "a revision's moves name their successor by identifier or by a handle it adds" do
            assert {:ok, %{op: :revise, moves: [%{"successor" => "UC-3"}]}} =
                     Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => "UC-3"})]})
       +
       +    revised = Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "records" => [succ("?n", ["UC-1"])], "moves" => [mv()]})
       +
       +    assert match?({:ok, %{op: :revise, moves: [%{"successor" => "?n"}]}}, revised),
       +           "the revision is parsed with its move to ?n, the handle of the record it adds, and not as #{inspect(revised)}"
          end
        
          # BR-229: A file or object not wholly in its form is refused whole
       diff --git a/service/test/recs_service/edge_moves_reads_test.exs b/service/test/recs_service/edge_moves_reads_test.exs
       index 9bae105..8076d29 100644
       --- a/service/test/recs_service/edge_moves_reads_test.exs
       +++ b/service/test/recs_service/edge_moves_reads_test.exs
       @@ -353,12 +353,15 @@ defmodule RecsService.EdgeOrderReadsTest do
              assert given.(c, "UC-1", []) == [citing("BR-13", nil, "USES")], "#{read} gives the standing record alone"
            end
        
       +    :ok = retire!(w, "UC-2", "Books are no longer returned.")
       +    :ok = retire!(w, "BR-13", "The rule is no longer followed.")
       +
            # UI-132: The reply that lists the records with an edge to a record
       +    # ADR-191 §Consequences: Keep a node for each move of an edge
       +    # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
            assert Reads.cited_by(c, "UC-1", all: true, as_of: made) == [citing("UC-2", "2", "CITES", "Return a book", ["4"]) | having],
                   "cited-by of all as of a version before a move gives each record with an edge with the status it had then"
        
       -    :ok = retire!(w, "UC-2", "Books are no longer returned.")
       -
            # UI-132 §2: The reply that lists the records with an edge to a record
            assert Reads.cited_by(c, "UC-4", all: true) == [citing("UC-2", "2", "CITES", "Return a book", ["5"], "Retired")],
                   "cited-by of all gives the record with the moved edge as Retired, once it is retired"
       diff --git a/service/test/recs_service/edge_moves_revise_test.exs b/service/test/recs_service/edge_moves_revise_test.exs
       index 9ddec30..a3421f1 100644
       --- a/service/test/recs_service/edge_moves_revise_test.exs
       +++ b/service/test/recs_service/edge_moves_revise_test.exs
       @@ -20,6 +20,21 @@ defmodule RecsService.EdgeMovesReviseTest do
                         %{"kind" => "Step", "key" => "5", "text" => "a"}, %{"kind" => "Step", "key" => "6", "text" => "b"}]}) |> Map.delete("handle")],
                       "moves" => [return_move(%{"successor" => "UC-3", "sections" => ["6"]})]})
            assert [%{"record" => "UC-2", "successor" => "UC-3", "sections" => ["6"]}] = held(c, "TRF-2")
       +
       +    _ = standing!(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}, %{"kind" => "Step", "key" => "2", "text" => "y"}],
       +                                            "cites" => [%{"to" => "UC-1", "from" => "1"}, %{"to" => "UC-1", "from" => "2"}]}))
       +    lend_move = fn from, sections -> %{"record" => "UC-4", "edge" => %{"to" => "UC-1", "from" => from}, "successor" => "UC-3", "sections" => sections} end
       +    moves = fn -> for m <- held(c, "TRF-2"), do: {m["record"], m["from"], m["sections"]} end
       +
       +    {:ok, _} = revise(w, "TRF-2", %{"moves" => [lend_move.("1", []), lend_move.("2", [])]})
       +    both = moves.()
       +    assert both == [{"UC-2", "2", ["6"]}, {"UC-4", "1", []}, {"UC-4", "2", []}], "the proposal holds the move of UC-2 and one of each edge of UC-4, and not #{inspect(both)}"
       +
       +    {:ok, _} = revise(w, "TRF-2", %{"moves" => [lend_move.("2", ["5"])]})
       +    left = moves.()
       +
       +    assert left == [{"UC-2", "2", ["6"]}, {"UC-4", "2", ["5"]}],
       +           "the one move of the revision replaces both the proposal held of UC-4's edges, the move of UC-2 staying as it was, and does not leave #{inspect(left)}"
          end
        
          # IO-160: A revision file
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index c4acefa..610c045 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -184,6 +184,9 @@ defmodule RecsService.EdgeMovesTest do
          test "a move at or before the version read is kept" do
            {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-07T10:00:00Z")
            assert e == @edge
       +
       +    {[later], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-08T10:00:00Z")
       +    assert later == @edge, "read as of a version after the move, the edge names what the move gave it, and is not #{inspect(later)}"
          end
        
          # ADR-191 §Consequences: Keep a node for each move of an edge
       @@ -210,6 +213,13 @@ defmodule RecsService.EdgeMovesTest do
            {now, p2} = EdgeMoves.rewrite(mid, m2, ["2"])
            moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], p1), hist("2026-12-07T10:00:00Z", 1, "UC-2", ["1"], "UC-4", [], p2)]
            assert {_, ^before} = EdgeMoves.undo([], now, moves, "2026-12-06T00:00:00Z")
       +
       +    before = rec([{"2", "[[UC-1 §4]] [[UC-1 §4]] [[UC-1 §4]] [[UC-4]] [[UC-2 §1]]"}])
       +    {mid, p1} = EdgeMoves.rewrite(before, %{@move | "sections" => []}, ["2"])
       +    {now, p2} = EdgeMoves.rewrite(mid, m2, ["2"])
       +    moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", [], p1), hist("2026-12-07T10:00:00Z", 1, "UC-2", ["1"], "UC-4", [], p2)]
       +    {_, back} = EdgeMoves.undo([], now, moves, "2026-12-06T00:00:00Z")
       +    assert back == before, "the text is read back as it stood before two moves that change its length, and not as #{inspect(back.text)}"
          end
        
          # ADR-191 §Consequences: Keep a node for each move of an edge
       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 51d65d3..7a1dc75 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -389,12 +389,18 @@ defmodule RecsService.StartTest do
          # UI-143 §2: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a records store that is a relative path is refused as RECS_STORE is not an absolute path, and no folder is made" do
       -    folder = make_folder!("recs-test-relative-store")
       +    checkout = make_folder!("recs-test-relative-store")
       +    folder = checkout!(checkout, "lending-library-7k3m9x2q\n")
       +    home = make_folder!("recs-test-home")
       +    held = fn -> for path <- Path.wildcard(Path.join(checkout, "**"), match_dot: true), do: Path.relative_to(path, checkout) end
       +    before = held.()
        
       -    assert assert_refused(run_service(%{"RECS_STORE" => "library/store"}, folder)) ==
       +    assert assert_refused(run_service(%{"HOME" => home, "RECS_STORE" => "library/store"}, folder)) ==
                     @did_not_start <> "RECS_STORE is not an absolute path: library/store"
        
            assert File.ls!(folder) == [], "the folder the service was started in is still empty"
       +    assert held.() == before, "the worktree holds the files and folders it held, and not #{inspect(held.())}"
       +    assert File.ls!(home) == [], "HOME holds nothing, and not #{inspect(File.ls!(home))}"
          end
        
          # BR-254 §1: RECS_STORE names another folder for the records store

3. The 7 tests pass on the code as it is, for `BR-241: Work is reported done only on checks run after its last change`:

       (cd service && own_network mix test $(cited_by) $(relative) $(in_order) $(by_handle) $(replaces) $(kept) $(undone))

   It gives 8 tests, 0 failures: a line of edge_moves_reads_test.exs picks a test of each of its two modules. Where one fails, the code does other than the record says: stop, and change neither the test nor the code before the record keeper's word.

4. See each test find the fault it is there to find, in the two clones and never here, for `UC-240 §8: Reify a change in the system's reification modalities`, from inference 198. Each fault goes into the code of both; in before the test passes with it, and in after it fails:

       fault() {
         case $1 in
           moved_status) sed -i '/\[head\] <- .*r.kind AS kind, status"/{s/status_of("r", "status")/status_of("r", "status", "now")/; s/p: p(opts)}/p: p(opts), now: @end_of_time}/}' lib/recs_service/reads.ex ;;
           other_status) sed -i '/^  defp current_citing/,/^  end/{s/status_of("r", "status")/status_of("r", "status", "now")/; s/moved: moved}/moved: moved, now: @end_of_time}/}' lib/recs_service/reads.ex ;;
           named_folder) sed -i '/raise ArgumentError, "RECS_STORE is not/i\        if folder = (try do named_store() rescue ArgumentError -> nil end), do: File.mkdir_p!(folder)' lib/recs_service/config.ex ;;
           worktree_folder) sed -i '/raise ArgumentError, "RECS_STORE is not/i\        if folder = worktree(File.cwd!()), do: File.mkdir_p!(Path.join(folder, value))' lib/recs_service/config.ex ;;
           reversed) sed -i 's/moves = Enum.map(moves, &elem(&1, 1))$/moves = moves |> Enum.map(\&elem(\&1, 1)) |> Enum.reverse()/' lib/recs_service/change.ex ;;
           identifier_alone) sed -i 's/if s =~ @handle or s =~ @identifier,/if s =~ @identifier,/' lib/recs_service/change.ex ;;
           same_edge) sed -i 's/unmoved = drop(tx, id, Enum.uniq(Enum.map(moves, & &1\["record"\]) ++ remove))/unmoved = drop(tx, id, remove)\n    for m <- moves, do: Relate.query!(tx, "MATCH (:Proposal {id: $id})-[:MOVES]->(m:EdgeMove {record: $r, from: $f}) DETACH DELETE m", %{id: id, r: m["record"], f: m["edge"]["from"]})/' lib/recs_service/proposals/moves.ex ;;
           every_move) sed -i 's/unmoved = drop(tx, id, .*/unmoved = drop(tx, id, records(tx, id))/' lib/recs_service/proposals/moves.ex ;;
           not_at) sed -i 's/(RecsService.Stamp.nine(&1\["at"\]) > since)/(RecsService.Stamp.nine(\&1["at"]) != since)/' lib/recs_service/edge_moves.ex ;;
           as_made) sed -i 's/&1\["order"\]}, :desc)/-\&1["order"]}, :desc)/' lib/recs_service/edge_moves.ex ;;
         esac
       }
       told() {
         for at in before after; do
           (
             cd $P/$at/service || exit
             fault $1
             changed=$(git diff --name-only --relative -- lib)
             echo "== $1, $at: ${changed:-NOTHING CHANGED}"
             own_network mix test $($2) >$P/out 2>&1
             grep -E '^ +[0-9]+\) test |^[0-9]+ tests?, ' $P/out
             sed -n '/^ *1) test/,/stacktrace:/p' $P/out | sed '1,2d;/stacktrace:/d'
             git checkout -q -- lib && touch $changed
           )
         done
       }
       told moved_status cited_by
       told other_status cited_by
       told named_folder relative
       told worktree_folder relative
       told reversed in_order
       told identifier_alone by_handle
       told same_edge replaces
       told every_move replaces
       told not_at kept
       told as_made undone

   Without the touch mix keeps the faulty code it compiled. In before each of the ten gives 0 failures. In after each gives 1 failure, of the test it is for, with the message that says what is asserted:
   - moved_status, cited-by reads today's status of a record whose edge moved since, and other_status, of one whose edge did not: both "cited-by of all as of a version before a move gives each record with an edge with the status it had then". The two are run as 2 tests, as in step 3, and the other passes.
   - named_folder, the start makes the folder the file names and then refuses: "HOME holds nothing, and not [".local"]".
   - worktree_folder, it makes library/store at the root of the worktree and then refuses: "the worktree holds the files and folders it held, and not …", library/store among them.
   - reversed, a proposal's moves are given in reverse: "the moves come in the order they were sent, of UC-5 and then of UC-2, and not of ["UC-2", "UC-5"]".
   - identifier_alone, a move's successor is an identifier alone: "the revision is parsed with its move to ?n, the handle of the record it adds, and not as {:malformed, …}", at change.moves[0].successor.
   - same_edge, a move of a revision replaces only the move of the same edge: "the one move of the revision replaces both the proposal held of UC-4's edges, the move of UC-2 staying as it was, and does not leave …", with the move of UC-4 from 1 among them.
   - every_move, it replaces every move the proposal holds, whatever its record: "the proposal holds the move of UC-2 and one of each edge of UC-4, and not …", without that of UC-2.
   - not_at, each move not made at the version read is undone: "read as of a version after the move, the edge names what the move gave it, and is not …", to UC-1 §4.
   - as_made, two moves at one version are undone in the order they were made: "the text is read back as it stood before two moves that change its length, and not as …", which ends "[[UC-2 §1]] [[UC-4]]" where it stood as "[[UC-4]] [[UC-2 §1]]".

5. Show that no test goes, comes or is renamed, that nothing asserted goes, and that each new citation is the record's own name, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn` and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. The last only reads, from the service at 127.0.0.1:4790, so it is not run in a network of its own:

       git diff | grep -E '^[-+] +test "'
       git diff | grep -E '^-  '
       git diff -U0 | sed -nE 's/^\+ *# //p' | sort | uniq -c
       (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && for id in ADR-191 ADR-196 DD-62 UI-132; do ./recs-db show $id | sed -n 1,2p; done)

   The first gives nothing. The second gives 3 lines: the retirement of UC-2, which stands higher up, and the folder and the start of the relative path, which are made otherwise; no check is among them but the last, whose words are the same. The third gives ADR-191 §Consequences, ADR-196 §Consequences and DD-62, once each. The fourth gives each title as cited, and "Accepted since" of each; `./recs-db show ADR-191` and `./recs-db show ADR-196` give each a Section Consequences.
6. Run the suite of the service after the last change, for `BR-241: Work is reported done only on checks run after its last change`: from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures. recs_db is not touched, so its suite is not run. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
7. `git status --short` names the 5 files of step 2 alone, and no file of service/lib/. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 5 files changed, 49 insertions(+), 4 deletions(-), with this message above the attribution lines your session gives you:

       service: 7 tests try what their name and the record they cite say

       Each passed with a fault it is there to find: a status read as of now and
       not as of the version, a folder made before the start is refused, moves in
       another order, a handle refused, a move left that is replaced, or one
       undone that is kept. Each asserts all it did and more, and was seen to
       fail with its fault put into a copy of the code. No code changes.

       BR-238: A test is removed or loosened only where a record it cites was withdrawn
