---
carried-out: 65fbb3ed2f9f8ab91264df5114b6bcac9b437852
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T05:27:43.642545171Z/epic-1-story-1-task-1.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }
       new_test() { (cd service && own_network mix test test/recs_service/start_copy_test.exs:$(grep -n 'each relate the service runs reports' test/recs_service/start_copy_test.exs | cut -d: -f1)); }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The citations, for `UC-251: Start the records service`. `git grep -o 'UC-249' -- service packaging | wc -l` gives 96. Move each, with its sections:

       git grep -l 'UC-249' -- service packaging | xargs sed -i 's/UC-249\( §[^:]*\)\?: Start the records service/UC-251\1: Start the records service/'

   `git grep -c 'UC-249' -- service packaging` then prints nothing, and `git diff --stat | tail -1` gives 12 files changed, 96 insertions(+), 96 deletions(-).
2. The test, in service/test/recs_service/start_copy_test.exs, for `BR-267 §1, §3: The service has Relate report no usage metrics` and `UC-251 §3b1, §4: Start the records service`. `difference 2 | git apply`: a start that takes the copy makes all four runs of Relate, and each is to be given RELATE_TELEMETRY=0, where the record keeper has the metrics on by their setting and by RELATE_TELEMETRY=1; nothing is to be left beside their setting, which stays as it was. `new_test` gives 1 test, 1 failure: "each relate the service runs is told to report none".

       diff --git a/service/test/recs_service/start_copy_test.exs b/service/test/recs_service/start_copy_test.exs
       index f95006f..dd0f3be 100644
       --- a/service/test/recs_service/start_copy_test.exs
       +++ b/service/test/recs_service/start_copy_test.exs
       @@ -2103,4 +2103,43 @@ defmodule RecsService.StartCopyTest do
            assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) ==
                     [@did_not_start <> copy <> ": thread main panicked at env.rs"]
          end
       +
       +  defp relate_noting_what_it_is_told! do
       +    dir = make_folder!("recs-test-relate-told")
       +    {relate, told} = {Path.join(dir, "relate"), Path.join(dir, "told")}
       +
       +    File.write!(relate, """
       +    #!/bin/sh
       +    echo "$1 $RELATE_TELEMETRY" >>'#{told}'
       +    exec '#{RecsService.Config.relate_bin()}' "$@"
       +    """)
       +
       +    File.chmod!(relate, 0o755)
       +    {relate, told}
       +  end
       +
       +  # BR-267 §1, §3: The service has Relate report no usage metrics
       +  # UC-251 §3b1, §4: Start the records service
       +  test "each relate the service runs reports no usage metrics where the record keeper has turned them on, and leaves their setting as it is" do
       +    base = store_with!([Enum.at(@titles, 0)])
       +    {ahead, added} = ahead_of!(base)
       +    store = store_as_copied!(base)
       +    {folder, _} = worktree!(ahead)
       +    {relate, told} = relate_noting_what_it_is_told!()
       +    config = make_folder!("recs-test-config")
       +    setting = Path.join(config, "relate/config.json")
       +    File.mkdir_p!(Path.dirname(setting))
       +    File.write!(setting, ~s({"telemetry":true}))
       +    turned_on = %{"XDG_CONFIG_HOME" => config, "RELATE_TELEMETRY" => "1", "DO_NOT_TRACK" => nil}
       +
       +    env = Map.merge(turned_on, %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
       +    answers!(run_service(env, folder), added, "the copy's added rule is given")
       +
       +    assert told |> File.read!() |> String.split("\n", trim: true) |> Enum.uniq() |> Enum.sort() ==
       +             ["--version 0", "-d 0", "clone 0", "serve 0"],
       +           "each relate the service runs is told to report none"
       +
       +    assert File.ls!(Path.dirname(setting)) == ["config.json"], "none of them leaves a usage event"
       +    assert File.read!(setting) == ~s({"telemetry":true}), "the record keeper's setting is as it was"
       +  end
        end

3. The code, and the entry of docs/knowledge-base/ it cites, for `BR-267: The service has Relate report no usage metrics`. `difference 3 | git apply`: RecsService.RelateProcess.run runs a relate to its end with RELATE_TELEMETRY=0, for the statement, the clone and --version, and the relate serve is given the same. `new_test` gives 1 test, 0 failures.

       diff --git a/docs/knowledge-base/relate-1-2-0-records-a-usage-event-for-each-serve-clone-statement-and-version-unless-relate-telemetry-is-0-which-beats-the-users-own-setting.org b/docs/knowledge-base/relate-1-2-0-records-a-usage-event-for-each-serve-clone-statement-and-version-unless-relate-telemetry-is-0-which-beats-the-users-own-setting.org
       new file mode 100644
       index 0000000..79d8538
       --- /dev/null
       +++ b/docs/knowledge-base/relate-1-2-0-records-a-usage-event-for-each-serve-clone-statement-and-version-unless-relate-telemetry-is-0-which-beats-the-users-own-setting.org
       @@ -0,0 +1,95 @@
       +#+TITLE: relate 1.2.0 records a usage event for each serve, clone, statement and --version unless RELATE_TELEMETRY is 0, which beats the user's own setting
       +
       +*What it establishes.* Relate 1.2.0 reports anonymous usage metrics unless told
       +not to. =relate serve= records one event as it ends, =relate clone= one, =relate
       +--version= one, and =relate -d STORE STATEMENT= two, one for its start and one
       +for the statement. With =RELATE_TELEMETRY=0= in its environment, each records
       +none and leaves no file. That variable beats what =relate telemetry on= has
       +stored, and changes nothing there; =DO_NOT_TRACK=1= beats both, and
       +=DO_NOT_TRACK=0= neither. The files are in =.config/relate/= of HOME, or in
       +=relate/= of =XDG_CONFIG_HOME= where that is set, whatever HOME is.
       +
       +*From the sources.* =relate telemetry --help= of 1.2.0 gives =on=, =off= (each
       +"persist the setting") and =status=. Relate's page on privacy and telemetry,
       +https://relatedb.ai/docs/reference/privacy-and-telemetry/, "Verified against
       +relate 1.7.0", read on 2026-12-26, says:
       +
       +- of =relate serve=: "One =RELATE-CLI_COMMAND= event when the server exits;
       +  statements it serves send nothing";
       +- that the first of these that matches decides: =DO_NOT_TRACK=,
       +  =RELATE_TELEMETRY=, the setting in =config.json=, and the default, on;
       +- of what is sent: "query text, store paths, and parameter values are never
       +  collected".
       +
       +*From runs.* On Linux on 2026-12-26 with =.relate/bin/relate= (v1.2.0), named by
       +=R=, in a scratch folder named by =B=, with a HOME of its own and in a network
       +of its own, by =unshare --user --net=; so an event recorded could not be sent,
       +and stayed. The text below, run three times with bash 5, gave the same each time.
       +
       +#+begin_src sh
       +unset XDG_CONFIG_HOME DO_NOT_TRACK RELATE_TELEMETRY
       +left() {
       +  (cd $HOME; find . -type f -path '*relate*' | sort | sed -E 's/[0-9a-f]{8}-[0-9a-f-]{27}/UUID/')
       +  cat $HOME/.config/relate/telemetry-*.jsonl 2>/dev/null | grep -oE '"RELATE-CLI_[A-Z]+"|"command": *"[^"]*"' | paste -sd' '
       +}
       +serve() {
       +  mkfifo in; $R serve --database s --bolt 0 "$@" --auth none <in >out 2>&1 & pid=$!
       +  exec 9>in; until grep -q bolt out; do sleep 0.1; done
       +  [ $# -eq 0 ] && kill -TERM $pid; exec 9>&-; wait $pid; rm in
       +}
       +cd $B; RELATE_TELEMETRY=0 $R -d good "CREATE (:A)" >/dev/null 2>&1
       +for setting in unset 0; do
       +  [ $setting = 0 ] && export RELATE_TELEMETRY=0
       +  for run in "serve, SIGTERM" "serve --mcp stdio, its input closed" clone statement --version; do
       +    export HOME=$B/home; rm -rf $HOME s x; mkdir $HOME
       +    case $run in
       +      *SIGTERM) serve;; *closed) serve --mcp stdio;;
       +      clone) $R clone good x;; statement) $R -d good --read-only --json "RETURN 1";;
       +      --version) $R --version;;
       +    esac >/dev/null 2>&1
       +    echo "== RELATE_TELEMETRY $setting: $run"; left
       +  done
       +done
       +echo "== the user's own setting on"; unset RELATE_TELEMETRY; $R telemetry on >/dev/null
       +$R telemetry status; RELATE_TELEMETRY=0 $R telemetry status; RELATE_TELEMETRY=1 DO_NOT_TRACK=1 $R telemetry status
       +RELATE_TELEMETRY=0 DO_NOT_TRACK=0 $R telemetry status
       +#+end_src
       +
       +#+begin_example
       +== RELATE_TELEMETRY unset: serve, SIGTERM
       +./.config/relate/state.json
       +./.config/relate/state.lock
       +./.config/relate/telemetry-spool-UUID.jsonl
       +"RELATE-CLI_COMMAND" "command":"serve"
       +== RELATE_TELEMETRY unset: serve --mcp stdio, its input closed
       +./.config/relate/state.json
       +./.config/relate/state.lock
       +./.config/relate/telemetry-spool-UUID.jsonl
       +"RELATE-CLI_COMMAND" "command":"serve"
       +== RELATE_TELEMETRY unset: clone
       +./.config/relate/state.json
       +./.config/relate/state.lock
       +./.config/relate/telemetry-spool-UUID.jsonl
       +"RELATE-CLI_COMMAND" "command":"clone"
       +== RELATE_TELEMETRY unset: statement
       +./.config/relate/state.json
       +./.config/relate/state.lock
       +./.config/relate/telemetry-spool-UUID.jsonl
       +"RELATE-CLI_STARTUP" "RELATE-CLI_QUERY"
       +== RELATE_TELEMETRY 0: serve, SIGTERM
       +
       +== RELATE_TELEMETRY 0: serve --mcp stdio, its input closed
       +
       +== RELATE_TELEMETRY 0: clone
       +
       +== RELATE_TELEMETRY 0: statement
       +
       +== the user's own setting on
       +enabled (config file)
       +disabled (RELATE_TELEMETRY)
       +disabled (DO_NOT_TRACK)
       +#+end_example
       +
       +*Not established.* That an event recorded is sent, and when: no run had a
       +network. That a =relate serve= whose statements come over Bolt records none for
       +them: from the page alone.
       diff --git a/service/lib/recs_service/copy.ex b/service/lib/recs_service/copy.ex
       index 2ee0cc1..e416ba9 100644
       --- a/service/lib/recs_service/copy.ex
       +++ b/service/lib/recs_service/copy.ex
       @@ -196,7 +196,7 @@ defmodule RecsService.Copy do
          defp read_only_clock(folder) do
            args = ["-d", folder, "--read-only", "--json", "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last"]
        
       -    case System.cmd(Config.relate_bin(), args, stderr_to_stdout: true) do
       +    case RelateProcess.run(Config.relate_bin(), args) do
              {output, 0} ->
                case Regex.run(~r/"last":"([^"]+)"/, output) do
                  [_, version] -> {:version, version}
       @@ -229,7 +229,7 @@ defmodule RecsService.Copy do
              clock = read_only_clock(copy)
        
              # ADR-203 §Decision: Copy the records store with relate clone while the service runs
       -      {output, status} = System.cmd(Config.relate_bin(), ["clone", copy, clone], stderr_to_stdout: true)
       +      {output, status} = RelateProcess.run(Config.relate_bin(), ["clone", copy, clone])
              if status != 0, do: raise(clone_failed(copy, output, status))
              refuse_unnamed_files!(copy)
        
       diff --git a/service/lib/recs_service/relate_process.ex b/service/lib/recs_service/relate_process.ex
       index 7cfb93b..902c835 100644
       --- a/service/lib/recs_service/relate_process.ex
       +++ b/service/lib/recs_service/relate_process.ex
       @@ -95,7 +95,13 @@ defmodule RecsService.RelateProcess do
          """
        
          # docs/knowledge-base/system-cmd-raises-for-a-program-that-is-missing-or-not-executable-and-gives-only-an-exit-status-for-one-the-system-cannot-run.org: System.cmd raises for a program that is missing or not executable, and gives only an exit status for one the system cannot run
       -  def runs?(bin), do: not match?({"", status} when status != 0, System.cmd(bin, ["--version"], stderr_to_stdout: true))
       +  def runs?(bin), do: not match?({"", status} when status != 0, run(bin, ["--version"]))
       +
       +  # BR-267: The service has Relate report no usage metrics
       +  # docs/knowledge-base/relate-1-2-0-records-a-usage-event-for-each-serve-clone-statement-and-version-unless-relate-telemetry-is-0-which-beats-the-users-own-setting.org: relate 1.2.0 records a usage event for each serve, clone, statement and --version unless RELATE_TELEMETRY is 0, which beats the user's own setting
       +  @no_usage_metrics {"RELATE_TELEMETRY", "0"}
       +
       +  def run(bin, args), do: System.cmd(bin, args, stderr_to_stdout: true, env: [@no_usage_metrics])
        
          @impl true
          def init(opts) do
       @@ -116,9 +122,12 @@ defmodule RecsService.RelateProcess do
        
            {program, program_args, env} =
              if ends_by_kill,
       -        do: {"/bin/sh", ["-c", @killed_as_input_closes, "sh", bin | args], [{~c"LC_ALL", ~c"C"}]},
       +        do: {"/bin/sh", ["-c", @killed_as_input_closes, "sh", bin | args], [{"LC_ALL", "C"}]},
                else: {bin, args, []}
        
       +    # BR-267 §1: The service has Relate report no usage metrics
       +    env = for {name, value} <- [@no_usage_metrics | env], do: {String.to_charlist(name), String.to_charlist(value)}
       +
            os_port =
              try do
                Port.open({:spawn_executable, program}, [:binary, :exit_status, :stderr_to_stdout, args: program_args, env: env])

4. For `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix test)` gives 850 tests, 0 failures (6 excluded), in some nine minutes. Then `sh packaging/build-binary.sh $P/out`, and `(cd service && RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 own_network mix test test/recs_service/binary_test.exs)` gives 6 tests, 0 failures. `RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 new_test` gives 1 test, 0 failures: the binary does as the source.
5. `git status --short` names the 12 files of step 1, service/lib/recs_service/relate_process.ex and the new entry of docs/knowledge-base/, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: each relate it runs reports no usage metrics, and its citations of its start are of the use case that stands (BR-267, UC-251)
