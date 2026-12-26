---
carried-out: 0b2b1398c53a9a3f9dc02e115bbeea9384eb9f54
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository.

       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-1-task-1.md
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

1. The four headings, for `ADR-208 §Context, §Consequences: Build each binary with mix release, started by a program of our own` and `ADR-209 §Consequences: Carry Relate inside the service's binary`; from inference 330. `difference 1 | git apply` adds four files to docs/knowledge-base/.

       diff --git a/docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org b/docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org
       new file mode 100644
       index 0000000..e799190
       --- /dev/null
       +++ b/docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org
       @@ -0,0 +1,24 @@
       +#+TITLE: A mix release names its node unless told not to, and the epmd it starts outlives it
       +
       +*What it establishes.* =bin/NAME start= gives the VM a node name unless =RELEASE_DISTRIBUTION= is =none=. A VM with a name starts epmd where none runs, and epmd is still there once the VM has ended.
       +
       +*From runs.* The =probe= release of "The start command of a mix release loses a SIGTERM for longer than an expression that starts the application", with no epmd running before.
       +
       +#+begin_src sh
       +P=$1/bin/probe; export ERL_EPMD_PORT=45369 ERL_CRASH_DUMP_SECONDS=0
       +for dist in sname none; do
       +  RELEASE_DISTRIBUTION=$dist $P start >/dev/null 2>&1 & vm=$!; sleep 4
       +  echo "$dist, while it runs: $(pgrep -xc epmd) epmd"
       +  kill -TERM $vm; wait $vm 2>/dev/null; echo "$dist, exit $?, once it has ended: $(pgrep -xc epmd) epmd"
       +  pkill -x epmd; sleep 1
       +done
       +#+end_src
       +
       +#+begin_example
       +sname, while it runs: 1 epmd
       +sname, exit 0, once it has ended: 1 epmd
       +none, while it runs: 0 epmd
       +none, exit 0, once it has ended: 0 epmd
       +#+end_example
       +
       +*When and where.* Run on 2026-12-25, on Linux x86-64 with glibc 2.44, Erlang/OTP 28.3 and Elixir 1.19.5, on a machine busy with other work (load 18 to 32 on 16 threads).
       diff --git a/docs/knowledge-base/burrito-1-6-0-runs-the-erlang-vm-as-a-second-process-and-passes-no-signal-on-to-it-where-1-5-0-becomes-the-vm.org b/docs/knowledge-base/burrito-1-6-0-runs-the-erlang-vm-as-a-second-process-and-passes-no-signal-on-to-it-where-1-5-0-becomes-the-vm.org
       new file mode 100644
       index 0000000..ed43110
       --- /dev/null
       +++ b/docs/knowledge-base/burrito-1-6-0-runs-the-erlang-vm-as-a-second-process-and-passes-no-signal-on-to-it-where-1-5-0-becomes-the-vm.org
       @@ -0,0 +1,46 @@
       +#+TITLE: Burrito 1.6.0 runs the Erlang VM as a second process and passes no signal on to it, where 1.5.0 becomes the VM
       +
       +*What it establishes.* The program that Burrito 1.6.0 puts in front of a release starts the VM with =std.process.spawn=, copies its standard output and waits for it. It sets no handler for any signal, so a SIGTERM sent to the process one started ends that program alone. Burrito 1.5.0's calls =std.process.execve= on Linux and macOS, and so becomes the VM. Both boot the release's =start= script, the one that starts the application as part of the boot.
       +
       +*From the sources.* =src/erlang_launcher.zig= in the packages https://repo.hex.pm/tarballs/burrito-1.6.0.tar and burrito-1.5.0.tar, read on 2026-12-25. In 1.6.0:
       +
       +#+begin_example
       +        child = try std.process.spawn(io, .{
       +            .argv = final_args,
       +            .environ_map = env_map,
       +            .stdout = .pipe,
       +        });
       +        copy_thread = try std.Thread.spawn(.{}, stdoutCopyThread, .{io, &child});
       +#+end_example
       +
       +In 1.5.0:
       +
       +#+begin_example
       +        return std.process.execve(allocator, final_args, &erl_env_map);
       +#+end_example
       +
       +In 1.5.0, and in 1.6.0 with =std.fs= for =fs=:
       +
       +#+begin_example
       +    const boot_path = try fs.path.join(allocator, &[_][]const u8{ rel_vsn_dir, "start" });
       +#+end_example
       +
       +*From runs.* Burrito itself was not run, as it needs Zig. Two shell commands of the two shapes were, in front of the =probe= release of "The start command of a mix release loses a SIGTERM for longer than an expression that starts the application":
       +
       +#+begin_src sh
       +P=$1/bin/probe; export RELEASE_DISTRIBUTION=none ERL_CRASH_DUMP_SECONDS=0
       +for way in "wait for it" "become it"; do
       +  if [ "$way" = "become it" ]; then sh -c "exec $P start" >/dev/null 2>&1 &
       +  else sh -c "$P start & wait" >/dev/null 2>&1 & fi; first=$!
       +  sleep 4; vm=$(pgrep -f "^$(cd $1; pwd)/erts.*beam.smp.*releases/0.1.0/start"); kill -TERM $first; wait $first 2>/dev/null; status=$?; sleep 1
       +  if kill -0 $vm 2>/dev/null; then echo "$way: the first process ends with $status, the VM runs on"; kill -TERM $vm
       +  else echo "$way: ends with $status, and the VM with it"; fi
       +done
       +#+end_src
       +
       +#+begin_example
       +wait for it: the first process ends with 143, the VM runs on
       +become it: ends with 0, and the VM with it
       +#+end_example
       +
       +*When and where.* Run on 2026-12-25, on Linux x86-64 with glibc 2.44, Erlang/OTP 28.3 and Elixir 1.19.5, on a machine busy with other work (load 18 to 32 on 16 threads).
       diff --git a/docs/knowledge-base/relate-1-2-0-for-x86-64-linux-needs-glibc-2-39-and-does-not-start-on-an-older-one.org b/docs/knowledge-base/relate-1-2-0-for-x86-64-linux-needs-glibc-2-39-and-does-not-start-on-an-older-one.org
       new file mode 100644
       index 0000000..e689345
       --- /dev/null
       +++ b/docs/knowledge-base/relate-1-2-0-for-x86-64-linux-needs-glibc-2-39-and-does-not-start-on-an-older-one.org
       @@ -0,0 +1,37 @@
       +#+TITLE: relate 1.2.0 for x86-64 Linux needs glibc 2.39, and does not start on an older one
       +
       +*What it establishes.* The =relate-linux-amd64= of Relate v1.2.0 asks the dynamic loader for version GLIBC_2.39 of libc.so.6. The loader refuses to start it with an older glibc. It also needs libgcc_s.so.1.
       +
       +*From the binary.* The two functions of GLIBC_2.39 are weak symbols, which a program can do without; the version itself is not marked weak, so the loader still asks for it.
       +
       +#+begin_src sh
       +objdump -T $R | grep -F GLIBC_2.39
       +readelf -V $R | grep -E 'Name: GLIBC_2.3[89]'
       +#+end_src
       +
       +#+begin_example
       +0000000000000000  w   DF *UND*	0000000000000000 (GLIBC_2.39) pidfd_spawnp
       +0000000000000000  w   DF *UND*	0000000000000000 (GLIBC_2.39) pidfd_getpid
       +  0x0170:   Name: GLIBC_2.39  Flags: none  Version: 23
       +  0x0220:   Name: GLIBC_2.38  Flags: none  Version: 32
       +#+end_example
       +
       +*From runs.* =R= names the binary. The glibc of Debian 12 (libc6 2.36-9+deb12u14) and of Debian 13 (2.41-12+deb13u6) were each unpacked from their package into a folder, =2.36= and =2.41=, with this machine's libgcc_s.so.1 in =gcc=. glibc 2.39 itself was not run.
       +
       +#+begin_src sh
       +for v in 2.36 2.41; do
       +  l=$(dirname $(find $v -name libc.so.6)); echo "== $v"
       +  $l/ld-linux-x86-64.so.2 --library-path $l:gcc $R --version 2>&1 | sed "s|$R|relate|g; s|$l/||"
       +done
       +#+end_src
       +
       +#+begin_example
       +== 2.36
       +relate: libc.so.6: version `GLIBC_2.39' not found (required by relate)
       +relate: libm.so.6: version `GLIBC_2.38' not found (required by relate)
       +== 2.41
       +Relate v1.2.0
       +License: Apache 2.0 (binary)
       +#+end_example
       +
       +*When and where.* Run on 2026-12-25, on Linux x86-64 with glibc 2.44, Erlang/OTP 28.3 and Elixir 1.19.5, on a machine busy with other work (load 18 to 32 on 16 threads).
       diff --git a/docs/knowledge-base/the-start-command-of-a-mix-release-loses-a-sigterm-for-longer-than-an-expression-that-starts-the-application.org b/docs/knowledge-base/the-start-command-of-a-mix-release-loses-a-sigterm-for-longer-than-an-expression-that-starts-the-application.org
       new file mode 100644
       index 0000000..c8827a0
       --- /dev/null
       +++ b/docs/knowledge-base/the-start-command-of-a-mix-release-loses-a-sigterm-for-longer-than-an-expression-that-starts-the-application.org
       @@ -0,0 +1,62 @@
       +#+TITLE: The start command of a mix release loses a SIGTERM for longer than an expression that starts the application
       +
       +*What it establishes.* =bin/NAME start=, which =mix release= writes, boots the VM on a script that starts the application as part of the boot. A SIGTERM sent early in that start is lost: the application comes up and runs on until a second one. Where the VM boots without the application, on =start_clean=, and an expression then starts it, as =bin/NAME eval= does, a SIGTERM sent at the same moments ends it. The first moments of the boot lose it either way, as "A SIGTERM that reaches an Erlang VM as it boots is dropped with no trace until kernel has added its handler, and a second one ends the VM" gives.
       +
       +*From runs.* =probe= was made with =mix new --sup probe= and =MIX_ENV=prod mix release=, with this application:
       +
       +#+begin_src elixir
       +defmodule Probe.Application do
       +  use Application
       +
       +  def start(_, _) do
       +    Process.sleep(500)
       +    IO.puts("started")
       +    Supervisor.start_link([], strategy: :one_for_one)
       +  end
       +end
       +#+end_src
       +
       +The text below, given the release's folder, sends SIGTERM at each moment, three starts each.
       +
       +#+begin_src sh
       +P=$1/bin/probe; export RELEASE_DISTRIBUTION=none ERL_CRASH_DUMP_SECONDS=0
       +boot='{:ok, _} = Application.ensure_all_started(:probe, :permanent); Process.sleep(:infinity)'
       +for way in start eval; do for ms in 100 200 300 400 500 600 800 1000 1500; do
       +  line="$way, SIGTERM after $ms ms:"
       +  for run in 1 2 3; do
       +    if [ $way = start ]; then $P start >out 2>&1 & else $P eval "$boot" >out 2>&1 & fi; vm=$!
       +    sleep $(printf '%d.%03d' $((ms/1000)) $((ms%1000))); kill -TERM $vm; sleep 3
       +    if kill -0 $vm 2>/dev/null; then kill -TERM $vm; sleep 2
       +      if kill -0 $vm 2>/dev/null; then line="$line runs on, after a second too;"; kill -KILL $vm
       +      else line="$line runs on until a second;"; fi; wait $vm 2>/dev/null
       +    else wait $vm 2>/dev/null; line="$line ends with $?$(grep -q started out && echo ' after "started"');"; fi
       +  done; echo "$line"
       +done; done
       +#+end_src
       +
       +#+begin_example
       +start, SIGTERM after 100 ms: runs on until a second; runs on until a second; runs on until a second;
       +start, SIGTERM after 200 ms: runs on until a second; runs on until a second; ends with 0 after "started";
       +start, SIGTERM after 300 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +start, SIGTERM after 400 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +start, SIGTERM after 500 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +start, SIGTERM after 600 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +start, SIGTERM after 800 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +start, SIGTERM after 1000 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +start, SIGTERM after 1500 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 100 ms: ends with 0 after "started"; ends with 0; ends with 0;
       +eval, SIGTERM after 200 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 300 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 400 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 500 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 600 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 800 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 1000 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +eval, SIGTERM after 1500 ms: ends with 0 after "started"; ends with 0 after "started"; ends with 0 after "started";
       +#+end_example
       +
       +The same was seen of the records service, one run each, at d7c8f4a (=rework-material/drafts/binaries/study.org=, section 1): lost from 0.08 to 0.30 s by =start=, and at 0.08 s alone by =eval=.
       +
       +*Not established.* Why the first is longer. How long either lasts follows the machine and its load.
       +
       +*When and where.* Run on 2026-12-25, on Linux x86-64 with glibc 2.44, Erlang/OTP 28.3 and Elixir 1.19.5, on a machine busy with other work (load 18 to 32 on 16 threads).

2. Each title is as the records quote it, for `ADR-208 §Context, §Consequences: Build each binary with mix release, started by a program of our own` and `ADR-209 §Consequences: Carry Relate inside the service's binary`. From recs_db/ of the main checkout, /home/stag/src/workbench/recs-files-relatedb, which only reads, this prints 4:

       cat $(git ls-files -o --exclude-standard docs/knowledge-base) | sed -n 's/^#+TITLE: //p' >$P/titles
       (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show ADR-208 && ./recs-db show ADR-209) >$P/records
       while read -r title; do /usr/bin/grep -qF "\"$title\"" $P/records && echo "$title"; done <$P/titles | wc -l
3. `git status --short` names the four files of step 1, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       docs/knowledge-base: what the records of TRF-236 rest on (ADR-208, ADR-209)
