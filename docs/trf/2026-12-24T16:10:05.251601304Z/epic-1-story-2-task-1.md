---
carried-out: 6ca6628b73f0e20f1ca4b9c7f615f059a208819d
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is outside any copy of the repository.

1. Add three entries to docs/knowledge-base/, which the tests' support cites from step 4 on, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`. Run each entry's command from service/, with its script in a scratch folder $S; the ports of the first and the inodes of the last differ from run to run, and the output kept is that of your run:

   docs/knowledge-base/linux-hands-out-by-itself-only-the-ports-of-ip-local-port-range-to-a-listener-on-port-0-and-to-an-outgoing-connection.org:

       #+TITLE: Linux hands out by itself only the ports of ip_local_port_range, to a listener on port 0 and to an outgoing connection

       *What it establishes.* Where a program listens on port 0, or connects without
       naming a port of its own, Linux gives it one from the range
       =/proc/sys/net/ipv4/ip_local_port_range= holds, its two ends included. A port
       below that range is taken only by a program that names it. The range is 32768 to
       60999 on the machine of the run.

       *On the sources.* A run on Linux 7.3.7 on 2026-12-24, Elixir 1.19.5 on Erlang/OTP
       28.3, from =service/=, with the script in a scratch folder $S.
       The second command runs the script in a network of its own, by =unshare=, whose
       range is narrowed to ten ports: each port given is one of them.
       =proc_sys_net_ipv4(5)= says the same of the range.

       =ports.exs=:

       #+begin_src elixir
       listeners = for _ <- 1..4, do: elem(:gen_tcp.listen(0, []), 1)
       {:ok, _} = :gen_tcp.listen(20_000, [])
       connections = for _ <- 1..4, do: elem(:gen_tcp.connect({127, 0, 0, 1}, 20_000, []), 1)
       ports = fn sockets -> Enum.sort(for socket <- sockets, do: elem(:inet.port(socket), 1)) end
       IO.inspect(ports.(listeners), label: "listeners on port 0")
       IO.inspect(ports.(connections), label: "outgoing connections")
       #+end_src

       #+begin_src sh
       cat /proc/sys/net/ipv4/ip_local_port_range
       unshare -rn sh -c 'ip link set lo up; echo "40000 40009" >/proc/sys/net/ipv4/ip_local_port_range; elixir $S/ports.exs'
       #+end_src

       #+begin_example
       32768	60999
       listeners on port 0: [40003, 40005, 40007, 40009]
       outgoing connections: [40000, 40002, 40004, 40008]
       #+end_example

   docs/knowledge-base/a-socket-bound-without-so-reuseaddr-and-given-it-then-keeps-its-port-from-a-bind-without-it-and-leaves-it-to-a-listener-that-has-it.org:

       #+TITLE: A socket bound without SO_REUSEADDR and given it then keeps its port from a bind without it, and leaves it to a listener that has it

       *What it establishes.* On Linux, a socket bound to a port without SO_REUSEADDR gets
       it only where no other socket has it, so of two programs that try one port, one
       alone is given it. Given SO_REUSEADDR once it is bound, and never listening, the
       socket keeps the port: another bind without SO_REUSEADDR is refused, and a
       connection to the port too, but one listener that has SO_REUSEADDR takes the
       port beside it. Bandit's listener has it
       (=deps/thousand_island/lib/thousand_island/transports/tcp.ex=). Erlang closes the socket as the
       process that opened it ends, and the port is free again.

       *On the sources.* A run on Linux 7.3.7 on 2026-12-24, Elixir 1.19.5 on Erlang/OTP
       28.3, from =service/=, with the script in a scratch folder $S.

       =hold.exs=:

       #+begin_src elixir
       test = self()

       holder =
         spawn(fn ->
           {:ok, held} = :socket.open(:inet, :stream, :tcp)
           :ok = :socket.bind(held, %{family: :inet, addr: {127, 0, 0, 1}, port: 20_000})
           send(test, :bound)
           receive do: (:set -> :ok = :socket.setopt(held, {:socket, :reuseaddr}, true))
           send(test, :set)
           receive do: (:end -> :ok)
         end)

       listen = fn options ->
         with {:ok, socket} <- :gen_tcp.listen(20_000, [ip: {127, 0, 0, 1}] ++ options), do: {:ok, :gen_tcp.close(socket)}
       end

       receive do: (:bound -> IO.inspect(listen.(reuseaddr: true), label: "a listener with it, the socket without it"))
       send(holder, :set)
       receive do: (:set -> IO.inspect(listen.([]), label: "a listener without it, the socket with it"))
       IO.inspect(:gen_tcp.connect({127, 0, 0, 1}, 20_000, []), label: "a connection")
       IO.inspect(listen.(reuseaddr: true), label: "a listener with it, the socket with it")
       {:ok, listener} = :gen_tcp.listen(20_000, ip: {127, 0, 0, 1}, reuseaddr: true)
       IO.inspect(listen.(reuseaddr: true), label: "a second listener with it, beside the first")
       :gen_tcp.close(listener)
       send(holder, :end)
       Process.sleep(100)
       IO.inspect(listen.([]), label: "a listener without it, once the socket's process ended")
       #+end_src

       #+begin_src sh
       elixir $S/hold.exs
       #+end_src

       #+begin_example
       a listener with it, the socket without it: {:error, :eaddrinuse}
       a listener without it, the socket with it: {:error, :eaddrinuse}
       a connection: {:error, :econnrefused}
       a listener with it, the socket with it: {:ok, :ok}
       a second listener with it, beside the first: {:error, :eaddrinuse}
       a listener without it, once the socket's process ended: {:ok, :ok}
       #+end_example

   docs/knowledge-base/the-inode-in-a-listeners-line-of-proc-net-tcp-is-the-one-a-file-descriptor-of-its-process-leads-to-which-tells-whether-a-process-listens-at-a-port.org:

       #+TITLE: The inode in a listener's line of /proc/net/tcp is the one a file descriptor of its process leads to, which tells whether a process listens at a port

       *What it establishes.* On Linux, =/proc/net/tcp= has a line for each IPv4 socket.
       Its second field is the address and port in hexadecimal, 127.0.0.1 as 0100007F
       on a little-endian machine; its fourth is the state, 0A for one that listens; its
       tenth is the socket's inode. The process that holds the socket has a link in
       =/proc/PID/fd/= to =socket:[inode]=, which the user who runs it can read. So
       whether a process listens at a port is read from files, with no program run.

       *On the sources.* A run on Linux 7.3.7 on 2026-12-24, Elixir 1.19.5 on Erlang/OTP
       28.3, from =service/=, with the script in a scratch folder $S.
       Two of the three links are of sockets Erlang opened for itself.
       =proc_pid_fd(5)= says the same of the link.

       =owner.exs=:

       #+begin_src elixir
       {:ok, _} = :gen_tcp.listen(20_001, ip: {127, 0, 0, 1})
       lines = "/proc/net/tcp" |> File.read!() |> String.split("\n") |> Enum.map(&String.split/1)
       [[_, address, _, state, _, _, _, _, _, inode | _]] = Enum.filter(lines, &match?([_, "0100007F:4E21", _, "0A" | _], &1))
       IO.inspect({address, state, inode})
       descriptors = "/proc/#{System.pid()}/fd"
       IO.inspect(for name <- File.ls!(descriptors), {:ok, "socket:[" <> _ = link} <- [File.read_link(Path.join(descriptors, name))], do: link)
       #+end_src

       #+begin_src sh
       elixir $S/owner.exs
       #+end_src

       #+begin_example
       {"0100007F:4E21", "0A", "1497740694"}
       ["socket:[1497742420]", "socket:[1497740687]", "socket:[1497740694]"]
       #+end_example

