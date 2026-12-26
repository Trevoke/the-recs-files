---
carried-out: 0e2438efe2b0c31c076c10cde824f6a8ee0016c6
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. The commands are

       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-1-task-3.md
       mkdir -p $P/home $P/tmp $P/out
       elixir=$(cd recs_db && asdf where elixir) erlang=$(cd recs_db && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The tests, in recs_db/test/, for `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`, `ADR-170 §Context: Write the records service in Elixir` and `UI-126 §1, §7: The reply recs-db gives when it is called wrongly`; from inferences 323 to 326. `difference 1 | git apply` adds binary_test.exs, run only where RECS_DB_BINARY names a binary, and in test_helper.exs the HOME and the PATH it is run with, whose folder holds the eight programs that unpack it and nothing of Erlang's.

       diff --git a/recs_db/test/recs_db/binary_test.exs b/recs_db/test/recs_db/binary_test.exs
       new file mode 100644
       index 0000000..5780bdb
       --- /dev/null
       +++ b/recs_db/test/recs_db/binary_test.exs
       @@ -0,0 +1,87 @@
       +defmodule RecsDb.BinaryTest do
       +  use ExUnit.Case, async: true
       +
       +  @moduletag :binary
       +
       +  defp open(args, home, dir) do
       +    env = [{~c"PATH", String.to_charlist(RecsDb.TestBinary.tools())}, {~c"HOME", if(home, do: String.to_charlist(home), else: false)}]
       +    Port.open({:spawn_executable, RecsDb.TestBinary.path()}, [:binary, :exit_status, :stderr_to_stdout, args: args, cd: dir, env: env])
       +  end
       +
       +  defp ended(port, said \\ "") do
       +    receive do
       +      {^port, {:data, more}} -> ended(port, said <> more)
       +      {^port, {:exit_status, status}} -> {status, said}
       +    after
       +      60_000 -> flunk("the binary did not end within a minute, having said #{inspect(said)}")
       +    end
       +  end
       +
       +  defp unpacked(home), do: Path.wildcard(Path.join(home, ".local/share/the-recs-files/binaries/*"), match_dot: true)
       +
       +  test "with nothing but a shell and what unpacks it, twelve first runs at once are each answered, and leave one folder" do
       +    home = RecsDb.TestTmp.dir()
       +    dir = RecsDb.TestTmp.dir()
       +    runs = for _ <- 1..12, do: open([], home, dir)
       +
       +    # ADR-170 §Context: Write the records service in Elixir
       +    # UI-126 §7: The reply recs-db gives when it is called wrongly
       +    for run <- runs, do: assert(ended(run) == {2, RecsDb.CLI.usage()}, "a first run says what recs-db run with no arguments says")
       +    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +    assert [folder] = unpacked(home), "one folder is left under ~/.local/share/the-recs-files/, and no part of one"
       +    assert Path.basename(folder) =~ ~r/\Arecs-db-[0-9a-f]{64}\z/, "it is named for the program and what it holds"
       +  end
       +
       +  test "the process started is the VM's, with no node name" do
       +    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
       +    {:ok, at} = :inet.port(listen)
       +    run = open(["--service", "http://127.0.0.1:#{at}", "proposals"], RecsDb.TestBinary.home(), RecsDb.TestTmp.dir())
       +    {:os_pid, pid} = Port.info(run, :os_pid)
       +    {:ok, asked} = :gen_tcp.accept(listen, 60_000)
       +
       +    # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       +    assert File.read!("/proc/#{pid}/comm") == "beam.smp\n", "the process started has become the VM's"
       +    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +    refute File.read!("/proc/#{pid}/cmdline") =~ ~r/\0-s?name\0/, "the VM is given no node name"
       +
       +    :gen_tcp.close(asked)
       +    assert {3, _} = ended(run)
       +  end
       +
       +  test "an answer that cannot be written leaves no crash dump in the folder recs-db is run in" do
       +    dir = RecsDb.TestTmp.dir()
       +    refused = RecsDb.TestTmp.path("proposal")
       +    File.write!(refused, "no proposal\n")
       +    refusing = [~s(exec "$0" --service http://127.0.0.1:1 propose "$1" >/dev/full), RecsDb.TestBinary.path(), refused]
       +    {said, status} = System.cmd("sh", ["-c" | refusing], cd: dir, env: [{"HOME", RecsDb.TestBinary.home()}], stderr_to_stdout: true)
       +
       +    assert {said =~ "no space left on device", status} == {true, 1}, "recs-db ends 1, having said why"
       +    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +    assert File.ls!(dir) == [], "the folder holds nothing it did not"
       +  end
       +
       +  test "an argument is read as it was given, whatever its bytes and the locale" do
       +    for locale <- ["C", "C.UTF-8"], word <- ["é", <<"x", 0xE9>>, <<"x", 0xE9, " é">>, ""] do
       +      {said, status} = System.cmd(RecsDb.TestBinary.path(), [word], env: [{"LC_ALL", locale}, {"HOME", RecsDb.TestBinary.home()}], stderr_to_stdout: true)
       +
       +      # UI-126 §1: The reply recs-db gives when it is called wrongly
       +      assert {said, status} == {word <> " is no command recs-db reads.\n" <> RecsDb.CLI.usage(), 2}, "#{inspect(word)} is named as given under LC_ALL=#{locale}"
       +    end
       +  end
       +
       +  test "with no HOME it ends 1, saying so, and unpacks nothing" do
       +    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +    assert ended(open([], nil, RecsDb.TestTmp.dir())) == {1, "recs-db: HOME names no folder to unpack into\n"}
       +  end
       +
       +  test "a file cut short ends 1, saying so, and leaves nothing unpacked" do
       +    home = RecsDb.TestTmp.dir()
       +    cut = RecsDb.TestTmp.path("recs-db")
       +    File.write!(cut, binary_part(File.read!(RecsDb.TestBinary.path()), 0, 4_000_000))
       +    {said, status} = System.cmd("sh", [cut], env: [{"HOME", home}], stderr_to_stdout: true)
       +
       +    assert {status, List.last(String.split(said, "\n", trim: true))} == {1, "recs-db: #{cut} could not be unpacked into #{home}/.local/share/the-recs-files/binaries"}
       +    # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +    assert unpacked(home) == [], "no part of a folder is left"
       +  end
       +end
       diff --git a/recs_db/test/test_helper.exs b/recs_db/test/test_helper.exs
       index f4c0fed..377cb78 100644
       --- a/recs_db/test/test_helper.exs
       +++ b/recs_db/test/test_helper.exs
       @@ -9,4 +9,27 @@ defmodule RecsDb.TestTmp do
          def path(name), do: Path.join(dir(), name)
        end
        
       -ExUnit.start()
       +defmodule RecsDb.TestBinary do
       +  def path, do: System.get_env("RECS_DB_BINARY")
       +
       +  def home, do: Path.join(folder(), "home")
       +
       +  # ADR-170 §Context: Write the records service in Elixir
       +  def tools, do: Path.join(folder(), "tools")
       +
       +  def make do
       +    for folder <- [home(), tools()], do: File.mkdir_p!(folder)
       +    for tool <- ~w(sh mkdir mktemp mv rm tail tar gzip), do: File.ln_s!(System.find_executable(tool), Path.join(tools(), tool))
       +  end
       +
       +  def remove, do: File.rm_rf!(folder())
       +
       +  defp folder, do: Path.join(System.tmp_dir!(), "recs-db-binary-test-" <> System.pid())
       +end
       +
       +if RecsDb.TestBinary.path() do
       +  RecsDb.TestBinary.make()
       +  ExUnit.after_suite(fn _ -> RecsDb.TestBinary.remove() end)
       +end
       +
       +ExUnit.start(exclude: if(RecsDb.TestBinary.path(), do: [], else: [:binary]))

2. See them fail before any code is written, for `BR-242 §1: Code is written only after a failing test of it`. `(cd recs_db && RECS_DB_BINARY=$P/out/recs-db-linux-amd64 own_network mix test test/recs_db/binary_test.exs)` gives 6 tests, 6 failures, as there is no such file.
3. The code, for `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`, `IO-193 §program, §platform: The files of a release of the recs files`, `UI-126 §1: The reply recs-db gives when it is called wrongly` and `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails`; from inferences 323 to 327 and 329. `difference 3 | git apply`: binary-start.sh is the program of our own that opens the file, build-binary.sh makes the release, packs it behind that program, and fills in the words between two @; RecsDb.Main.binary is what the VM then runs.

       diff --git a/packaging/binary-start.sh b/packaging/binary-start.sh
       new file mode 100644
       index 0000000..6094c2d
       --- /dev/null
       +++ b/packaging/binary-start.sh
       @@ -0,0 +1,26 @@
       +#!/bin/sh
       +# ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
       +case "${HOME:-}" in
       +  /*) ;;
       +  *) echo "recs-db: HOME names no folder to unpack into" >&2; exit 1 ;;
       +esac
       +binaries="$HOME/.local/share/the-recs-files/binaries"
       +unpacked="$binaries/recs-db-@checksum@"
       +if [ ! -d "$unpacked" ]; then
       +  mkdir -p "$binaries" && partial=$(mktemp -d "$binaries/partial.XXXXXX") || exit 1
       +  trap 'rm -rf "$partial"' EXIT
       +  trap 'exit 129' HUP
       +  trap 'exit 130' INT
       +  trap 'exit 143' TERM
       +  tail -n +@lines@ "$0" | tar -xzf - -C "$partial" || { echo "recs-db: $0 could not be unpacked into $binaries" >&2; exit 1; }
       +  mv -T "$partial" "$unpacked" 2>/dev/null || [ -d "$unpacked" ] || { echo "recs-db: $0 could not be put at $unpacked" >&2; exit 1; }
       +  rm -rf "$partial"
       +  trap - EXIT HUP INT TERM
       +fi
       +# docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org: A mix release names its node unless told not to, and the epmd it starts outlives it
       +unset ERL_LIBS ERL_FLAGS ERL_AFLAGS ERL_ZFLAGS
       +export ROOTDIR="$unpacked" BINDIR="$unpacked/erts-@erts@/bin" EMU=beam PROGNAME=erl ERL_CRASH_DUMP_SECONDS=0
       +release="$unpacked/releases/@version@"
       +exec "$BINDIR/erlexec" +fnu +Bd -noshell -mode interactive \
       +  -boot "$release/start_clean" -boot_var RELEASE_LIB "$unpacked/lib" -config "$release/sys" -pa "$release/consolidated" \
       +  -s Elixir.RecsDb.Main binary -extra "$@"
       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       new file mode 100644
       index 0000000..f4d00db
       --- /dev/null
       +++ b/packaging/build-binary.sh
       @@ -0,0 +1,24 @@
       +#!/bin/sh
       +# ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       +# IO-193 §program, §platform: The files of a release of the recs files
       +set -eu
       +[ $# = 1 ] || { echo "usage: sh packaging/build-binary.sh FOLDER" >&2; exit 2; }
       +[ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
       +here=$(cd "$(dirname "$0")" && pwd)
       +mkdir -p "$1"
       +binary=$(cd "$1" && pwd)/recs-db-linux-amd64
       +work=$(mktemp -d)
       +trap 'rm -rf "$work"' EXIT
       +
       +(cd "$here/../recs_db" && MIX_ENV=prod mix release recs_db --quiet --overwrite --path "$work/release")
       +rm "$work/release/releases/COOKIE"
       +read -r erts version <"$work/release/releases/start_erl.data" || [ -n "$version" ]
       +find "$work/release" -type f \( -path '*/erts-*/bin/*' -o -name '*.so' \) -exec sh -c 'for f; do case $(head -c4 "$f" | tail -c3) in ELF) strip "$f" ;; esac; done' sh {} +
       +tar -C "$work/release" --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | gzip -9n >"$work/packed"
       +
       +checksum=$(sha256sum "$work/packed" | cut -d' ' -f1)
       +lines=$(($(wc -l <"$here/binary-start.sh") + 1))
       +sed -e "s/@checksum@/$checksum/" -e "s/@lines@/$lines/" -e "s/@erts@/$erts/" -e "s/@version@/$version/" "$here/binary-start.sh" >"$work/binary"
       +cat "$work/packed" >>"$work/binary"
       +chmod 755 "$work/binary"
       +mv "$work/binary" "$binary"
       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       index a225189..246c2f3 100644
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -1,4 +1,14 @@
        defmodule RecsDb.Main do
       +  # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       +  def binary do
       +    {:ok, _} = Application.ensure_all_started(:recs_db)
       +    Kernel.CLI.run(fn _ -> :init.get_plain_arguments() |> Enum.map(&bytes/1) |> main() end)
       +  end
       +
       +  # docs/knowledge-base/init-get-plain-arguments-gives-an-argument-that-is-not-utf-8-as-a-tuple-where-the-vm-reads-names-as-utf-8-and-elixirs-command-line-ends-on-it.org: init:get_plain_arguments gives an argument that is not UTF-8 as a tuple where the VM reads names as UTF-8, and Elixir's command line ends on it
       +  defp bytes({_, read, rest}), do: List.to_string(read) <> rest
       +  defp bytes(argument), do: List.to_string(argument)
       +
          # UI-146: The reply recs-db gives when the service cannot be reached or fails
          # UI-126: The reply recs-db gives when it is called wrongly
          # IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db
       diff --git a/recs_db/mix.exs b/recs_db/mix.exs
       index c077892..20f6a02 100644
       --- a/recs_db/mix.exs
       +++ b/recs_db/mix.exs
       @@ -8,6 +8,7 @@ defmodule RecsDb.MixProject do
              elixir: "~> 1.19",
              start_permanent: Mix.env() == :prod,
              escript: [main_module: RecsDb.Main, name: "recs-db"],
       +      releases: [recs_db: [include_executables_for: []]],
              deps: []
            ]
          end

4. Build it: `sh packaging/build-binary.sh $P/out && sh packaging/build-binary.sh $P/again && cmp $P/out/recs-db-linux-amd64 $P/again/recs-db-linux-amd64 && ls -l $P/out` shows one file of about 8 MB, the same both times, from inference 329. `shellcheck packaging/*.sh` says nothing.
5. Run the tests after the last change, for `BR-241: Work is reported done only on checks run after its last change`: the command of step 2 gives 6 tests, 0 failures; `(cd recs_db && own_network mix test)` gives 416 tests, 0 failures (6 excluded), with no warning.
6. See it run where nothing of this machine is but /usr, for `ADR-170 §Context: Write the records service in Elixir`: no Erlang, no /etc, no network. It prints the 2 of a call with no command, then "cannot reach the service at http://127.0.0.1:4790: connection refused" and 3, and nothing before them, as no erl and no elixir is found.

       mkdir $P/a
       bwrap --unshare-all --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 --proc /proc --dev /dev --tmpfs /tmp --bind $P/a /home/a --ro-bind $P/out/recs-db-linux-amd64 /opt/recs-db --clearenv --setenv PATH /usr/bin:/opt --setenv HOME /home/a --chdir /home/a \
         sh -c 'command -v erl elixir; recs-db 2>/dev/null; echo $?; recs-db show EX-1; echo $?'
7. `git status --short` names the six files of steps 1 and 3, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: one command builds the file that runs it with no Erlang installed (ADR-208, IO-193)
