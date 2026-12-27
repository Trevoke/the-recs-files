---
carried-out: cc22b1141a91ae87195bb797dade21122b8c32db
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-lean-fetched in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

No test downloads Lean: each has the service fetch a small archive of its own from an address on this machine, and every other start of a test has RECS_LEAN_BIN set, which fetches nothing.
1. The tools, with the Lean 4.37.1 that is on this machine already. `block 1 >$P/env.sh` once; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; `(. $P/env.sh; $RECS_LEAN_BIN --version)` says "Lean (version 4.37.1"; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(ls -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       export RECS_LEAN_BIN=$lean

2. The tests, for `UC-274 §1a1, §2f1, §2g, §2g1, §2g1a: Start the records service`, `UI-153: The reply the service gives when it fetches what its binary does not carry`, `UI-154 §4, §14, §15: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails` and `ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/fetch_test.exs test/recs_service/config_test.exs)` gives 36 tests, 8 failures: that of where Lean is, and all of fetch_test.exs but the one where the place is taken.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       def write(path, text):
           open(path, 'x', encoding='utf-8').write(text)

       swap('service/test/support/relate_case.ex', [
       ('''          "HOME" => Path.join(dir, "home")
       ''', '''          "HOME" => Path.join(dir, "home"),
                 "RECS_LEAN_BIN" => RecsService.Config.lean_bin()
       '''),
       ])

       swap('service/test/recs_service/config_test.exs', [
       ('''  test "Lean is in the service's own folder, or where RECS_LEAN_BIN names it" do
           with_env("RECS_LEAN_BIN", nil)
           assert Config.lean_bin() == Path.expand("~/.local/share/the-recs-files/lean/bin/lean"), "Lean is in the service's own folder"
       ''', '''  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         test "Lean is in a folder of the service's own named for its version, or where RECS_LEAN_BIN names it" do
           for unset <- [nil, ""] do
             with_env("RECS_LEAN_BIN", unset)
             assert Config.lean_bin() == Path.expand("~/.local/share/the-recs-files/lean-4.37.1/bin/lean"), "Lean is in a folder named for its version"
           end
       '''),
       ])

       write('service/test/recs_service/fetch_test.exs', r'''# ADR-213: Fetch what the service's binary does not carry at its first start
       defmodule RecsService.FetchTest do
         use RecsService.RelateCase, async: false

         alias RecsService.Fetch

         @fetching "the service is fetching Lean 9.9.9 before it starts: 661 MB"
         @did_not_start "the service did not start: "
         @stand_in "#!/bin/sh\necho 'Lean (version 9.9.9)'\n"

         setup do
           {home, test, packed} = {make_folder!("recs-test-home"), self(), packed()}
           {:ok, listening} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
           {:ok, port} = :inet.port(listening)
           server = start_supervised!({Task, fn -> accept_each(listening, test, packed) end})
           :ok = :gen_tcp.controlling_process(listening, server)
           sha256 = :crypto.hash(:sha256, packed) |> Base.encode16(case: :lower)
           %{home: home, ours: Path.join(home, ".local/share/the-recs-files"), at: "http://127.0.0.1:#{port}", sha256: sha256}
         end

         defp packed do
           folder = make_folder!("recs-test-archive")
           lean = Path.join(folder, "lean-9.9.9-linux")

           for {path, text} <- [{"bin/lean", @stand_in}, {"lib/libleanshared.so", :binary.copy("a shared library\n", 200_000)}] do
             File.mkdir_p!(Path.dirname(Path.join(lean, path)))
             File.write!(Path.join(lean, path), text)
           end

           File.chmod!(Path.join(lean, "bin/lean"), 0o755)
           archive = Path.join(folder, "archive.tar")
           :ok = :erl_tar.create(archive, [{~c"lean-9.9.9-linux", String.to_charlist(lean)}])
           archive |> File.read!() |> :zstd.compress() |> IO.iodata_to_binary()
         end

         defp accept_each(listening, test, packed) do
           {:ok, socket} = :gen_tcp.accept(listening)
           {:ok, asking} = Task.start(fn -> receive do: (:go -> answer(socket, test, packed)) end)
           :ok = :gen_tcp.controlling_process(socket, asking)
           send(asking, :go)
           accept_each(listening, test, packed)
         end

         defp answer(socket, test, packed) do
           {:ok, asked} = :gen_tcp.recv(socket, 0)
           ["GET", path | _] = String.split(asked, " ")
           send(test, {:asked, path})
           whole = "HTTP/1.1 200 OK\r\ncontent-length: #{byte_size(packed)}\r\n\r\n"
           half = binary_part(packed, 0, div(byte_size(packed), 2))

           case path do
             "/lean.tar.zst" -> :gen_tcp.send(socket, "HTTP/1.1 302 Found\r\nlocation: /kept.tar.zst\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")
             "/kept.tar.zst" -> :gen_tcp.send(socket, [whole, packed])
             "/cut-off" -> :gen_tcp.send(socket, [whole, half])
             "/silent" -> :gen_tcp.send(socket, [whole, half]) && :gen_tcp.recv(socket, 0, 60_000)
             _ -> :gen_tcp.send(socket, "HTTP/1.1 404 Not Found\r\ncontent-length: 0\r\n\r\n")
           end

           :gen_tcp.close(socket)
         end

         defp pinned(c, address, sha256 \\ nil) do
           %{name: "Lean 9.9.9", folder: "lean-9.9.9", holds: "bin/lean", address: address, size: 661_235_214, sha256: sha256 || c.sha256}
         end

         # docs/knowledge-base/an-empty-value-in-the-env-of-an-erlang-port-takes-the-variable-out.org: An empty value in the env of an Erlang port takes the variable out
         defp begin_pinning(pinned, home, env \\ %{}) do
           starting = """
           Application.put_env(:recs_service, :lean, #{inspect(pinned, limit: :infinity, printable_limit: :infinity)})
           {:ok, _} = Application.ensure_all_started(:recs_service)
           """

           begin_service(Map.merge(%{"HOME" => home, "RECS_LEAN_BIN" => nil}, env), nil, starting: starting)
         end

         defp said(%{files: {_, err}}), do: File.read!(err)

         defp ends_unstarted!(begun) do
           assert {:exited, %{status: 1, stdout: "", stderr: said}} = await_started(begun), "the start ends with 1 and writes nothing to standard output"
           said
         end

         # UC-274 §2g, §2g1: Start the records service
         # UI-153: The reply the service gives when it fetches what its binary does not carry
         # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
         test "a first start says that it fetches Lean, puts it whole in a folder named for its version and answers, and the next, of another system, asks for nothing", c do
           before = Path.join(c.ours, "lean-9.9.8/bin/lean")
           File.mkdir_p!(Path.dirname(before))
           File.write!(before, "the one before")
           pinned = pinned(c, c.at <> "/lean.tar.zst")

           begun = begin_pinning(pinned, c.home)
           assert {:answering, _} = first = await_started(begun)
           assert said(begun) == @fetching <> "\n", "one line is written to standard error"
           stop_service(first)

           lean = Path.join(c.ours, "lean-9.9.9/bin/lean")
           assert {"Lean (version 9.9.9)\n", 0} = System.cmd(lean, []), "the Lean fetched runs"
           assert File.stat!(Path.join(c.ours, "lean-9.9.9/lib/libleanshared.so")).size == 3_400_000, "each file beside it is whole"
           assert File.read!(before) == "the one before", "the version before is left where it is"
           assert Enum.sort(File.ls!(c.ours)) == ["lean-9.9.8", "lean-9.9.9"], "nothing else is left"

           assert_received {:asked, "/lean.tar.zst"}
           assert_received {:asked, "/kept.tar.zst"}
           begun = begin_pinning(pinned, c.home)
           assert {:answering, _} = second = await_started(begun)
           assert said(begun) == "", "the second start says nothing"
           refute_received {:asked, _}, "the second start asks for nothing"
           stop_service(second)
         end

         # UC-274 §2g1a: Start the records service
         # UI-154 §14: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start that cannot fetch Lean is refused, with the address and why, and leaves nothing of it", c do
           nothing_there = "http://127.0.0.1:#{free_port()}/lean.tar.zst"

           for {address, why} <- [
                 {c.at <> "/no-longer-there", "404 Not Found"},
                 {nothing_there, "connection refused"},
                 {"http://no-such-host.invalid/lean.tar.zst", "no address for no-such-host.invalid"},
                 {c.at <> "/cut-off", "connection reset by peer"}
               ] do
             store = Path.join(make_folder!("recs-test-store-parent"), "store")

             assert ends_unstarted!(begin_pinning(pinned(c, address), c.home, %{"RECS_STORE" => store})) ==
                      "#{@fetching}\n#{@did_not_start}Lean 9.9.9 could not be fetched from #{address}: #{why}\n"

             assert File.ls!(c.ours) == [], "nothing of it is left"
             refute File.exists?(store), "no records store is made"
           end
         end

         # UC-274 §2g1a: Start the records service
         # UI-154 §14: The reply the service gives when a start fails
         test "a start with no folder to put Lean in is refused with the path and why", c do
           File.mkdir_p!(Path.dirname(c.ours))
           File.write!(c.ours, "a file")
           address = c.at <> "/lean.tar.zst"

           assert ends_unstarted!(begin_pinning(pinned(c, address), c.home)) =~
                    ~r/\A#{@fetching}\n#{@did_not_start}Lean 9.9.9 could not be fetched from #{address}: #{c.ours}\/\S+: not a directory\n\z/
         end

         # UC-274 §2g1a: Start the records service
         # UI-154 §15: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start that fetches what does not have the checksum its release carries is refused, and leaves nothing of it", c do
           address = c.at <> "/lean.tar.zst"

           assert ends_unstarted!(begin_pinning(pinned(c, address, String.duplicate("0", 64)), c.home)) ==
                    "#{@fetching}\n#{@did_not_start}Lean 9.9.9, fetched from #{address}, does not have the checksum this release carries\n"

           assert File.ls!(c.ours) == [], "nothing of it is left"
         end

         # UC-274 §2f, §2f1: Start the records service
         test "a start whose place is taken is refused before it fetches anything", c do
           port = free_port()
           {:ok, taken} = :gen_tcp.listen(port, ip: {127, 0, 0, 1}, reuseaddr: true)
           place = "http://127.0.0.1:#{port}"

           assert ends_unstarted!(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{"RECS_PLACE" => place})) ==
                    "#{@did_not_start}#{place} is taken; to name another place, set RECS_PLACE to it\n"

           :gen_tcp.close(taken)
           refute_received {:asked, _}, "nothing is asked for"
         end

         # UC-274 §1a, §1a1: Start the records service
         # UI-154 §4: The reply the service gives when a start fails
         # UI-151 §1: The reply recs-db gives when the service cannot be reached or fails
         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         test "a start stopped as it fetches says that it was stopped first; its place is free while it fetches, and the next start clears what it left, and nothing another start still writes", c do
           begun = begin_pinning(pinned(c, c.at <> "/silent"), c.home)
           assert_receive {:asked, "/silent"}, 20_000
           assert {:error, :econnrefused} = :gen_tcp.connect({127, 0, 0, 1}, begun.http_port, []), "nothing listens at its place"

           other = begin_pinning(pinned(c, c.at <> "/silent"), c.home)
           assert_receive {:asked, "/silent"}, 20_000
           assert wait_until(fn -> length(File.ls!(c.ours)) == 2 end), "each start has a part of its own"
           {_, 0} = System.cmd("kill", ["-KILL", to_string(begun.os_pid)])
           assert os_process_gone?(begun.os_pid)

           assert {:answering, _} = last = await_started(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home))
           stop_service(last)
           assert ["lean-9.9.9", "partial." <> _] = Enum.sort(File.ls!(c.ours)), "the part of the start that was ended is gone, and the other's is there"

           {_, 0} = System.cmd("kill", ["-TERM", to_string(other.os_pid)])
           assert ends_unstarted!(other) == "#{@fetching}\n#{@did_not_start}it was stopped first\n"

           assert {:answering, _} = again = await_started(begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home))
           stop_service(again)
           assert File.ls!(c.ours) == ["lean-9.9.9"], "a start that finds Lean there clears what is left too"
         end

         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         test "of two first starts at once each answers, on one whole Lean", c do
           begun = for _ <- 1..2, do: begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home)

           for service <- Enum.map(begun, &await_started/1) do
             assert match?({:answering, _}, service), "each answers, and does not end with #{inspect(service)}"
             stop_service(service)
           end

           assert File.ls!(c.ours) == ["lean-9.9.9"], "one folder is left, and no part of one"
         end

         # UI-154 §14: The reply the service gives when a start fails
         test "where nothing more comes, the fetching ends", c do
           folder = Path.join(c.ours, "lean-9.9.9")
           address = c.at <> "/silent"

           ExUnit.CaptureIO.capture_io(:stderr, fn ->
             assert_raise ArgumentError, "Lean 9.9.9 could not be fetched from #{address}: connection timed out", fn ->
               Fetch.fetch!(pinned(c, address), folder, silent_for: 300)
             end
           end)

           assert File.ls!(c.ours) == [], "nothing of it is left"
         end
       end
       ''')

3. The code, for the same records and `BR-275: A proposal's data descriptions compile, with those that rest on them`: `block 3 >$P/code.py; python3 $P/code.py`. RecsService.Config holds the release's pin: the version, the address, the size and the checksum. The two entries of docs/knowledge-base/ it cites are there already.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       def write(path, text):
           open(path, 'x', encoding='utf-8').write(text)

       swap('service/mix.exs', [('extra_applications: [:logger],', 'extra_applications: [:logger, :inets, :ssl],')])

       swap('service/lib/recs_service/service.ex', [
       ('''  alias RecsService.Config

         # UC-274 §2, §2f, §2f1, §3: Start the records service
       ''', '''  alias RecsService.{Config, Fetch}

         # UC-274 §2, §2f, §2f1, §2g, §3: Start the records service
       '''),
       ('''    held = hold!(place, ip)
       ''', '''    held = hold!(place, ip)
           held = if lean_there?(), do: held, else: fetch_lean!(held, place, ip)
       '''),
       ('''  # IO-187 §host: The file that names the service's place
       ''', '''  defp lean_there? do
           Config.lean_set?() or (Fetch.remove_left(Config.lean_folder()) == :ok and File.regular?(Config.lean_bin()))
         end

         # UC-274 §2g, §2g1: Start the records service
         defp fetch_lean!(held, place, ip) do
           :ok = :gen_tcp.close(held)
           :ok = Fetch.fetch!(Config.lean(), Config.lean_folder())
           hold!(place, ip)
         end

         # IO-187 §host: The file that names the service's place
       '''),
       ])

       swap('service/lib/recs_service/config.ex', [
       ('''  def lean_bin, do: Path.expand(System.get_env("RECS_LEAN_BIN") || "~/.local/share/the-recs-files/lean/bin/lean")
       ''', '''  # UC-274 §2: Start the records service
         def lean_bin, do: if(lean_set?(), do: Path.expand(System.get_env("RECS_LEAN_BIN")), else: Path.join(lean_folder(), lean().holds))

         def lean_set?, do: System.get_env("RECS_LEAN_BIN", "") != ""

         # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
         # docs/knowledge-base/lean-4-37-1-for-x86-64-linux-is-661-mb-to-download-and-3-3-gb-on-disk.org: Lean 4.37.1 for x86-64 Linux is 661 MB to download and 3.3 GB on disk
         @lean %{
           name: "Lean 4.37.1",
           folder: "lean-4.37.1",
           holds: "bin/lean",
           address: "https://github.com/leanprover/lean4/releases/download/v4.37.1/lean-4.37.1-linux.tar.zst",
           size: 661_235_214,
           sha256: "dd354d8f12414de3ca9c53290c70c38f4272bd6d6c9b659da24fd3438873bea1"
         }

         def lean, do: Application.get_env(:recs_service, :lean, @lean)

         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         def lean_folder, do: Path.expand("~/.local/share/the-recs-files/" <> lean().folder)
       '''),
       ])

       write('service/lib/recs_service/fetch.ex', r'''defmodule RecsService.Fetch do
         @connects_within 30_000
         @silent_for 60_000

         # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
         # UI-153: The reply the service gives when it fetches what its binary does not carry
         def fetch!(%{name: name, address: address} = pinned, folder, opts \\ []) do
           IO.binwrite(:stderr, "the service is fetching #{name} before it starts: #{round(pinned.size / 1_000_000)} MB\n")
           silent_for = Keyword.get(opts, :silent_for, @silent_for)

           case in_part(folder, &whole(pinned, &1, folder, silent_for)) do
             :ok ->
               :ok

             # UI-154 §15: The reply the service gives when a start fails
             {:error, :checksum} ->
               raise ArgumentError, "#{name}, fetched from #{address}, does not have the checksum this release carries"

             # UI-154 §14: The reply the service gives when a start fails
             {:error, why} ->
               raise ArgumentError, "#{name} could not be fetched from #{address}: #{why}"
           end
         end

         defp whole(pinned, part, folder, silent_for) do
           {packed, unpacked} = {Path.join(part, "packed"), Path.join(part, "unpacked")}

           with {:ok, sha256} <- download(pinned.address, packed, silent_for),
                :ok <- if(sha256 == pinned.sha256, do: :ok, else: {:error, :checksum}),
                :ok <- named(File.mkdir(unpacked), unpacked),
                :ok <- unpack(packed, unpacked) do
             put(unpacked, folder, pinned.holds)
           end
         end

         # docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
         defp in_part(folder, fun) do
           name = "partial." <> Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)
           part = Path.join(Path.dirname(folder), name)
           {:ok, held} = hold(name)

           try do
             with :ok <- named(File.mkdir_p(part), part), do: fun.(part)
           after
             File.rm_rf(part)
             :gen_tcp.close(held)
           end
         end

         defp hold(name), do: :gen_tcp.listen(0, ifaddr: {:local, <<0, "recs-service-", name::binary>>})

         # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         # docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
         def remove_left(folder) do
           beside = Path.dirname(folder)

           with {:ok, names} <- File.ls(beside) do
             for "partial." <> _ = name <- names, {:ok, held} <- [hold(name)] do
               File.rm_rf(Path.join(beside, name))
               :gen_tcp.close(held)
             end
           end

           :ok
         end

         defp download(address, packed, silent_for) do
           with {:ok, file} <- named(:file.open(packed, [:write, :raw, :binary]), packed) do
             options = [connect_timeout: @connects_within, ssl: ssl()]

             try do
               {:ok, request} = :httpc.request(:get, {String.to_charlist(address), []}, options, sync: false, stream: {:self, :once}, body_format: :binary)
               take(request, nil, file, packed, :crypto.hash_init(:sha256), silent_for)
             after
               :file.close(file)
             end
           end
         end

         defp take(request, from, file, packed, sha256, silent_for) do
           receive do
             {:http, {^request, :stream_start, _headers, from}} ->
               :httpc.stream_next(from)
               take(request, from, file, packed, sha256, silent_for)

             {:http, {^request, :stream, bytes}} ->
               with :ok <- named(:file.write(file, bytes), packed) do
                 :httpc.stream_next(from)
                 take(request, from, file, packed, :crypto.hash_update(sha256, bytes), silent_for)
               end

             {:http, {^request, :stream_end, _headers}} ->
               {:ok, sha256 |> :crypto.hash_final() |> Base.encode16(case: :lower)}

             {:http, {^request, {:error, cause}}} ->
               {:error, why(cause)}

             {:http, {^request, {{_, status, phrase}, _headers, _body}}} ->
               {:error, "#{status} #{phrase}"}
           after
             silent_for ->
               :httpc.cancel_request(request)
               {:error, why(:etimedout)}
           end
         end

         # docs/knowledge-base/httpc-looks-for-the-systems-certificates-at-each-request-http-too-and-raises-where-there-are-none-unless-it-is-given-ssl-options.org: httpc looks for the system's certificates at each request, http too, and raises where there are none, unless it is given ssl options
         defp ssl do
           :httpc.ssl_verify_host_options(true)
         rescue
           _ -> [verify: :verify_peer, cacerts: []]
         end

         # UI-154 §14: The reply the service gives when a start fails
         defp why({:failed_connect, [{:to_address, {host, _}}, {_, _, :nxdomain} | _]}), do: "no address for #{host}"
         defp why({:failed_connect, [_, {_, _, cause} | _]}), do: why(cause)
         defp why({:tls_alert, {_, said}}), do: said |> to_string() |> String.replace(~r/\s+/, " ") |> String.trim()
         defp why(:timeout), do: why(:etimedout)
         defp why(cause) when cause in [:closed, :socket_closed_remotely, {:shutdown, :server_closed}], do: why(:econnreset)
         defp why(cause) when is_atom(cause), do: to_string(:inet.format_error(cause))
         defp why(cause), do: inspect(cause)

         # docs/knowledge-base/erlang-otp-28s-zstd-and-erl-tar-unpack-leans-661-mb-archive-as-tar-does-in-under-500-mb-of-memory-where-each-file-is-gathered-in-one-binary.org: Erlang/OTP 28's zstd and erl_tar unpack Lean's 661 MB archive as tar does, in under 500 MB of memory where each file is gathered in one binary
         defp unpack(packed, unpacked) do
           with {:ok, file} <- named(:file.open(packed, [:read, :raw, :binary]), packed) do
             {:ok, context} = :zstd.context(:decompress)
             Process.put(__MODULE__, {0, ""})
             {:ok, tar} = :erl_tar.init({file, context}, :read, &answer/2)

             try do
               with {:error, cause} <- :erl_tar.extract(tar, cwd: String.to_charlist(unpacked)), do: {:error, to_string(:erl_tar.format_error(cause))}
             after
               Process.delete(__MODULE__)
               :file.close(file)
             end
           end
         end

         defp answer(:read2, {from, size}), do: read(from, size)
         defp answer(:position, {_from, {:cur, 0}}), do: {:ok, elem(Process.get(__MODULE__), 0)}

         defp answer(:position, {from, to}) do
           {at, _} = Process.get(__MODULE__)
           with {:ok, _} <- read(from, to - at), do: answer(:position, {from, {:cur, 0}})
         end

         defp read(from, size) do
           {at, held} = Process.get(__MODULE__)

           case gather(from, size, held) do
             {:error, _} = refused ->
               refused

             "" when size > 0 ->
               :eof

             held ->
               size = min(size, byte_size(held))
               <<given::binary-size(^size), left::binary>> = held
               Process.put(__MODULE__, {at + size, :binary.copy(left)})
               {:ok, given}
           end
         end

         defp gather(_from, size, held) when byte_size(held) >= size, do: held

         defp gather({file, context} = from, size, held) do
           case :file.read(file, 65_536) do
             {:ok, bytes} -> gather(from, size, decompress(context, bytes, held))
             :eof -> held
             refused -> refused
           end
         end

         defp decompress(context, bytes, held) do
           case :zstd.stream(context, bytes) do
             {:continue, more} -> held <> more
             {:continue, left, more} -> decompress(context, IO.iodata_to_binary(left), held <> more)
           end
         end

         defp put(unpacked, folder, holds) do
           with {:ok, [one]} <- File.ls(unpacked),
                {:error, cause} <- File.rename(Path.join(unpacked, one), folder) do
             if File.regular?(Path.join(folder, holds)), do: :ok, else: named({:error, cause}, folder)
           end
         end

         defp named({:error, cause}, path), do: {:error, "#{path}: #{:file.format_error(cause)}"}
         defp named(done, _path), do: done
       end
       ''')

4. See the command of step 2 give 36 tests, 0 failures, and the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing. Where a file step 2 or 3 edits had changed since this plan was written, its sum differs, and that is no fault.

       d2fb406d4d23cdfc1af0ee2f62e0829e4e9e5652dd5c23e803f7d0bb6941dbc0  service/lib/recs_service/fetch.ex
       f6ad8ebe0558f2163723fce5604fc6ef43ee78847fe2e0584e74e2b7f461430f  service/lib/recs_service/config.ex
       21b3ee83ac0940e8795ce508dbdb93d2e42d33b079e35e232e1d8c2c68bcb64b  service/lib/recs_service/service.ex
       4246a73e7ef1fddf38ad524d3acdfe0a0c11b4ef80dec76b7962c29fd5c8a97b  service/mix.exs
       274828eaf1c4bd84b0ea569fb2db236d345d36f783fc18b0ede1bfc30e42e5d3  service/test/recs_service/fetch_test.exs
       02e190ebafdd17286cf83e1b2a57850b204582ecfe55a6552913de088c445fce  service/test/recs_service/config_test.exs
       511757626a05eb77e9ce1d8808a9a1aca1ce7a469dece6691e7a7dc143be56fb  service/test/support/relate_case.ex

5. The whole suites, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "801 tests, 0 failures (6 excluded)" and twice "36 tests, 0 failures (36 excluded)", in some minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure. Then `(. $P/env.sh; cd recs_db && own_network mix test)` gives 426 tests, 0 failures (11 excluded).

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^  [0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- service/lib/recs_service/fetch.ex service/test/recs_service/fetch_test.exs
       git commit -q -m "service: the first start fetches the Lean its release pins, checks it and puts it in the service's folder, and is refused where it cannot (ADR-213, UC-274, UI-153, UI-154)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- service/lib/recs_service/fetch.ex service/lib/recs_service/config.ex service/lib/recs_service/service.ex service/mix.exs service/test/recs_service/fetch_test.exs service/test/recs_service/config_test.exs service/test/support/relate_case.ex
