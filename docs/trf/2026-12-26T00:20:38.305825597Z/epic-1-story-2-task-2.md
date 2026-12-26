---
carried-out: 960290708ddc1730402104acb7d5cc5f2c91cb65
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-gaps-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-1-story-2-task-2.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-cannot-come-back-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The tests, in service/test/recs_service/start_test.exs, for `UI-143: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails`, `UI-145: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back` and `BR-263: A running service that cannot come back ends, and says why`; from inference 260. `difference 1 | git apply` adds two tests, of a relate serve that says that it listens and then answers no connection: at a start, and each time a running service whose relate serve was killed starts it again.

       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 217116f..658879c 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -111,6 +111,14 @@ defmodule RecsService.StartTest do
                     @did_not_start <> "relate binary not found: " <> path
          end
        
       +  # UI-143: The reply the service gives when a start fails
       +  # IO-185 §1: Exit status and stream of a start that fails
       +  test "a relate serve that says it listens and answers no connection is refused as one that did not answer" do
       +    relate = relate_away_at!(Path.join(make_folder!("recs-test-listens"), "away"), listens_and_answers_nothing())
       +
       +    assert assert_refused(run_service(%{"RECS_RELATE_BIN" => relate})) == @did_not_start <> "relate serve did not answer"
       +  end
       +
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a relate binary that says nothing is refused as one that did not answer, and its process is gone" do
       @@ -945,6 +953,9 @@ defmodule RecsService.StartTest do
            relate
          end
        
       +  defp listens_and_answers_nothing,
       +    do: "echo 'serve: Bolt listening on bolt://127.0.0.1:#{free_port()} (auth: none)' && exec cat"
       +
          defp loses_its_relate_serve!(%{http_port: port}, store, away) do
            File.write!(away, "")
            assert [serve] = relate_serves(store), "one relate serve runs on the service's records store"
       @@ -1021,6 +1032,23 @@ defmodule RecsService.StartTest do
            assert assert_ended_as_it_cannot_come_back(begun) == "the service ended: a cause of its own"
          end
        
       +  # BR-263: A running service that cannot come back ends, and says why
       +  # UI-145: The reply a running service gives when it cannot come back
       +  # IO-189 §1: Exit status and stream of a running service that cannot come back
       +  test "a service whose relate serve is killed, and answers no connection each time it is started again, ends and says that it did not answer", %{store: store, writer: writer} do
       +    store_with_rule!(store, writer)
       +    folder = make_folder!("recs-test-relate")
       +    {away, silent} = {Path.join(folder, "away"), Path.join(folder, "silent")}
       +    begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_away_at!(away, "[ -e '#{silent}' ] && #{listens_and_answers_nothing()}")})
       +    assert {:answering, _} = await_started(begun)
       +
       +    File.write!(silent, "")
       +    loses_its_relate_serve!(begun, store, away)
       +    File.rm!(away)
       +
       +    assert assert_ended_as_it_cannot_come_back(begun) == "the service ended: relate serve did not answer"
       +  end
       +
          # UI-145: The reply a running service gives when it cannot come back
          test "a relate serve that ended is said with its exit status, and nothing of what it wrote" do
            assert Start.reason({:relate_serve_exited, 137, "serve: Bolt listening on bolt://127.0.0.1:4000 (auth: none)\n"}) ==

