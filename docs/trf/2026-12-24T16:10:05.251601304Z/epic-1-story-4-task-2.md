---
carried-out: 7fb0ab7c9c6449cf3766a6040ebfc70c14934bea
---
Every command is run in bash, from service/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 1 is carried out, but where a step says otherwise. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. Nothing may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own: `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. HOME, RECS_STORE and RECS_PLACE are scratch ones; the tools are named by their folders, as asdf finds none with another HOME, so git is run in a shell of its own. The commands are

       mkdir -p $P/home $P/tmp
       elixir=$(asdf where elixir) erlang=$(asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp RECS_STORE=$P/home/store RECS_PLACE=http://127.0.0.1:20791 MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       own_processes() { unshare -rnpf --mount-proc --kill-child sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       test_at() { echo test/recs_service/$1:$(grep -n "test \"$2" test/recs_service/$1 | cut -d: -f1); }
       compared() { test_at start_copy_test.exs "a start ended by kill -KILL as the copy"; }
       first() { test_at start_copy_test.exs "a start ended by kill -KILL or kill -TERM as it"; }
       replaced() { test_at start_copy_test.exs "a start ended by kill -#{signal} at any"; }
       served() { test_at start_test.exs "a service ended by kill -KILL or"; }

own_processes is own_network with process ids of its own beside: whatever a run on a changed copy leaves ends with it. It is for step 4 alone.

1. In service/test/support/relate_case.ex, stop_held! sends the signal it is given, SIGTERM where it is given none, for `BR-239 §2: A test uses the tests' own fixtures and setup before adding its own`. `git apply` takes the difference from the root of the worktree once the 7 spaces before each line are gone:

       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index ead9123..d9b9982 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -150,9 +150,9 @@ defmodule RecsService.RelateCase do
            {relate, held}
          end
        
       -  def stop_held!(%{os_pid: os_pid}, held) do
       +  def stop_held!(%{os_pid: os_pid}, held, signal \\ "TERM") do
            assert wait_until(fn -> File.exists?(held) end, 1_000), "the start comes to where it is held within 20 seconds"
       -    {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(os_pid)])
       +    {_, 0} = System.cmd("kill", ["-" <> signal, Integer.to_string(os_pid)])
          end
        
          def os_process_gone?(os_pid) do