2. In service/test/recs_service/start_test.exs, have what listens at the port in use answer as an HTTP server does, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`. Right after listening!, which it uses, add:

         defp answering!(port) do
           listening = listening!(port)
           start_supervised!({Task, fn -> answer_each(listening) end})
         end

         defp answer_each(listening) do
           with {:ok, socket} <- :gen_tcp.accept(listening) do
             :gen_tcp.recv(socket, 0, 1_000)
             :gen_tcp.send(socket, "HTTP/1.1 200 OK\r\ncontent-length: 0\r\n\r\n")
             :gen_tcp.close(socket)
             answer_each(listening)
           end
         end

   and in the test "an HTTP port in use is refused as cannot bind its address, address already in use", put `answering!(port)` in place of `listening!(port)`. Its name, its citations and its assertion stay, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`; the citation of UI-137 moves with task 4.
3. See it fail, for `BR-242: Code is written only after a failing test of it`. From service/, after `mix deps.get`, which leaves mix.lock as it is:

       RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test test/recs_service/start_test.exs:$(grep -n 'test "an HTTP port in use' test/recs_service/start_test.exs | cut -d: -f1)

   1 test, 1 failure, in under a second: "the service did not end its start: {:answering, …}", as the tests take the answer of what listens there for the service's.
   Then see the rest of step 4 fail, by a test kept in no commit, from inference 100. Write service/test/recs_service/support_scratch_test.exs:

       defmodule RecsService.SupportScratchTest do
         use RecsService.RelateCase, async: false

         test "a free port is one the machine hands to nobody, and is kept for a service" do
           [first | _] = File.read!("/proc/sys/net/ipv4/ip_local_port_range") |> String.split()
           ports = for _ <- 1..200, do: free_port()

           assert Enum.max(ports) < String.to_integer(first), "each port is below those the machine hands"
           assert Enum.min(ports) > 4791, "each port is above 4790 and 4791"
           assert Enum.uniq(ports) == ports, "no port is given twice"

           for port <- ports do
             assert {:error, :eaddrinuse} = :gen_tcp.listen(port, ip: {127, 0, 0, 1})
             assert {:ok, _} = :gen_tcp.listen(port, ip: {127, 0, 0, 1}, reuseaddr: true)
           end
         end

         test "a start is given RECS_PLACE beside RECS_PORT, of one port" do
           port = free_port()

           for {env, given} <- [{%{}, nil}, {%{"RECS_PORT" => "#{port}"}, port}] do
             {:answering, %{http_port: answered, service: {{os_pid, _}, _}}} = service = run_service(env)
             named = for "RECS_P" <> _ = set <- String.split(File.read!("/proc/#{os_pid}/environ"), "\0"), do: set
             stop_service(service)

             assert given in [nil, answered]
             assert Enum.sort(named) == ["RECS_PLACE=http://127.0.0.1:#{answered}", "RECS_PORT=#{answered}"]
           end
         end
       end

   `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test test/recs_service/support_scratch_test.exs`, from service/, gives 2 tests, 2 failures: the first with "each port is below those the machine hands", the second as RECS_PORT alone is given.