2. See them fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `(cd service && own_network mix test test/recs_service/start_test.exs)`, two to four minutes, in the background, waiting for its end, gives 63 tests, 2 failures, the two new ones, each of whose left ends in "You can address this by:".
3. The code, for `UI-143: The reply the service gives when a start fails` and `UI-145: The reply a running service gives when it cannot come back`; from inferences 260 and 261; and what it rests on, in a new heading of docs/knowledge-base/. `difference 3 | git apply`: start.ex has the words of a relate serve that did not answer for what db_connection says where a statement got no connection.

       diff --git a/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org b/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org
       new file mode 100644
       index 0000000..5d76ee3
       --- /dev/null
       +++ b/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org
       @@ -0,0 +1,42 @@
       +#+TITLE: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
       +
       +*What it establishes.* A statement sent through a pool of db_connection's whose
       +server takes no connection is given up after some seconds, with a
       +=DBConnection.ConnectionError= whose reason is =:queue_timeout=. Its message
       +begins =connection not available and request was dropped from queue=, runs over
       +several lines, and gives no cause: its first line ends in =You can address this
       +by:=. A statement that waits too long for a connection of a pool that is busy
       +is given up by the same function, with the same words, so neither the reason nor
       +the message tells the two apart; what tells them apart is that, as the service
       +starts, nothing else uses the pool.
       +
       +*On the sources.* =drop/2= of =lib/db_connection/connection_pool.ex= in
       +db_connection 2.6.0, the version =service/mix.lock= names, makes the message;
       +=lib/db_connection/ownership/proxy.ex= makes one that begins the same, for a
       +pool of =DBConnection.Ownership=, which the service does not use. A run on 2026-12-26, with boltx 0.0.6, Elixir 1.19.5
       +on Erlang/OTP 28.3, from =service/= by =mix run --no-start silent.exs=:
       +
       +#+begin_src elixir
       +{:ok, _} = Application.ensure_all_started(:boltx)
       +Logger.configure(level: :none)
       +{:ok, socket} = :gen_tcp.listen(0, ip: {127, 0, 0, 1})
       +{:ok, port} = :inet.port(socket)
       +:ok = :gen_tcp.close(socket)
       +{:ok, conn} = DBConnection.start_link(Boltx.Connection, uri: "bolt://127.0.0.1:#{port}", auth: [username: "neo4j", password: "none"], pool_size: 2)
       +{:error, error} = Boltx.query(conn, "RETURN 1")
       +IO.inspect({error.__struct__, error.reason})
       +IO.puts(error.message)
       +#+end_src
       +
       +#+begin_example
       +{DBConnection.ConnectionError, :queue_timeout}
       +connection not available and request was dropped from queue after 2997ms. This means requests are coming in and your connection pool cannot serve them fast enough. You can address this by:
       +
       +  1. Ensuring your database is available and that you can connect to it
       +  2. Tracking down slow queries and making sure they are running fast enough
       +  3. Increasing the pool_size (although this increases resource consumption)
       +  4. Allowing requests to wait longer by increasing :queue_target and :queue_interval
       +
       +See DBConnection.start_link/2 for more information
       +
       +#+end_example
       diff --git a/service/lib/recs_service/start.ex b/service/lib/recs_service/start.ex
       index 8f042ba..449dc26 100644
       --- a/service/lib/recs_service/start.ex
       +++ b/service/lib/recs_service/start.ex
       @@ -119,6 +119,10 @@ defmodule RecsService.Start do
        
          defp relate_reason(output), do: RecsService.RelateProcess.cause(output) || "relate serve did not answer"
        
       +  # UI-143: The reply the service gives when a start fails
       +  # UI-145: The reply a running service gives when it cannot come back
       +  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
       +  defp first_line("connection not available and request was dropped from queue" <> _), do: "relate serve did not answer"
          defp first_line(text), do: text |> String.split("\n") |> Enum.find(&(String.trim(&1) != ""))
        
          defp inspected(term), do: term |> inspect(width: :infinity) |> String.replace(~r/\s*\n\s*/, " ")

   The command of step 2 gives 63 tests, 0 failures.
4. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)`, 415 tests, 0 failures, and `(cd service && own_network mix test)`, about 11 minutes, in the background, waiting for its end: 846 tests, 0 failures.
5. `git status --short` names the three files of steps 1 and 3, and nothing else but service/deps, where it is not ignored. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: a relate serve that answers no connection is said to have not answered (UI-143, UI-145)