2. The tests. Each asserts all it did, from `BR-238: A test is removed or loosened only where a record it cites was withdrawn`. They are for `BR-256 §1, §2: However the service ends, nothing it started still holds its records store`, `BR-249 §1, §2, §5: Starting the records service loses no record change`, `UC-239 §1a, §1a1: Start the records service`, `UI-143 §4: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 130, 133 and 136 to 138.

   In service/test/recs_service/start_copy_test.exs, right below `@did_not_start "the service did not start: "`, goes `  @stopped_first @did_not_start <> "it was stopped first"`, and answers! takes one rule or a list of them:

         defp answers!(started, ids, said) do
           assert match?({:answering, _}, started), "#{said}: the service answers, and does not end with #{inspect(started)}"
           reply = answer(started)
           for id <- List.wrap(ids), do: assert(reply =~ id, said)
         end

   The test "a service ended by kill -KILL or kill -TERM while relate clone runs…", with its citation, becomes the one below, and the test of task 1 "a start that gets a SIGTERM as the copy is cloned, or as the clone is held to be compared…" goes, with its citations, as the one below asserts all it did.
   - Before: with the records store the same as the copy, a relate serve holds the records store; after each signal none does within 5 seconds, and the next start gives the rule. The SIGTERM half shows nothing, as its stand-in for relate clone ends by itself after 3 seconds, and the start with it.
   - After: the same, with a records store one rule ahead of the copy, both of whose rules the next start gives. The stand-in ends only as the VM does: held at the clone, it outlasts any wait; held as the clone is, the start gives up by itself after about 5 seconds and says that relate serve did not answer, not that it was stopped first. A start that gets a SIGTERM, as the copy is cloned or as the clone is held, ends 1 with its line alone.

         # UC-239 §1a, §1a1: Start the records service
         # BR-256 §2: However the service ends, nothing it started still holds its records store
         # BR-249 §2: Starting the records service loses no record change
         # UI-143 §4: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start ended by kill -KILL as the copy is cloned, or kill -TERM then or as the clone is held, leaves no relate serve, and the next gives each rule; on SIGTERM it ends 1 and says that it was stopped first, that line alone" do
           base = store_with!([Enum.at(@titles, 0)])
           {ahead, added} = ahead_of!(base)
           rules = [rule_id(base), added]

           for {signal, moment, called} <- [
                 {"KILL", "as the copy is cloned", "'clone '*"},
                 {"TERM", "as the copy is cloned", "'clone '*"},
                 {"TERM", "as the clone is held", "'serve '*.copy-*"}
               ] do
             store = store_as_copied!(ahead)
             {folder, _} = worktree!(base)
             {relate, held} = relate_held_at!(called)
             begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
             assert [_ | _] = relate_serve_held(store), "a relate serve holds the records store"
             stop_held!(begun, held, signal)

             assert relate_serves_gone?(store), "after kill -#{signal} #{moment} no relate serve holds the records store within 5 seconds"
             if signal == "TERM", do: assert({moment, refused_line!(await_started(begun))} == {moment, @stopped_first})
             answers!(run_service(%{"RECS_STORE" => store}, folder), rules, "the next start gives each rule, after kill -#{signal} #{moment}")
           end
         end

   The test "a start ended by kill -KILL as it holds a clone…", with its citations, becomes
   - Before: after kill -KILL no records store is there, the next two starts give the copy's rule, and the records store is then alone beside itself.
   - After: the same for each signal, the start held once relate has cloned the copy whole, which the hold itself shows, as relate is asked to serve the clone only once relate clone has ended 0; and the one that gets a SIGTERM ends 1 with its line alone.

         # UC-239 §1a, §1a1: Start the records service
         # BR-256 §2: However the service ends, nothing it started still holds its records store
         # BR-249 §5: Starting the records service loses no record change
         # UI-143 §4: The reply the service gives when a start fails
         # IO-185 §1: Exit status and stream of a start that fails
         test "a start ended by kill -KILL or kill -TERM as it holds a clone leaves no records store, and the next two starts take the copy and leave it alone beside itself" do
           base = store_with!([Enum.at(@titles, 0)])

           for signal <- ["KILL", "TERM"] do
             {folder, _} = worktree!(base)
             store = Path.join(make_folder!("recs-test-store-parent"), "store")
             {relate, held} = relate_held_at!("'serve '*.copy-*")
             begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
             stop_held!(begun, held, signal)

             ended = await_started(begun)
             if signal == "TERM", do: assert(refused_line!(ended) == @stopped_first)
             refute File.exists?(store), "the records store is not there, after kill -#{signal}"
             answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the next start gives the rule, after kill -#{signal}")
             answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the one after it gives the rule, after kill -#{signal}")
             assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, after kill -#{signal}"
           end
         end

   The test "a start ended by kill -KILL at any moment of the replacement…", with its citations, becomes two, one to each signal, as the two in one took up to 76 seconds with the machine busy, and ExUnit ends a test after 60; each of the two has 240, as one took 111.8 seconds on a busy machine:
   - Before: at 8 moments, 200 to 1600 ms after the command, 200 apart, after kill -KILL no relate serve holds the records store within 5 seconds, the next start gives the copy's added rule, and the records store is alone beside itself.
   - After: the same for each signal at 8 moments, 0 to 1500 ms after the start says that the service's own code is about to run, about 150 ms after the command; the start has ended within 5 seconds, and the next gives the rule the records store held too. As run, the replacement was over within 500 ms of that, so 3 of the 8 moments were in it before and 5 are now. Neither line nor status is asserted, as the start may have answered by then.

         for signal <- ["KILL", "TERM"] do
           # BR-249 §1: Starting the records service loses no record change
           # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
           # docs/knowledge-base/a-sigterm-that-reaches-an-erlang-vm-as-it-boots-is-dropped-with-no-trace-until-kernel-has-added-its-handler-and-a-second-one-ends-the-vm.org: A SIGTERM that reaches an Erlang VM as it boots is dropped with no trace until kernel has added its handler, and a second one ends the VM
           @tag timeout: 240_000
           test "a start ended by kill -#{signal} at any moment of the replacement leaves no relate serve, and the next start takes the copy and leaves the records store alone" do
             base = store_with!([Enum.at(@titles, 0)])
             {ahead, added} = ahead_of!(base)
             rules = [rule_id(base), added]

             for milliseconds <- [0, 100, 200, 300, 400, 500, 700, 1500] do
               store = store_as_copied!(base)
               {folder, _} = worktree!(ahead)
               starts = Path.join(folder, "starts")
               starting = "File.write!(#{inspect(starts)}, \"\")\n{:ok, _} = Application.ensure_all_started(:recs_service)"
               %{os_pid: os_pid} = begin_service(%{"RECS_STORE" => store}, folder, starting: starting)
               assert wait_until(fn -> File.exists?(starts) end, 1_000), "the service's own code is about to run within 20 seconds"
               Process.sleep(milliseconds)
               {_, 0} = System.cmd("kill", ["-" <> unquote(signal), Integer.to_string(os_pid)])
               after_it = "after kill -#{unquote(signal)} at #{milliseconds} ms"

               assert os_process_gone?(os_pid), "the start has ended within 5 seconds, #{after_it}"
               assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds, #{after_it}"
               answers!(run_service(%{"RECS_STORE" => store}, folder), rules, "the next start gives each rule, #{after_it}")
               assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{after_it}"
             end
           end
         end

3. In service/test/recs_service/start_test.exs, the test "a service killed as soon as its relate serve is there…", with its citations, becomes the one below, for `BR-256 §1, §2: However the service ends, nothing it started still holds its records store` and `UC-239 §1a, §4: Start the records service`; from inference 138.
   - Before: after kill -KILL no relate serve holds the records store within 5 seconds, and a second service gives its rule.
   - After: the same for each signal. This is the relate serve the service runs on, which ends as its standard input closes; the one that holds the records store in the tests of step 2 is ended by the shell beside it.

         # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
         # UC-239 §1a, §4: Start the records service
         test "a service ended by kill -KILL or kill -TERM as soon as its relate serve is there leaves no relate serve, and a second service answers on the records store", %{store: store, writer: writer} do
           rule = store_with_rule!(store, writer)

           for signal <- ["KILL", "TERM"] do
             %{os_pid: os_pid} = begin_service(%{"RECS_STORE" => store})
             assert [_] = relate_serve_held(store), "a relate serve holds the records store"
             {_, 0} = System.cmd("kill", ["-" <> signal, Integer.to_string(os_pid)])

             assert relate_serves_gone?(store), "after kill -#{signal} no relate serve holds the records store within 5 seconds"
             starts_again_with!(rule, store)
           end
         end

   `own_network mix test $(compared) $(first) $(replaced) $(served)` gives 5 tests, 0 failures, in about 70 seconds, with no warning. They pass at once, as task 1's code ends the VM as a kill does, so no code is written on them, from `BR-242 §3: Code is written only after a failing test of it`. Where one fails here, that is a fault of the code: stop, find its cause and report it before any code is changed.
4. See each test fail on changed copies of the code, kept in no commit, for `BR-242 §3: Code is written only after a failing test of it`. They are made in a clone, never in the worktree. From the root of the worktree:

       git clone -q --no-hardlinks . $P/clone && cp -r service/deps $P/clone/service/

   From $P/clone/service, whose tests are still those of task 1, with the functions

       no_end() { sed -i 's/end_start("it was stopped first") end)/Process.sleep(:infinity) end)/' lib/recs_service/start.ex; }
       held_outlives() { sed -i 's/done; kill -KILL 0; }/done; sleep 20; }/' lib/recs_service/relate_process.ex; }
       served_outlives() { sed -i 's/"--mcp", "stdio", //' lib/recs_service/relate_process.ex; }
       always_replaces() { sed -i -e '/holds?(held, copy_latest) -> :ignore/d' -e 's/true -> {:error, {:each_lacks, store, copy}}/true -> check_clone!(cloned, copy, version_of_copy(copy, clock))/' -e 's/^        if rounds > 1, do: {:again, rounds - 1}, else: :ignore/        File.rm_rf(aside)\n&/' lib/recs_service/copy.ex; }
       never_replaces() { sed -i 's/holds?(cloned, store_latest) -> check_clone!(cloned, copy, version_of_copy(copy, clock))/holds?(cloned, store_latest) -> :ignore/' lib/recs_service/copy.ex; }
       clone_stays() { sed -i '/defp remove_left_over/s/&File.rm_rf\/1/fn _ -> :ok end/' lib/recs_service/copy.ex; }
       folder_first() { sed -i 's/^    clone = draw(store, ".copy-")$/&\n    if held == nil, do: File.mkdir_p!(place(store))/' lib/recs_service/copy.ex; }
       sigterm_alone() { sed -i -e 's/signal <- \["KILL", "TERM"\]/signal <- ["TERM"]/' -e '/{"KILL", "as the copy is cloned"/d' test/recs_service/start_copy_test.exs test/recs_service/start_test.exs; }
       on() { git checkout -q . && $1 && ${3:-true} && own_processes mix test $($2) 2>&1 | awk '/^  [0-9]+\) test /{said=NR+2} NR==said || /^[0-9]+ tests?,/'; git checkout -q .; }

   first see that the test as it was shows nothing of SIGTERM: `no_end; own_processes mix test $(test_at start_copy_test.exs "a service ended by kill -KILL or"); git checkout -q .` gives 1 test, 0 failures, though no start ends on SIGTERM there. Then copy the 3 changed files of service/test/ over the clone's and commit them there, as `on` goes back to the clone's last commit: `git -c user.name=a -c user.email=a commit -qam tests`. Then run each of these. It gives the messages and the count of failures below it:

       on no_end compared
         after kill -TERM as the copy is cloned no relate serve holds the records store within 5 seconds
         1 test, 1 failure
       on no_end first
         the service neither ended nor answered in 30 seconds
         1 test, 1 failure
       on no_end replaced
         the start has ended within 5 seconds, after kill -TERM at 100 ms
         2 tests, 1 failure
       on no_end served
         after kill -TERM no relate serve holds the records store within 5 seconds
         1 test, 1 failure
       on held_outlives compared
         after kill -KILL as the copy is cloned no relate serve holds the records store within 5 seconds
         1 test, 1 failure
       on held_outlives compared sigterm_alone
         after kill -TERM as the copy is cloned no relate serve holds the records store within 5 seconds
         1 test, 1 failure
       on held_outlives replaced
         no relate serve holds the records store within 5 seconds, after kill -TERM at 100 ms
         no relate serve holds the records store within 5 seconds, after kill -KILL at 100 ms
         2 tests, 2 failures
       on served_outlives served
         after kill -KILL no relate serve holds the records store within 5 seconds
         1 test, 1 failure
       on served_outlives served sigterm_alone
         after kill -TERM no relate serve holds the records store within 5 seconds
         1 test, 1 failure
       on always_replaces compared
         the next start gives each rule, after kill -KILL as the copy is cloned
         1 test, 1 failure
       on always_replaces compared sigterm_alone
         the next start gives each rule, after kill -TERM as the copy is cloned
         1 test, 1 failure
       on never_replaces replaced
         the next start gives each rule, after kill -KILL at 0 ms
         the next start gives each rule, after kill -TERM at 0 ms
         2 tests, 2 failures
       on clone_stays first
         the records store is alone beside itself, after kill -KILL
         1 test, 1 failure
       on clone_stays first sigterm_alone
         the records store is alone beside itself, after kill -TERM
         1 test, 1 failure
       on clone_stays replaced
         the records store is alone beside itself, after kill -KILL at 400 ms
         the records store is alone beside itself, after kill -TERM at 200 ms
         2 tests, 2 failures
       on folder_first first
         the records store is not there, after kill -KILL
         1 test, 1 failure

   What each changed copy does: no_end, a SIGTERM ends no start; held_outlives, the relate serve that holds the records store while it is compared outlives the VM by 20 seconds; served_outlives, the one the service runs on does not end as its standard input closes; always_replaces, a start puts the copy in the place of a records store ahead of it, and keeps nothing aside; never_replaces, a start leaves a records store the copy is ahead of as it is; clone_stays, no start removes the clone of an earlier one; folder_first, a start makes the folder of its records store before it has cloned the copy. sigterm_alone is a change of the tests, in the clone alone: it leaves out kill -KILL, which comes first in a test of both, so that the SIGTERM half is seen to fail by itself. The milliseconds in a message can be others.
5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `own_network mix test`: 835 tests, 0 failures, as after task 1: step 2 takes one test into another and makes one two; about 30 seconds more than before, as the 5 tests changed took 37 seconds and the 5 they become take 68;
   - from recs_db/, `own_network mix test`: 416 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run that suite once more. No process and no recs-test-* folder of a test is left. Then delete P, by its name, in a command of its own.
6. `git status --short` names service/test/recs_service/start_copy_test.exs, service/test/recs_service/start_test.exs and service/test/support/relate_case.ex alone. Commit the 3 files, each staged by its name, `git show --shortstat` giving 3 files changed, 74 insertions(+), 62 deletions(-), with this message above the attribution lines your session gives you:

       tests: a start stopped by SIGTERM leaves nothing that holds its records store, and the next answers with every record change

       A start is held by a relate that waits for as long as the start runs, so
       that what its SIGTERM does is told from an end it comes to by itself. The
       moments of the replacement are counted from when the service's own code
       is about to run. A test of the start's line goes into the one that
       asserts all it did.

       BR-256 §1, §2: However the service ends, nothing it started still holds its records store
       BR-249 §1, §2, §5: Starting the records service loses no record change
       UC-239 §1a, §1a1: Start the records service
       UI-143 §4: The reply the service gives when a start fails
       IO-185 §1: Exit status and stream of a start that fails
