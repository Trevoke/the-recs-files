---
carried-out: 19395dcc63e9cd36bb48ff22bdaa4ab0d4cd8097
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-lean-compiles in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:25:40.992265930Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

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

2. The tests, for `BR-275: A proposal's data descriptions compile, with those that rest on them`, one for each of its sections, with `IO-165: The text of a data description`, `IO-107: A block in a record's text`, `IO-190 §refused, §error: The service's answer to a record change`, `ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence` and `UC-271 §i1: Agree to a proposal`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs test/recs_service/config_test.exs)` gives 42 tests, 12 failures: 11 of the 14 of the write rule, and that of where Lean is.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/test/recs_service/config_test.exs', [
       ('''  @file_name "docs/records-store.name"
       ''', '''  # BR-275: A proposal's data descriptions compile, with those that rest on them
         test "Lean is in the service's own folder, or where RECS_LEAN_BIN names it" do
           with_env("RECS_LEAN_BIN", nil)
           assert Config.lean_bin() == Path.expand("~/.local/share/the-recs-files/lean/bin/lean"), "Lean is in the service's own folder"

           with_env("RECS_LEAN_BIN", "/opt/lean/bin/lean")
           assert Config.lean_bin() == "/opt/lean/bin/lean", "Lean is where RECS_LEAN_BIN names it"
         end

         @file_name "docs/records-store.name"
       '''),
       ])

       def write(path, text):
           open(path, 'x', encoding='utf-8').write(text)

       write('service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs', r'''# BR-275: A proposal's data descriptions compile, with those that rest on them
       defmodule RecsService.Rules.AProposalsDataDescriptionsCompileWithThoseThatRestOnThemTest do
         use RecsService.RelateCase, async: false

         import Plug.Test
         import Plug.Conn

         alias RecsService.{Config, Reads, Web, Writer}

         @rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"

         @loan_id "structure LoanId where\n  number : Nat\n"
         @loan_number "structure LoanNumber where\n  number : Nat\n"
         @lasting "structure Lasting where\n  loan : LoanId\n  days : Nat\n"

         test "the one where a proposed data description does not compile", %{writer: w} do
           %{"?loan-id" => "DD-1"} = standing!(w, led([described("?loan-id", @loan_id)]))

           # BR-275 §1: A proposal's data descriptions compile, with those that rest on them
           # IO-165: The text of a data description
           # IO-190 §refused: The service's answer to a record change
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "?renewal", "says" => "4:9: Unknown identifier `LoanIdentifier`" <> _}]}]} =
                    propose(w, led([described("?renewal", "structure Renewal where\n  loan : LoanIdentifier\n", ["DD-1"])], "?renew")),
                  "the proposal is refused for ?renewal alone, with what Lean says of LoanIdentifier at line 4 of its Lean file"
         end

         test "the one where a standing data description rests on the one changed", %{writer: w} do
           lasting!(w)

           # BR-275 §2: A proposal's data descriptions compile, with those that rest on them
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "DD-2", "says" => "4:9: Unknown identifier `LoanId`" <> _}]}]} =
                    propose(w, described("?number", @loan_number, [], ["DD-1"]), moves: [leading_move("UC-1", "DD-1", "?number"), importing_move("DD-2", "DD-1", "?number")]),
                  "the proposal is refused for DD-2 alone, with what Lean says of LoanId"
         end

         test "the one where the proposal also changes the one that rests on it", %{writer: w} do
           lasting!(w)
           lasting = described("?lasting", String.replace(@lasting, "LoanId", "LoanNumber"), ["?number"], ["DD-2"])

           # BR-275 §3: A proposal's data descriptions compile, with those that rest on them
           assert match?({:ok, %{ids: %{"?number" => "DD-3", "?lasting" => "DD-4"}}},
                         propose(w, [described("?number", @loan_number, [], ["DD-1"]), lasting],
                           moves: [leading_move("UC-1", "DD-1", "?number"), leading_move("UC-1", "DD-2", "?lasting", "2")])),
                  "the proposal of both successors is made"
         end

         test "the one where a proof is left out", %{writer: w} do
           standing!(w, led([described("?loan-id", @loan_id)]))
           renewal = "structure Renewal where\n  loan : LoanId\n\ntheorem kept (r : Renewal) : r.loan.number = r.loan.number + 0 := by\n  sorry\n"

           # BR-275 §4: A proposal's data descriptions compile, with those that rest on them
           assert propose(w, led([described("?renewal", renewal, ["DD-1"])], "?renew")) ==
                    {:refused, [%{rule: @rule, rows: [%{"record" => "?renewal", "says" => "6:8: declaration uses `sorry`"}]}]},
                  "the proposal is refused for ?renewal alone, with what Lean says of sorry"
         end

         test "the one where one that rests on it through another is accepted before Ola agrees", %{writer: w, conn: c} do
           lasting!(w)
           {:ok, %{proposal: "TRF-2"}} =
             propose(w, described("?bare", "structure LoanId where\n  name : String\n", [], ["DD-1"]),
               moves: [leading_move("UC-1", "DD-1", "?bare"), importing_move("DD-2", "DD-1", "?bare")])
           %{"?first" => "DD-4"} = standing!(w, led([described("?first", "structure First where\n  lasting : Lasting\n  v1 : lasting.loan.number = 1\n", ["DD-2"])], "?mara"))

           # BR-275 §5: A proposal's data descriptions compile, with those that rest on them
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "DD-4", "says" => "5:20: Invalid field `number`" <> _}]}]} = agree(w, "TRF-2"),
                  "agreeing to the proposal is refused for DD-4 alone, with what Lean says of the field number"

           # BR-275: A proposal's data descriptions compile, with those that rest on them
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "DD-4"}]}]} = revise(w, "TRF-2", %{"title" => "Name each loan"}),
                  "a revision of the proposal that leaves it so is refused for DD-4 alone"

           # UC-271 §i1: Agree to a proposal
           assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "DD-1")), "DD-1, which the proposal supersedes, still stands"
         end

         test "a revision whose data description does not compile is refused, and one that brings it right is made and agreed to", %{writer: w} do
           {:ok, %{proposal: "TRF-1"}} = propose(w, led([described("?loan-id", @loan_id)]))
           revised = fn lean -> described("?x", lean) |> Map.delete("handle") |> Map.put("id", "DD-1") end

           # BR-275: A proposal's data descriptions compile, with those that rest on them
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "DD-1"}]}]} = revise(w, "TRF-1", %{"records" => [revised.("structure LoanId where\n  number : Number\n")]}),
                  "the revision is refused for DD-1 alone"

           # BR-275: A proposal's data descriptions compile, with those that rest on them
           assert match?({:ok, _}, revise(w, "TRF-1", %{"records" => [revised.("structure LoanId where\n  number : Int\n")]})), "the revision that compiles is made"
           assert match?({:ok, _}, agree(w, "TRF-1")), "the proposal so revised is agreed to"
         end

         test "each data description that would not compile is named, one that imports another of them too, by their handles", %{writer: w} do
           records = [described("?a", "structure A where\n  a : Missing\n"), described("?b", "structure B where\n  a : A\n", ["?a"])]

           # BR-275: A proposal's data descriptions compile, with those that rest on them
           # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "?a", "says" => "2:6: Unknown identifier `Missing`" <> _}, %{"record" => "?b", "says" => "1:0: unknown module prefix '?a'"}]}]} =
                    propose(w, led(records)),
                  "the refusal names ?a and ?b, and gives neither the identifier drawn for ?a nor a folder of the service's machine"
         end

         test "a variable no declaration uses is let through, and a type nothing defines is refused where it is an argument's", %{writer: w} do
           unused = "structure A where\n  a : Nat\n\n/-- One. -/\ndef one (a : A) : Nat := 1\n"

           # BR-275: A proposal's data descriptions compile, with those that rest on them
           assert match?({:ok, _}, propose(w, led([described("?a", unused)]), dry_run: true)), "a warning of Lean's other than that of sorry refuses nothing"

           # BR-275 §1: A proposal's data descriptions compile, with those that rest on them
           assert {:refused, [%{rule: @rule, rows: [%{"record" => "?a", "says" => "5:13: Unknown identifier `Loan`" <> _}]}]} =
                    propose(w, led([described("?a", String.replace(unused, "a : A)", "a : Loan)"))]), dry_run: true),
                  "the dry run is refused for the type Loan, which nothing defines"
         end

         test "the Lean of a block is compiled without the commas org has before its lines", %{writer: w} do
           # IO-107: A block in a record's text
           assert match?({:ok, _}, propose(w, led([described("?a", "structure A where\n  a : Nat\n\n/-- Six. -/\ndef six : Nat := 2\n,* 3\n")]))),
                  "a line of the block that org has a comma before compiles"
         end

         # BR-275: A proposal's data descriptions compile, with those that rest on them
         # IO-190 §error: The service's answer to a record change
         describe "where Lean" do
           setup %{conn: c} do
             dir = make_folder!("recs-lean-test")
             %{writer_with: fn lean -> start_supervised!({Writer, conn: c, name: nil, lean: lean}, id: make_ref()) end, dir: dir}
           end

           test "is not there, a proposal of a data description is not applied, with why, and one of none is made", %{writer_with: writer_with, dir: dir, conn: c} do
             bin = Path.join(dir, "lean")
             w = writer_with.(bin: bin)

             # IO-190 §error: The service's answer to a record change
             assert propose(w, led([described("?a", @loan_id)])) == {:error, "Lean, which compiles data descriptions, is not at #{bin}"},
                    "the proposal of a data description is answered with why it could not be applied"

             # IO-190 §error: The service's answer to a record change
             body = JSON.encode!(%{"op" => "propose", "title" => "Lend a book", "source" => "?a", "records" => led([described("?a", @loan_id)])})
             answer = conn(:post, "/changes", body) |> put_req_header("content-type", "application/json") |> Web.call(Web.init(writer: w, relate: c))
             assert {answer.status, JSON.decode!(answer.resp_body)} == {503, %{"error" => "Lean, which compiles data descriptions, is not at #{bin}"}},
                    "the service answers 503, with why"
             assert Reads.proposals(c) == [], "nothing was written"

             # BR-275: A proposal's data descriptions compile, with those that rest on them
             assert match?({:ok, %{proposal: "TRF-1"}}, propose(w, draft("UC", "?lend"))), "the proposal of a use case, which needs no Lean, is made"
           end

           test "is not there, a proposal another write rule refuses is refused by it", %{writer_with: writer_with, dir: dir} do
             w = writer_with.(bin: Path.join(dir, "lean"))

             # IO-190 §refused: The service's answer to a record change
             assert {:refused, [%{rule: "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off"}]} = propose(w, described("?a", @loan_id)),
                    "the refusal names the rule that needs no Lean"
           end

           test "ends with no message, what it wrote is given as why", %{writer_with: writer_with, dir: dir} do
             bin = Path.join(dir, "lean")
             File.write!(bin, "#!/bin/sh\necho 'Stack overflow detected. Aborting.' >&2\nexit 134\n")
             File.chmod!(bin, 0o755)

             # IO-190 §error: The service's answer to a record change
             assert propose(writer_with.(bin: bin), led([described("?a", @loan_id)])) ==
                      {:error, "Lean could not compile ?a: it ended with status 134: Stack overflow detected. Aborting."},
                    "the answer names the data description by its handle, and gives what Lean wrote"
           end

           test "cannot be run, that is given as why", %{writer_with: writer_with, dir: dir} do
             bin = Path.join(dir, "lean")
             File.write!(bin, "")

             # IO-190 §error: The service's answer to a record change
             assert propose(writer_with.(bin: bin), led([described("?a", @loan_id)])) == {:error, "Lean could not compile ?a: #{bin} cannot be run: permission denied"},
                    "the answer says that the file cannot be run"
           end

           test "does not end in time, it is ended, the change is not applied, with why, and the next one is", %{writer_with: writer_with} do
             w = writer_with.(within: 2_000)
             endless = "structure A where\n  a : Nat\n\npartial def on (n : Nat) : Nat := on (n + 1)\n#eval on 0\n"

             # IO-190 §error: The service's answer to a record change
             assert propose(w, led([described("?a", endless)])) == {:error, "Lean had not compiled ?a 2.0 seconds after the first data description was begun"},
                    "the answer names the data description by its handle, and says how long Lean was given"
             {running, 0} = System.cmd("ps", ["-eo", "args"])
             refute running =~ "#{Config.lean_bin()} --json", "no Lean is left running"
             assert Path.wildcard(Path.join(System.tmp_dir!(), "recs-lean-????????????????")) == [], "no folder of Lean's is left"
             assert match?({:ok, _}, propose(w, draft("UC", "?lend"))), "the next record change is applied"
           end
         end

         defp lasting!(writer), do: standing!(writer, led([described("?loan-id", @loan_id), described("?lasting", @lasting, ["?loan-id"])]))

         defp led(records, use_case \\ "?use-case"), do: records ++ use_case_leading_to(records, use_case)

         # IO-165: The text of a data description
         defp described(handle, lean, imports \\ [], supersedes \\ []) do
           cited = if imports == [], do: "", else: Enum.map_join(imports, ", ", &"[[#{&1}]]") <> "\n"

           draft("DD", handle, %{"text" => "#{cited}#+begin_src lean\n#{lean}#+end_src\n", "supersedes" => supersedes,
                                 "cites" => Enum.map(imports, &%{"to" => &1, "rel" => "IMPORTS"})})
         end

         defp importing_move(record, to, successor),
           do: %{"record" => record, "edge" => %{"to" => to, "rel" => "IMPORTS"}, "successor" => successor, "sections" => []}
       end
       ''')

3. The code, for the records step 2 names and `BR-225: A proposal moves each standing record's edge to what it supersedes`: `block 3 >$P/code.py; python3 $P/code.py`. The write rule is code of service/lib/, as no Cypher runs Lean: it reads the data descriptions within the transaction of the record change, their imports as the moves would leave them, writes the Lean files to a folder of its own outside the records store, compiles in the order of the imports those the proposal proposes, the standing ones that rest on them and what these import, and removes the folder. It is asked where the change is not malformed, and nothing is compiled where the proposal proposes no data description. The other write rules' refusals come before a Lean that is missing, cannot be run or does not end in time.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/lib/recs_service/config.ex', [
       ('''  # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
       ''', '''  # BR-275: A proposal's data descriptions compile, with those that rest on them
         def lean_bin, do: Path.expand(System.get_env("RECS_LEAN_BIN") || "~/.local/share/the-recs-files/lean/bin/lean")

         # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
       '''),
       ])

       swap('service/lib/recs_service/writer.ex', [
       ('alias RecsService.{Change, Relate, Rules}', 'alias RecsService.{Change, DataDescriptions, Relate, Rules}'),
       ('''{:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load()}}''',
        '''{:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load(), lean: Keyword.get(opts, :lean, [])}}'''),
       ('''        refusals = Rules.check(tx, state.rules, params, handles)

       ''', '''        refusals = Rules.check(tx, state.rules, params, handles)

               # BR-275: A proposal's data descriptions compile, with those that rest on them
               {refusals, uncompiled} =
                 case malformed == [] and unmatched == [] && DataDescriptions.check(tx, params, handles, state.lean) do
                   {:ok, more} -> {Enum.sort_by(refusals ++ more, & &1.rule), nil}
                   {:error, why} -> {refusals, why}
                   false -> {refusals, nil}
                 end

       '''),
       ('''          dry_run -> Relate.rollback(tx, {:dry_run, version})
       ''', '''          # IO-190 §error: The service's answer to a record change
                 uncompiled -> Relate.rollback(tx, uncompiled)
                 dry_run -> Relate.rollback(tx, {:dry_run, version})
       '''),
       ])

       swap('service/lib/recs_service/web.ex', [
       ('''          {:error, error} -> reply(conn, 503, %{"error" => inspect(error)})
       ''', '''          {:error, error} -> reply(conn, 503, %{"error" => if(is_binary(error), do: error, else: inspect(error))})
       '''),
       ])

       swap('README.md', [
       ('(cd service && RECS_RELATE_BIN=$PWD/../.relate/bin/relate mix test)\n```\n', '''(cd service && RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_LEAN_BIN=/path/to/lean mix test)
       ```

       `RECS_LEAN_BIN` names the `lean` program of Lean 4.37.1, which the service
       compiles data descriptions with. Without it, the service looks for
       `~/.local/share/the-recs-files/lean/bin/lean`; where Lean is not there, it applies
       no change that proposes a data description.
       '''),
       ])

       def write(path, text):
           open(path, 'x', encoding='utf-8').write(text)

       write('service/lib/recs_service/lean.ex', r'''defmodule RecsService.Lean do
         alias RecsService.{Config, RelateProcess}

         @within 40_000

         # BR-275: A proposal's data descriptions compile, with those that rest on them
         # docs/knowledge-base/lean-lets-a-name-nothing-defines-pass-in-an-argument-and-a-proof-left-out-by-sorry-unless-it-is-told-not-to-and-reads-an-import-from-the-compiled-file-of-its-name-in-lean-path.org: lean lets a name nothing defines pass in an argument, and a proof left out by sorry, unless it is told not to, and reads an import from the compiled file of its name in LEAN_PATH
         @options ["--json", "-DautoImplicit=false", "-E", "hasSorry"]

         # BR-275: A proposal's data descriptions compile, with those that rest on them
         # IO-190 §error: The service's answer to a record change
         def compile(files, opts \\ []) do
           bin = Keyword.get_lazy(opts, :bin, &Config.lean_bin/0)
           within = Keyword.get(opts, :within, @within)
           until = now() + within

           if File.regular?(bin) do
             in_folder(fn folder ->
               Enum.reduce_while(files, {:ok, %{}}, fn {name, lean}, {:ok, said} ->
                 File.write!(Path.join(folder, name <> ".lean"), lean)

                 case run(bin, name, folder, until) do
                   {:ok, messages} -> {:cont, {:ok, Map.put(said, name, messages)}}
                   :unfinished -> {:halt, {:error, "Lean had not compiled #{name} #{within / 1000} seconds after the first data description was begun"}}
                   {:error, why} -> {:halt, {:error, "Lean could not compile #{name}: #{why}"}}
                 end
               end)
             end)
           else
             {:error, "Lean, which compiles data descriptions, is not at #{bin}"}
           end
         end

         defp in_folder(fun) do
           folder = Path.join(System.tmp_dir!(), "recs-lean-" <> Base.encode16(:crypto.strong_rand_bytes(8), case: :lower))
           File.mkdir!(folder)

           try do
             fun.(folder)
           after
             File.rm_rf(folder)
           end
         end

         defp run(bin, name, folder, until) do
           args = @options ++ ["-o", name <> ".olean", name <> ".lean"]
           env = [{~c"LEAN_PATH", String.to_charlist(folder)}]
           port = Port.open({:spawn_executable, bin}, [:binary, :exit_status, :stderr_to_stdout, args: args, cd: folder, env: env])
           os_pid = with {:os_pid, os_pid} <- Port.info(port, :os_pid), do: os_pid

           case output(port, "", until) do
             {:ok, _, 0} -> {:ok, []}
             {:ok, said, status} -> read(said, status)
             :unfinished -> kill(port, os_pid)
           end
         rescue
           error in ErlangError -> {:error, "#{bin} cannot be run: #{:file.format_error(error.original)}"}
         end

         defp output(port, said, until) do
           receive do
             {^port, {:data, data}} -> output(port, said <> data, until)
             {^port, {:exit_status, status}} -> {:ok, said, status}
           after
             max(until - now(), 0) -> :unfinished
           end
         end

         defp kill(port, os_pid) do
           if os_pid, do: System.cmd("/bin/sh", ["-c", ~s(kill "$@"), "sh" | RelateProcess.kill_args("KILL", os_pid)], stderr_to_stdout: true)
           output(port, "", now() + 1_000)
           :unfinished
         end

         defp read(said, status) do
           messages =
             for line <- String.split(said, "\n"),
                 {:ok, %{"severity" => "error", "data" => data, "pos" => pos}} <- [JSON.decode(line)],
                 do: "#{pos["line"]}:#{pos["column"]}: #{without_the_folders(data)}"

           case {messages, String.trim(said)} do
             {[], ""} -> {:error, "it ended with status #{status}"}
             {[], said} -> {:error, "it ended with status #{status}: #{said}"}
             _ -> {:ok, messages}
           end
         end

         # docs/knowledge-base/lean-lets-a-name-nothing-defines-pass-in-an-argument-and-a-proof-left-out-by-sorry-unless-it-is-told-not-to-and-reads-an-import-from-the-compiled-file-of-its-name-in-lean-path.org: lean lets a name nothing defines pass in an argument, and a proof left out by sorry, unless it is told not to, and reads an import from the compiled file of its name in LEAN_PATH
         defp without_the_folders(data), do: data |> String.split("\n\nNo directory '") |> hd() |> String.trim_trailing()

         defp now, do: System.monotonic_time(:millisecond)
       end
       ''')

       write('service/lib/recs_service/data_descriptions.ex', r'''defmodule RecsService.DataDescriptions do
         alias RecsService.{Lean, Ordering, Relate}

         @rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"

         # BR-275: A proposal's data descriptions compile, with those that rest on them
         # UI-106: The reply that says why a write rule refused a record change
         # IO-190 §refused, §error: The service's answer to a record change
         def check(tx, params, handles, lean \\ [])

         def check(tx, %{"op" => op} = params, handles, lean)
             when op in ["propose", "revise", "agree"] do
           case resting(tx, params) do
             {_, []} ->
               {:ok, []}

             {all, checked} ->
               with {:ok, said} <-
                      all |> in_order(checked) |> Enum.map(&{&1, all[&1].lean}) |> Lean.compile(lean) do
                 rows =
                   for id <- checked,
                       says <- said[id],
                       do: %{"record" => Map.get(handles, id, id), "says" => by_handle(says, handles)}

                 {:ok, if(rows == [], do: [], else: [%{rule: @rule, rows: rows}])}
               else
                 {:error, why} -> {:error, by_handle(why, handles)}
               end
           end
         end

         def check(_tx, _params, _handles, _lean), do: {:ok, []}

         defp resting(tx, %{"proposal" => proposal, "op" => op} = params) do
           proposing? =
             Relate.query!(
               tx,
               "MATCH (:Proposal {id: $id})-[:PROPOSES]->(r:DD) RETURN r.id AS id LIMIT 1",
               %{id: proposal}
             ) != []

           all = if proposing?, do: held(tx, params), else: %{}

           proposed =
             for {id, r} <- all,
                 r.proposed,
                 r.status == if(op == "agree", do: "Accepted", else: "Proposed"),
                 do: id

           standing = for {id, r} <- all, r.stands, do: id
           {all, all |> rest_on(standing, MapSet.new(proposed)) |> Enum.sort_by(&Ordering.key/1)}
         end

         defp rest_on(all, standing, found) do
           case Enum.filter(
                  standing,
                  &(&1 not in found and Enum.any?(all[&1].imports, fn id -> id in found end))
                ) do
             [] -> found
             more -> rest_on(all, standing, MapSet.union(found, MapSet.new(more)))
           end
         end

         defp in_order(all, ids),
           do:
             ids
             |> Enum.reduce({[], MapSet.new()}, &after_its_imports(&1, &2, all))
             |> elem(0)
             |> Enum.reverse()

         defp after_its_imports(id, {ordered, seen}, all) do
           if id in seen or not is_map_key(all, id) do
             {ordered, seen}
           else
             {ordered, seen} =
               Enum.reduce(
                 all[id].imports,
                 {ordered, MapSet.put(seen, id)},
                 &after_its_imports(&1, &2, all)
               )

             {[id | ordered], seen}
           end
         end

         # BR-225: A proposal moves each standing record's edge to what it supersedes
         defp held(tx, params) do
           withdrawn =
             Enum.map(params["supersedes"], & &1["old"]) ++ Enum.map(params["retires"], & &1["id"])

           moves =
             for %{"rel" => "IMPORTS"} = m <- params["moves"],
                 into: %{},
                 do: {{m["record"], m["to"]}, m["successor"]}

           tx
           |> Relate.query!(
             """
             MATCH (r:DD)-[:STATUS_CHANGE]->(x:StatusChange) WHERE x.at <= datetime($version)
             WITH r, x ORDER BY x.at DESC
             WITH r, head(collect(x.status)) AS status
             OPTIONAL MATCH (r)-[:HAS_SECTION*0..1]->()-[:IMPORTS]->(t:Record)
             WITH r, status, collect(DISTINCT t.id) AS imports
             RETURN r.id AS id, r.text AS text, status, imports, EXISTS { MATCH (:Proposal {id: $proposal})-[:PROPOSES]->(r) } AS proposed
             """,
             Map.take(params, ["version", "proposal"])
           )
           |> Map.new(fn %{"id" => id, "text" => text, "status" => status} = r ->
             {before, block} = lean(text)
             stands = status == "Accepted" and id not in withdrawn

             imports =
               r["imports"]
               |> Enum.sort_by(&{place(before, &1), Ordering.key(&1)})
               |> Enum.map(&if(stands, do: Map.get(moves, {id, &1}, &1), else: &1))

             {id,
              %{
                status: status,
                stands: stands,
                proposed: r["proposed"],
                imports: imports,
                lean: lean_file(imports, block)
              }}
           end)
         end

         # IO-165: The text of a data description
         # IO-107: A block in a record's text
         defp lean(text) do
           case Regex.run(~r/\A(.*?)^#\+begin_src lean[^\n]*\n(.*?)^#\+end_src/ms, text) do
             [_, before, block] -> {before, Regex.replace(~r/^,(?=,*(\*|#\+))/m, block, "")}
             nil -> {text, ""}
           end
         end

         # IO-165: The text of a data description
         defp place(before, id) do
           case :binary.match(before, "[[" <> id <> "]") do
             {at, _} -> {0, at}
             :nomatch -> {1, 0}
           end
         end

         # IO-165: The text of a data description
         defp lean_file([], block), do: block

         defp lean_file(imports, block),
           do: Enum.map_join(imports, "", &"import «#{&1}»\n") <> "\n" <> block

         # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
         defp by_handle(says, handles),
           do: Regex.replace(~r/\bDD-\d+\b/, says, &Map.get(handles, &1, &1))
       end
       ''')

