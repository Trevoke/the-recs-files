---
carried-out: 69c173b7bbde2ac20f8a91dfb8a20f1133e34f29
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The service as it is before this task deletes whole a folder that RECS_STORE names and that holds no records store: outside the tests, which name folders they made, start no service, and leave RECS_STORE unset, as the commands do. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-1-story-1-task-3.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       step() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan; }
       difference() { step $1 | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

The tests run in parts at once, each with a network, a HOME, a TMPDIR and a _build of its own; the longest file is run by its tests' lines, half and half, and whole_suite leaves out no test:

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && rm -rf "${P:?}/$1/_build" && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       sums() { tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt | awk '{ t += $1; f += $3 } END { print t " tests in all, " f " failures" }'; }
       whole_suite() { part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait; sums; }

The tests of this task are run by their lines, as a part of their own, by `these`:

       these() { part these $longest$(grep -nE '^ +test "' service/$longest | grep -E 'that holds|named like|above another|repository|person puts?|cut short left|committed file names|no one may read is named' | cut -d: -f1 | awk '{ printf ":%s", $0 }'); tail -qn 1 $P/out/these.txt; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there; and `(cd service && MIX_ENV=test own_network mix compile)` ends 0. A run that takes more than two minutes goes in the background, its output to a file of $P.

What a start does with the folder of its records store after this task, in the order it does it, once it has its place:
- It looks at what the folder holds, and writes and runs nothing to find out: a records store, by what Relate alone writes; nothing; no more than an earlier start left there; or other files. Other files are refused, by the words of `UI-152 §12, §13: The reply the service gives when a start fails`.
- A records store it starts on, as it is, once two questions it asks of Relate by a read-only open, which writes nothing, are answered: whether data files are there that no manifest.json names, as before, and whether the nodes are those of another Relate database, which is refused by the same words.
- Where the folder is not there, is empty, or holds what an earlier start left, and a copy is there, the clone of the copy is made beside the folder and looked into, as before. Then the folder is looked at again; what an earlier start left is removed; and the clone is put there by a rename, which the system refuses onto a folder that holds anything. Refused so, the start looks at the folder again, as at first.
- With no copy, what an earlier start left is removed, and relate serve makes the records store in a folder that is not there or is empty.

What the service still deletes, all of it in service/lib/recs_service/copy.ex, and why no file of anyone else's goes with it:
- `File.rmdir(clone)`, of the empty folder it made a line before to see that it can make one: it removes no folder that holds anything.
- `File.rm_rf(clone)`, of the clone relate clone made in this same start, or for this same answer to `recs-db check copy`, at a name the service drew, of 32 characters at random. It is reached only once the service has made and removed a folder of that name itself, and relate clone refuses a place where anything is. Once the clone is renamed into place nothing is at that name. No other call removes a folder that holds anything.
- `File.rm` in clear_folder!, by name, of the lock files, the writer files and the log cut short that @cut_short lists; only once every entry of the folder has been found in that list, a file and no link, with contents the list gives, and found so again half a second later, while no other start on that folder can remove any: a local socket, named for the folder, lets one start at a time do this, and is free again however that start ends. Without it, of two starts at once one removed the lock files the other's relate serve had just made. None of the contents listed is a person's or holds a record.
- `File.rmdir` in clear_folder!, of wal/, nodes/ and relationships/, after the files above: it removes no folder that holds anything. The folder of the records store itself is never removed.
`put_whole`, which renamed the folder aside and removed it whole, and `open_beside_files!`, which wrote lock files beside a person's files, go.

1. The tests, for `BR-273: A start takes only a folder not there or empty`, `UC-265 §3a, §3b, §3d, §3d1: Start the records service` and `UI-152 §12, §13: The reply the service gives when a start fails`. `difference 1 | git apply`. The three tests that expected a person's file to be given away, or to be started beside, go; those that take their place name only folders they have made. `these` gives "14 tests, 12 failures": the two that pass already are of a file in the folder of a records store that is there, and of two starts at once. The other lines of the two files change their citations alone, to the records that stand.

       diff --git a/service/test/recs_service/copy_test.exs b/service/test/recs_service/copy_test.exs
       index 1d82f49e3297c90ee36c90666f1661da69b1b84d..2005e256d75585bf211f1ba6f2f511a5a014c575 100644
       --- a/service/test/recs_service/copy_test.exs
       +++ b/service/test/recs_service/copy_test.exs
       @@ -45,15 +45,15 @@ defmodule RecsService.CopyTest do
            assert Copy.holds?(conn, version), "a move's node carries the version"
          end
        
       -  # BR-271: The records store's folder is the service's own, and is replaced whole
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # BR-273 §4: A start takes only a folder not there or empty
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a rename that finds a disk mounted on the records store's folder is refused by saying so, with the records store as given" do
            assert Copy.refusal("/disk/store/.", "/disk/store", :ebusy) ==
                     "/disk/store/. is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"
          end
        
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-152: The reply the service gives when a start fails
          test "a rename that fails for another cause is refused by the path of the folder and what the system says" do
            assert Copy.refusal("/disk/store/.", "/disk/store", :eacces) == "/disk/store: permission denied"
          end
       diff --git a/service/test/recs_service/start_copy_test.exs b/service/test/recs_service/start_copy_test.exs
       index a03876d77b1a2754197f7b9944533ef26c2fb91a..59b66850836e35ef7d167f78ea7eed54ec288191 100644
       --- a/service/test/recs_service/start_copy_test.exs
       +++ b/service/test/recs_service/start_copy_test.exs
       @@ -142,10 +142,10 @@ defmodule RecsService.StartCopyTest do
            store
          end
        
       -  # UC-261 §1a, §1a1: Start the records service
       +  # UC-265 §1a, §1a1: Start the records service
          # BR-256 §2: However the service ends, nothing it started still holds its records store
          # BR-270 §1: A start reads the copy only where the records store is missing
       -  # UI-143 §4: The reply the service gives when a start fails
       +  # UI-152 §4: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a start ended by kill -KILL or kill -TERM as the copy is cloned or the clone is held leaves no records store and the copy, which the next start takes; on SIGTERM it ends 1 and says that it was stopped first, that line alone" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -167,7 +167,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-270 §2, §3, §4: A start reads the copy only where the records store is missing
       -  # UC-261 §3, §4: Start the records service
       +  # UC-265 §3, §4: Start the records service
          test "a records store that is there is started on as it is, and the copy is left as it was, whatever each holds" do
            base = store_with!([Enum.at(@titles, 0)])
            {ahead, _} = ahead_of!(base)
       @@ -201,8 +201,8 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-261 §3c, §3c1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3c, §3c1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a copy whose manifest.json cannot be read is refused with its path, where the records store is not there" do
            {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
            File.write!(Path.join(copy, "manifest.json"), "<<<")
       @@ -216,10 +216,10 @@ defmodule RecsService.StartCopyTest do
            assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # UC-261 §2, §2d1, §2e1, §3: Start the records service
       -  # UI-143 §5, §7: The reply the service gives when a start fails
       +  # UC-265 §2, §2d1, §2e1, §3: Start the records service
       +  # UI-152 §5, §7: The reply the service gives when a start fails
          # IO-187 §host: The file that names the service's place
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-152: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a start whose place is refused, or has no address, makes no records store of the copy" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -241,8 +241,8 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-261 §2f, §2f1, §3: Start the records service
       -  # UI-143 §8, §9: The reply the service gives when a start fails
       +  # UC-265 §2f, §2f1, §3: Start the records service
       +  # UI-152 §8, §9: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a start whose place is taken, or cannot be had, makes no records store of the copy, and what holds the place answers on" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -269,8 +269,8 @@ defmodule RecsService.StartCopyTest do
            stop_service(holder)
          end
        
       -  # UC-261 §2, §2f, §2f1, §3: Start the records service
       -  # UI-143 §9: The reply the service gives when a start fails
       +  # UC-265 §2, §2f, §2f1, §3: Start the records service
       +  # UI-152 §9: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          test "a start has its place before it reads the copy, and another start there is refused as taken meanwhile" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -299,7 +299,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-270: A start reads the copy only where the records store is missing
       -  # UC-261 §3, §4: Start the records service
       +  # UC-265 §3, §4: Start the records service
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "where the copy is the records store itself, by its path or a link, or there is no copy, relate is not asked to clone" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -320,8 +320,8 @@ defmodule RecsService.StartCopyTest do
            assert answer(run_service(Map.put(script, "RECS_STORE", store), no_copy)) =~ id, "no copy gives the records store's rule"
          end
        
       -  # UC-261 §3c, §3c1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3c, §3c1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a copy that relate clone cannot read, and says nothing of, is named with what relate clone ended with" do
            {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
            env = %{"RECS_STORE" => Path.join(beside!(), "store"), "RECS_RELATE_BIN" => relate_cloning("exit 1")}
       @@ -329,7 +329,7 @@ defmodule RecsService.StartCopyTest do
            assert refused_line!(run_service(env, folder)) == @did_not_start <> copy <> ": relate clone ended with exit status 1"
          end
        
       -  # UC-261 §3b, §3b1: Start the records service
       +  # UC-265 §3b, §3b1: Start the records service
          # BR-272 §1: A first start with no copy makes an empty records store
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a records store that is not there, named with a last /. or /./, is made empty where there is no copy, or the copy holds no record change" do
       @@ -353,7 +353,7 @@ defmodule RecsService.StartCopyTest do
            assert File.dir?(Path.join(parent, "x/y")), "the records store is made under the folders that were not there"
          end
        
       -  # UC-261 §3b, §3b1: Start the records service
       +  # UC-265 §3b, §3b1: Start the records service
          # BR-272 §1: A first start with no copy makes an empty records store
          test "in a worktree with no copy, a records store that is not there is made empty" do
            {folder, _} = worktree!()
       @@ -362,19 +362,18 @@ defmodule RecsService.StartCopyTest do
            assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
          end
        
       -  # UC-261 §3b, §3b1: Start the records service
       -  # BR-272: A first start with no copy makes an empty records store
       -  test "in a worktree with no copy, a folder that holds no records store, but a file a person put in it or a lock file alone, is started on as an empty records store, and the file stays" do
       -    for file <- ["notes.txt", ".cypherlite.writer"] do
       +  # UC-265 §3b, §3b1: Start the records service
       +  # BR-273 §5: A start takes only a folder not there or empty
       +  @tag timeout: 240_000
       +  test "in a worktree with no copy, a folder that is empty or holds only what a start cut short left is started on as an empty records store" do
       +    for {said, files} <- [{"nothing", []} | left_by_a_start()] do
              {folder, _} = worktree!()
       -      store = make_folder!("recs-test-store")
       -      File.write!(Path.join(store, file), "")
       +      store = left!(files)
        
       -      for said <- ["the first start", "the next"] do
       +      for start <- ["the first start", "the next"] do
                started = run_service(%{"RECS_STORE" => store}, folder)
       -        assert match?({:answering, _}, started), "#{said} answers, beside #{file}, and does not end with #{inspect(started)}"
       -        assert answer(started) =~ ~r/\r\n\r\n\[\]\z/, "#{said} gives no rule, beside #{file}"
       -        assert File.exists?(Path.join(store, file)), "#{file} is still there after #{said}"
       +        assert match?({:answering, _}, started), "#{start} answers, on a folder that holds #{said}, and does not end with #{inspect(started)}"
       +        assert answer(started) =~ ~r/\r\n\r\n\[\]\z/, "#{start} gives no rule, on a folder that holds #{said}"
              end
            end
          end
       @@ -392,8 +391,8 @@ defmodule RecsService.StartCopyTest do
            refute File.exists?(Path.join(copy, "wal/.cypherlite.lock")), "the copy holds no write-ahead log lock file"
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a records store that is a file, or a folder no one may read, is refused with Relate's cause, beside a copy" do
            base = store_with!([Enum.at(@titles, 0)])
            parent = make_folder!("recs-test-store-parent")
       @@ -414,7 +413,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-254 §1: RECS_STORE names another folder for the records store
       -  # UC-261 §3, §4: Start the records service
       +  # UC-265 §3, §4: Start the records service
          test "a records store named with a last /. or /./ is started as the folder it names, and nothing is made inside it" do
            base = store_with!([Enum.at(@titles, 0)])
        
       @@ -431,8 +430,8 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-261 §3, §4: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3, §4: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a relate binary named by a path relative to the folder the service is started in is asked and run, and is said as given" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -461,8 +460,8 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a records store that is a link to a folder that is not there is refused with Relate's cause, not as one that is not there" do
            base = store_with!([Enum.at(@titles, 0)])
            ahead = store_as_copied!(base)
       @@ -479,7 +478,7 @@ defmodule RecsService.StartCopyTest do
            assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # UC-261 §3, §4: Start the records service
       +  # UC-265 §3, §4: Start the records service
          test "an absolute relate binary spelled through a link and .. is run as the system follows it" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -509,8 +508,8 @@ defmodule RecsService.StartCopyTest do
                   "the records store's rule is given"
          end
        
       -  # UC-261 §3c, §3c1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3c, §3c1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a copy that cannot be written into is refused by the path of the lock file that cannot be written" do
            base = store_with!([Enum.at(@titles, 0)])
            {folder, copy} = worktree!(base)
       @@ -521,8 +520,8 @@ defmodule RecsService.StartCopyTest do
                     @did_not_start <> Path.join(copy, ".cypherlite.lock") <> ": permission denied"
          end
        
       -  # UC-261 §3c, §3c1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3c, §3c1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a copy with no wal/ is refused by the path of the lock file that cannot be written, and no wal/ is made" do
            base = store_with!([Enum.at(@titles, 0)])
            {folder, copy} = worktree!(base)
       @@ -535,8 +534,8 @@ defmodule RecsService.StartCopyTest do
            refute File.exists?(Path.join(copy, "wal")), "the copy has no wal/ still"
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a records store in a folder no one may write into is refused by the path of the folder, with a copy" do
            base = store_with!([Enum.at(@titles, 0)])
            closed = closed!(make_folder!("recs-test-closed"))
       @@ -546,8 +545,8 @@ defmodule RecsService.StartCopyTest do
                     @did_not_start <> Path.join(closed, "none") <> ": permission denied"
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a records store in a folder that is a file is refused by the path of the file, with a copy" do
            base = store_with!([Enum.at(@titles, 0)])
            file = Path.join(make_folder!("recs-test-file"), "file")
       @@ -558,8 +557,8 @@ defmodule RecsService.StartCopyTest do
                     @did_not_start <> file <> ": not a directory"
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a folder for the clone that cannot be made beside a records store that is not there is refused by the clone's path" do
            parent = closed!(beside!())
            store = Path.join(parent, "store")
       @@ -581,8 +580,8 @@ defmodule RecsService.StartCopyTest do
                {"no-program", "relate binary cannot be run: ", true},
                {"no-interpreter", "relate binary cannot be run: ", true}
              ] do
       -    # UC-261 §4a, §4a1: Start the records service
       -    # UI-143: The reply the service gives when a start fails
       +    # UC-265 §4a, §4a1: Start the records service
       +    # UI-152: The reply the service gives when a start fails
            test "a relate binary #{name} is said as given, with nothing made beside the records store" do
              name = unquote(name)
              base = store_with!([Enum.at(@titles, 0)])
       @@ -615,8 +614,8 @@ defmodule RecsService.StartCopyTest do
                {"no-program", "relate binary cannot be run: "},
                {"no-interpreter", "relate binary cannot be run: "}
              ] do
       -    # UC-261 §4a, §4a1: Start the records service
       -    # UI-143: The reply the service gives when a start fails
       +    # UC-265 §4a, §4a1: Start the records service
       +    # UI-152: The reply the service gives when a start fails
            test "a relate binary #{name} is said as given, with nothing made beside a records store that is there" do
              name = unquote(name)
              base = store_with!([Enum.at(@titles, 0)])
       @@ -700,8 +699,8 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          # BR-270: A start reads the copy only where the records store is missing
          test "a records store of data files no manifest.json names, with no manifest.json and no .relate/, is refused, as STORE/." do
       @@ -710,8 +709,8 @@ defmodule RecsService.StartCopyTest do
            end)
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          # BR-270: A start reads the copy only where the records store is missing
          test "a records store of data files no manifest.json names, and no write-ahead log, is refused, as a link to it" do
       @@ -723,8 +722,8 @@ defmodule RecsService.StartCopyTest do
            end)
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          # BR-270: A start reads the copy only where the records store is missing
          test "a records store of data files whose manifest.json, written after, names none, is refused" do
       @@ -735,8 +734,8 @@ defmodule RecsService.StartCopyTest do
            end)
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a records store whose manifest.json holds <<< is refused with Relate's line" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -775,7 +774,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-256 §2: However the service ends, nothing it started still holds its records store
       -  # UC-261 §4: Start the records service
       +  # UC-265 §4: Start the records service
          test "a first start cut short, with a data file no manifest.json names, is there, and started on as an empty records store, whatever the copy holds" do
            store = cut_short_store!()
            {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))
       @@ -783,8 +782,8 @@ defmodule RecsService.StartCopyTest do
            assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a records store whose manifest.json holds <<< is refused with Relate's line at the first start of a relate that never ran" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -797,8 +796,8 @@ defmodule RecsService.StartCopyTest do
            assert refused_lines(run_service(env, folder)) == [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          test "a refusal whose cause holds the path of the records store says it once" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -813,7 +812,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-270 §1: A start reads the copy only where the records store is missing
       -  # UC-261 §3a, §3a1: Start the records service
       +  # UC-265 §3a, §3a1: Start the records service
          # BR-272 §2: A first start with no copy makes an empty records store
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a copy is taken for a records store not there, however it is named, and for an empty one of mode 0750, and nothing else is made" do
       @@ -892,8 +891,8 @@ defmodule RecsService.StartCopyTest do
            assert Enum.sort(File.ls!(disk)) == ["none", "real", "second"], "nothing named .copy- is beside the link or the folder"
          end
        
       -  # UC-261 §3c, §3c1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3c, §3c1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          # BR-272 §2: A first start with no copy makes an empty records store
          test "a copy that cannot be taken is refused, for a records store not there and an empty one, which are as they were" do
       @@ -1015,7 +1014,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-270 §1: A start reads the copy only where the records store is missing
       -  # UC-261 §3a, §3a1: Start the records service
       +  # UC-265 §3a, §3a1: Start the records service
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
          test "a copy is taken for a records store that is a link to a folder whose name holds ü, by a VM whose file names are latin1" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -1032,42 +1031,211 @@ defmodule RecsService.StartCopyTest do
            assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # BR-271 §1, §2: The records store's folder is the service's own, and is replaced whole
       -  test "a copy takes the place of a folder that holds only a file whose name is not UTF-8" do
       +  defp sh!(script, args), do: {_, 0} = System.cmd("sh", ["-ec", script, "sh" | args], stderr_to_stdout: true)
       +
       +  @everything_in """
       +  cd "$1"
       +  find . -printf '%y %m %n %i %l %p\\0' | LC_ALL=C sort -z | od -An -c
       +  find . -type f -exec sha256sum {} + | LC_ALL=C sort
       +  """
       +
       +  defp everything_in(folder) do
       +    {said, 0} = System.cmd("sh", ["-ec", @everything_in, "sh", folder], stderr_to_stdout: true)
       +    said
       +  end
       +
       +  defp other_files_line(given), do: @did_not_start <> given <> " holds other files and no records store; to name another folder, set RECS_STORE to it"
       +
       +  @notes_what_it_is_asked """
       +  #!/bin/sh
       +  echo "$@" >>"$0.asked"
       +  exit 1
       +  """
       +
       +  defp relate_that_is_never_asked! do
       +    script = Path.join(make_folder!("recs-test-never-asked"), "relate")
       +    File.write!(script, @notes_what_it_is_asked)
       +    File.chmod!(script, 0o755)
       +    script
       +  end
       +
       +  defp refused_as_it_was!(kinds, from) do
       +    for {said, prepare} <- kinds do
       +      parent = beside!()
       +      store = Path.join(parent, "store")
       +      File.mkdir_p!(store)
       +      File.write!(Path.join(parent, "notes.txt"), "a note beside")
       +      prepare.(store)
       +      before = everything_in(parent)
       +      {folder, copy} = worktree!(from)
       +      copy_before = bytes(copy)
       +      relate = relate_that_is_never_asked!()
       +
       +      assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)) == other_files_line(store),
       +             "the start is refused for #{said}"
       +
       +      assert everything_in(parent) == before, "the folder, and what is beside it, is as it was, for #{said}"
       +      assert bytes(copy) == copy_before, "the copy is as it was, for #{said}"
       +      refute File.exists?(relate <> ".asked"), "relate is not run, for #{said}"
       +    end
       +  end
       +
       +  defp files_of_a_person do
       +    [
       +      {"a file", &File.write!(Path.join(&1, "notes.txt"), "a note")},
       +      {"a hidden file alone", &File.write!(Path.join(&1, ".notes"), "")},
       +      {"a file whose name is not UTF-8", &sh!(~S|touch "$1/$(printf 'bad\377')"|, [&1])},
       +      {"an empty folder", &File.mkdir_p!(Path.join(&1, "papers"))},
       +      {"a link to a file", &File.ln_s!("../notes.txt", Path.join(&1, "notes"))},
       +      {"a link to nothing", &File.ln_s!("none", Path.join(&1, "notes"))}
       +    ]
       +  end
       +
       +  defp files_like_relates do
       +    [
       +      {"a file beside what a start cut short left", fn store -> sh!(~S|mkdir "$1/wal"; touch "$1/.cypherlite.lock" "$1/wal/.cypherlite.lock" "$1/notes.txt"|, [store]) end},
       +      {"a lock file with words of a person's", &File.write!(Path.join(&1, ".cypherlite.lock"), "keep")},
       +      {"a writer file with words of a person's", &File.write!(Path.join(&1, ".cypherlite.writer"), "keep")},
       +      {"a lock file that is a link", &File.ln_s!("../notes.txt", Path.join(&1, ".cypherlite.lock"))},
       +      {"a wal/ that is a link to an empty folder", fn store -> sh!(~S|mkdir "$1/../elsewhere"; ln -s ../elsewhere "$1/wal"|, [store]) end},
       +      {"a wal/ with a log of a person's", fn store -> sh!(~S|mkdir "$1/wal"; echo 'Monday: rain' >"$1/wal/00000001.log"|, [store]) end},
       +      {"a nodes/ with a file of a person's", fn store -> sh!(~S|mkdir "$1/nodes"; echo 'a note' >"$1/nodes/notes.txt"|, [store]) end},
       +      {"a manifest.json of another program", &File.write!(Path.join(&1, "manifest.json"), ~S|{"name": "app", "icons": []}|)}
       +    ]
       +  end
       +
       +  # BR-273 §1, §7: A start takes only a folder not there or empty
       +  # UC-265 §3d, §3d1: Start the records service
       +  # UI-152 §13: The reply the service gives when a start fails
       +  for {copy, from} <- [{"a copy", quote(do: store_with!([Enum.at(@titles, 0)]))}, {"no copy", nil}] do
       +    @tag timeout: 240_000
       +    test "a folder that holds no records store but a person's files is refused, with #{copy}, and is as it was" do
       +      refused_as_it_was!(files_of_a_person(), unquote(from))
       +    end
       +
       +    @tag timeout: 240_000
       +    test "a folder whose files are named like Relate's and are not a start's is refused, with #{copy}, and is as it was" do
       +      refused_as_it_was!(files_like_relates(), unquote(from))
       +    end
       +  end
       +
       +  # BR-273 §2: A start takes only a folder not there or empty
       +  test "the folder one level above another system's records store is refused, with a copy and with none, and that records store is as it was" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {folder, _} = worktree!(base)
       -    store = Path.join(beside!(), "store")
       +    museum = store_with!([Enum.at(@titles, 1)])
       +
       +    for from <- [base, nil], do: refused_as_it_was!([{"another system's records store", &File.cp_r!(museum, Path.join(&1, "museum"))}], from)
       +  end
       +
       +  # BR-273 §3: A start takes only a folder not there or empty
       +  test "the system's own repository, and the folder its copy is in, are refused, and the repository is as it was" do
       +    base = store_with!([Enum.at(@titles, 0)])
       +
       +    for from <- [base, nil], within <- [".", "records"] do
       +      {folder, copy} = worktree!(from)
       +      repository = Path.dirname(folder)
       +      File.mkdir_p!(Path.dirname(copy))
       +      if from == nil, do: File.write!(Path.join(repository, "records/notes.txt"), "a note")
       +      File.write!(Path.join(repository, ".git/HEAD"), "ref: refs/heads/main\n")
       +      before = everything_in(repository)
       +      store = Path.join(repository, within)
       +
       +      assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) == other_files_line(store), "the start is refused for #{within}"
       +      assert everything_in(repository) == before, "the repository is as it was, for #{within}"
       +      assert File.ls!(Path.dirname(repository)) |> Enum.filter(&(&1 =~ ".copy-")) == [], "no clone is left beside the repository, for #{within}"
       +    end
       +  end
       +
       +  # BR-273: A start takes only a folder not there or empty
       +  # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
       +  test "a folder that holds another Relate database is refused, with a copy and with none, and is as it was" do
       +    base = store_with!([Enum.at(@titles, 0)])
       +    parent = beside!()
       +    other = Path.join(parent, "store")
       +    {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["-d", other, "--json", "UNWIND range(1, 5) AS n CREATE (:Painting {n: n})"], stderr_to_stdout: true)
       +
       +    for from <- [base, nil] do
       +      before = everything_in(parent)
       +      {folder, _} = worktree!(from)
       +
       +      assert refused_line!(run_service(%{"RECS_STORE" => other}, folder)) == other_files_line(other)
       +      assert everything_in(parent) == before, "the other Relate database is as it was"
       +    end
       +  end
       +
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
       +  test "a folder in the folder that no one may read is named, and the start is refused, with a copy and with none" do
       +    base = store_with!([Enum.at(@titles, 0)])
       +
       +    for from <- [base, nil] do
       +      store = Path.join(beside!(), "store")
       +      wal = Path.join(store, "wal")
       +      File.mkdir_p!(wal)
       +      File.chmod!(wal, 0o000)
       +      on_exit(fn -> File.chmod!(wal, 0o755) end)
       +      {folder, _} = worktree!(from)
       +
       +      assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) == @did_not_start <> wal <> ": permission denied"
       +      assert File.ls!(store) == ["wal"], "the folder holds what it held"
       +      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is beside the folder"
       +    end
       +  end
       +
       +  # UI-152 §12: The reply the service gives when a start fails
       +  # BR-254 §4: RECS_STORE names another folder for the records store
       +  test "where the committed file names the folder that holds other files, the start says to move them" do
       +    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))
       +    docs = Path.join(Path.dirname(folder), "docs")
       +    File.mkdir_p!(docs)
       +    File.write!(Path.join(docs, "records-store.name"), "lending-library-7k3m9x2q\n")
       +    home = make_folder!("recs-test-home")
       +    store = Path.join(home, ".local/share/the-recs-files/stores/lending-library-7k3m9x2q")
            File.mkdir_p!(store)
       -    {_, 0} = System.cmd("sh", ["-c", ~S|touch "$1/$(printf 'bad\377')"|, "sh", store])
       +    File.write!(Path.join(store, "notes.txt"), "a note")
        
       -    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the copy's rule is given")
       -    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
       +    for value <- [nil, ""] do
       +      env = %{"HOME" => home, "XDG_CONFIG_HOME" => Path.join(home, "config"), "RECS_STORE" => value}
       +
       +      assert refused_line!(run_service(env, folder)) ==
       +               @did_not_start <> store <> " holds other files and no records store; to start in it, move them to another folder"
       +
       +      assert File.ls!(store) == ["notes.txt"], "the folder holds the file alone"
       +    end
          end
        
       -  # BR-271 §1, §2, §4: The records store's folder is the service's own, and is replaced whole
       -  # UC-261 §3a, §3a1: Start the records service
       -  test "a file a person put in a folder that holds no records store goes with it where the copy takes its place, and one beside the folder stays" do
       +  # BR-273 §1: A start takes only a folder not there or empty
       +  test "a file a person puts in the folder as the copy is cloned stays, and the start is refused" do
       +    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
       +    store = Path.join(beside!(), "store")
       +    script = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nmkdir #{store}; echo 'a note' >#{store}/notes.txt\nexit $status")
       +    copy_before = snapshot(copy)
       +
       +    assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) == other_files_line(store)
       +
       +    assert File.read(Path.join(store, "notes.txt")) == {:ok, "a note\n"}, "the file is as it was"
       +    assert File.ls!(store) == ["notes.txt"], "the folder holds the file alone"
       +    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the folder"
       +    assert snapshot(copy) == copy_before, "the copy is as it was"
       +  end
       +
       +  # BR-273 §4: A start takes only a folder not there or empty
       +  test "a file beside an empty folder stays as the copy takes that folder" do
            base = store_with!([Enum.at(@titles, 0)])
            store = Path.join(beside!(), "store")
            File.mkdir_p!(store)
       -    File.chmod!(store, 0o750)
       -    inside = Path.join(store, "notes.txt")
            beside = Path.join(Path.dirname(store), "notes.txt")
       -    for file <- [inside, beside], do: File.write!(file, "a note")
       -    {folder, copy} = worktree!(base)
       -    copy_before = snapshot(copy)
       +    File.write!(beside, "a note")
       +    {folder, _} = worktree!(base)
        
       -    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the copy's rule is given")
       +    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the copy's rule is given")
        
       -    refute File.exists?(inside), "the file in the folder is gone with it"
            assert File.read(beside) == {:ok, "a note"}, "the file beside the folder is as it was"
            assert Enum.sort(File.ls!(Path.dirname(store))) == ["notes.txt", "store"], "nothing else is left beside the records store"
       -    assert mode_of(store) == 0o750, "the folder has the mode it had"
       -    assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # BR-271 §3: The records store's folder is the service's own, and is replaced whole
       -  # UC-261 §3, §4: Start the records service
       +  # BR-273 §6: A start takes only a folder not there or empty
       +  # UC-265 §3, §4: Start the records service
          test "a file a person put in the folder of a records store stays, whatever the copy holds" do
            base = store_with!([Enum.at(@titles, 0)])
            {ahead, _} = ahead_of!(base)
       @@ -1081,15 +1249,48 @@ defmodule RecsService.StartCopyTest do
            assert File.read(inside) == {:ok, "a note"}, "the file in the folder is as it was"
          end
        
       +  # docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
       +  defp left_by_a_start do
       +    {root, wal} = {{".cypherlite.lock", "CYPHERLITE-LOCK-v1 root\n"}, {"wal/.cypherlite.lock", "CYPHERLITE-LOCK-v1 wal\n"}}
       +    writers = [{".cypherlite.writer", ""}, {"wal/.cypherlite.writer", ""}]
       +
       +    [
       +      {"an empty lock file", [{".cypherlite.lock", ""}]},
       +      {"an empty lock file and an empty wal/", [{".cypherlite.lock", ""}, "wal"]},
       +      {"two empty lock files", [{".cypherlite.lock", ""}, {"wal/.cypherlite.lock", ""}]},
       +      {"one lock file written", [root, {"wal/.cypherlite.lock", ""}]},
       +      {"each lock and writer file", [root, wal | writers]},
       +      {"each lock and writer file and a log cut short", [root, wal, {"wal/00000001.log", "MDB"} | writers]},
       +      {"each lock and writer file and empty folders", [root, wal, "nodes", "relationships" | writers]}
       +    ]
       +  end
       +
       +  defp left!(files) do
       +    store = Path.join(beside!(), "store")
       +    File.mkdir_p!(store)
       +
       +    for file <- files do
       +      case file do
       +        {name, contents} ->
       +          File.mkdir_p!(Path.dirname(Path.join(store, name)))
       +          File.write!(Path.join(store, name), contents)
       +
       +        folder ->
       +          File.mkdir_p!(Path.join(store, folder))
       +      end
       +    end
       +
       +    store
       +  end
       +
       +  # BR-273 §5: A start takes only a folder not there or empty
          # BR-270 §1: A start reads the copy only where the records store is missing
       -  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
       -  test "a folder that holds lock files and folders alone holds no records store, and the copy takes its place" do
       +  @tag timeout: 240_000
       +  test "a folder that holds only what a start cut short left is taken for the copy" do
            base = store_with!([Enum.at(@titles, 0)])
        
       -    for {said, files} <- [{"a lock file", [".cypherlite.lock"]}, {"each lock and writer file", @held_files}] do
       -      store = Path.join(beside!(), "store")
       -      for folder <- ["nodes", "relationships", "wal"], do: File.mkdir_p!(Path.join(store, folder))
       -      for file <- files, do: File.cp!(Path.join(base, file), Path.join(store, file))
       +    for {said, files} <- left_by_a_start() do
       +      store = left!(files)
              {folder, _} = worktree!(base)
        
              answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the copy's rule is given for #{said}")
       @@ -1097,6 +1298,28 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       +  # BR-273 §5: A start takes only a folder not there or empty
       +  # BR-270 §1: A start reads the copy only where the records store is missing
       +  # ADR-206 §Decision: Run relate serve as the one writer of the records store
       +  test "of two starts at once on a folder a start cut short left, with a copy and with none, one answers and the other is refused, and one records store is there" do
       +    base = store_with!([Enum.at(@titles, 0)])
       +
       +    for from <- [base, nil] do
       +      {folder, _} = worktree!(from)
       +      {_, files} = List.keyfind(left_by_a_start(), "each lock and writer file", 0)
       +      store = left!(files)
       +      begun = for _ <- 1..2, do: begin_service(%{"RECS_STORE" => store}, folder)
       +      started = Enum.map(begun, &await_started/1)
       +      on_exit(fn -> for {:answering, _} = one <- started, do: stop_service(one) end)
       +
       +      assert [{:answering, %{http_port: port}}] = Enum.filter(started, &match?({:answering, _}, &1)), "one of the two answers"
       +      assert [other] = Enum.reject(started, &match?({:answering, _}, &1))
       +      assert refused_line!(other) =~ ~r/#{@did_not_start}storage (locked: |error: ambiguous legacy storage role)/, "the other is refused as Relate refuses a second writer"
       +      if from, do: assert(http_get(port, "/projections/BR") =~ rule_id(base), "the one that answers gives the copy's rule")
       +      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
       +    end
       +  end
       +
          for signal <- ["KILL", "TERM"] do
            # BR-270 §1: A start reads the copy only where the records store is missing
            # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
       @@ -1134,7 +1357,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-270 §2: A start reads the copy only where the records store is missing
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-152: The reply the service gives when a start fails
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
          test "a records store that is a link to a folder whose name is not UTF-8 is started on as it is, and where the folder is empty the start is refused with the link's path" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -1154,7 +1377,7 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-152: The reply the service gives when a start fails
          test "what relate clone says is said by its first line that is not blank" do
            base = store_with!([Enum.at(@titles, 0)])
            {folder, copy} = worktree!(base)
       @@ -1180,7 +1403,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-267 §1, §3: The service has Relate report no usage metrics
       -  # UC-261 §3a1, §4: Start the records service
       +  # UC-265 §3a1, §4: Start the records service
          test "each relate the service runs reports no usage metrics where the record keeper has turned them on, and leaves their setting as it is" do
            base = store_with!([Enum.at(@titles, 0)])
            store = Path.join(beside!(), "store")