4. Change service/test/support/relate_case.ex, for `BR-239: A test uses the tests' own fixtures and setup before adding its own` and, as what the tests of the place rest on, `BR-234: Work no end user sees comes before the work the end user sees that rests on it`:
   - begin_service gives RECS_PORT and RECS_PLACE, both of one port, the one the test names in RECS_PORT or else a free one. Its opening, down to the line before `File.mkdir_p!(env["HOME"])`, becomes the following, and the line that set http_port after the Map.merge is gone:

         def begin_service(env \\ %{}, folder \\ nil, opts \\ []) do
           dir = make_folder!("recs-test-service")
           http_port = with {port, ""} when port in 1..65535 <- Integer.parse(env["RECS_PORT"] || ""), do: port, else: (_ -> free_port())

           env =
             Map.merge(
               %{
                 "RECS_STORE" => Path.join(dir, "store"),
                 "RECS_RELATE_BIN" => RecsService.Config.relate_bin(),
                 "RECS_PORT" => "#{http_port}",
                 "RECS_PLACE" => "http://127.0.0.1:#{http_port}",
                 "HOME" => Path.join(dir, "home")
               },
               env
             )

   - in await_service, `answers?(http_port) ->` becomes `listens?(service, http_port) and answers?(http_port) ->`, and right above `defp answers?(port) do` comes the function below. The process begin_service starts is the one that listens, as /bin/sh and erl each give it over by exec; one it starts in turn, as relate serve, is not taken for the service:

         # docs/knowledge-base/the-inode-in-a-listeners-line-of-proc-net-tcp-is-the-one-a-file-descriptor-of-its-process-leads-to-which-tells-whether-a-process-listens-at-a-port.org: The inode in a listener's line of /proc/net/tcp is the one a file descriptor of its process leads to, which tells whether a process listens at a port
         defp listens?({{os_pid, _}, _}, port) do
           descriptors = "/proc/#{os_pid}/fd"

           with inode when inode != nil <- listener_inode(port),
                {:ok, names} <- File.ls(descriptors) do
             Enum.any?(names, &(File.read_link(Path.join(descriptors, &1)) == {:ok, "socket:[#{inode}]"}))
           else
             _ -> false
           end
         end

         defp listener_inode(port) do
           address = "0100007F:" <> String.pad_leading(Integer.to_string(port, 16), 4, "0")

           Enum.find_value(String.split(File.read!("/proc/net/tcp"), "\n"), fn line ->
             case String.split(line) do
               [_, ^address, _, "0A", _, _, _, _, _, inode | _] -> inode
               _ -> nil
             end
           end)
         end

   - free_port draws from 10000, above 4790 and 4791, up to the port before the first the machine hands out, and keeps the port from any other free_port, of the same suite or another, until the test's process ends:

         # docs/knowledge-base/linux-hands-out-by-itself-only-the-ports-of-ip-local-port-range-to-a-listener-on-port-0-and-to-an-outgoing-connection.org: Linux hands out by itself only the ports of ip_local_port_range, to a listener on port 0 and to an outgoing connection
         # docs/knowledge-base/a-socket-bound-without-so-reuseaddr-and-given-it-then-keeps-its-port-from-a-bind-without-it-and-leaves-it-to-a-listener-that-has-it.org: A socket bound without SO_REUSEADDR and given it then keeps its port from a bind without it, and leaves it to a listener that has it
         def free_port do
           [first_handed_out | _] = String.split(File.read!("/proc/sys/net/ipv4/ip_local_port_range"))
           port = Enum.random(10_000..(String.to_integer(first_handed_out) - 1)//1)
           {:ok, socket} = :socket.open(:inet, :stream, :tcp)

           case :socket.bind(socket, %{family: :inet, addr: {127, 0, 0, 1}, port: port}) do
             :ok ->
               :ok = :socket.setopt(socket, {:socket, :reuseaddr}, true)
               port

             {:error, :eaddrinuse} ->
               :socket.close(socket)
               free_port()
           end
         end

   In start_test.exs, listening! has to take a port kept so, and becomes:

         # docs/knowledge-base/a-socket-bound-without-so-reuseaddr-and-given-it-then-keeps-its-port-from-a-bind-without-it-and-leaves-it-to-a-listener-that-has-it.org: A socket bound without SO_REUSEADDR and given it then keeps its port from a bind without it, and leaves it to a listener that has it
         defp listening!(port) do
           {:ok, socket} = :gen_tcp.listen(port, [:binary, active: false, reuseaddr: true, ip: {127, 0, 0, 1}])
           on_exit(fn -> :gen_tcp.close(socket) end)
           socket
         end

5. See them pass, from service/, by the two commands of step 3: 1 test, 0 failures, then 2 tests, 0 failures. Then `rm test/recs_service/support_scratch_test.exs`.
6. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 7 and a half minutes: 803 tests, 0 failures, as before the task;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more. No process and no recs-test-* folder of a test is left.
7. Show that nothing else changed, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: `git status --short` names the three entries, start_test.exs and relate_case.ex alone; `git diff --shortstat -- service` gives 2 files changed, 59 insertions(+), 9 deletions(-); and `git diff -- service/test/recs_service/start_test.exs` removes two lines, the listen of listening! and the test's `listening!(port)`.
8. Commit the 5 files, each staged by its name, `git status --short` empty after, with this message above the attribution lines your session gives you:

       tests: an answer is the service's only where the process started listens at the port

       free_port draws below the ports the machine hands out and keeps the port
       until the test ends, and each start is given RECS_PLACE beside RECS_PORT.

       BR-239: A test uses the tests' own fixtures and setup before adding its own
       BR-234: Work no end user sees comes before the work the end user sees that rests on it