4. See the command of step 2 give 42 tests, 0 failures, and the files as they were tried: `block 4 | sha256sum -c --quiet` says nothing.

       d4e43c8778f0259117088796e33973b35f76e34adec0dc686ee644db0b77bfe3  service/lib/recs_service/lean.ex
       aaee478db3f85b1e37625cc5b65448430360c440bb9af0e841ae85e17aeef73d  service/lib/recs_service/data_descriptions.ex
       672cf9fe74e16a207c45628ba5c5f76f50a3266aad85f80fc54a10315a1ebea8  service/lib/recs_service/config.ex
       c0598413eb768ac27456a32022808ee70a5e6b998866c93c68156987e79aa9d5  service/lib/recs_service/writer.ex
       fd455c2b0010a00d49a333e84ca0b8e409597ec39a3c35689460e0dbcd02479a  service/lib/recs_service/web.ex
       3f17abea5546ec7b3d6676e89484596db46f79c8a1e88115ce28f28420ad1fab  service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       329e2d5a6422e34b5abc091a5a0726bd9eff769b9e85801c5db3edf2cf87ce8b  service/test/recs_service/config_test.exs
       e6565efb61f02ca85bb767a1883b4eaa7e2395e467648826a986f0ca5257a25c  README.md

5. The whole suites, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "787 tests, 0 failures (6 excluded)" and twice "36 tests, 0 failures (36 excluded)", in some minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure. Then `(. $P/env.sh; cd recs_db && own_network mix test)` gives 426 tests, 0 failures (11 excluded).

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^  [0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- service/lib/recs_service/lean.ex service/lib/recs_service/data_descriptions.ex service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       git commit -q -m "service: a proposal whose data descriptions, or the standing ones resting on them, do not compile is refused (BR-275)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- service/lib/recs_service/lean.ex service/lib/recs_service/data_descriptions.ex service/lib/recs_service/config.ex service/lib/recs_service/writer.ex service/lib/recs_service/web.ex service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs service/test/recs_service/config_test.exs README.md
