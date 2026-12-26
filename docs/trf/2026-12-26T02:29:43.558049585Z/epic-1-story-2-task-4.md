---
carried-out: e8aa3f407b4dd37680e273a56d15e85210e03301
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-2-task-4.md
       mkdir -p $P/home $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

Relate's license, its notices and the checksums of its v1.2.0 release are in packaging/relate/ already.

1. The tests, in service/test/, for `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`, `ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary`, `UC-249 §1a, §1a1: Start the records service`, `UI-143: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 336 to 339. `difference 1 | git apply` adds binary_test.exs, run only where RECS_SERVICE_BINARY names a binary, and support/test_binary.ex, which gives it a PATH of eleven programs and nothing of Erlang's or Relate's; begin_service in support/relate_case.ex starts that binary where one is named.

       diff --git a/service/test/recs_service/binary_test.exs b/service/test/recs_service/binary_test.exs
       new file mode 100644
       index 0000000..8cfbfef
       --- /dev/null
       +++ b/service/test/recs_service/binary_test.exs
       @@ -0,0 +1,129 @@
       +defmodule RecsService.BinaryTest do
       +  use ExUnit.Case, async: false
       +
       +  import RecsService.RelateCase
       +  alias RecsService.TestBinary
       +
       +  @moduletag :binary
       +
       +  @did_not_start "the service did not start: "
       +
       +  defp ended!(%{port: port, files: {out, err}}) do
       +    assert_receive {^port, {:exit_status, status}}, 20_000
       +    {status, File.read!(out), File.read!(err)}
       +  end
       +
       +  defp signal(name, os_pid), do: {_, 0} = System.cmd("kill", ["-" <> name, to_string(os_pid)])
       +
       +  defp holding(folder, tool) do
       +    held = Path.join(folder, "held")
       +
       +    File.write!(Path.join(folder, tool), """
       +    #!/bin/sh
       +    : >"#{held}"
       +    tries=0
       +    until [ -e "#{folder}/goes-on" ] || [ $tries = 1200 ]; do tries=$((tries + 1)); #{System.find_executable("sleep")} 0.05; done
       +    exec "#{System.find_executable(tool)}" "$@"
       +    """)
       +
       +    File.chmod!(Path.join(folder, tool), 0o755)
       +    held
       +  end
       +
       +  # UC-249 §4: Start the records service
       +  test "with nothing but a shell and what unpacks it, the service answers, on the Relate it carries" do
       +    home = make_folder!("recs-test-home")
       +    store = Path.join(make_folder!("recs-test-store-parent"), "store")
       +    {:answering, %{service: {{os_pid, _}, _}}} = service = run_service(%{"HOME" => home, "RECS_STORE" => store})
       +
       +    # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       +    assert File.read!("/proc/#{os_pid}/comm") == "beam.smp\n", "the process started has become the VM's"
       +    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +    refute File.read!("/proc/#{os_pid}/cmdline") =~ ~r/\0-s?name\0/, "the VM is given no node name"
       +    assert [unpacked] = TestBinary.unpacked(home), "one folder is left, and no part of one"
       +    assert Path.basename(unpacked) =~ ~r/\Arecs-service-[0-9a-f]{64}\z/, "it is named for the program and what it holds"
       +
       +    # ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary
       +    assert [relate] = relate_serves(store)
       +    assert File.read_link!("/proc/#{relate}/exe") == Path.join(unpacked, "relate/relate"), "the relate serve that runs is the one the binary carries"
       +
       +    for text <- ["LICENSE", "THIRDPARTY-NOTICES.md"],
       +        do: assert(File.read!(Path.join([unpacked, "relate", text])) == File.read!(Path.join("../packaging/relate", text)), "Relate's #{text} goes with it")
       +
       +    # ADR-203 §Decision: Copy the records store with relate clone while the service runs
       +    copy = Path.join(make_folder!("recs-test-copy"), "store")
       +    assert {_, 0} = System.cmd(TestBinary.relate(home), ["clone", store, copy], stderr_to_stdout: true)
       +    assert File.exists?(Path.join(copy, "manifest.json")), "the relate put at bin/relate copies the records store while the service runs"
       +    assert File.ls!(Path.dirname(TestBinary.relate(home))) == ["relate"], "bin/ holds relate alone"
       +    stop_service(service)
       +
       +    put = File.stat!(TestBinary.relate(home))
       +    {:answering, _} = again = run_service(%{"HOME" => home, "RECS_STORE" => store})
       +    stop_service(again)
       +    assert File.stat!(TestBinary.relate(home)).inode == put.inode, "a second start leaves the relate it finds there"
       +  end
       +
       +  # ADR-209 §Consequences: Carry Relate inside the service's binary
       +  test "a relate of another version is replaced, and a process that runs it runs on" do
       +    home = make_folder!("recs-test-home")
       +    File.mkdir_p!(Path.dirname(TestBinary.relate(home)))
       +    File.cp!(System.find_executable("sleep"), TestBinary.relate(home))
       +    running = Port.open({:spawn_executable, TestBinary.relate(home)}, [:exit_status, args: ["60"]])
       +    {:os_pid, other} = Port.info(running, :os_pid)
       +
       +    service = run_service(%{"HOME" => home})
       +    assert match?({:answering, _}, service), "the service answers, and does not end with #{inspect(service)}"
       +    assert [unpacked] = TestBinary.unpacked(home)
       +    assert File.read!(TestBinary.relate(home)) == File.read!(Path.join(unpacked, "relate/relate")), "bin/relate is the one the binary carries"
       +    refute os_process_gone?(other), "the process that ran the one before runs on"
       +    signal("KILL", other)
       +    stop_service(service)
       +  end
       +
       +  # ADR-209 §Consequences: Carry Relate inside the service's binary
       +  test "the services of two systems first started at once both answer, and leave one folder and one relate" do
       +    home = make_folder!("recs-test-home")
       +    services = for _ <- 1..2, do: begin_service(%{"HOME" => home})
       +
       +    for service <- Enum.map(services, &await_started/1) do
       +      assert match?({:answering, _}, service), "each answers, and does not end with #{inspect(service)}"
       +      stop_service(service)
       +    end
       +
       +    assert [_] = TestBinary.unpacked(home), "one folder is left, and no part of one"
       +    assert File.ls!(Path.dirname(TestBinary.relate(home))) == ["relate"], "bin/ holds relate alone"
       +  end
       +
       +  # UI-143: The reply the service gives when a start fails
       +  # IO-185 §1: Exit status and stream of a start that fails
       +  test "with no HOME, or no place for Relate, it ends 1, saying why in one line" do
       +    home = make_folder!("recs-test-home")
       +    File.mkdir_p!(TestBinary.relate(home))
       +    File.write!(Path.join(TestBinary.relate(home), "held"), "")
       +    bin = Path.dirname(TestBinary.relate(home))
       +
       +    assert {1, "", why} = ended!(begin_service(%{"HOME" => home, "LC_ALL" => "C"}))
       +    assert [line, ""] = String.split(why, "\n"), "one line is said, not #{inspect(why)}"
       +    assert String.starts_with?(line, @did_not_start <> "Relate could not be put at #{bin}/relate: mv: "), "it says why: #{line}"
       +    assert File.ls!(bin) == ["relate"], "nothing else is left in bin/"
       +
       +    assert ended!(begin_service(%{"HOME" => nil})) == {1, "", @did_not_start <> "HOME names no folder to unpack into\n"}
       +  end
       +
       +  # UC-249 §1a, §1a1: Start the records service
       +  # UI-143 §4: The reply the service gives when a start fails
       +  # IO-185 §1: Exit status and stream of a start that fails
       +  test "a start stopped as it unpacks, or as it puts Relate in its place, ends 1, says that it was stopped first and leaves no part of what it wrote" do
       +    for tool <- ["mktemp", "tar", "cp"], name <- ["HUP", "INT", "TERM"] do
       +      {home, folder} = {make_folder!("recs-test-home"), make_folder!("recs-test-tools")}
       +      held = holding(folder, tool)
       +      begun = begin_service(%{"HOME" => home, "PATH" => folder <> ":" <> TestBinary.tools()})
       +      assert wait_until(fn -> File.exists?(held) end, 1_000), "the start comes to #{tool}"
       +      signal(name, begun.os_pid)
       +      File.write!(Path.join(folder, "goes-on"), "")
       +
       +      assert {tool, name, ended!(begun)} == {tool, name, {1, "", @did_not_start <> "it was stopped first\n"}}
       +      assert Path.wildcard(Path.join(home, ".local/share/the-recs-files/*/partial*")) == [], "SIG#{name} at #{tool} leaves no part"
       +    end
       +  end
       +end
       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index d9b9982..e58c5ad 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -45,12 +45,14 @@ defmodule RecsService.RelateCase do
          def begin_service(env \\ %{}, folder \\ nil, opts \\ []) do
            dir = make_folder!("recs-test-service")
            free_port = free_port()
       +    binary = if opts[:starting], do: nil, else: RecsService.TestBinary.path()
        
            env =
              Map.merge(
                %{
                  "RECS_STORE" => Path.join(dir, "store"),
       -          "RECS_RELATE_BIN" => RecsService.Config.relate_bin(),
       +          "RECS_RELATE_BIN" => if(binary, do: nil, else: RecsService.Config.relate_bin()),
       +          "PATH" => if(binary, do: RecsService.TestBinary.tools(), else: System.get_env("PATH")),
                  "RECS_PLACE" => "http://127.0.0.1:#{free_port}",
                  "HOME" => Path.join(dir, "home")
                },
       @@ -58,7 +60,7 @@ defmodule RecsService.RelateCase do
              )
        
            http_port = port_to_answer_at!(env["RECS_PLACE"], folder || dir) || free_port
       -    File.mkdir_p!(env["HOME"])
       +    if env["HOME"], do: File.mkdir_p!(env["HOME"])
            out = Path.join(dir, "stdout")
            err = Path.join(dir, "stderr")
            started = Path.join(dir, "started")
       @@ -76,20 +78,17 @@ defmodule RecsService.RelateCase do
                do: "{ok, _} = application:ensure_all_started(logger), 'Elixir.Code':eval_file(<<\"#{starting}\">>).",
                else: "{ok, _} = application:ensure_all_started(recs_service)."
        
       -    command =
       -      Enum.join(
       -        exported ++
       -          [
       -            "exec",
       -            quoted(Path.join([root, "bin", "erl"])),
       -            "-noshell",
       -            if(Keyword.get(opts, :fnu, true), do: "+fnu", else: ""),
       -            Enum.intersperse(paths, " "),
       -            "-eval #{quoted(eval)}",
       -            ">#{quoted(out)} 2>#{quoted(err)}"
       -          ],
       -        " "
       -      )
       +    from_source = [
       +      quoted(Path.join([root, "bin", "erl"])),
       +      "-noshell",
       +      if(Keyword.get(opts, :fnu, true), do: "+fnu", else: ""),
       +      Enum.intersperse(paths, " "),
       +      "-eval #{quoted(eval)}"
       +    ]
       +
       +    # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       +    started_by = if binary, do: [quoted(binary)], else: from_source
       +    command = Enum.join(exported ++ ["exec"] ++ started_by ++ [">#{quoted(out)} 2>#{quoted(err)}"], " ")
        
            unset =
              for name <- ~w(RECS_RUN_RELATE RECS_RELATE_ADDRESS XDG_DATA_HOME), not Map.has_key?(env, name),
       diff --git a/service/test/support/test_binary.ex b/service/test/support/test_binary.ex
       new file mode 100644
       index 0000000..b7af6a7
       --- /dev/null
       +++ b/service/test/support/test_binary.ex
       @@ -0,0 +1,19 @@
       +defmodule RecsService.TestBinary do
       +  def path, do: System.get_env("RECS_SERVICE_BINARY")
       +
       +  # ADR-170 §Context: Write the records service in Elixir
       +  def tools, do: Path.join(System.tmp_dir!(), "recs-service-binary-test-" <> System.pid())
       +
       +  def make do
       +    File.mkdir_p!(tools())
       +    for tool <- ~w(sh mkdir mktemp mv rm tail tar gzip cmp cp chmod), do: File.ln_s!(System.find_executable(tool), Path.join(tools(), tool))
       +  end
       +
       +  def remove, do: File.rm_rf!(tools())
       +
       +  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +  def unpacked(home), do: Path.wildcard(Path.join(home, ".local/share/the-recs-files/binaries/*"), match_dot: true)
       +
       +  # ADR-209 §Consequences: Carry Relate inside the service's binary
       +  def relate(home), do: Path.join(home, ".local/share/the-recs-files/bin/relate")
       +end
       diff --git a/service/test/test_helper.exs b/service/test/test_helper.exs
       index 869559e..2e07a9c 100644
       --- a/service/test/test_helper.exs
       +++ b/service/test/test_helper.exs
       @@ -1 +1,6 @@
       -ExUnit.start()
       +if RecsService.TestBinary.path() do
       +  RecsService.TestBinary.make()
       +  ExUnit.after_suite(fn _ -> RecsService.TestBinary.remove() end)
       +end
       +
       +ExUnit.start(exclude: if(RecsService.TestBinary.path(), do: [], else: [:binary]))

2. For `BR-242 §1: Code is written only after a failing test of it`: `(cd service && RECS_SERVICE_BINARY=/usr/bin/false own_network mix test test/recs_service/binary_test.exs)` gives 5 tests, 5 failures.
3. The code: `difference 3 | git apply`. packaging/build-binary.sh builds both programs, each into a file named as `IO-193 §program: The files of a release of the recs files` gives, and puts Relate in the service's, once its checksum is that of the release; packaging/binary-start.sh, the program each opens with, names the program it starts, puts Relate at ~/.local/share/the-recs-files/bin/relate, and answers for the service as `UI-143: The reply the service gives when a start fails` gives.

       diff --git a/packaging/binary-start.sh b/packaging/binary-start.sh
       index f2c9911..b69042f 100644
       --- a/packaging/binary-start.sh
       +++ b/packaging/binary-start.sh
       @@ -1,34 +1,66 @@
        #!/bin/sh
        # ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
       -case "${HOME:-}" in
       -  /*) ;;
       -  *) echo "recs-db: HOME names no folder to unpack into" >&2; exit 1 ;;
       +program=@program@
       +case $program in
       +  recs-db) says=recs-db main=Elixir.RecsDb.Main ;;
       +  # UI-143: The reply the service gives when a start fails
       +  recs-service) says='the service did not start' main=Elixir.RecsService.Start ;;
        esac
       -binaries="$HOME/.local/share/the-recs-files/binaries"
       -unpacked="$binaries/recs-db-@checksum@"
        newline='
        '
       -not_unpacked() {
       -  why=${1#"$newline"}
       -  echo "recs-db: $0 could not be unpacked into $binaries: ${why%%"$newline"*}" >&2
       +partial=
       +not_started() {
       +  why=${2#"$newline"}
       +  echo "$says: $1${why%%"$newline"*}" >&2
          exit 1
        }
       +stopped() {
       +  # UC-249 §1a, §1a1: Start the records service
       +  # UI-143 §4: The reply the service gives when a start fails
       +  # IO-185 §1: Exit status and stream of a start that fails
       +  [ $program = recs-db ] || not_started 'it was stopped first'
       +  exit "$1"
       +}
       +# docs/knowledge-base/bash-runs-a-scripts-exit-trap-when-a-signal-ends-it-and-zsh-run-as-sh-does-not-on-a-sigint-or-a-sigterm-so-a-script-that-must-clean-up-traps-each-signal-too.org: bash runs a script's EXIT trap when a signal ends it, and zsh run as sh does not on a SIGINT or a SIGTERM, so a script that must clean up traps each signal too
       +trap 'case $partial in /*) rm -rf "$partial" ;; esac' EXIT
       +trap 'stopped 129' HUP
       +trap 'stopped 130' INT
       +trap 'stopped 143' TERM
       +
       +case "${HOME:-}" in
       +  /*) ;;
       +  *) not_started 'HOME names no folder to unpack into' ;;
       +esac
       +ours="$HOME/.local/share/the-recs-files"
       +binaries="$ours/binaries"
       +unpacked="$binaries/$program-@checksum@"
        if [ ! -d "$unpacked" ]; then
       -  partial=$(exec 2>&1; mkdir -p "$binaries" && mktemp -d "$binaries/partial.XXXXXX") || not_unpacked "$partial"
       -  # docs/knowledge-base/bash-runs-a-scripts-exit-trap-when-a-signal-ends-it-and-zsh-run-as-sh-does-not-on-a-sigint-or-a-sigterm-so-a-script-that-must-clean-up-traps-each-signal-too.org: bash runs a script's EXIT trap when a signal ends it, and zsh run as sh does not on a SIGINT or a SIGTERM, so a script that must clean up traps each signal too
       -  trap 'rm -rf "$partial"' EXIT
       -  trap 'exit 129' HUP
       -  trap 'exit 130' INT
       -  trap 'exit 143' TERM
       -  said=$(exec 2>&1; tail -n +@lines@ "$0" | tar -xzf - -C "$partial") || not_unpacked "$said"
       -  mv -T "$partial" "$unpacked" 2>/dev/null || [ -d "$unpacked" ] || { echo "recs-db: $0 could not be put at $unpacked" >&2; exit 1; }
       +  not_unpacked="$0 could not be unpacked into $binaries: "
       +  partial=$(exec 2>&1; mkdir -p "$binaries" && mktemp -d "$binaries/partial.XXXXXX") || not_started "$not_unpacked" "$partial"
       +  said=$(exec 2>&1; tail -n +@lines@ "$0" | tar -xzf - -C "$partial") || not_started "$not_unpacked" "$said"
       +  mv -T "$partial" "$unpacked" 2>/dev/null || [ -d "$unpacked" ] || not_started "$0 could not be put at $unpacked"
          rm -rf "$partial"
       -  trap - EXIT HUP INT TERM
       +  partial=
       +fi
       +
       +if [ $program = recs-service ]; then
       +  # ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary
       +  carried="$unpacked/relate/relate"
       +  relate="$ours/bin/relate"
       +  export RECS_RELATE_BIN="${RECS_RELATE_BIN:-$carried}"
       +  if ! cmp -s "$carried" "$relate" 2>/dev/null; then
       +    not_put="Relate could not be put at $relate: "
       +    partial=$(exec 2>&1; mkdir -p "$ours/bin" && mktemp "$ours/bin/partial.XXXXXX") || not_started "$not_put" "$partial"
       +    said=$(exec 2>&1; cp "$carried" "$partial" && chmod 755 "$partial" && mv -fT "$partial" "$relate") || not_started "$not_put" "$said"
       +    partial=
       +  fi
        fi
       +
        # docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org: A mix release names its node unless told not to, and the epmd it starts outlives it
        unset ERL_LIBS ERL_FLAGS ERL_AFLAGS ERL_ZFLAGS ERL_OTP@otp@_FLAGS
        export ROOTDIR="$unpacked" BINDIR="$unpacked/erts-@erts@/bin" EMU=beam PROGNAME=erl ERL_CRASH_DUMP_SECONDS=0
        release="$unpacked/releases/@version@"
       +trap - EXIT HUP INT TERM
        exec "$BINDIR/erlexec" +fnu +Bd -noshell -mode interactive \
          -boot "$release/start_clean" -boot_var RELEASE_LIB "$unpacked/lib" -config "$release/sys" -pa "$release/consolidated" \
       -  -s Elixir.RecsDb.Main binary -extra "$@"
       +  -s "$main" binary -extra "$@"
       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       index 70f688c..a977e64 100644
       --- a/packaging/build-binary.sh
       +++ b/packaging/build-binary.sh
       @@ -6,20 +6,36 @@ set -eu
        [ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
        here=$(cd "$(dirname "$0")" && pwd)
        mkdir -p "$1"
       -binary=$(cd "$1" && pwd)/recs-db-linux-amd64
       +folder=$(cd "$1" && pwd)
        work=$(mktemp -d)
        trap 'rm -rf "$work"' EXIT
        
       -(cd "$here/../recs_db" && MIX_ENV=prod mix release recs_db --quiet --path "$work/release")
       -rm "$work/release/releases/COOKIE"
       -read -r erts version <"$work/release/releases/start_erl.data" || [ -n "$version" ]
       -otp=$(cd "$here/../recs_db" && erl -noshell -eval 'io:put_chars(erlang:system_info(otp_release)), halt().')
       -find "$work/release" -type f \( -path '*/erts-*/bin/*' -o -name '*.so' \) -exec sh -c 'for f; do case $(head -c4 "$f" | tail -c3) in ELF) strip "$f" ;; esac; done' sh {} +
       -tar -C "$work/release" --sort=name --mode=u=rwX,go=rX --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | gzip -9n >"$work/packed"
       +# ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary
       +carry_relate() {
       +  mkdir "$1"
       +  cp "${RECS_RELATE_BIN:-$here/../.relate/bin/relate}" "$1/relate-linux-amd64"
       +  (cd "$1" && sha256sum --check --quiet --ignore-missing "$here/relate/SHA256SUMS") >&2
       +  mv "$1/relate-linux-amd64" "$1/relate"
       +  chmod 755 "$1/relate"
       +  cp "$here/relate/LICENSE" "$here/relate/THIRDPARTY-NOTICES.md" "$1/"
       +}
        
       -checksum=$(sha256sum "$work/packed" | cut -d' ' -f1)
       -lines=$(($(wc -l <"$here/binary-start.sh") + 1))
       -sed -e "s/@checksum@/$checksum/" -e "s/@lines@/$lines/" -e "s/@erts@/$erts/" -e "s/@otp@/$otp/" -e "s/@version@/$version/" "$here/binary-start.sh" >"$work/binary"
       -cat "$work/packed" >>"$work/binary"
       -chmod 755 "$work/binary"
       -mv "$work/binary" "$binary"
       +build() {
       +  program=$1 source=$here/../$2 made=$work/$1
       +  (cd "$source" && MIX_ENV=prod mix release --quiet --path "$made/release")
       +  rm "$made/release/releases/COOKIE"
       +  read -r erts version <"$made/release/releases/start_erl.data" || [ -n "$version" ]
       +  otp=$(cd "$source" && erl -noshell -eval 'io:put_chars(erlang:system_info(otp_release)), halt().')
       +  find "$made/release" -type f \( -path '*/erts-*/bin/*' -o -name '*.so' \) -exec sh -c 'for f; do case $(head -c4 "$f" | tail -c3) in ELF) strip "$f" ;; esac; done' sh {} +
       +  [ "$program" = recs-db ] || carry_relate "$made/release/relate"
       +  tar -C "$made/release" --sort=name --mode=u=rwX,go=rX --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | gzip -9n >"$made/packed"
       +  checksum=$(sha256sum "$made/packed" | cut -d' ' -f1)
       +  lines=$(($(wc -l <"$here/binary-start.sh") + 1))
       +  sed -e "s/@program@/$program/" -e "s/@checksum@/$checksum/" -e "s/@lines@/$lines/" -e "s/@erts@/$erts/" -e "s/@otp@/$otp/" -e "s/@version@/$version/" "$here/binary-start.sh" >"$made/binary"
       +  cat "$made/packed" >>"$made/binary"
       +  chmod 755 "$made/binary"
       +  mv "$made/binary" "$folder/$program-linux-amd64"
       +}
       +
       +build recs-db recs_db
       +build recs-service service
       diff --git a/service/mix.exs b/service/mix.exs
       index dc52b1e..b132267 100644
       --- a/service/mix.exs
       +++ b/service/mix.exs
       @@ -8,6 +8,7 @@ defmodule RecsService.MixProject do
              elixir: "~> 1.19",
              elixirc_paths: elixirc_paths(Mix.env()),
              start_permanent: Mix.env() == :prod,
       +      releases: [recs_service: [include_executables_for: []]],
              deps: deps()
            ]
          end

4. `shellcheck packaging/*.sh` says nothing. `sh packaging/build-binary.sh $P/out && sh packaging/build-binary.sh $P/again && for f in recs-db recs-service; do cmp $P/out/$f-linux-amd64 $P/again/$f-linux-amd64; done && command ls -l $P/out` shows two files, of about 8 MB and 22 MB, the same both times, from inference 329. `RECS_RELATE_BIN=/usr/bin/true sh packaging/build-binary.sh $P/none; echo $?; command ls $P/none` says that a checksum did not match, gives 1, and shows recs-db-linux-amd64 alone.
5. After the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd service && RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 own_network mix test test/recs_service/binary_test.exs)` gives 5 tests, 0 failures; `(cd service && own_network mix test test/recs_service/start_test.exs)` gives 66 tests, 0 failures; `(cd recs_db && RECS_DB_BINARY=$P/out/recs-db-linux-amd64 own_network mix test)` gives 426 tests, 0 failures (1 excluded).
6. `git status --short` names packaging/binary-start.sh, packaging/build-binary.sh, service/mix.exs, service/test/support/relate_case.ex, service/test/support/test_binary.ex, service/test/recs_service/binary_test.exs and service/test/test_helper.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: one command builds the file that runs it, Relate inside, with no Erlang installed (ADR-208, ADR-209, IO-193)
