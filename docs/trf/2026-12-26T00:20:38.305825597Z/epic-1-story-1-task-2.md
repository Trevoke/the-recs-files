---
carried-out: 94b4ad233c36856c140c7a44b6ce908fc67b83bf
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-gaps-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-1-story-1-task-2.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-cannot-come-back-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The test, in service/test/recs_service/edge_moves_reads_test.exs, for `UI-149: The reply that lists each edge to a record that no longer stands` and `UL-136: Superseded` (Record management); from inference 254. `difference 1 | git apply` adds one test: of the records with an edge that supersedes one record, check citations names those accepted, one superseded since included, and neither the proposed nor the abandoned one, now, and as of an earlier version, by which one of them was not yet accepted.

       diff --git a/service/test/recs_service/edge_moves_reads_test.exs b/service/test/recs_service/edge_moves_reads_test.exs
       index ebebbbe..7e421dd 100644
       --- a/service/test/recs_service/edge_moves_reads_test.exs
       +++ b/service/test/recs_service/edge_moves_reads_test.exs
       @@ -256,6 +256,34 @@ defmodule RecsService.EdgeOrderReadsTest do
                   "check citations as of a version before a move gives edges alike but for the sections they mean by those sections"
          end
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
       +  # UL-136: Superseded
       +  test "check citations names each record that superseded the one an edge names, one superseded since included, and none proposed or abandoned, now and as of a version before a move and before one was accepted", %{writer: w, conn: c} do
       +    {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
       +    {:ok, %{version: later}} = agree(w, p)
       +    seed_status(c, "BR-9", "Superseded", 2)
       +    seed_edge(c, "UC-2", "10", "CITES", "BR-9")
       +    seed_successors(c, "BR-9", ["BR-21"])
       +
       +    for {id, statuses} <- [{"BR-22", ["Accepted", "Superseded"]}, {"BR-23", ["Proposed"]}, {"BR-24", ["Proposed", "Abandoned"]}] do
       +      seed_record(c, id, "BR", 1)
       +      for {status, at} <- Enum.with_index(statuses, 1), do: seed_status(c, id, status, at)
       +      seed_edge(c, id, nil, "SUPERSEDES", "BR-9")
       +    end
       +
       +    seed_record(c, "BR-25", "BR", 1)
       +    rows!(c, "MATCH (r:Record {id: 'BR-25'}) CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: 'Accepted', at: datetime($at)})", %{"at" => later})
       +    seed_edge(c, "BR-25", nil, "SUPERSEDES", "BR-9")
       +
       +    named = fn successors -> [%{stale("10", "CITES", "BR-9", []) | "status" => "Superseded", "successors" => successors}] end
       +
       +    assert Reads.check_citations(c) == named.(["BR-21", "BR-22", "BR-25"]),
       +           "check citations names the three that superseded BR-9, and not the proposed or the abandoned one"
       +
       +    assert Reads.check_citations(c, as_of: made) == named.(["BR-21", "BR-22"]),
       +           "check citations as of a version before a move names the two accepted by then"
       +  end
       +
          test "the records with an edge to a record come by identifier, and one's edges in its own order, now and as of a version before a move", %{writer: w, conn: c} do
            {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
            {:ok, _} = agree(w, p)

2. See it fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `(cd service && own_network mix test test/recs_service/edge_moves_reads_test.exs)` gives 18 tests, 1 failure, with "check citations names the three that superseded BR-9, and not the proposed or the abandoned one".
3. The code, for `UI-149: The reply that lists each edge to a record that no longer stands`; from inference 254. `difference 3 | git apply` changes service/lib/recs_service/reads.ex: both reads that name what superseded a record, that of the edges standing now and that of the edges as they stood before a move, name only a record accepted by the version read.

       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index ffa866e..8862673 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -484,7 +484,7 @@ defmodule RecsService.Reads do
          end
        
          # DD-63: Identifier
       -  # UI-131: The reply that lists a record's edges
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          def check_citations(conn, opts \\ []) do
            moves = moves_after(conn, opts, :all)
        
       @@ -510,13 +510,17 @@ defmodule RecsService.Reads do
                "to" => e["to"],
                "to_title" => e["title"],
                "status" => e["status"],
       -        "successors" => successors(conn, e["to"])
       +        "successors" => successors(conn, e["to"], opts)
              }
            end
          end
        
       -  defp successors(conn, id) do
       -    rows(conn, "MATCH (n:Record)-[:SUPERSEDES]->(:Record {id: $id}) RETURN n.id AS id", %{id: id})
       +  # UI-149: The reply that lists each edge to a record that no longer stands
       +  # UL-136: Superseded
       +  @has_superseded "EXISTS { MATCH (n)-[:STATUS_CHANGE]->(a:StatusChange {status: 'Accepted'}) WHERE a.at <= datetime($p) }"
       +
       +  defp successors(conn, id, opts) do
       +    rows(conn, "MATCH (n:Record)-[:SUPERSEDES]->(:Record {id: $id}) WHERE #{@has_superseded} RETURN n.id AS id", %{id: id, p: p(opts)})
            |> Enum.map(& &1["id"])
            |> Enum.sort_by(&Ordering.key/1)
          end
       @@ -531,7 +535,7 @@ defmodule RecsService.Reads do
              WITH r, src, e, t, citing_status WHERE citing_status = 'Accepted'
              #{status_of("t", "status")}
              WITH r, src, e, t, status WHERE status <> 'Accepted'
       -      OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t)
       +      OPTIONAL MATCH (n:Record)-[:SUPERSEDES]->(t) WHERE #{@has_superseded}
              WITH r, src, e, t, status, n ORDER BY #{Ordering.cypher("n.id")}
              RETURN r.id AS from, r.title AS title, CASE WHEN src:Section THEN src.key ELSE null END AS section,
                     src.order AS ord, type(e) AS rel, e.sections AS sections, t.id AS to, t.title AS to_title, status,

   The command of step 2 gives 18 tests, 0 failures.
4. Run the suite after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix test)`, about 11 minutes, in the background, waiting for its end: 844 tests, 0 failures, one more than before.
5. `git status --short` names the two files of steps 1 and 3, and nothing else but service/deps, where it is not ignored. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: check citations names only what superseded a record, and nothing proposed or abandoned (UI-149)
