---
carried-out: e77e6f5a
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-start-says in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T01:14:55.226095285Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; tests before service $apart)` says `98 tests, 0 failures`; the first run compiles for some minutes.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(command ls --color=never -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() { said=$P/out/$1; part=$2; shift 2; (cd $part && own_network nice mix test "$@" >$said 2>&1); grep -E '^ +[0-9]+\) test|tests, |^ *error:' $said; }
       apart="test/recs_service/reads_test.exs test/recs_service/check_compile_test.exs test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs test/recs_service/config_test.exs"
       near="$apart test/recs_service/fetch_test.exs test/recs_service/start_test.exs"

2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `UI-186: The reply the service gives as it starts`, a test that waits for a service waits for the line that says where it answers, whole and last on standard error, and the service answers by then; so every start the tests make holds to it, a first start with a new records store among them. Each start that succeeds says that and, where the model is loaded, that before it, and nothing more; "Running" is on neither stream.
   - For `UI-187: The reply the service gives when nothing names its records store's folder`, the line whole.
   - For `UI-185 §3: The reply that shows a record`, a record shown as of a version names its proposals as they are now: one still open, one accepted since, and one open now that would retire it.
   - For `IO-197 §error: The service's answer to a record change`, a Lean that compiles nothing is named as failing, in `check compile` and for a proposal; an empty file is compiled once, and only where a data description does not compile.

   `(. $P/env.sh; tests red service $apart)` lists 7 tests that fail and ends `101 tests, 7 failures`. Do not run fetch_test.exs and start_test.exs here: each start in them would wait its 30 seconds out.

       diff --git a/service/test/recs_service/check_compile_test.exs b/service/test/recs_service/check_compile_test.exs
       index 7dcb207e..96b84fad 100644
       --- a/service/test/recs_service/check_compile_test.exs
       +++ b/service/test/recs_service/check_compile_test.exs
       @@ -75,6 +75,34 @@ defmodule RecsService.CheckCompileTest do
            assert {503, %{"error" => "Lean had not compiled DD-2 0.3 seconds after the first data description was begun"}} = get(ctx, "/checks/compile", bin: stand_in("sleep 30\n"), within: 300)
          end
        
       +  # UC-301 §4b: Take the recs-db and the service of a newer release
       +  # UI-184: The reply recs-db gives when the service cannot be reached or fails
       +  # docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org: lean 4.37.1 with a file of its Init library missing says so as an error of whatever it compiles, an empty file too
       +  test "a Lean that compiles nothing, not an empty file, is said to fail, and no data description is named", ctx do
       +    loans!(ctx.writer)
       +    {asked, says} = {Path.join(make_folder!("recs-lean-asked"), "asked"), ~s({"severity":"error","pos":{"line":1,"column":0},"data":"object file Init.olean of module Init does not exist"})}
       +    damaged = stand_in("for file; do :; done\necho \"$file\" >>#{asked}\necho '#{says}'\nexit 1\n")
       +
       +    assert get(ctx, "/checks/compile", bin: damaged) == {503, %{"error" => "Lean could not compile an empty file: 1:0: object file Init.olean of module Init does not exist"}}
       +    assert File.read!(asked) == "DD-2.lean\nan empty file.lean\n", "it is asked no more once it compiles neither"
       +  end
       +
       +  # BR-275: A proposal's data descriptions compile, with those that rest on them
       +  # UI-162: The reply that says which data descriptions Lean does not compile
       +  test "an empty file is compiled once, and only where a data description does not compile", ctx do
       +    ids = loans!(ctx.writer)
       +    asked = Path.join(make_folder!("recs-lean-asked"), "asked")
       +    noting = stand_in("for file; do :; done\necho \"$file\" >>#{asked}\nexec '#{Config.lean_bin()}' \"$@\"\n")
       +
       +    assert {200, %{"not_compiled" => []}} = get(ctx, "/checks/compile", bin: noting)
       +    assert File.read!(asked) == "DD-2.lean\nDD-1.lean\nDD-3.lean\n--version\n", "where each compiles, Lean is asked nothing more"
       +
       +    for id <- ["?loan-id", "?fine"], do: no_longer_compiles!(ctx.conn, ids[id], "structure No where\n  a : Missing\n")
       +    File.rm!(asked)
       +    assert {200, %{"not_compiled" => [_, _, _]}} = get(ctx, "/checks/compile", bin: noting)
       +    assert File.read!(asked) == "DD-2.lean\nan empty file.lean\nDD-1.lean\nDD-3.lean\n--version\n", "where three do not, it is compiled once"
       +  end
       +
          test "while it runs a read and a record change are answered", ctx do
            loans!(ctx.writer)
            folder = make_folder!("recs-lean-held")
       diff --git a/service/test/recs_service/config_test.exs b/service/test/recs_service/config_test.exs
       index 2372fbba..a565b3d6 100644
       --- a/service/test/recs_service/config_test.exs
       +++ b/service/test/recs_service/config_test.exs
       @@ -175,7 +175,7 @@ defmodule RecsService.ConfigTest do
        
            File.write!(Path.join(inner, ".git"), "gitdir: elsewhere\n")
        
       -    assert_raise ArgumentError, Path.join(inner, @file_name) <> " is not there, and no other folder is named for the records store", fn ->
       +    assert_raise ArgumentError, Path.join(inner, @file_name) <> " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart", fn ->
              store_in(start)
            end
        
       @@ -189,7 +189,7 @@ defmodule RecsService.ConfigTest do
          # BR-252 §2: The records service starts only where its records store's folder is named
          test "in a folder under no .git the file is read under the folder the service is started in" do
            folder = make_folder!("recs-test-archive")
       -    refusal = Path.join(folder, @file_name) <> " is not there, and no other folder is named for the records store"
       +    refusal = Path.join(folder, @file_name) <> " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"
        
            assert_raise ArgumentError, refusal, fn -> store_in(folder) end
        
       diff --git a/service/test/recs_service/fetch_test.exs b/service/test/recs_service/fetch_test.exs
       index c888fff1..ba25d8a3 100644
       --- a/service/test/recs_service/fetch_test.exs
       +++ b/service/test/recs_service/fetch_test.exs
       @@ -90,6 +90,8 @@ defmodule RecsService.FetchTest do
        
          defp said(%{files: {_, err}}), do: File.read!(err)
        
       +  defp answers_at(%{http_port: port}), do: "the service answers at http://127.0.0.1:#{port}\n"
       +
          defp ends_unstarted!(begun) do
            assert {:exited, %{status: 1, stdout: "", stderr: said}} = await_started(begun), "the start ends with 1 and writes nothing to standard output"
            said
       @@ -106,7 +108,7 @@ defmodule RecsService.FetchTest do
        
            begun = begin_pinning(pinned, c.home)
            assert {:answering, _} = first = await_started(begun)
       -    assert said(begun) == @fetching <> "\n", "one line is written to standard error"
       +    assert said(begun) == "#{@fetching}\n#{answers_at(begun)}", "it says first that it fetches, and last where it answers"
            stop_service(first)
        
            lean = Path.join(c.ours, "lean-9.9.9/bin/lean")
       @@ -119,7 +121,7 @@ defmodule RecsService.FetchTest do
            assert_received {:asked, "/kept.tar.zst"}
            begun = begin_pinning(pinned, c.home)
            assert {:answering, _} = second = await_started(begun)
       -    assert said(begun) == "", "the second start says nothing"
       +    assert said(begun) == answers_at(begun), "the second start says where it answers alone"
            refute_received {:asked, _}, "the second start asks for nothing"
            stop_service(second)
          end
       @@ -210,6 +212,7 @@ defmodule RecsService.FetchTest do
          end
        
          @fetching_model "the service is fetching F2LLM-v9-1M before it starts: 3450 MB"
       +  @loading_model "the service is loading F2LLM-v9-1M before it starts"
        
          defp meminfo(free, available) do
            file = Path.join(make_folder!("recs-test-meminfo"), "meminfo")
       @@ -227,7 +230,8 @@ defmodule RecsService.FetchTest do
            model = SmallModel.pinned(c.at <> "/model/")
            begun = begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{}, model: model)
            assert {:answering, first} = started = await_started(begun)
       -    assert said(begun) == "#{@fetching}\n#{@fetching_model}\n", "a line for each is written to standard error"
       +    # UI-186 §1, §3: The reply the service gives as it starts
       +    assert said(begun) == "#{@fetching}\n#{@fetching_model}\n#{@loading_model}\n#{answers_at(begun)}", "a line for each it fetches, one for the model it loads, and where it answers, in that order"
            assert searched(first) =~ ~s("nearest":[]), "a search is compared"
            stop_service(started)
        
       @@ -239,7 +243,7 @@ defmodule RecsService.FetchTest do
        
            begun = begin_pinning(pinned(c, c.at <> "/lean.tar.zst"), c.home, %{}, model: model)
            assert {:answering, _} = second = await_started(begun)
       -    assert said(begun) == "", "the second start says nothing"
       +    assert said(begun) == "#{@loading_model}\n#{answers_at(begun)}", "the second start says that it loads the model, and where it answers"
            refute_received {:asked, _}, "the second start asks for nothing"
            stop_service(second)
          end
       @@ -276,6 +280,19 @@ defmodule RecsService.FetchTest do
            assert File.ls!(folder) == ["notes"], "the folder is as it was"
          end
        
       +  # UC-313 §3: Start the records service
       +  # UI-186 §3: The reply the service gives as it starts
       +  # UI-158: The reply the service gives when a start fails
       +  test "a start whose model cannot be read says that it loads it, and then why it did not start", c do
       +    model = SmallModel.pinned("http://127.0.0.1:1/")
       +    folder = Path.join(c.ours, model.folder)
       +    File.mkdir_p!(folder)
       +    for {name, _} <- model.files, do: File.write!(Path.join(folder, name), "{")
       +
       +    assert ends_unstarted!(begin_pinning(pinned(c, "http://127.0.0.1:1/"), c.home, %{"RECS_LEAN_BIN" => "/bin/true"}, model: model)) =~
       +             ~r/\A#{@loading_model}\n#{@did_not_start}F2LLM-v9-1M could not be read from #{folder}: .+\n\z/
       +  end
       +
          # UC-308 §2h, §2h1: Start the records service
          # UI-158 §16: The reply the service gives when a start fails
          # IO-212 §1: Exit status and stream of a start that fails
       diff --git a/service/test/recs_service/reads_test.exs b/service/test/recs_service/reads_test.exs
       index ad7585c5..08907ec9 100644
       --- a/service/test/recs_service/reads_test.exs
       +++ b/service/test/recs_service/reads_test.exs
       @@ -520,13 +520,20 @@ defmodule RecsService.ReadsTest do
                     Reads.show(c, "UL-1")
          end
        
       -  test "show names an open proposal that would retire a record, and gives none as of a version", %{writer: w, conn: c} do
       +  # UI-185 §3: The reply that shows a record
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       +  test "show names the proposals that propose a record or would retire it, as they are now, whatever version it is shown as of", %{writer: w, conn: c} do
            a = draft("ADR", "?a")
       -    _ = standing!(w, [a | use_case_leading_to([a])])
       -    {:ok, %{version: v}} = propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Retire it")
       +    {:ok, %{proposal: "TRF-1", version: proposed}} = propose(w, [a | use_case_leading_to([a])], title: "Serve over HTTP")
       +    by = fn opts -> {:ok, %{status: status, proposals: proposals}} = Reads.show(c, "ADR-1", opts); {status, Enum.map(proposals, &{&1["id"], &1["rel"], &1["status"]})} end
        
       -    assert {:ok, %{proposals: [_, %{"id" => "TRF-2", "rel" => "RETIRES", "status" => nil}]}} = Reads.show(c, "ADR-1")
       -    assert {:ok, shown} = Reads.show(c, "ADR-1", as_of: v)
       -    refute Map.has_key?(shown, :proposals)
       +    assert by.(as_of: proposed) == {"Proposed", [{"TRF-1", "PROPOSES", nil}]}, "one still open is named as of the version it was made at"
       +
       +    {:ok, %{version: agreed}} = agree(w, "TRF-1")
       +    assert by.(as_of: proposed) == {"Proposed", [{"TRF-1", "PROPOSES", "Accepted"}]}, "and once it is accepted, with the status it has now"
       +
       +    {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-1", "reason" => "Gone."}], title: "Retire it")
       +    both = [{"TRF-1", "PROPOSES", "Accepted"}, {"TRF-2", "RETIRES", nil}]
       +    assert {by.([]), by.(as_of: agreed)} == {{"Accepted", both}, {"Accepted", both}}, "one open now that would retire it is named as of a version before it was made"
          end
        end
       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 6a31f920..c5877dab 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -453,7 +453,7 @@ defmodule RecsService.StartTest do
        
          @file_name "docs/records-store.name"
          @place_file "docs/records-service.place"
       -  @no_folder " is not there, and no other folder is named for the records store"
       +  @no_folder " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"
        
          defp checkout!(folder, content, git \\ :folder, place \\ nil) do
            File.mkdir_p!(Path.join(folder, "docs"))
       @@ -629,7 +629,9 @@ defmodule RecsService.StartTest do
          test "a start at a place whose host is a name answers at the IPv4 address of that name" do
            port = free_port()
        
       -    started = run_service(%{"RECS_PLACE" => "http://LocalHost:#{port}"})
       +    {:answering, %{place: said}} = started = run_service(%{"RECS_PLACE" => "http://LocalHost:#{port}"})
       +    # UI-186: The reply the service gives as it starts
       +    assert said == "http://LocalHost:#{port}", "the place is said as it is named"
            answered!(started, port, "the service answers at 127.0.0.1")
            stop_service(started)
          end
       @@ -824,14 +826,16 @@ defmodule RecsService.StartTest do
        
          # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
          # UC-308 §4: Start the records service
       -  test "the service started as its binary starts it answers, and a SIGTERM then ends it with 0" do
       +  # UI-186: The reply the service gives as it starts
       +  test "the service started as its binary starts it says where it answers, and nothing else, and a SIGTERM then ends it with 0" do
            begun = begin_service(%{}, nil, starting: "RecsService.Start.binary()")
            assert {:answering, _} = await_started(begun)
            {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
        
            ended = ended!(begun)
            assert ended.status == 0, "the service ends with exit status 0"
       -    assert ended.stderr == "", "nothing is written to standard error"
       +    assert ended.stderr == "the service answers at http://127.0.0.1:#{begun.http_port}\n", "one line is written to standard error"
       +    refute ended.stdout =~ "Running", "and none that it runs to standard output"
          end
        
          # UC-308 §1a, §1a1: Start the records service
       @@ -990,7 +994,8 @@ defmodule RecsService.StartTest do
            assert {other, _} = answer, "within 10 seconds the service answers with the record, on another relate serve"
            refute other == first
            assert ended.status == 0, "the service ends with exit status 0"
       -    assert ended.stderr == "", "nothing is written to standard error"
       +    # UI-186: The reply the service gives as it starts
       +    assert ended.stderr == "the service answers at http://127.0.0.1:#{port}\n", "where it answers is said once, as it started"
          end
        
          defp relate_away_at!(away, serving \\ "") do
       @@ -1021,7 +1026,7 @@ defmodule RecsService.StartTest do
            %{status: status, stdout: stdout, stderr: stderr} = ended!(begun)
            assert status == 1, "the service ends with exit status 1"
            refute stdout =~ "the service ended", "why is not written to standard output"
       -    assert [line, ""] = String.split(stderr, "\n"), "standard error holds one line, ended by a line end"
       +    assert ["the service answers at " <> _, line, ""] = String.split(stderr, "\n"), "standard error holds where it answered and one line more, ended by a line end"
            line
          end
        
       diff --git a/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs b/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       index d6d26418..cb082ca3 100644
       --- a/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       +++ b/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       @@ -213,6 +213,17 @@ defmodule RecsService.Rules.AProposalsDataDescriptionsCompileWithThoseThatRestOn
                     "the answer names the data description by its handle, and gives what Lean wrote"
            end
        
       +    test "compiles nothing, not an empty file, a proposal is not refused but not applied, with why", %{writer_with: writer_with, dir: dir, conn: c} do
       +      bin = Path.join(dir, "lean")
       +      File.write!(bin, "#!/bin/sh\necho '{\"severity\":\"error\",\"pos\":{\"line\":1,\"column\":0},\"data\":\"no Init\"}'\nexit 1\n")
       +      File.chmod!(bin, 0o755)
       +
       +      # IO-197 §error: The service's answer to a record change
       +      assert propose(writer_with.(bin: bin), led([described("?a", @loan_id)])) == {:error, "Lean could not compile an empty file: 1:0: no Init"},
       +             "the answer says that Lean fails, and names no data description"
       +      assert Reads.proposals(c) == [], "nothing was written"
       +    end
       +
            test "cannot be run, that is given as why", %{writer_with: writer_with, dir: dir} do
              bin = Path.join(dir, "lean")
              File.write!(bin, "")
       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index 80e0bd80..7ace21d9 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -221,8 +221,9 @@ defmodule RecsService.RelateCase do
                note_started(service)
        
                cond do
       -          listens?(service, http_port) and answers?(http_port) ->
       -            {:answering, %{http_port: http_port, service: service}}
       +          place = says_where_it_answers(err) ->
       +            assert listens?(service, http_port) and answers?(http_port), "once the service says that it answers at #{place}, it answers at port #{http_port}"
       +            {:answering, %{http_port: http_port, service: service, place: place}}
        
                  System.monotonic_time(:millisecond) > deadline ->
                    stop_service_process(service)
       @@ -234,6 +235,11 @@ defmodule RecsService.RelateCase do
            end
          end
        
       +  # UI-186: The reply the service gives as it starts
       +  defp says_where_it_answers(err) do
       +    with [_, place] <- Regex.run(~r/(?:\A|\n)the service answers at (.*)\n\z/, File.read!(err)), do: place
       +  end
       +
          # docs/knowledge-base/the-inode-in-a-listeners-line-of-proc-net-tcp-is-the-one-a-file-descriptor-of-its-process-leads-to-which-tells-whether-a-process-listens-at-a-port.org: The inode in a listener's line of /proc/net/tcp is the one a file descriptor of its process leads to, which tells whether a process listens at a port
          defp listens?({{os_pid, _}, _}, port) do
            descriptors = "/proc/#{os_pid}/fd"

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`.
   - For `UC-313 §3, §4: Start the records service`, the service says that it loads the model before it does, and where it answers once every part has started and a SIGTERM stops it as it stops a running service. The place is the one its listener was started with, as it was named. Bandit's own line goes.
   - Lean compiles an empty file at the first data description that does not compile, within the same time, and the change or the check ends there where it does not compile that either.
   - show/3 gives the proposals whatever version is asked for.

   `(. $P/env.sh; tests green service $near)` says `184 tests, 0 failures`, in some five minutes: run it in the background, and wait for it.

       diff --git a/docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org b/docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org
       new file mode 100644
       index 00000000..e981d21f
       --- /dev/null
       +++ b/docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org
       @@ -0,0 +1,36 @@
       +#+TITLE: lean 4.37.1 with a file of its Init library missing says so as an error of whatever it compiles, an empty file too
       +
       +*What it establishes.* =lean= (4.37.1) imports its library =Init= into every file,
       +an empty one too. Where a file of =Init= is missing, it says so under =--json= as
       +it says what is wrong in the file it compiles: an error at line 1, column 0, and
       +the status 1. So what it says of one file does not tell a fault of the file from a
       +fault of Lean; that it does not compile an empty file does. An empty file compiles
       +in some 0.1 s. Where =Init.olean= is there and cut short, =lean= ends by a
       +segmentation fault, with the status 139 and no message.
       +
       +What an empty file does not tell: a fault in a library it does not import, such as
       +=Std=.
       +
       +*On the sources.* Run on Linux on 2026-12-31, on a copy of =bin/lean= beside links to
       +each file of the toolchain's =lib=.
       +
       +#+begin_src sh
       +T=$(dirname "$(dirname "$(elan which lean)")")
       +mkdir -p t/bin t/lib/lean && cp "$T/bin/lean" t/bin/
       +for f in "$T"/lib/*; do [ "${f##*/}" = lean ] || ln -s "$f" t/lib/; done
       +for f in "$T"/lib/lean/*; do ln -s "$f" t/lib/lean/; done
       +: >empty.lean
       +t/bin/lean --json -o empty.olean empty.lean; echo "whole: $?"
       +rm t/lib/lean/Init.olean
       +t/bin/lean --json -o empty.olean empty.lean; echo "no Init.olean: $?"
       +head -c 1000 "$T/lib/lean/Init.olean" >t/lib/lean/Init.olean
       +t/bin/lean --json -o empty.olean empty.lean; echo "Init.olean cut short: $?"
       +#+end_src
       +
       +#+begin_example
       +whole: 0
       +{"caption":"","data":"object file '…/t/lib/lean/Init.olean' of module Init does not exist","endPos":null,"fileName":"empty.lean","isSilent":false,"keepFullRange":false,"kind":"[anonymous]","pos":{"column":0,"line":1},"severity":"error"}
       +no Init.olean: 1
       +Segmentation fault (core dumped)
       +Init.olean cut short: 139
       +#+end_example
       diff --git a/service/lib/recs_service/application.ex b/service/lib/recs_service/application.ex
       index bb2da707..de71c189 100644
       --- a/service/lib/recs_service/application.ex
       +++ b/service/lib/recs_service/application.ex
       @@ -10,7 +10,11 @@ defmodule RecsService.Application do
            opts = [strategy: :rest_for_one, name: RecsService.Supervisor, max_restarts: 3, max_seconds: 60]
        
            if Application.get_env(:recs_service, :start, true) do
       -      with {:ok, service} <- Start.start_link(&Service.children/0, opts), do: {:ok, service, Start.note_failures(service)}
       +      with {:ok, service} <- Start.start_link(&Service.children/0, opts) do
       +        failures = Start.note_failures(service)
       +        :ok = Service.say_where_it_answers(service)
       +        {:ok, service, failures}
       +      end
            else
              Supervisor.start_link([], opts)
            end
       diff --git a/service/lib/recs_service/config.ex b/service/lib/recs_service/config.ex
       index 06499fdc..2db99d98 100644
       --- a/service/lib/recs_service/config.ex
       +++ b/service/lib/recs_service/config.ex
       @@ -106,7 +106,7 @@ defmodule RecsService.Config do
        
              {:error, cause} when cause in [:enoent, :enotdir] ->
                # UI-135: The reply the service gives when nothing names its records store's folder
       -        raise ArgumentError, file <> " is not there, and no other folder is named for the records store"
       +        raise ArgumentError, file <> " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"
        
              {:error, cause} ->
                # UI-158: The reply the service gives when a start fails
       diff --git a/service/lib/recs_service/lean.ex b/service/lib/recs_service/lean.ex
       index 9454301d..06b3c557 100644
       --- a/service/lib/recs_service/lean.ex
       +++ b/service/lib/recs_service/lean.ex
       @@ -18,14 +18,16 @@ defmodule RecsService.Lean do
            until = now() + within
        
            if File.regular?(bin) do
       +      unfinished = fn name -> {:error, "Lean had not compiled #{name} #{within / 1000} seconds after the first data description was begun"} end
       +
              in_folder(fn folder ->
                Enum.reduce_while(files, {:ok, %{}}, fn {name, lean}, {:ok, said} ->
       -          File.write!(Path.join(folder, name <> ".lean"), lean)
       -
       -          case run(bin, name, folder, until) do
       -            {:ok, messages} -> {:cont, {:ok, Map.put(said, name, messages)}}
       -            :unfinished -> {:halt, {:error, "Lean had not compiled #{name} #{within / 1000} seconds after the first data description was begun"}}
       -            {:error, why} -> {:halt, {:error, "Lean could not compile #{name}: #{why}"}}
       +          with {:ok, messages} <- compiled(bin, name, lean, folder, until),
       +               :ok <- if(messages == [] or Enum.any?(said, &(elem(&1, 1) != [])), do: :ok, else: whole(bin, folder, until)) do
       +            {:cont, {:ok, Map.put(said, name, messages)}}
       +          else
       +            {:unfinished, name} -> {:halt, unfinished.(name)}
       +            {:error, name, why} -> {:halt, {:error, "Lean could not compile #{name}: #{why}"}}
                  end
                end)
              end)
       @@ -34,6 +36,28 @@ defmodule RecsService.Lean do
            end
          end
        
       +  defp compiled(bin, name, lean, folder, until) do
       +    File.write!(Path.join(folder, name <> ".lean"), lean)
       +
       +    case run(bin, name, folder, until) do
       +      {:ok, messages} -> {:ok, messages}
       +      :unfinished -> {:unfinished, name}
       +      {:error, why} -> {:error, name, why}
       +    end
       +  end
       +
       +  @empty "an empty file"
       +
       +  # IO-197 §error: The service's answer to a record change
       +  # docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org: lean 4.37.1 with a file of its Init library missing says so as an error of whatever it compiles, an empty file too
       +  defp whole(bin, folder, until) do
       +    case compiled(bin, @empty, "", folder, until) do
       +      {:ok, []} -> :ok
       +      {:ok, messages} -> {:error, @empty, Enum.join(messages, "; ")}
       +      other -> other
       +    end
       +  end
       +
          # UI-162: The reply that says which data descriptions Lean does not compile
          def version(opts \\ []) do
            bin = Keyword.get_lazy(opts, :bin, &Config.lean_bin/0)
       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index e74dcd96..d3f98087 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -217,14 +217,11 @@ defmodule RecsService.Reads do
                  history: history,
                  sections: sections,
                  cites: edges,
       -          supersedes: supersedes(conn, id, opts)
       +          supersedes: supersedes(conn, id, opts),
       +          proposals: proposals(conn, id)
                }
        
       -        if opts[:as_of] do
       -          {:ok, shown}
       -        else
       -          {:ok, Map.put(shown, :proposals, proposals(conn, id))}
       -        end
       +        {:ok, shown}
            end
          end
        
       diff --git a/service/lib/recs_service/service.ex b/service/lib/recs_service/service.ex
       index 92b9c4ed..98c0443e 100644
       --- a/service/lib/recs_service/service.ex
       +++ b/service/lib/recs_service/service.ex
       @@ -61,10 +61,23 @@ defmodule RecsService.Service do
            hold!(place, ip)
          end
        
       +  # UC-313 §3: Start the records service
       +  # UI-186 §3: The reply the service gives as it starts
          # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
       -  defp loaded(%{files: _} = model), do: Model.load!(model, Config.folder(model))
       +  defp loaded(%{files: _, name: name} = model) do
       +    IO.binwrite(:stderr, "the service is loading #{name} before it starts\n")
       +    Model.load!(model, Config.folder(model))
       +  end
       +
          defp loaded(model), do: model
        
       +  # UC-313 §4: Start the records service
       +  # UI-186: The reply the service gives as it starts
       +  def say_where_it_answers(service) do
       +    {:ok, %{start: {_, :start_bandit, [%{place: place} | _]}}} = :supervisor.get_childspec(service, Bandit)
       +    IO.binwrite(:stderr, "the service answers at #{place}\n")
       +  end
       +
          # IO-187 §host: The file that names the service's place
          defp ip!(%{host: host} = place) do
            case :inet.getaddr(String.to_charlist(host), :inet) do
       @@ -99,7 +112,7 @@ defmodule RecsService.Service do
            # docs/knowledge-base/relate-1-2-0-refuses-a-full-text-query-of-more-than-1024-clauses-and-bandit-a-request-line-longer-than-10000-bytes-unless-told-a-longer-one.org: Relate 1.2.0 refuses a full-text query of more than 1,024 clauses, and Bandit a request line longer than 10,000 bytes unless told a longer one
            lines = [max_request_line_length: 4_000_000]
        
       -    case Bandit.start_link(plug: {RecsService.Web, web}, ip: ip, port: place.port, thousand_island_options: options, http_1_options: lines) do
       +    case Bandit.start_link(plug: {RecsService.Web, web}, ip: ip, port: place.port, startup_log: false, thousand_island_options: options, http_1_options: lines) do
              {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) -> {:error, cause}
              other -> other
            end

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org
       git diff --name-only HEAD -- service docs/knowledge-base >$P/files
       git commit -q -m "The service says that it loads its model and last where it answers; a record shown as of a version names its proposals; a Lean that compiles nothing is said to fail" --pathspec-from-file=$P/files
