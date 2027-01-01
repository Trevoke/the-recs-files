---
carried-out: 3252b026
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-31-edge-held-once in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2026-12-31T23:41:24.809922315Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives. The test file edge_held_once_test.exs comes with step 2, so before it `(. $P/env.sh; tests before service ${near#* })` says `141 tests, 0 failures`; the first run compiles for some minutes.


       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(command ls --color=never -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() { said=$P/out/$1; part=$2; shift 2; (cd $part && own_network nice mix test "$@" >$said 2>&1); grep -E '^ +[0-9]+\) test|tests, ' $said; }
       near="test/recs_service/edge_held_once_test.exs test/recs_service/edge_moves_test.exs test/recs_service/edge_moves_agree_test.exs test/recs_service/edge_moves_reads_test.exs test/recs_service/reads_test.exs"

2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `BR-323 §12: A proposal moves each standing record's edge to what it supersedes`, two edges moved to one section are held once, in any order of the sections, as `DD-67: Edge` and `BR-316 §8: A file or object is read in any case or order only where this rule says` give an edge; two that differ stay two.
   - For `ADR-191 §Consequences: Keep a node for each move of an edge`, each read as of before the acceptance gives both: `show`, `cites`, `cited-by`, `uses`, `context`, `check citations`, the use cases that lead to a record, and `read --as-of`, with `--all` too; and so past a later proposal that moves the one edge on.
   - For `BR-324 §5: recs-db refuses a file that shows it would break an invariant`, an edge given twice is refused at its line, in a proposal file and a revision file, a supersession too.

   `(. $P/env.sh; tests red service $near)` lists 7 tests that fail and ends `150 tests, 7 failures`; `(. $P/env.sh; tests red-db recs_db)` lists 1 and ends `464 tests, 1 failure (11 excluded)`.

       diff --git a/service/test/recs_service/edge_held_once_test.exs b/service/test/recs_service/edge_held_once_test.exs
       new file mode 100644
       index 00000000..22a243dc
       --- /dev/null
       +++ b/service/test/recs_service/edge_held_once_test.exs
       @@ -0,0 +1,156 @@
       +# BR-323 §12: A proposal moves each standing record's edge to what it supersedes
       +defmodule RecsService.EdgeHeldOnceTest do
       +  use RecsService.RelateCase, async: false
       +
       +  alias RecsService.Reads
       +
       +  @said "A reserved book is refused, as [[UC-1 §3]] and [[UC-1 §4]] say."
       +
       +  setup %{writer: w} do
       +    said = String.replace(@said, "UC-1", "?renew")
       +
       +    ids =
       +      standing!(w, [
       +        use_case("?renew", "Renew a loan", [{"3", "The library finds the book reserved."}, {"4", "The library refuses a reserved book."}]),
       +        Map.put(use_case("?return", "Return a book", [{"2", said}]), "cites", [
       +          %{"to" => "?renew", "sections" => ["3"], "from" => "2"},
       +          %{"to" => "?renew", "sections" => ["4"], "from" => "2"}
       +        ])
       +      ])
       +
       +    assert %{"?renew" => "UC-1", "?return" => "UC-2"} = ids
       +    :ok
       +  end
       +
       +  defp use_case(handle, title, steps, overrides \\ %{}) do
       +    draft("UC", handle, Map.merge(%{"title" => title, "text" => Enum.map_join(steps, fn {k, t} -> "#{k}. #{t}\n" end),
       +                                    "sections" => for({k, t} <- steps, do: %{"kind" => "Step", "key" => k, "text" => t})}, overrides))
       +  end
       +
       +  defp move(to, sections, successor, moved_to, overrides \\ %{}) do
       +    edge = Map.merge(%{"to" => to, "rel" => "CITES", "sections" => sections, "from" => "2"}, overrides)
       +    %{"record" => "UC-2", "edge" => edge, "successor" => successor, "sections" => moved_to}
       +  end
       +
       +  defp become_one!(w, moves \\ [move("UC-1", ["3"], "?renew2", ["5"]), move("UC-1", ["4"], "?renew2", ["5"])]) do
       +    steps = [{"5", "The library refuses a reserved book."}, {"6", "The library tells the borrower."}]
       +    {:ok, %{proposal: p, version: made, ids: %{"?renew2" => "UC-3"}}} = propose(w, use_case("?renew2", "Renew a loan", steps, %{"supersedes" => ["UC-1"]}), moves: moves)
       +    {:ok, %{version: agreed}} = agree(w, p)
       +    %{made: made, agreed: agreed}
       +  end
       +
       +  defp move_on!(w) do
       +    successor = use_case("?renew3", "Renew a loan", [{"1", "The library refuses a reserved book."}], %{"supersedes" => ["UC-3"]})
       +    {:ok, %{proposal: p, ids: %{"?renew3" => "UC-4"}}} = propose(w, successor, moves: [move("UC-3", ["5"], "?renew3", ["1"])])
       +    {:ok, %{version: agreed}} = agree(w, p)
       +    agreed
       +  end
       +
       +  defp held(conn, opts \\ []), do: for(e <- Reads.cites(conn, "UC-2", opts), do: {e["from"], e["rel"], e["to"], e["sections"]})
       +
       +  defp both, do: [{"2", "CITES", "UC-1", ["3"]}, {"2", "CITES", "UC-1", ["4"]}]
       +
       +  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
       +  test "two edges moved to one section are held once, and the text is rewritten where it cites each", %{writer: w, conn: c} do
       +    assert held(c) == both()
       +    become_one!(w)
       +    assert held(c) == [{"2", "CITES", "UC-3", ["5"]}], "step 2 holds one edge to UC-3 §5"
       +
       +    # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
       +    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-3 §5]] and [[UC-3 §5]] say.\n"},
       +                   sections: [%{"text" => "A reserved book is refused, as [[UC-3 §5]] and [[UC-3 §5]] say."}]}} = Reads.show(c, "UC-2")
       +
       +    # ADR-191 §Decision: Keep a node for each move of an edge
       +    assert [%{"was" => ["3"]}, %{"was" => ["4"]}] =
       +             rows!(c, "MATCH (:Record {id: 'UC-2'})-[:EDGE_MOVE]->(m:EdgeMove) RETURN m.edge_sections AS was ORDER BY m.order"),
       +           "each move is kept on a node of its own"
       +  end
       +
       +  # BR-323: A proposal moves each standing record's edge to what it supersedes
       +  # BR-316 §8: A file or object is read in any case or order only where this rule says
       +  test "two edges moved to the same two sections, given in two orders, are held once", %{writer: w, conn: c} do
       +    become_one!(w, [move("UC-1", ["3"], "?renew2", ["5", "6"]), move("UC-1", ["4"], "?renew2", ["6", "5"])])
       +    assert held(c) == [{"2", "CITES", "UC-3", ["5", "6"]}]
       +  end
       +
       +  # BR-323: A proposal moves each standing record's edge to what it supersedes
       +  # DD-67: Edge
       +  test "two edges moved to two sections of one record are two edges", %{writer: w, conn: c} do
       +    become_one!(w, [move("UC-1", ["3"], "?renew2", ["6"]), move("UC-1", ["4"], "?renew2", ["5"])])
       +    assert held(c) == [{"2", "CITES", "UC-3", ["5"]}, {"2", "CITES", "UC-3", ["6"]}]
       +  end
       +
       +  # BR-323: A proposal moves each standing record's edge to what it supersedes
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  test "the edges of one step to two UL terms that one UL term supersedes are held once, and both are read as of before", %{writer: w, conn: c} do
       +    seed_bounded_context(c)
       +    said = "The library ends the [[?loan][loan]] or the [[?lending][lending]]."
       +    uses = for to <- ["?loan", "?lending"], do: %{"to" => to, "rel" => "USES", "from" => "1"}
       +    drafts = [term("?loan", %{"title" => "Loan"}), term("?lending", %{"title" => "Lending"}), Map.put(use_case("?end", "End a loan", [{"1", said}]), "cites", uses)]
       +    %{"?loan" => loan, "?lending" => lending, "?end" => ending} = standing!(w, drafts)
       +
       +    moves = for to <- [loan, lending], do: %{"record" => ending, "edge" => %{"to" => to, "rel" => "USES", "sections" => [], "from" => "1"}, "successor" => "?one", "sections" => []}
       +    {:ok, %{proposal: p, version: made, ids: %{"?one" => one}}} = propose(w, term("?one", %{"title" => "Loan", "supersedes" => [loan, lending]}), moves: moves)
       +    {:ok, _} = agree(w, p)
       +
       +    assert [%{"to" => ^one, "from" => "1", "rel" => "USES"}] = Reads.cites(c, ending)
       +    assert [%{"to" => ^loan}, %{"to" => ^lending}] = Reads.cites(c, ending, as_of: made)
       +    assert [%{"from" => ^ending}] = Reads.uses(c, lending, as_of: made)
       +  end
       +
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  test "as of before the acceptance each read gives both edges, and the text, as they stood", %{writer: w, conn: c} do
       +    before = %{cites: Reads.cites(c, "UC-2"), cited_by: Reads.cited_by(c, "UC-1"), context: Reads.context(c, "UC-2"), led: Reads.led_to_by(c, "UC-1")}
       +    %{made: made, agreed: agreed} = become_one!(w)
       +
       +    assert Reads.cites(c, "UC-2", as_of: made) == before.cites
       +    assert Reads.cited_by(c, "UC-1", as_of: made) == before.cited_by
       +    assert Reads.cited_by(c, "UC-1", as_of: made, all: true) == before.cited_by
       +    assert Reads.cited_by(c, "UC-3", as_of: made, all: true) == []
       +    assert Reads.context(c, "UC-2", as_of: made) == before.context
       +    assert Reads.led_to_by(c, "UC-1", as_of: made) == before.led
       +    assert {:ok, %{record: %{"text" => text}, cites: cites}} = Reads.show(c, "UC-2", as_of: made)
       +    assert {text, cites} == {"2. " <> @said <> "\n", before.cites}
       +    assert held(c, as_of: agreed) == [{"2", "CITES", "UC-3", ["5"]}]
       +  end
       +
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  # UI-178: The reply that says what a check of the citations finds
       +  test "check citations as of before the acceptance names both edges to a record that no longer stood", %{writer: w, conn: c} do
       +    %{made: made} = become_one!(w)
       +    rows!(c, "MATCH (:Record {id: 'UC-1'})-[:STATUS_CHANGE]->(s:StatusChange {status: 'Superseded'}) SET s.at = datetime($at)", %{at: made})
       +    assert [%{"to" => "UC-1", "sections" => ["3"]}, %{"to" => "UC-1", "sections" => ["4"]}] = Reads.check_citations(c, as_of: made)
       +  end
       +
       +  # BR-322 §2: A read with Cypher finds only records that stand, unless asked for all
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  test "a read with Cypher as of before the acceptance finds both edges, of all the records too, and now finds one", %{writer: w, conn: c} do
       +    %{made: made} = become_one!(w)
       +    asked = "MATCH (:Record {id: 'UC-2'})-[:HAS_SECTION]->(s:Section)-[e:CITES]->(t:Record) RETURN t.id AS to, e.sections AS sections, s.text AS text ORDER BY to, sections"
       +    stood = {:ok, for(section <- ["3", "4"], do: %{"to" => "UC-1", "sections" => [section], "text" => @said})}
       +
       +    assert Reads.read(c, asked, %{}, as_of: made) == stood
       +    assert Reads.read(c, asked, %{}, as_of: made, all: true) == stood
       +    assert {:ok, [%{"to" => "UC-3", "sections" => ["5"]}]} = Reads.read(c, asked)
       +    assert {:ok, [%{"to" => "UC-3", "sections" => ["5"]}]} = Reads.read(c, asked), "a read leaves the edge held once"
       +  end
       +
       +  # BR-323: A proposal moves each standing record's edge to what it supersedes
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  test "the one edge is moved on by one move, and as of before each acceptance the edges are as they stood", %{writer: w, conn: c} do
       +    %{made: made, agreed: agreed} = become_one!(w)
       +    on = move_on!(w)
       +
       +    assert held(c) == [{"2", "CITES", "UC-4", ["1"]}]
       +    assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-4 §1]] and [[UC-4 §1]] say.\n"}}} = Reads.show(c, "UC-2")
       +    assert held(c, as_of: on) == held(c)
       +    assert held(c, as_of: agreed) == [{"2", "CITES", "UC-3", ["5"]}]
       +    assert held(c, as_of: made) == both()
       +
       +    for {version, said} <- [{agreed, "2. A reserved book is refused, as [[UC-3 §5]] and [[UC-3 §5]] say.\n"}, {made, "2. " <> @said <> "\n"}] do
       +      assert {:ok, %{record: %{"text" => ^said}}} = Reads.show(c, "UC-2", as_of: version)
       +      asked = "MATCH (r:Record {id: 'UC-2'})-[:HAS_SECTION]->()-[e:CITES]->(:Record) RETURN r.text AS text, count(e) AS edges"
       +      assert Reads.read(c, asked, %{}, as_of: version) == {:ok, [%{"text" => said, "edges" => length(held(c, as_of: version))}]}
       +    end
       +  end
       +end
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index a1f36caa..fbee13ab 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -198,6 +198,27 @@ defmodule RecsService.EdgeMovesTest do
            assert {[%{"to" => "UC-1"}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-06T00:00:00Z")
          end
        
       +  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  test "edges that came to be one, and then one with another, are each as they stood at each version" do
       +    moves = [
       +      hist("2026-12-07T10:00:00Z", 0, "UC-1", ["3"], "UC-3", ["5", "6"]),
       +      hist("2026-12-07T10:00:00Z", 1, "UC-1", ["4"], "UC-3", ["6", "5"]),
       +      hist("2026-12-07T10:00:00Z", 2, "UC-1", ["7"], "UC-3", ["8"]),
       +      hist("2026-12-08T10:00:00Z", 0, "UC-3", ["5", "6"], "UC-5", ["2"]),
       +      hist("2026-12-08T10:00:00Z", 1, "UC-3", ["8"], "UC-5", ["2"])
       +    ]
       +
       +    stood = fn at ->
       +      {edges, _} = EdgeMoves.undo([%{@edge | "to" => "UC-5", "sections" => ["2"]}], @plain, moves, at)
       +      edges |> Enum.map(&{&1["to"], &1["sections"]}) |> Enum.sort()
       +    end
       +
       +    assert stood.("2026-12-08T10:00:00Z") == [{"UC-5", ["2"]}]
       +    assert stood.("2026-12-07T10:00:00Z") == [{"UC-3", ["5", "6"]}, {"UC-3", ["8"]}]
       +    assert stood.("2026-12-06T00:00:00Z") == [{"UC-1", ["3"]}, {"UC-1", ["4"]}, {"UC-1", ["7"]}]
       +  end
       +
          # ADR-191 §Consequences: Keep a node for each move of an edge
          test "the text is turned back where the move rewrote it" do
            before = rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}])
       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 281def0c..9c53ac88 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -126,6 +126,38 @@ defmodule RecsDb.ProposalFileTest do
            assert {:error, "#{p}:2: ?renewal is the handle of no record of this file, and the identifier of none it retires"} == ProposalFile.read(p)
          end
        
       +  # BR-324 §5: recs-db refuses a file that shows it would break an invariant
       +  # DD-68 §v4: Proposed record
       +  # BR-316 §8: A file or object is read in any case or order only where this rule says
       +  test "an edge given twice in one record is refused at its line, in a proposal file and in a revision file" do
       +    proposal = fn edges -> "#+TITLE: T\n#+SOURCE_RECORD: ?renew\n\n* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UC\n#{edges}\n:END:\n" end
       +    revision = fn edges -> "#+REVISES: TRF-7\n\n\n* EX-3 Renew a loan\n:PROPERTIES:\n:KIND: UC\n#{edges}\n:END:\n" end
       +
       +    for {edges, line, twice} <- [
       +          {":CITES: EX-12 §1 from 2; EX-6 from 3; EX-12 §1 from 2", 7, "CITES gives EX-12 §1 from 2"},
       +          {":CITES: EX-12 §1, §2 from 2; EX-12 §2, §1 from 2", 7, "CITES gives EX-12 §2, §1 from 2"},
       +          {":CITES: EX-6\n:USES: EX-1; EX-1", 8, "USES gives EX-1"},
       +          {":SUPERSEDES: EX-3, EX-4, EX-3", 7, "SUPERSEDES gives EX-3"}
       +        ],
       +        {read, text} <- [{&ProposalFile.read/1, proposal.(edges)}, {&ProposalFile.read_revision/1, revision.(edges)}] do
       +      p = file(text)
       +      assert read.(p) == {:error, "#{p}:#{line}: #{twice} twice in this record"}
       +    end
       +  end
       +
       +  # DD-67: Edge
       +  # BR-324: recs-db refuses a file that shows it would break an invariant
       +  test "edges of one record that differ in their name, the record they name, its sections or the section that holds them are read" do
       +    p =
       +      file(
       +        "#+TITLE: T\n#+SOURCE_RECORD: ?renew\n\n* ?renew The renewal screen\n:PROPERTIES:\n:KIND: UI\n" <>
       +          ":CITES: EX-12; EX-12 §1; EX-12 §1, §2; EX-12 §1 from 2; EX-12 §1 from 3; EX-6\n:USES: EX-12\n:END:\nThe desk shows it.\n\nExample:\n\n    Renew\n" <>
       +          "* ?return The return screen\n:PROPERTIES:\n:KIND: UI\n:CITES: EX-12; EX-6\n:END:\nThe desk shows it.\n\nExample:\n\n    Return\n"
       +      )
       +
       +    assert {:ok, _} = ProposalFile.read(p)
       +  end
       +
          # IO-224: A proposal file
          test "a source record is the handle of a record of the file or the identifier of a record it retires, and is sent as source" do
            assert {:ok, %{payload: %{"source" => "?quote"}}} = ProposalFile.read("test/fixtures/define-a-quote")

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`.
   - In moves.ex, shift_edge/2 makes no second edge where the record holds the moved one already, for `BR-323 §12: A proposal moves each standing record's edge to what it supersedes`.
   - In edge_moves.ex, undo/4 turns back the moves of one version together, latest version first: an edge that several of them made gives one edge for each, for `ADR-191 §Consequences: Keep a node for each move of an edge`. The text is turned back move by move, as before.
   - In reads.ex, turned/5 and stood_then/4 no longer pair the edges before with those after one by one, as there may be more of them after.
   - In recs-db, edge_given_twice/1 stands beside handle_fault/1, and both kinds of file ask it, for `BR-324 §5: recs-db refuses a file that shows it would break an invariant`.

   `(. $P/env.sh; tests green service $near)` says `150 tests, 0 failures`, and `(. $P/env.sh; tests green-db recs_db)` says `464 tests, 0 failures (11 excluded)`.

       diff --git a/service/lib/recs_service/edge_moves.ex b/service/lib/recs_service/edge_moves.ex
       index 0f07f036..cb1fa805 100644
       --- a/service/lib/recs_service/edge_moves.ex
       +++ b/service/lib/recs_service/edge_moves.ex
       @@ -170,13 +170,18 @@ defmodule RecsService.EdgeMoves do
            moves
            |> Enum.filter(&(RecsService.Stamp.nine(&1["at"]) > since))
            |> Enum.sort_by(&{RecsService.Stamp.nine(&1["at"]), &1["order"]}, :desc)
       -    |> Enum.reduce({edges, record}, fn move, {edges, record} -> {turn_edge(edges, move), turn_text(record, move)} end)
       +    |> Enum.chunk_by(& &1["at"])
       +    |> Enum.reduce({edges, record}, fn made, {edges, record} ->
       +      {Enum.flat_map(edges, &turn_edge(&1, made)), Enum.reduce(made, record, fn move, record -> turn_text(record, move) end)}
       +    end)
          end
        
       -  defp turn_edge(edges, move) do
       -    case Enum.find_index(edges, &moved_edge?(&1, move)) do
       -      nil -> edges
       -      i -> List.update_at(edges, i, &(&1 |> Map.put("to", move["to"]) |> Map.put("sections", move["edge_sections"])))
       +  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  defp turn_edge(edge, made) do
       +    case Enum.filter(made, &moved_edge?(edge, &1)) do
       +      [] -> [edge]
       +      moves -> for move <- moves, do: edge |> Map.put("to", move["to"]) |> Map.put("sections", move["edge_sections"])
            end
          end
        
       diff --git a/service/lib/recs_service/proposals/moves.ex b/service/lib/recs_service/proposals/moves.ex
       index 88911e4f..e680b15f 100644
       --- a/service/lib/recs_service/proposals/moves.ex
       +++ b/service/lib/recs_service/proposals/moves.ex
       @@ -185,7 +185,13 @@ defmodule RecsService.Proposals.Moves do
            end
          end
        
       +  # BR-323 §12: A proposal moves each standing record's edge to what it supersedes
       +  # DD-67: Edge
       +  # BR-316 §8: A file or object is read in any case or order only where this rule says
          defp shift_edge(tx, move) do
       +    moved = %{"to" => move["successor"], "rel" => move["rel"], "sections" => move["sections"], "from" => move["from"]}
       +    held? = holds_edge?(tx, %{"record" => move["record"], "edge" => moved})
       +
            Relate.query!(
              tx,
              """
       @@ -196,7 +202,7 @@ defmodule RecsService.Proposals.Moves do
              WITH src, e LIMIT 1
              MATCH (n:Record {id: $successor})
              DELETE e
       -      CREATE (src)-[:#{move["rel"]} {sections: $sections}]->(n)
       +      #{if held?, do: "", else: "CREATE (src)-[:#{move["rel"]} {sections: $sections}]->(n)"}
              RETURN 1 AS moved
              """,
              Map.take(move, ["record", "from", "to", "edge_sections", "successor", "sections"])
       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index 9a5b10f3..e74dcd96 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -112,17 +112,17 @@ defmodule RecsService.Reads do
          defp turned(conn, id, opts, moves, record) do
            before = edges_of(conn, id, opts)
            {edges, record} = EdgeMoves.undo(before, record, moves, p(opts))
       -    changed = for {a, b} <- Enum.zip(before, edges), a["to"] != b["to"], do: b["to"]
       +    changed = for e <- edges, e not in before, do: e["to"]
            found = targets(conn, Enum.uniq(changed), opts)
        
            edges =
       -      for {a, b} <- Enum.zip(before, edges) do
       -        if a["to"] == b["to"] do
       -          b
       +      for e <- edges do
       +        if e in before do
       +          e
                else
       -          case found[b["to"]] do
       -            nil -> Map.merge(b, %{"title" => nil, "status" => nil, "visible" => false})
       -            t -> Map.merge(b, Map.take(t, ["title", "status", "visible"]))
       +          case found[e["to"]] do
       +            nil -> Map.merge(e, %{"title" => nil, "status" => nil, "visible" => false})
       +            t -> Map.merge(e, Map.take(t, ["title", "status", "visible"]))
                  end
                end
              end
       @@ -865,12 +865,13 @@ defmodule RecsService.Reads do
          defp leave_what_stands(tx, opts) do
            turned = for {id, moves} <- moves_after(tx, opts, :all), do: stood_then(tx, id, moves, opts)
            turned_edges = Enum.flat_map(turned, & &1.edges)
       +    moved = Enum.flat_map(turned, & &1.moved)
            version = %{p: p(opts)}
        
            Relate.query!(tx, "MATCH (r:Record) #{status_of("r", "status")} SET r.status = status", version)
        
            if opts[:as_of] do
       -      Relate.query!(tx, "UNWIND $edges AS was MATCH (src)-[e]->() WHERE elementId(src) = was.src AND elementId(e) = was.e DELETE e", %{edges: turned_edges})
       +      Relate.query!(tx, "UNWIND $edges AS now MATCH (src)-[e]->() WHERE elementId(src) = now.src AND elementId(e) = now.e DELETE e", %{edges: moved})
              Relate.query!(tx, "MATCH (n:StatusChange|EdgeMove) WHERE n.at > datetime($p) DETACH DELETE n", version)
              Relate.query!(tx, "MATCH (q:Proposal) WHERE q.recorded_at > datetime($p) DETACH DELETE q", version)
            end
       @@ -926,7 +927,8 @@ defmodule RecsService.Reads do
            %{
              id: id,
              said: Map.put(record.fields, "text", record.text),
       -      edges: for({edge, was} <- Enum.zip(edges, stood), edge != was, do: was),
       +      moved: edges -- stood,
       +      edges: stood -- edges,
              sections: for({section, was} <- Enum.zip(now.sections, record.sections), section != was, do: Map.put(was, "id", id))
            }
          end
       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index ef227056..af9ad476 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -19,7 +19,8 @@ defmodule RecsDb.ProposalFile do
                  errors([source_record(elem(kept, 0), chunks, outlines)]) ++
                  item_faults ++
                  added_with_identifier(items) ++
       -          List.wrap(RecordInFile.handle_fault(outlines)) ++ moves_to_fault(items, outlines, :propose)
       +          List.wrap(RecordInFile.handle_fault(outlines)) ++
       +          List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(items, outlines, :propose)
        
              case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
                nil ->
       @@ -53,7 +54,8 @@ defmodule RecsDb.ProposalFile do
                  item_faults ++
                  named_twice(items) ++
                  added_with_identifier(items) ++
       -          List.wrap(RecordInFile.handle_fault(outlines)) ++ moves_to_fault(items, outlines, :revise)
       +          List.wrap(RecordInFile.handle_fault(outlines)) ++
       +          List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(items, outlines, :revise)
        
              case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
                nil ->
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index 0ea93db9..52cb0020 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -159,6 +159,30 @@ defmodule RecsDb.RecordInFile do
            end
          end
        
       +  # BR-324 §5: recs-db refuses a file that shows it would break an invariant
       +  # DD-68 §v4: Proposed record
       +  # BR-316 §8: A file or object is read in any case or order only where this rule says
       +  def edge_given_twice(records) do
       +    Enum.find_value(records, fn r ->
       +      Enum.find_value(r.edges, fn %{name: name, value: value, line: line} ->
       +        given = given(name, value)
       +
       +        case given -- Enum.uniq_by(given, &elem(&1, 0)) do
       +          [{_, twice} | _] -> {line, "#{name} gives #{twice} twice in this record"}
       +          [] -> nil
       +        end
       +      end)
       +    end)
       +  end
       +
       +  defp given("SUPERSEDES", value), do: for(one <- String.split(value, ", "), do: {one, one})
       +
       +  defp given(name, value) when name in @rels do
       +    for one <- String.split(value, "; "), {:ok, edge} <- [citation(one)], do: {Map.update(edge, "sections", [], &Enum.sort/1), one}
       +  end
       +
       +  defp given(_, _), do: []
       +
          defp unheaded(r, headed) do
            in_edges =
              for %{name: n, value: v, line: line} <- r.edges, n in ~w(BELONGS_TO CITES USES CALLS IMPORTS),

4. The whole of the service's tests, some 13 minutes, in the background: `(. $P/env.sh; tests whole service)` says `1037 tests, 0 failures (7 excluded)`. Where the test of two starts at once in start_copy_test.exs alone fails, make the whole run again: it tests a race, and the record keeper has ruled that it is not looked into.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add service/test/recs_service/edge_held_once_test.exs
       git diff --name-only HEAD -- service recs_db >$P/files
       git commit -q -m "Edges a proposal's moves make the same are held once and read back as they stood; recs-db refuses an edge given twice at its line" --pathspec-from-file=$P/files