2. The refusal, and the two entries of docs/knowledge-base/ that say how what a start left is known, and how one start keeps another out as it removes it, for the same records and `BR-270 §1: A start reads the copy only where the records store is missing`. `difference 2 | git apply`. `these` gives "14 tests, 0 failures".

       diff --git a/docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org b/docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org
       new file mode 100644
       index 0000000000000000000000000000000000000000..9ecc4e113b13122a2b32fb736ff7cf4aad931983
       --- /dev/null
       +++ b/docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org
       @@ -0,0 +1,40 @@
       +#+TITLE: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
       +
       +*What it establishes.* A local socket whose name begins with a zero byte is
       +known by that name alone, in the network namespace it is in, and makes no file.
       +While one process listens on it, a second that asks to is refused with
       +=:eaddrinuse=, in the same VM or in another; once the first closes it, or is
       +killed with SIGKILL, the next is given it. So one start of the service can keep
       +another out for a moment, and leaves nothing that a killed start would have to
       +have cleaned up.
       +
       +*On the sources.* A run on Linux 7.3.7 on 2026-12-26, with Elixir 1.19.5 on
       +Erlang/OTP 28.3, of =elixir sock.exs= in a folder that holds that file alone.
       +
       +#+begin_src elixir
       +name = <<0, "recs-kb-", 200, 1, 2>>
       +listen = fn -> :gen_tcp.listen(0, ifaddr: {:local, name}) end
       +{:ok, one} = listen.()
       +IO.inspect(System.argv() != [] or listen.(), label: "a second, while the first is held")
       +if System.argv() != [], do: Process.sleep(:infinity)
       +IO.inspect(File.ls!("."), label: "the folder holds")
       +:gen_tcp.close(one)
       +{:ok, two} = listen.()
       +IO.puts("once the first is closed, one listens")
       +:gen_tcp.close(two)
       +port = Port.open({:spawn_executable, System.find_executable("elixir")}, [:binary, args: ["sock.exs", "hold"]])
       +{:os_pid, pid} = Port.info(port, :os_pid)
       +Process.sleep(4000)
       +IO.inspect(listen.(), label: "while another VM holds it")
       +System.cmd("kill", ["-KILL", "#{pid}"])
       +Process.sleep(200)
       +IO.inspect(elem(listen.(), 0), label: "once that VM is killed")
       +#+end_src
       +
       +#+begin_example
       +a second, while the first is held: {:error, :eaddrinuse}
       +the folder holds: ["sock.exs"]
       +once the first is closed, one listens
       +while another VM holds it: {:error, :eaddrinuse}
       +once that VM is killed: :ok
       +#+end_example
       diff --git a/docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org b/docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org
       new file mode 100644
       index 0000000000000000000000000000000000000000..af159ebaacc0d7b92143740d480aa1b98f8f0470
       --- /dev/null
       +++ b/docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org
       @@ -0,0 +1,56 @@
       +#+TITLE: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
       +
       +*What it establishes.* A writing =relate serve= (Relate 1.2.0), killed with
       +SIGKILL as it makes a store in a folder that is not there or is empty, leaves
       +in it no more than =.cypherlite.lock=, =.cypherlite.writer= and =wal/=, which
       +holds a lock file and a writer file of its own, until =wal/00000001.log= is
       +there. A writer file is empty; a lock file is empty, or holds its one line
       +whole; a log that nothing was written to is the 8 bytes =MDBWAL01=. So these
       +files are known by their names and contents, and none holds anything a person
       +or a store has written. In 660 runs the log was there within about a
       +millisecond of the first file. Where the folder holds a =manifest.json= of
       +another program, =relate serve= refuses to open it, and by then has written the
       +same files beside it: a folder is not left as it was by asking =relate serve=
       +whether it can be opened.
       +
       +*On the sources.* Runs on Linux on 2026-12-26 with =.relate/bin/relate=
       +(v1.2.0), named by =R=, in a scratch folder with a HOME of its own and
       +=RELATE_TELEMETRY=0=. =shape= gives each path under a folder with what the
       +file holds.
       +
       +#+begin_src python
       +for pre in (0, 1):              # the folder not there, then there and empty
       +  for i in range(330):
       +    shutil.rmtree("n", ignore_errors=True)
       +    if pre: os.mkdir("n")
       +    p = subprocess.Popen([R, "serve", "--database", "n", "--bolt", "0", "--mcp", "stdio", "--auth", "none"], stdin=PIPE, stdout=DEVNULL, stderr=DEVNULL)
       +    while not (os.path.isdir("n") and (not pre or os.listdir("n"))): pass
       +    time.sleep(0.00004 * i); p.kill(); p.wait()
       +    seen[shape("n")] += 1
       +#+end_src
       +
       +#+begin_example
       +root and wal stand for the lines CYPHERLITE-LOCK-v1 root and CYPHERLITE-LOCK-v1 wal
       +  2  .cypherlite.lock empty
       +  2  .cypherlite.lock empty, wal/
       +  9  .cypherlite.lock empty, wal/.cypherlite.lock empty
       +  1  .cypherlite.lock root,  wal/.cypherlite.lock empty
       +  1  .cypherlite.lock root,  wal/.cypherlite.lock wal, .cypherlite.writer empty
       + 10  .cypherlite.lock root,  wal/.cypherlite.lock wal, both .cypherlite.writer empty
       +635  the same, and wal/00000001.log holding MDBWAL01
       +#+end_example
       +
       +#+begin_src sh
       +mkdir web; echo '{"name":"app","icons":[]}' >web/manifest.json
       +sleep 2 | timeout 1 $R serve --database web --bolt 0 --mcp stdio --auth none
       +find web -type f -printf '%P %s\n'
       +#+end_src
       +
       +#+begin_example
       +Error: Failed to open Relate: storage error: missing field `format_version` at line 1 column 25
       +.cypherlite.writer 0
       +wal/.cypherlite.writer 0
       +wal/.cypherlite.lock 23
       +.cypherlite.lock 0
       +manifest.json 26
       +#+end_example
       diff --git a/service/lib/recs_service/config.ex b/service/lib/recs_service/config.ex
       index 8d09d2e59bd61c7feaacd6a88ab4a7a7d76d8540..d30cc27074ea259de639f14a22d7bd4e5bfea580 100644
       --- a/service/lib/recs_service/config.ex
       +++ b/service/lib/recs_service/config.ex
       @@ -1,5 +1,5 @@
        defmodule RecsService.Config do
       -  # UC-261 §3, §4: Start the records service
       +  # UC-265 §3, §4: Start the records service
          def relate_bin do
            case relate_bin_as_given() do
              "" -> ""
       @@ -13,7 +13,7 @@ defmodule RecsService.Config do
          end
        
          # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
       -  # UI-143 §2: The reply the service gives when a start fails
       +  # UI-152 §2: The reply the service gives when a start fails
          def store do
            case System.get_env("RECS_STORE", "") do
              "" ->
       @@ -27,6 +27,9 @@ defmodule RecsService.Config do
            end
          end
        
       +  # BR-254 §2, §4: RECS_STORE names another folder for the records store
       +  def store_set?, do: System.get_env("RECS_STORE", "") != ""
       +
          # BR-251: A committed file names the records store's folder, once
          # BR-250 §1: The records store is kept outside the repository by default
          # IO-186 §readable-name, §drawn: The file that names the records store's folder
       @@ -40,7 +43,7 @@ defmodule RecsService.Config do
                if Regex.match?(~r/\A([a-z0-9]+-)+[a-z0-9]{8}\z/, line) do
                  Path.expand("~/.local/share/the-recs-files/stores/" <> line)
                else
       -          # UI-143 §1: The reply the service gives when a start fails
       +          # UI-152 §1: The reply the service gives when a start fails
                  raise ArgumentError, file <> " does not name a folder: " <> line
                end
        
       @@ -49,7 +52,7 @@ defmodule RecsService.Config do
                raise ArgumentError, file <> " is not there, and no other folder is named for the records store"
        
              {:error, cause} ->
       -        # UI-143: The reply the service gives when a start fails
       +        # UI-152: The reply the service gives when a start fails
                raise ArgumentError, file <> ": " <> to_string(:file.format_error(cause))
            end
          end
       @@ -62,7 +65,7 @@ defmodule RecsService.Config do
            end
          end
        
       -  # UC-261 §1, §3a, §3b, §3c: Start the records service
       +  # UC-265 §1, §3a, §3b, §3c: Start the records service
          def copy do
            case worktree(File.cwd!()) do
              nil ->
       @@ -80,7 +83,7 @@ defmodule RecsService.Config do
          @place_file "docs/records-service.place"
        
          # BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it
       -  # UI-143 §7: The reply the service gives when a start fails
       +  # UI-152 §7: The reply the service gives when a start fails
          def place do
            case System.get_env("RECS_PLACE", "") do
              "" -> named_place()
       @@ -88,7 +91,7 @@ defmodule RecsService.Config do
            end
          end
        
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-152: The reply the service gives when a start fails
          defp first_line(value) do
            [first | _] = lines = lines(value)
            Enum.find(lines, first, &(String.trim(&1) != ""))
       @@ -102,11 +105,11 @@ defmodule RecsService.Config do
            case file && File.read(file) do
              {:ok, text} ->
                line = held_line(file, text, "a place")
       -        # UI-143 §5: The reply the service gives when a start fails
       +        # UI-152 §5: The reply the service gives when a start fails
                read_place(line, @place_file) || raise ArgumentError, file <> " does not name a place: " <> line
        
              {:error, cause} when cause not in [:enoent, :enotdir] ->
       -        # UI-143: The reply the service gives when a start fails
       +        # UI-152: The reply the service gives when a start fails
                raise ArgumentError, file <> ": " <> to_string(:file.format_error(cause))
        
              _ ->
       @@ -114,7 +117,7 @@ defmodule RecsService.Config do
            end
          end
        
       -  # UI-143 §3, §6, §10, §11: The reply the service gives when a start fails
       +  # UI-152 §3, §6, §10, §11: The reply the service gives when a start fails
          defp held_line(file, text, named) do
            [first | others] = lines = lines(text)
        
       diff --git a/service/lib/recs_service/copy.ex b/service/lib/recs_service/copy.ex
       index b2fd3f4d008984b60d133b677448cdd6ec3fc4ce..e02c818cd3b59546573efa927a6f19052fb76ac9 100644
       --- a/service/lib/recs_service/copy.ex
       +++ b/service/lib/recs_service/copy.ex
       @@ -11,35 +11,162 @@ defmodule RecsService.Copy do
        
          def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}
        
       -  # UC-261 §3, §3a, §3b, §3c: Start the records service
       +  # UC-265 §3, §3a, §3b, §3c, §3d, §3d1: Start the records service
          # BR-270: A start reads the copy only where the records store is missing
       +  # BR-272 §1: A first start with no copy makes an empty records store
       +  # BR-273: A start takes only a folder not there or empty
          def start_link(opts) do
            {store, copy} = {Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy)}
            RelateProcess.make_folder!(Path.dirname(folder_of(store)))
       -
       -    cond do
       -      there?(store) -> refuse_unnamed_files!(store)
       -      copy != nil -> with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store))
       -      true -> open_beside_files!(folder_of(store))
       -    end
       -
       +    begin(store, copy)
            :ignore
          rescue
            error -> {:error, {error, __STACKTRACE__}}
          end
        
       -  # UC-261 §3b, §3b1: Start the records service
       -  # BR-272: A first start with no copy makes an empty records store
       -  # docs/knowledge-base/a-writer-refuses-a-folder-that-holds-files-of-a-persons-alone-and-opens-it-as-an-empty-store-beside-them-once-its-two-lock-files-name-each-directorys-role.org: A writer refuses a folder that holds files of a person's alone, and opens it as an empty store beside them once its two lock files name each directory's role
       -  defp open_beside_files!(folder) do
       -    if match?({:ok, [_ | _]}, File.ls(folder)) do
       -      RelateProcess.make_folder!(Path.join(folder, "wal"))
       -      write_lock_files!(folder)
       +  defp begin(store, copy) do
       +    case holds(store) do
       +      :records_store ->
       +        refuse_no_records_store!(store)
       +
       +      :other_files ->
       +        refuse_other_files!(store)
       +
       +      _ when copy != nil ->
       +        with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store))
       +
       +      :cut_short ->
       +        clear!(store)
       +        begin(store, copy)
       +
       +      :nothing ->
       +        :ok
            end
          end
        
       +  # BR-273 §5: A start takes only a folder not there or empty
       +  # docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
       +  @cut_short %{
       +    ".cypherlite.lock" => ["", "CYPHERLITE-LOCK-v1 root\n"],
       +    ".cypherlite.writer" => [""],
       +    "wal" => %{
       +      ".cypherlite.lock" => ["", "CYPHERLITE-LOCK-v1 wal\n"],
       +      ".cypherlite.writer" => [""],
       +      "00000001.log" => ["", "M", "MD", "MDB", "MDBW", "MDBWA", "MDBWAL", "MDBWAL0"]
       +    },
       +    "nodes" => %{},
       +    "relationships" => %{}
       +  }
       +
          # BR-270 §1: A start reads the copy only where the records store is missing
       -  # BR-271 §1, §3: The records store's folder is the service's own, and is replaced whole
       +  # BR-273: A start takes only a folder not there or empty
       +  defp holds(store) do
       +    folder = folder_of(store)
       +
       +    case names(folder) do
       +      {:ok, []} -> :nothing
       +      {:ok, _} -> if records_store?(folder), do: :records_store, else: if(left?(folder <> "/.", @cut_short), do: :cut_short, else: :other_files)
       +      {:error, _} -> if File.lstat(folder) == {:error, :enoent}, do: :nothing, else: :records_store
       +    end
       +  end
       +
       +  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
       +  defp names(folder) do
       +    with {:ok, names} <- :file.list_dir_all(folder), do: {:ok, Enum.map(names, &if(is_list(&1), do: List.to_string(&1), else: &1))}
       +  end
       +
       +  defp records_store?(folder) do
       +    said(Path.join(folder, "manifest.json"), &File.read/1, "") =~ ~s("format_version") or
       +      Enum.any?(["nodes", "relationships"], fn kind -> Enum.any?(said(Path.join(folder, kind), &names/1, []), &String.ends_with?(&1, ".parquet")) end) or
       +      Enum.any?(said(Path.join(folder, "wal"), &names/1, []), &(&1 =~ ~r/\A\d{8}\.log\z/ and log?(Path.join([folder, "wal", &1]))))
       +  end
       +
       +  defp log?(path), do: said(path, fn path -> File.open(path, [:read], &IO.binread(&1, 8)) end, "") == "MDBWAL01"
       +
       +  defp said(path, ask, none) do
       +    case ask.(path) do
       +      {:ok, said} -> said
       +      {:error, cause} when cause in [:enoent, :enotdir, :eisdir] -> none
       +      {:error, cause} -> RelateProcess.refuse!(path, cause)
       +    end
       +  end
       +
       +  defp left?(path, held) do
       +    case {held, File.lstat(path)} do
       +      {%{}, {:ok, %File.Stat{type: :directory}}} -> Enum.all?(said(path, &names/1, []), &(held[&1] != nil and left?(Path.join(path, &1), held[&1])))
       +      {[_ | _], {:ok, %File.Stat{type: :regular, size: size}}} when size < 100 -> said(path, &File.read/1, nil) in held
       +      _ -> false
       +    end
       +  end
       +
       +  # BR-273 §5: A start takes only a folder not there or empty
       +  # docs/knowledge-base/what-a-relate-serve-killed-as-it-makes-a-store-leaves-before-its-log-is-its-lock-and-writer-files-each-empty-or-whole-and-one-refused-over-another-programs-manifest-leaves-them-too.org: What a relate serve killed as it makes a store leaves before its log is its lock and writer files, each empty or whole, and one refused over another program's manifest leaves them too
       +  defp clear!(store) do
       +    alone(store, fn ->
       +      if holds(store) == :cut_short do
       +        Process.sleep(500)
       +        if holds(store) == :cut_short, do: clear_folder!(folder_of(store), @cut_short)
       +      end
       +    end)
       +  end
       +
       +  # ADR-206 §Decision: Run relate serve as the one writer of the records store
       +  # docs/knowledge-base/on-linux-an-abstract-local-socket-name-is-held-by-one-process-at-a-time-makes-no-file-and-is-free-once-that-process-ends-however-it-ends.org: On Linux an abstract local socket name is held by one process at a time, makes no file, and is free once that process ends, however it ends
       +  defp alone(store, fun, tries \\ 200) do
       +    {:ok, %File.Stat{major_device: device, inode: inode}} = File.stat(folder_of(store))
       +
       +    case :gen_tcp.listen(0, ifaddr: {:local, <<0, "recs-service-#{device}-#{inode}">>}) do
       +      {:ok, held} ->
       +        try do
       +          fun.()
       +        after
       +          :gen_tcp.close(held)
       +        end
       +
       +      {:error, :eaddrinuse} when tries > 0 ->
       +        Process.sleep(50)
       +        alone(store, fun, tries - 1)
       +
       +      {:error, cause} ->
       +        RelateProcess.refuse!(folder_of(store), cause)
       +    end
       +  end
       +
       +  defp clear_folder!(folder, held) do
       +    for {name, held} <- held, path = Path.join(folder, name) do
       +      if is_map(held), do: clear_folder!(path, held)
       +
       +      case if(is_map(held), do: File.rmdir(path), else: File.rm(path)) do
       +        :ok -> :ok
       +        {:error, cause} when cause in [:enoent, :enotdir, :eexist, :enotempty] -> :ok
       +        {:error, cause} -> RelateProcess.refuse!(path, cause)
       +      end
       +    end
       +
       +    :ok
       +  end
       +
       +  # UI-152 §12, §13: The reply the service gives when a start fails
       +  defp refuse_other_files!(store) do
       +    another = if Config.store_set?(), do: "to name another folder, set RECS_STORE to it", else: "to start in it, move them to another folder"
       +    raise ArgumentError, store <> " holds other files and no records store; " <> another
       +  end
       +
       +  # BR-273: A start takes only a folder not there or empty
       +  # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
       +  @foreign """
       +  MATCH (n) WITH count(n) AS nodes, count(CASE WHEN n:Clock OR n:Record OR n:Part THEN 1 END) AS known
       +  RETURN nodes > 0 AND known = 0 AS foreign
       +  """
       +
       +  defp refuse_no_records_store!(store) do
       +    refuse_unnamed_files!(store)
       +    RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
       +    {output, _} = RelateProcess.run(Config.relate_bin(), ["-d", folder_of(store), "--read-only", "--json", @foreign])
       +    if output =~ ~s("foreign":true), do: refuse_other_files!(store)
       +  end
       +
       +  # UC-265 §3a, §3b, §3c: Start the records service
          # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
          def there?(store) do
            folder = folder_of(store)
       @@ -57,8 +184,8 @@ defmodule RecsService.Copy do
            end
          end
        
       -  # UC-261 §3a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §3a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
          defp refuse_unreadable_link!(store) do
            place = place(store)
       @@ -66,8 +193,8 @@ defmodule RecsService.Copy do
            if unread? or not String.valid?(place), do: RelateProcess.refuse!(folder_of(store), :einval)
          end
        
       -  # UC-261 §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UC-265 §4a, §4a1: Start the records service
       +  # UI-152: The reply the service gives when a start fails
          defp refuse_unnamed_files!(named) do
            folder = folder_of(named)
        
       @@ -120,11 +247,10 @@ defmodule RecsService.Copy do
            RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
            write_lock_files!(copy)
            clone = draw(store)
       +    with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
       +    with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)
        
            try do
       -      with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
       -      with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)
       -
              clock = read_only_clock(copy)
              {output, status} = RelateProcess.run(Config.relate_bin(), ["clone", copy, clone])
              if status != 0, do: raise(clone_failed(copy, output, status))
       @@ -173,7 +299,7 @@ defmodule RecsService.Copy do
            end
          end
        
       -  # UC-261 §3a1: Start the records service
       +  # UC-265 §3a1: Start the records service
          # ADR-205 §Decision: Take each record change's version from Relate's clock
          defp check_clone!(cloned, copy, version) do
            if version != nil and not holds?(cloned, version),
       @@ -185,12 +311,31 @@ defmodule RecsService.Copy do
            end
          end
        
       -  # BR-271: The records store's folder is the service's own, and is replaced whole
       -  # UC-261 §3a1: Start the records service
       +  # BR-273: A start takes only a folder not there or empty
       +  # UC-265 §3a1, §3d, §3d1: Start the records service
          # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
          # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
          defp take(clone, store) do
            refuse_unreadable_link!(store)
       +
       +    case holds(store) do
       +      :records_store ->
       +        refuse_no_records_store!(store)
       +
       +      :other_files ->
       +        refuse_other_files!(store)
       +
       +      :cut_short ->
       +        clear!(store)
       +        take(clone, store)
       +
       +      :nothing ->
       +        put(clone, store)
       +    end
       +  end
       +
       +  # BR-273 §4: A start takes only a folder not there or empty
       +  defp put(clone, store) do
            place = place(store)
        
            with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
       @@ -199,27 +344,12 @@ defmodule RecsService.Copy do
        
            case File.rename(clone, place) do
              :ok -> :ok
       -      {:error, cause} when cause in [:eexist, :enotempty] -> if there?(store), do: refuse_unnamed_files!(store), else: put_whole(clone, place, store)
       +      {:error, cause} when cause in [:eexist, :enotempty] -> take(clone, store)
              {:error, cause} -> raise ArgumentError, refusal(store, place, cause)
            end
          end
        
       -  # BR-271 §1: The records store's folder is the service's own, and is replaced whole
       -  defp put_whole(clone, place, store) do
       -    left = draw(store)
       -    with {:error, cause} <- File.rename(place, left), do: raise(ArgumentError, refusal(store, place, cause))
       -    put = if there?(left), do: {:error, :eexist}, else: File.rename(clone, place)
       -
       -    if put == :ok do
       -      File.rm_rf(left)
       -    else
       -      with {:error, cause} <- File.rename(left, place), do: RelateProcess.refuse!(left, cause)
       -      {:error, cause} = put
       -      RelateProcess.refuse!(place, cause)
       -    end
       -  end
       -
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-152: The reply the service gives when a start fails
          def refusal(store, _place, :ebusy),
            do: store <> " is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"
        

3. For `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix compile --force --warnings-as-errors)` ends 0; `git grep -nE 'File\.(rm|rmdir|rm_rf)!?\(' -- service/lib` names service/lib/recs_service/copy.ex alone, in the four calls above, on three lines; `git grep -nE 'put_whole|open_beside_files|UC-261|UI-143|BR-271' -- service/lib/recs_service/copy.ex service/lib/recs_service/config.ex service/test/recs_service/start_copy_test.exs service/test/recs_service/copy_test.exs` gives nothing; and `whole_suite` gives "829 tests in all, 0 failures", in about five minutes. A test that depends on timing and fails there is run alone once before it is called a failure. recs_db/ is not changed.
4. `git status --short` names the four files of service/ above and the two entries of docs/knowledge-base/, and nothing else. Delete P, by its name, in a command of its own. Commit the six files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: a start refuses a folder that holds other files and no records store, and leaves it as it was (BR-273, UC-265, UI-152)

   Then put the revision of that commit in place of false in this plan's front matter, and commit the plan by its name.
