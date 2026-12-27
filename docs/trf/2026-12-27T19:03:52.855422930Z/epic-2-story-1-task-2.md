---
carried-out: 7566bb583f86a228f4839b207eb8c653688fb793
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. The tools, with the Lean 4.37.1 that is on this machine already: `first 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives, in a network, a home and stores of its own.

2. The tests, for `BR-290 §1, §2, §3, §4: A read with Cypher finds only records that stand, unless asked for all` and `UI-165 §1, §2: The reply recs-db gives to a read with Cypher`: `block 2 >$P/tests.patch; git apply -C1 $P/tests.patch`.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index d47fd10c..4a8185d9 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1706,6 +1706,25 @@ defmodule RecsDb.CLITest do
          test "read sends Cypher and prints the rows as JSON" do
            {0, out} = CLI.run(["read", "MATCH (r:Record) RETURN count(r) AS n"], fake([]) |> always(200, %{"rows" => [%{"n" => 3}]}))
            assert JSON.decode!(out) == [%{"n" => 3}]
       +    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
       +    assert_received {:request, :post, "/read", asked} when asked == %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"}, "asked for no version and not for all, it sends the query alone"
       +  end
       +
       +  test "read asks the service for every record under --all, and for the records as they stood under --as-of" do
       +    for {options, more} <- [
       +          {["--all"], %{"all" => true}},
       +          {["--as-of", "2026-12-10"], %{"as_of" => "2026-12-10"}},
       +          {["--all", "--as-of", "2026-12-10 09:58z"], %{"all" => true, "as_of" => "2026-12-10 09:58Z"}}
       +        ],
       +        flags <- [[], ["--json"]] do
       +      # UI-165 §1: The reply recs-db gives to a read with Cypher
       +      # IO-182 §0: Exit statuses and streams of recs-db
       +      assert CLI.run(flags ++ ["read", "RETURN 1" | options], fake([], {200, %{"rows" => []}})) == {0, "[]\n"}, "read #{Enum.join(flags ++ options, " ")} that finds nothing says []"
       +      assert_received {:request, :post, "/read", asked}
       +      # BR-290 §2, §3: A read with Cypher finds only records that stand, unless asked for all
       +      # IO-213 §offset: A time given to recs-db
       +      assert asked == Map.put(more, "cypher", "RETURN 1"), "it sends #{inspect(more)} with the query"
       +    end
          end
        
          test "a service that does not answer is named with its address" do
       @@ -1810,6 +1829,10 @@ defmodule RecsDb.CLITest do
            # IO-182 §1: Exit statuses and streams of recs-db
            assert CLI.run(["read", "RETRUN 1"], fake([]) |> always(400, %{"error" => reason})) == {1, reason <> "\n"},
                   "read of a statement the service refuses ends 1 with the service's reason alone"
       +
       +    # UI-165 §2: The reply recs-db gives to a read with Cypher
       +    # IO-182 §1: Exit statuses and streams of recs-db
       +    assert CLI.run(["--json", "read", "RETRUN 1"], fake([]) |> always(400, %{"error" => reason})) == {1, reason <> "\n"}, "and the same under --json"
          end
        
          test "show names each proposal that proposes the record, with no status, and no proposal that no longer would retire it" do
       @@ -3188,7 +3211,7 @@ defmodule RecsDb.CLITest do
                {["proposals"], []},
                {["proposal", "TRF-7"], ["--file"]},
                {["projection", "UL", "EX-2"], ["--proposed", "--as-of"]},
       -        {["read", "RETURN 1"], []},
       +        {["read", "RETURN 1"], ["--all", "--as-of"]},
                {["propose", proposing], ["--dry-run"]},
                {["supersede", superseding], ["--dry-run"]},
                {["revise", revising], ["--dry-run"]},
       @@ -3234,7 +3257,7 @@ defmodule RecsDb.CLITest do
                    {"since", ["VERSION", "[--as-of VERSION]"]},
                    {"proposals", []},
                    {"proposal", ["TRF-N", "[--file PATH]"]},
       -            {"read", ["CYPHER"]},
       +            {"read", ["CYPHER", "[--all]", "[--as-of STAMP]"]},
                    {"propose", ["FILE", "[--dry-run]"]},
                    {"supersede", ["FILE", "[--dry-run]"]},
                    {"revise", ["FILE", "[--dry-run]"]},
       @@ -3415,7 +3438,7 @@ defmodule RecsDb.CLITest do
                  {args, query} <- [{["since", time], "since=#{asked}"} | for([command | _] = args when command != "read" <- taking_as_of(), do: {args ++ ["--as-of", time], "as_of=#{asked}"})] do
                said = Enum.join(["--json" | args], " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # IO-213: A time given to recs-db
                # IO-182 §0: Exit statuses and streams of recs-db
                assert CLI.run(["--json" | args], fake([], {200, nothing_found(args)})) == {0, JSON.encode!(nothing_found(args)) <> "\n"}, "#{said} ends 0 with the service's answer"
                # UI-126: The reply recs-db gives when it is called wrongly
       diff --git a/service/test/recs_service/cypher_read_test.exs b/service/test/recs_service/cypher_read_test.exs
       new file mode 100644
       index 00000000..94510936
       --- /dev/null
       +++ b/service/test/recs_service/cypher_read_test.exs
       @@ -0,0 +1,126 @@
       +defmodule RecsService.CypherReadTest do
       +  use RecsService.RelateCase, async: false
       +  import Plug.Conn
       +  import Plug.Test
       +
       +  alias RecsService.{Relate, Web}
       +
       +  setup %{conn: conn}, do: seed_bounded_context(conn)
       +
       +  defp asked(ctx, cypher, more) do
       +    conn = conn(:post, "/read", JSON.encode!(Map.put(more, "cypher", cypher))) |> put_req_header("content-type", "application/json")
       +    conn = Web.call(conn, Web.init(writer: ctx.writer, relate: ctx.conn))
       +    {conn.status, JSON.decode!(conn.resp_body)}
       +  end
       +
       +  defp found(ctx, cypher, more \\ %{}) do
       +    {200, %{"rows" => rows}} = asked(ctx, cypher, more)
       +    rows
       +  end
       +
       +  defp use_case(handle, title, cites, more \\ %{}) do
       +    draft("UC", handle, Map.merge(%{"title" => title, "text" => "1. As [[#{hd(cites)}]] gives.", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "As [[#{hd(cites)}]] gives."}], "cites" => for(to <- cites, do: %{"to" => to, "from" => "1"})}, more))
       +  end
       +
       +  defp version(ctx), do: ctx |> found("MATCH (k:Clock) RETURN k.last AS v") |> hd() |> Map.fetch!("v")
       +
       +  defp renewed(ctx) do
       +    rule = draft("BR", "?rule", %{"title" => "Renew a loan"})
       +    standing!(ctx.writer, [rule, use_case("?uc", "Return a book", ["?rule"])])
       +    before = version(ctx)
       +    standing!(ctx.writer, draft("BR", "?new", %{"title" => "Renew a loan", "supersedes" => ["BR-1"]}), moves: [%{"record" => "UC-1", "edge" => %{"rel" => "CITES", "from" => "1", "to" => "BR-1"}, "successor" => "?new"}])
       +    before
       +  end
       +
       +  @renew "MATCH (r:Record {title: 'Renew a loan'}) RETURN r.id AS id ORDER BY id"
       +  @edge "MATCH (u:Record {id: 'UC-1'})-[:HAS_SECTION]->(s)-[:CITES]->(r:Record) RETURN r.id AS id, u.text AS text, s.text AS section"
       +
       +  test "a query that says nothing of status finds the records that stand alone", ctx do
       +    renewed(ctx)
       +    {:ok, _} = propose(ctx.writer, [draft("BR", "?later", %{"title" => "Renew a loan"}), use_case("?uc2", "Lend", ["?later"])])
       +
       +    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, @renew) == [%{"id" => "BR-2"}], "the superseded and the proposed one are left out"
       +    # BR-290: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, "MATCH (s:Section)<-[:HAS_SECTION]-(r) RETURN DISTINCT r.id AS id") == [%{"id" => "UC-1"}], "nor is a section of theirs found"
       +  end
       +
       +  test "a query as of an earlier version finds the records that stood then, with their text and edges as they were", ctx do
       +    before = renewed(ctx)
       +
       +    # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, @renew, %{"as_of" => before}) == [%{"id" => "BR-1"}], "the record since superseded is found, and its successor is not"
       +    # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, @edge, %{"as_of" => before}) == [%{"id" => "BR-1", "text" => "1. As [[BR-1]] gives.", "section" => "As [[BR-1]] gives."}],
       +           "the edge since moved goes where it went, and the text and the section name it"
       +
       +    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, @edge) == [%{"id" => "BR-2", "text" => "1. As [[BR-2]] gives.", "section" => "As [[BR-2]] gives."}], "asked for no version, the edge goes where it goes now"
       +    # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, "MATCH (n) WHERE n:Record OR n:StatusChange AND n.status = 'Superseded' RETURN n.id AS id ORDER BY id", %{"as_of" => before}) == [%{"id" => "BC-99"}, %{"id" => "BR-1"}, %{"id" => "UC-1"}],
       +           "nothing made since is found"
       +    # IO-213 §day: A time given to recs-db
       +    assert found(ctx, @renew, %{"as_of" => "2000-01-01"}) == [], "before the first record, none is found"
       +  end
       +
       +  test "asked for all, a query finds every record, each with its status", ctx do
       +    before = renewed(ctx)
       +    query = "MATCH (r:Record {kind: 'BR'}) RETURN r.id AS id, r.status AS status ORDER BY id"
       +
       +    # BR-290 §3: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, query, %{"all" => true}) == [%{"id" => "BR-1", "status" => "Superseded"}, %{"id" => "BR-2", "status" => "Accepted"}], "both are found, each with its status"
       +    # BR-290 §2, §3: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, query, %{"all" => true, "as_of" => before}) == [%{"id" => "BR-1", "status" => "Accepted"}], "as of a version, each has the status it had"
       +  end
       +
       +  test "a read changes nothing, whatever the query says and whatever it is asked for", ctx do
       +    before = renewed(ctx)
       +    held = fn -> for cypher <- ["MATCH (n) RETURN labels(n) AS l, properties(n) AS p ORDER BY elementId(n)", "MATCH (a)-[e]->(b) RETURN type(e) AS t, properties(e) AS p, elementId(a) AS a, elementId(b) AS b ORDER BY elementId(e)"], do: Relate.query!(ctx.conn, cypher) end
       +    was = held.()
       +
       +    for more <- [%{}, %{"all" => true}, %{"as_of" => before}], cypher <- ["MATCH (r:Record {id: 'BC-99'}) SET r.title = 'x'", "MATCH (n) DETACH DELETE n", "CREATE (:Record {id: 'X'})", "RETRUN 1"] do
       +      asked(ctx, cypher, more)
       +      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
       +      assert held.() == was, "#{cypher}, asked with #{inspect(more)}, leaves the records store as it was"
       +    end
       +  end
       +
       +  test "a query that would delete what it is asked for as of an earlier version leaves the service answering", ctx do
       +    before = renewed(ctx)
       +
       +    for n <- 1..8 do
       +      asked(ctx, "MATCH (n) DETACH DELETE n", %{"as_of" => before})
       +      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
       +      assert found(ctx, @renew) == [%{"id" => "BR-2"}], "the read after deleting query #{n} is answered"
       +    end
       +
       +    # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
       +    assert {:ok, _} = propose(ctx.writer, [draft("BR", "?later"), use_case("?uc2", "Lend", ["?later"])]), "and a proposal is made after them"
       +  end
       +
       +  test "record changes made while reads go on are each made, and each read finds one version of the records", ctx do
       +    before = renewed(ctx)
       +    standing = "MATCH (r:Record {kind: 'BR'}) RETURN count(r) AS n, count(CASE WHEN r.status = 'Accepted' THEN r END) AS standing"
       +
       +    readers =
       +      for more <- [%{}, %{"as_of" => before}, %{}] do
       +        Task.async(fn -> for _ <- 1..15, do: found(ctx, standing, more) end)
       +      end
       +
       +    for n <- 1..5 do
       +      rule = draft("BR", "?rule#{n}", %{"title" => "Rule #{n}"})
       +      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
       +      assert {:ok, %{proposal: made}} = propose(ctx.writer, [rule, use_case("?uc#{n}", "Goal #{n}", ["?rule#{n}"])]), "a proposal sent beside the reads is made"
       +      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
       +      assert {:ok, _} = agree(ctx.writer, made), "a proposal agreed to beside the reads is accepted"
       +    end
       +
       +    for [%{"n" => n, "standing" => standing}] <- readers |> Task.await_many(60_000) |> Enum.concat() do
       +      # BR-290: A read with Cypher finds only records that stand, unless asked for all
       +      assert n == standing and n in 1..6, "each read finds records that stand and no other"
       +    end
       +
       +    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
       +    assert found(ctx, standing) == [%{"n" => 6, "standing" => 6}], "each record change is there after the reads"
       +  end
       +end
       diff --git a/service/test/recs_service/web_test.exs b/service/test/recs_service/web_test.exs
       index 189f3c4c..4435742d 100644
       --- a/service/test/recs_service/web_test.exs
       +++ b/service/test/recs_service/web_test.exs
       @@ -193,7 +193,7 @@ defmodule RecsService.WebTest do
          end
        
          defp read!(ctx, cypher, params \\ %{}) do
       -    assert {200, %{"rows" => rows}} = call(ctx, :post, "/read", %{"cypher" => cypher, "params" => params})
       +    assert {200, %{"rows" => rows}} = call(ctx, :post, "/read", %{"cypher" => cypher, "params" => params, "all" => true})
            rows
          end
        

3. See them fail, for `BR-242: Code is written only after a failing test of it`: `block 3 >$P/run.sh; bash $P/run.sh` gives "3 failures" of 446 in recs-db, and "5 failures" of 53 in the service, each in cypher_read_test.exs.

       (. $P/env.sh; cd recs_db && MIX_ENV=test own_network mix test >$P/out/run 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run)
       (. $P/env.sh; cd service && MIX_ENV=test own_network mix test test/recs_service/web_test.exs test/recs_service/cypher_read_test.exs >$P/out/run-service 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run-service)

4. The code, for `BR-290: A read with Cypher finds only records that stand, unless asked for all`; the two entries of the knowledge base hold what the way rests on: `block 4 >$P/code.patch; git apply -C1 $P/code.patch`. Then `bash $P/run.sh` gives "446 tests, 0 failures", then "53 tests, 0 failures"; the number of tests is higher where a merge brought more.

       diff --git a/docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org b/docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org
       new file mode 100644
       index 00000000..91660db0
       --- /dev/null
       +++ b/docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org
       @@ -0,0 +1,54 @@
       +#+TITLE: Relate closes the connection of a statement that deletes what an earlier one of its transaction made
       +
       +*What it establishes.* In a transaction over Bolt, a statement that deletes a
       +node or an edge an earlier statement of the same transaction made ends Relate
       +1.2.0's thread for that connection: it panics, "update counters are
       +non-negative", and closes the connection with no answer. =relate serve= itself
       +goes on, the transaction is undone, and other connections are served. One
       +statement that makes and deletes is answered as usual, and so is deleting what
       +was there before the transaction, in any order.
       +
       +Boltx 0.0.6 gives the closed connection back as a pair where DBConnection takes
       +a triple, so the process that holds it crashes; more than three in five seconds
       +end the whole pool, and every read after them. A callback that gives
       +=:disconnect= in its place has the process open a new connection, as
       +[[./boltx-0-0-6-gives-back-as-usable-a-connection-relate-ignores-or-closes-after-a-refused-statement.org][Boltx 0.0.6 gives back as usable a connection Relate ignores or closes after a refused statement]]
       +says.
       +
       +*On the sources.* Runs of Relate 1.2.0 on Linux on 2026-12-27, through the
       +service's own =RecsService.Relate=.
       +
       +* Each pair of statements in a transaction of its own, on a store of three nodes and two edges
       +
       +#+begin_src elixir
       +Relate.query!(c, "CREATE (a:A {i:1})-[:E {k:1}]->(b:B {i:1}), (c:C {i:1}), (a)-[:E {k:2}]->(c)")
       +Relate.transaction(c, fn tx -> Enum.each(statements, &Relate.query!(tx, &1)); Relate.rollback(tx, :undone) end)
       +#+end_src
       +
       +| The statements, in order                                                        | The answer |
       +|---------------------------------------------------------------------------------+------------|
       +| =MATCH (:A)-[e:E]->(:B) DELETE e=, =MATCH (b:B) DETACH DELETE b=                | answered   |
       +| =MATCH (a:A), (c:C) CREATE (a)-[:E]->(c)=, =MATCH (c:C) DETACH DELETE c=        | closed     |
       +| =CREATE (n:N)=, =MATCH (n:N) DELETE n=                                          | closed     |
       +| =CREATE (n:N)-[:E]->(m:N) DETACH DELETE n, m=                                   | answered   |
       +| =MATCH (a:A), (c:C) CREATE (a)-[:E]->(c) WITH c DETACH DELETE c=                | answered   |
       +
       +What =relate serve= writes on standard error at each one closed:
       +
       +#+begin_example
       +thread '<unnamed>' panicked at relate/relate/src/binding.rs:62:43:
       +update counters are non-negative: TryFromIntError(())
       +#+end_example
       +
       +* Eight in a row, with the pair given back and with =:disconnect=
       +
       +As the pair, the fifth such transaction is told that the pool is gone:
       +
       +#+begin_example
       +{:error, "{:noproc, {DBConnection.Holder, :checkout, [#PID<0.175.0>, [timeout: 60000, extra_parameters: %{}]]}}"}
       +#+end_example
       +
       +With =:disconnect=, each read between them, and a proposal after them, is
       +answered: the test "a query that would delete what it is asked for as of an
       +earlier version leaves the service answering" of
       +=service/test/recs_service/cypher_read_test.exs=.
       diff --git a/docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org b/docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org
       new file mode 100644
       index 00000000..42c35942
       --- /dev/null
       +++ b/docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org
       @@ -0,0 +1,73 @@
       +#+TITLE: Relate refuses no record change and turns no read beside an open transaction, and writes none of it before its commit
       +
       +*What it establishes.* On a writing =relate serve --bolt= (Relate 1.2.0), a
       +transaction that takes 1,201 of 1,492 records out of the store, and is rolled
       +back, is seen by no one else. While it is open, another read finds all 1,492, and
       +a record change is made and committed, on the same records too: neither waits, and
       +neither is refused. The open transaction goes on finding what it found before the
       +record change. A =kill -9= of =relate serve= while it is open leaves every byte
       +of the store as it was, and one of the Elixir that holds it leaves every record:
       +the store opens again whole. So a query can be run over the standing records
       +alone by taking the others out, and rolling back.
       +
       +It costs 40 to 60 ms on 1,492 records with 23,392 nodes. The other way, a =relate
       +clone= opened by a =relate serve= of its own, which commits the same, takes some
       +3.8 s, and leaves a folder where it is killed.
       +
       +*On the sources.* Runs of Relate 1.2.0 on Linux on 2026-12-27, on clones of this
       +system's records store, through the service's own =RecsService.Relate=, the
       +machine under a load of 25.
       +
       +* Another read and a record change go on beside the open transaction
       +
       +#+begin_src elixir
       +taking = Task.async(fn -> Relate.transaction(c, fn tx ->
       +  Relate.query(tx, "MATCH (r:Record) #{status} WITH r, status WHERE coalesce(status, '') <> 'Accepted' DETACH DELETE r")
       +  send(me, :taken); Process.sleep(2500)
       +  Relate.query(tx, "MATCH (r:Record) RETURN count(r) AS n") |> IO.inspect(label: "in it")
       +  Relate.rollback(tx, :undone) end) end)
       +receive do :taken -> :ok end
       +IO.inspect(Relate.query(c, "MATCH (r:Record) RETURN count(r) AS n"), label: "another read beside")
       +#+end_src
       +
       +#+begin_example
       +another read beside: {:ok, [%{"n" => 1492}]}
       +in it: {:ok, [%{"n" => 291}]}
       +after: {:ok, [%{"n" => 1492}]}
       +#+end_example
       +
       +Three such transactions, each open for 3 s, beside five proposals made and
       +accepted, each two record changes; then each transaction's count before and after
       +them:
       +
       +#+begin_example
       +{:proposed_and_accepted, 378, :ok}
       +{:proposed_and_accepted, 341, :ok}
       +{:proposed_and_accepted, 386, :ok}
       +{:proposed_and_accepted, 309, :ok}
       +{:proposed_and_accepted, 295, :ok}
       +[error: {true, [%{"n" => 291, "t" => 518647}]}, error: {true, [%{"n" => 291, "t" => 518647}]}, error: {true, [%{"n" => 291, "t" => 518647}]}]
       +{:after, [%{"e" => 53455, "n" => 23422}], [%{"n" => 1497, "t" => 3071886}]}
       +#+end_example
       +
       +The numbers are milliseconds; =true= says that the count was the same twice, and
       +=error= is what a rolled back transaction gives.
       +
       +* A kill leaves the store as it was
       +
       +A transaction with the records taken out is held open, and =kill -9= sent to the
       +Elixir that holds it, then, in a second run, to =relate serve=; the files are
       +summed before and after, and the store opened again:
       +
       +#+begin_example
       +{:in_it, [%{"n" => 291, "t" => 518647}]}
       +killed vm
       +{"look", [%{"e" => 53430, "n" => 23392}], [%{"n" => 1492, "t" => 3071861}]}
       +{:in_it, [%{"n" => 291, "t" => 518647}]}
       +killed relate
       +no byte of the store changed
       +{"look", [%{"e" => 53430, "n" => 23392}], [%{"n" => 1492, "t" => 3071861}]}
       +#+end_example
       +
       +After the first kill =relate serve= sees its standard input close and ends by
       +itself, which writes the store's own bookkeeping.
       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index 24100551..009d3cc9 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -24,7 +24,9 @@ defmodule RecsDb.CLI do
            proposal TRF-N [--file PATH]
                                a proposal, its records and retirements by name; with
                                --file, each record's text too, written to PATH
       -    read CYPHER
       +    read CYPHER [--all] [--as-of STAMP]
       +                        what a query finds in the records that stand, or with
       +                        --all in every record, each with its status property
          write (one record change each):
            propose FILE [--dry-run]
                                a proposal file
       @@ -74,7 +76,7 @@ defmodule RecsDb.CLI do
            "since" => [:as_of],
            "proposals" => [],
            "proposal" => [:file],
       -    "read" => [],
       +    "read" => [:all, :as_of],
            "propose" => [:dry_run],
            "supersede" => [:dry_run],
            "revise" => [:dry_run],
       @@ -280,9 +282,11 @@ defmodule RecsDb.CLI do
          end
        
          defp command(["read", cypher], f, http) do
       -    case http.(:post, "/read", %{"cypher" => cypher}) do
       +    # BR-290: A read with Cypher finds only records that stand, unless asked for all
       +    case http.(:post, "/read", Map.new([{"cypher", cypher} | read_q(f)])) do
              {:ok, 200, %{"rows" => rows}} -> {0, JSON.encode!(rows) <> "\n"}
       -      other -> failed(other, f)
       +      # UI-165 §2: The reply recs-db gives to a read with Cypher
       +      other -> failed(other)
            end
          end
        
       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index 5db1aa91..995aad30 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -35,7 +35,7 @@ defmodule RecsService.Reads do
              rows(
                conn,
                """
       -        MATCH (r:Record)-[:EDGE_MOVE]->(m:EdgeMove) WHERE m.at > datetime($p)#{where}
       +        MATCH (r:Record)-[:EDGE_MOVE]->(m:EdgeMove) WHERE m.at > datetime($p) AND r.recorded_at <= datetime($p)#{where}
                RETURN r.id AS record, m {.*, at: toString(m.at)} AS m
                """,
                Map.put(params, :p, p(opts))
       @@ -835,8 +835,11 @@ defmodule RecsService.Reads do
            end
          end
        
       -  def read(conn, cypher, params \\ %{}) do
       +  # BR-290 §1, §2, §3, §4: A read with Cypher finds only records that stand, unless asked for all
       +  # docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org: Relate refuses no record change and turns no read beside an open transaction, and writes none of it before its commit
       +  def read(conn, cypher, params \\ %{}, opts \\ []) do
            case Relate.transaction(conn, fn tx ->
       +           leave_what_stands(tx, opts)
                   Relate.rollback(tx, {:rows, Relate.query!(tx, cypher, params)})
                 end) do
              {:error, {:rows, rows}} -> {:ok, rows}
       @@ -844,4 +847,75 @@ defmodule RecsService.Reads do
              {:error, other} -> {:error, inspect(other)}
            end
          end
       +
       +  # BR-290 §1, §2, §3: A read with Cypher finds only records that stand, unless asked for all
       +  # docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org: Relate closes the connection of a statement that deletes what an earlier one of its transaction made
       +  defp leave_what_stands(tx, opts) do
       +    turned = for {id, moves} <- moves_after(tx, opts, :all), do: stood_then(tx, id, moves, opts)
       +    turned_edges = Enum.flat_map(turned, & &1.edges)
       +    version = %{p: p(opts)}
       +
       +    Relate.query!(tx, "MATCH (r:Record) #{status_of("r", "status")} SET r.status = status", version)
       +
       +    if opts[:as_of] do
       +      Relate.query!(tx, "UNWIND $edges AS was MATCH (src)-[e]->() WHERE elementId(src) = was.src AND elementId(e) = was.e DELETE e", %{edges: turned_edges})
       +      Relate.query!(tx, "MATCH (n:StatusChange|EdgeMove) WHERE n.at > datetime($p) DETACH DELETE n", version)
       +      Relate.query!(tx, "MATCH (q:Proposal) WHERE q.recorded_at > datetime($p) DETACH DELETE q", version)
       +    end
       +
       +    Relate.query!(tx, """
       +    MATCH (r:Record) WHERE #{if opts[:all], do: "r.status IS NULL", else: "coalesce(r.status, '') <> 'Accepted'"}
       +    OPTIONAL MATCH (r)-[:HAS_SECTION|STATUS_CHANGE|EDGE_MOVE]->(held)
       +    DETACH DELETE held, r
       +    """)
       +
       +    for {rel, edges} <- Enum.group_by(turned_edges, & &1["rel"]) do
       +      Relate.query!(
       +        tx,
       +        """
       +        UNWIND $edges AS was
       +        MATCH (src) WHERE elementId(src) = was.src
       +        MATCH (t:Record {id: was.to})
       +        CREATE (src)-[:#{rel} {sections: was.sections}]->(t)
       +        """,
       +        %{edges: edges}
       +      )
       +    end
       +
       +    if turned != [] do
       +      Relate.query!(tx, "UNWIND $records AS was MATCH (r:Record {id: was.id}) SET r += was.said", %{records: for(was <- turned, do: Map.take(was, [:id, :said]))})
       +
       +      Relate.query!(
       +        tx,
       +        "UNWIND $sections AS was MATCH (:Record {id: was.id})-[:HAS_SECTION]->(s:Section {key: was.key}) SET s.text = was.text",
       +        %{sections: Enum.flat_map(turned, & &1.sections)}
       +      )
       +    end
       +  end
       +
       +  # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  defp stood_then(tx, id, moves, opts) do
       +    now = state(tx, id)
       +
       +    edges =
       +      rows(
       +        tx,
       +        """
       +        MATCH (:Record {id: $id})-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record) WHERE type(e) IN $rels
       +        RETURN elementId(src) AS src, elementId(e) AS e, type(e) AS rel, t.id AS to, e.sections AS sections,
       +               CASE WHEN src:Section THEN src.key ELSE null END AS from
       +        """,
       +        %{id: id, rels: @citing}
       +      )
       +
       +    {stood, record} = EdgeMoves.undo(edges, now, moves, p(opts))
       +
       +    %{
       +      id: id,
       +      said: Map.put(record.fields, "text", record.text),
       +      edges: for({edge, was} <- Enum.zip(edges, stood), edge != was, do: was),
       +      sections: for({section, was} <- Enum.zip(now.sections, record.sections), section != was, do: Map.put(was, "id", id))
       +    }
       +  end
        end
       diff --git a/service/lib/recs_service/relate.ex b/service/lib/recs_service/relate.ex
       index 75ebd65a..d08652bf 100644
       --- a/service/lib/recs_service/relate.ex
       +++ b/service/lib/recs_service/relate.ex
       @@ -26,6 +26,10 @@ defmodule RecsService.Relate do
                  refusal = DBConnection.ConnectionError.exception(message: RecsService.Relate.describe(error), severity: :debug)
                  {:disconnect, refusal, state}
        
       +        # docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org: Relate closes the connection of a statement that deletes what an earlier one of its transaction made
       +        {:error, _closed} ->
       +          {:disconnect, DBConnection.ConnectionError.exception(message: "Relate closed the connection", severity: :debug), state}
       +
                answer ->
                  answer
              end
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 94bb1ba0..af4322ea 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -208,8 +208,11 @@ defmodule RecsService.Web do
        
          defp route(conn, "POST", ["read"], o) do
            case conn.body_params do
       -      %{"cypher" => cypher} when is_binary(cypher) ->
       -        case Reads.read(o.relate, cypher, Map.get(conn.body_params, "params", %{})) do
       +      # BR-290: A read with Cypher finds only records that stand, unless asked for all
       +      %{"cypher" => cypher} = asked when is_binary(cypher) ->
       +        as_of = if is_binary(asked["as_of"]), do: Reads.in_utc(o.relate, asked["as_of"])
       +
       +        case Reads.read(o.relate, cypher, Map.get(asked, "params", %{}), as_of: as_of, all: asked["all"] == true) do
                  {:ok, rows} -> reply(conn, 200, %{"rows" => rows})
                  {:error, message} -> reply(conn, 400, %{"error" => message})
                end

5. The whole suite of the service, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` ends each part with "0 failures", in five minutes or more; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- 'docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org' 'docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org' 'recs_db/lib/recs_db/cli.ex' 'recs_db/test/recs_db/cli_test.exs' 'service/lib/recs_service/reads.ex' 'service/lib/recs_service/relate.ex' 'service/lib/recs_service/web.ex' 'service/test/recs_service/cypher_read_test.exs' 'service/test/recs_service/web_test.exs'
       git commit -q -m "A read with Cypher finds the records that stand, or stood at a version, and writes nothing (BR-290, UI-165)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- 'docs/knowledge-base/relate-closes-the-connection-of-a-statement-that-deletes-what-an-earlier-one-of-its-transaction-made.org' 'docs/knowledge-base/relate-refuses-no-record-change-and-turns-no-read-beside-an-open-transaction-and-writes-none-of-it-before-its-commit.org' 'recs_db/lib/recs_db/cli.ex' 'recs_db/test/recs_db/cli_test.exs' 'service/lib/recs_service/reads.ex' 'service/lib/recs_service/relate.ex' 'service/lib/recs_service/web.ex' 'service/test/recs_service/cypher_read_test.exs' 'service/test/recs_service/web_test.exs'
