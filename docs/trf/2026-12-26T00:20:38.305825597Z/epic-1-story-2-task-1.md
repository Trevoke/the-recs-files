---
carried-out: 75174ef2c94a394aa365abac372d7c8f200e190d
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-gaps-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-1-story-2-task-1.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-cannot-come-back-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The test, in recs_db/test/recs_db/main_test.exs, for `IO-182 §0, §1: Exit statuses and streams of recs-db`; from inference 259. `difference 1 | git apply` adds one test, after that of `>>`: a file that recs-db's standard output shares with a command before it and one after it, under `>` and under `1<>`, holds what each wrote, in turn.

       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 45e28cc..3ad425f 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -141,6 +141,19 @@ defmodule RecsDb.MainTest do
                   "show ends 0, the file holding what it held, then the whole answer, and nothing on standard error"
          end
        
       +  test "an answer written into a file its standard output shares with other commands comes after what those before wrote, and before what those after write" do
       +    file = RecsDb.TestTmp.path("stdout")
       +
       +    for redirect <- [~s(>"#{file}"), ~s(1<>"#{file}")] do
       +      File.write!(file, "")
       +      ended = run(~s[(echo before; ELIXIR; echo after) #{redirect}])
       +
       +      # IO-182 §0: Exit statuses and streams of recs-db
       +      assert {ended, File.read!(file) == "before\n" <> shown() <> "after\n"} == {{"", "0\n"}, true},
       +             "show under #{redirect} ends 0, its whole answer in the file between the two lines, and nothing on standard error"
       +    end
       +  end
       +
          test "an answer of status 0 longer than a pipe holds is written whole to one that does not block, whose reader starts late" do
            file = RecsDb.TestTmp.path("stdout")
            flags = RecsDb.TestTmp.path("flags")

2. See it fail before any code is changed, for `BR-242 §1: Code is written only after a failing test of it`. `(cd recs_db && own_network mix test test/recs_db/main_test.exs)` gives 40 tests, 1 failure, "an answer written into a file its standard output shares with other commands…".
3. The code, for `IO-182 §0, §1: Exit statuses and streams of recs-db`; from inference 259; and what it rests on, in the two headings of docs/knowledge-base/ that write of /dev/stdout. `difference 3 | git apply`: main.ex writes through descriptor 1 itself where it is a plain file, and opens /dev/stdout anew where it is not, as before.

       diff --git a/docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org b/docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org
       index 08ceb51..f77868d 100644
       --- a/docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org
       +++ b/docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org
       @@ -56,7 +56,7 @@ no raise
        
        The write raises `:terminated` for a closed pipe and for a full device alike, and the cause (`:epipe`, `:enospc`) reaches only the logger line, which is printed or not depending on whether the escript halts first. A rescue of `:terminated` therefore cannot tell the two apart, and leaves the logger line on stderr in some runs.
        
       -A raw file opened on `/dev/stdout` with `[:append, :raw, :binary]` gives the cause itself from `:file.write/2`, and no logger line: `{:error, :epipe}` for the closed pipe, `{:error, :enospc}` for `/dev/full`, `:ok` to a pipe that is read. `:append` leaves what a file redirect already holds (`t4.exs` below, run as `(printf 'abc\n'; elixir t4.exs) > out`, leaves `abc` then `def`); `:write` truncates it. `{:fd, 0, 1}` is refused with `{:error, :badarg}`.
       +A raw file opened on `/dev/stdout` with `[:append, :raw, :binary]` gives the cause itself from `:file.write/2`, and no logger line: `{:error, :epipe}` for the closed pipe, `{:error, :enospc}` for `/dev/full`, `:ok` to a pipe that is read. `:append` leaves what a file redirect already holds (`t4.exs` below, run as `(printf 'abc\n'; elixir t4.exs) > out`, leaves `abc` then `def`), but what another command writes into the file after it is written over it, as "Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in" establishes; `:write` truncates it. `{:fd, 0, 1}` is refused with `{:error, :badarg}`.
        
        `t4.exs`, which prints the result of the write to stderr:
        
       @@ -84,12 +84,16 @@ Reading the mode, then matching the cause, in `recs_db/lib/recs_db/main.ex`, its
        defp write(:stdio, out) do
          if reading_alone?(), do: not_written(:ebadf)
        
       -  case :file.open(~c"/dev/stdout", [:append, :raw, :binary]) do
       +  case standard_output([:append, :raw, :binary]) do
            {:ok, device} -> raw_write(device, out)
            {:error, _} -> IO.write(:stdio, out)
          end
        end
        
       +defp standard_output(modes) do
       +  if File.regular?("/dev/stdout"), do: :prim_file.file_desc_to_ref(1, modes), else: :file.open(~c"/dev/stdout", modes)
       +end
       +
        defp reading_alone? do
          with {:ok, info} <- File.read("/proc/self/fdinfo/1"),
               [_, flags] <- Regex.run(~r/^flags:\s*([0-7]+)$/m, info) do
       diff --git a/docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org b/docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org
       index ed30f2c..1f5ff9d 100644
       --- a/docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org
       +++ b/docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org
       @@ -116,3 +116,28 @@ elixir prim.exs big | head -c0
        {:error, :eagain}
        65536
        #+end_example
       +
       +A file opened anew has an offset of its own. Where descriptor 1 is a plain file that several commands write into by one `>`, they share the offset of the descriptor (`open(2)`, `dup(2)`), and a write through the file opened anew does not move it: the next command writes where the one before that write ended, over what it wrote. A write by `:prim_file.file_desc_to_ref/2` goes through the descriptor and moves the offset the others share. Run on 2026-12-26, Elixir 1.19.5 on Erlang/OTP 28.3:
       +
       +#+begin_src sh
       +(echo before; elixir raw.exs; echo after) >out.txt; cat out.txt
       +#+end_src
       +
       +#+begin_example
       +:ok
       +before
       +after
       +#+end_example
       +
       +#+begin_src sh
       +(echo before; elixir prim.exs; echo after) >out.txt; cat out.txt
       +#+end_src
       +
       +#+begin_example
       +:ok
       +before
       +def
       +after
       +#+end_example
       +
       +`file_desc_to_ref/2` is internal to OTP, with no documentation, and may change in any release; OTP 28.3 calls it itself, in `application_controller.erl`, to read a configuration from a descriptor. `recs_db/lib/recs_db/main.ex` calls it where descriptor 1 is a plain file, which does not stop at `:eagain`, and opens `/dev/stdout` anew for a pipe or a device.
       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       index 06bfd12..a225189 100644
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -23,12 +23,18 @@ defmodule RecsDb.Main do
            # docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org: Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in
            if reading_alone?(), do: not_written(:ebadf)
        
       -    case :file.open(~c"/dev/stdout", [:append, :raw, :binary]) do
       +    case standard_output([:append, :raw, :binary]) do
              {:ok, device} -> raw_write(device, out)
              {:error, _} -> IO.write(:stdio, out)
            end
          end
        
       +  # IO-182 §0, §1: Exit statuses and streams of recs-db
       +  # docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org: Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in
       +  defp standard_output(modes) do
       +    if File.regular?("/dev/stdout"), do: :prim_file.file_desc_to_ref(1, modes), else: :file.open(~c"/dev/stdout", modes)
       +  end
       +
          defp reading_alone? do
            # docs/knowledge-base/opening-dev-stdout-anew-writes-into-a-file-descriptor-1-holds-for-reading-alone-and-proc-self-fdinfo-1-gives-the-mode-it-is-open-in.org: Opening /dev/stdout anew writes into a file descriptor 1 holds for reading alone, and /proc/self/fdinfo/1 gives the mode it is open in
            with {:ok, info} <- File.read("/proc/self/fdinfo/1"),

4. Run the suite after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)` gives 415 tests, 0 failures, with no warning. Those of `>>`, a pipe, a closed pipe, a closed standard output, /dev/full and a descriptor open for reading alone are among them, and stay as they are.
5. `git status --short` names the four files of steps 1 and 3, and nothing else but service/deps, where it is not ignored. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: an answer into a file shared with other commands is not written over by the next (IO-182)
