---
carried-out: 8893f687e5cee6fdcc4b8e3c0ec17fa8736b907e
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-newer-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints a script of the plan it names, whose tools these are. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

The service compiles every standing data description, each after what it imports, apart from the part that writes record changes, and recs-db says what came of it.
1. The tools: `first 1 >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.
2. The tests, for `BR-286 §1, §2, §3: A newer Lean never stops the service from starting`, `UI-162: The reply that says which data descriptions Lean does not compile`, `UC-284 §4, §4b, §5, §5a1: Take the recs-db and the service of a newer release`, `IO-182: Exit statuses and streams of recs-db` and `IO-179: recs-db's answer under --json`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/check_compile_test.exs)` gives 8 tests, 6 failures, the two that pass being of what the service does already, and `(. $P/env.sh; cd recs_db && own_network mix test)` gives 442 tests, 2 failures (11 excluded).

       from pathlib import Path

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       Path('service/test/recs_service/check_compile_test.exs').write_text('''# BR-286: A newer Lean never stops the service from starting
       defmodule RecsService.CheckCompileTest do
         use RecsService.RelateCase, async: false

         import Plug.Test

         alias RecsService.{Config, Reads, Web}

         @loan_id "structure LoanId where\\n  number : Nat\\n"
         @lasting "structure Lasting where\\n  loan : LoanId\\n"

         defp described(handle, title, lean, imports \\\\ []) do
           cited = Enum.map_join(imports, "", &"[[#{&1}]]\\n")
           draft("DD", handle, %{"title" => title, "text" => cited <> block(lean), "cites" => Enum.map(imports, &%{"to" => &1, "rel" => "IMPORTS"})})
         end

         defp block(lean), do: "#+begin_src lean\\n#{lean}#+end_src\\n"
         defp led(records, use_case \\\\ "?use-case"), do: records ++ use_case_leading_to(records, use_case)

         defp loans!(writer) do
           standing!(writer, led([described("?lasting", "Lasting", @lasting, ["?loan-id"]), described("?loan-id", "Loan id", @loan_id), described("?fine", "Fine", "structure Fine where\\n  cents : Nat\\n")]))
         end

         defp no_longer_compiles!(conn, id, lean), do: rows!(conn, "MATCH (r:Record {id: $id}) SET r.text = $text", %{"id" => id, "text" => block(lean)})

         defp get(ctx, path, lean \\\\ []) do
           conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store, lean: lean))
           {conn.status, JSON.decode!(conn.resp_body)}
         end

         defp stand_in(says) do
           bin = Path.join(make_folder!("recs-lean-test"), "lean")
           File.write!(bin, "#!/bin/sh\\n" <> says)
           File.chmod!(bin, 0o755)
           bin
         end

         test "each standing data description that compiles is counted, with the version of the Lean that ran", ctx do
           # UI-162 §2: The reply that says which data descriptions Lean does not compile
           assert get(ctx, "/checks/compile", bin: "/no/lean") == {200, %{"standing" => 0, "lean" => nil, "not_compiled" => []}}, "where none stands Lean is not asked"

           loans!(ctx.writer)
           {:ok, _} = propose(ctx.writer, led([described("?new", "New", "structure New where\\n  n : Nat\\n")], "?other"))
           # UI-162 §1: The reply that says which data descriptions Lean does not compile
           assert {200, %{"standing" => 3, "lean" => version, "not_compiled" => []}} = get(ctx, "/checks/compile")
           assert {said, 0} = System.cmd(Config.lean_bin(), ["--version"])
           assert version =~ ~r/\\A\\d+\\.\\d+\\.\\d+\\S*\\z/ and said =~ "version #{version},", "the version is the one Lean gives"
         end

         test "each that does not compile is named with its title and all Lean says, one another imports before it, the others by identifier", ctx do
           ids = loans!(ctx.writer)
           no_longer_compiles!(ctx.conn, ids["?loan-id"], "structure LoanId where\\n  number : Natural\\n  other : Whole\\n")
           no_longer_compiles!(ctx.conn, ids["?fine"], "structure Fine where\\n  cents : Sum\\n")

           # UI-162: The reply that says which data descriptions Lean does not compile
           assert {200, %{"standing" => 3, "not_compiled" => [loan_id, lasting, fine]}} = get(ctx, "/checks/compile")
           assert %{"id" => "DD-2", "title" => "Loan id", "says" => ["2:11: Unknown identifier `Natural`" <> _, "3:10: Unknown identifier `Whole`" <> _]} = loan_id
           assert %{"id" => "DD-1", "title" => "Lasting", "says" => [_ | _]} = lasting
           assert %{"id" => "DD-3", "title" => "Fine", "says" => [_ | _]} = fine

           # BR-286: A newer Lean never stops the service from starting
           assert {:ok, %{status: "Accepted"}} = Reads.show(ctx.conn, "DD-2"), "it stands as it did"
         end

         test "one whose text holds no Lean block is named", ctx do
           ids = loans!(ctx.writer)
           rows!(ctx.conn, "MATCH (r:Record {id: $id}) SET r.text = 'A fine.'", %{"id" => ids["?fine"]})
           assert {200, %{"not_compiled" => [%{"id" => "DD-3", "says" => ["its text holds no Lean block"]}]}} = get(ctx, "/checks/compile")
         end

         test "where Lean is not there, or does not end in time, that is said, and the check ends", ctx do
           loans!(ctx.writer)
           # UC-284 §4b: Take the recs-db and the service of a newer release
           assert get(ctx, "/checks/compile", bin: "/no/lean") == {503, %{"error" => "Lean, which compiles data descriptions, is not at /no/lean"}}
           assert {503, %{"error" => "Lean had not compiled DD-2 0.3 seconds after the first data description was begun"}} = get(ctx, "/checks/compile", bin: stand_in("sleep 30\\n"), within: 300)
         end

         test "while it runs a read and a record change are answered", ctx do
           loans!(ctx.writer)
           folder = make_folder!("recs-lean-held")
           lean = stand_in("[ \\"$1\\" = --version ] && { echo 'Lean (version 9.9.9, none)'; exit; }\\n: >#{folder}/begun\\nuntil [ -e #{folder}/goes-on ]; do sleep 0.05; done\\n")
           checking = Task.async(fn -> get(ctx, "/checks/compile", bin: lean) end)
           assert wait_until(fn -> File.exists?(Path.join(folder, "begun")) end)

           assert {200, %{"record" => %{"title" => "Loan id"}}} = get(ctx, "/records/DD-2")
           assert match?({:ok, _}, propose(ctx.writer, draft("UC", "?lend"))), "the proposal of a use case is made"
           File.write!(Path.join(folder, "goes-on"), "")
           assert Task.await(checking) == {200, %{"standing" => 3, "lean" => "9.9.9", "not_compiled" => []}}
         end

         describe "with a Lean that does not compile a standing data description" do
           setup %{writer: w, conn: c} do
             %{"?loan-id" => "DD-2"} = loans!(w)
             no_longer_compiles!(c, "DD-2", "structure LoanId where\\n  number : Natural\\n")
             :ok
           end

           test "the one where a newer release's Lean compiles one no more", ctx do
             store = Path.join(make_folder!("recs-test-clone"), "store")
             {_, 0} = System.cmd(Config.relate_bin(), ["clone", ctx.store, store], stderr_to_stdout: true)

             # BR-286 §1: A newer Lean never stops the service from starting
             assert {:answering, %{http_port: port}} = service = run_service(%{"RECS_STORE" => store})
             assert http_get(port, "/records/DD-2") =~ ~s("status":"Accepted"), "it stands"
             assert http_get(port, "/checks/compile") =~ ~s("id":"DD-2"), "the service names it to whoever asks"
             stop_service(service)
           end

           test "the one where a proposal does not touch it", %{writer: w} do
             # BR-286 §2: A newer Lean never stops the service from starting
             assert match?({:ok, _}, propose(w, led([draft("BR", "?twice")], "?renew"))), "a proposal of a rule and a use case is made"
             assert match?({:ok, _}, propose(w, led([described("?other", "Other", "structure Other where\\n  n : Nat\\n")], "?another"))), "and one of a data description that does not rest on it"
           end

           test "the one where a proposed data description rests on it", %{writer: w} do
             # BR-286 §3: A newer Lean never stops the service from starting
             assert {:refused, [%{rows: [%{"record" => "?renewal"} | _] = rows}]} = propose(w, led([described("?renewal", "Renewal", "structure Renewal where\\n  loan : LoanId\\n", ["DD-2"])], "?renew"))
             assert Enum.all?(rows, &(&1["record"] == "?renewal")), "the proposal is refused for ?renewal alone"
           end
         end
       end
       ''', encoding='utf-8')

       swap('recs_db/test/recs_db/cli_test.exs', [('''  test "--json prints the service's answer as it came" do
       ''', '''  # UC-284 §4, §5, §5a1: Take the recs-db and the service of a newer release
         test "check compile says which standing data descriptions the service's Lean does not compile, with what it says of each" do
           says = ["4:12: Unknown identifier `Natural`", "5:2: Type mismatch\\n  loan\\nhas type\\n  LoanId\\n"]

           calls = [
             # UI-162: The reply that says which data descriptions Lean does not compile
             # UI-162 §3: The reply that says which data descriptions Lean does not compile
             {%{"standing" => 8, "lean" => "4.38.0", "not_compiled" => [%{"id" => "DD-57", "title" => "Loan id", "says" => says}, %{"id" => "DD-3", "title" => "Fine", "says" => ["2:1: no"]}]}, 1,
              "Lean 4.38.0 does not compile DD-57: Loan id:\\n  4:12: Unknown identifier `Natural`\\n  5:2: Type mismatch loan has type LoanId\\nLean 4.38.0 does not compile DD-3: Fine:\\n  2:1: no\\n"},
             # UI-162 §1: The reply that says which data descriptions Lean does not compile
             {%{"standing" => 8, "lean" => "4.38.0", "not_compiled" => []}, 0, "Lean 4.38.0 compiles every standing data description.\\n"},
             # UI-162 §2: The reply that says which data descriptions Lean does not compile
             {%{"standing" => 0, "lean" => nil, "not_compiled" => []}, 0, "No data description stands.\\n"}
           ]

           for {answer, status, said} <- calls do
             service = fake([{{:get, "/checks/compile"}, {200, answer}}])
             # IO-182 §0, §1: Exit statuses and streams of recs-db
             assert CLI.run(["check", "compile"], service) == {status, said}
             assert {^status, json} = CLI.run(["check", "compile", "--json"], service)
             # IO-179: recs-db's answer under --json
             assert JSON.decode!(json) == answer and json =~ ~r/\\A[^\\n]*\\n\\z/, "under --json check compile gives the service's answer on one line"
           end
         end

         test "check compile called wrongly, or asked of a service that fails, says so" do
           for argv <- [["check", "compile", "DD-1"], ["check", "compile", "--all"]] do
             # UI-126: The reply recs-db gives when it is called wrongly
             # IO-182 §2: Exit statuses and streams of recs-db
             assert {2, "check was given the wrong arguments.\\n" <> _} = CLI.run(argv, fake([]))
           end

           fails = fake([{{:get, "/checks/compile"}, {503, ~s({"error":"Lean, which compiles data descriptions, is not at /opt/lean"})}}])
           # UI-151: The reply recs-db gives when the service cannot be reached or fails
           # IO-182 §3: Exit statuses and streams of recs-db
           assert CLI.run(["check", "compile"], fails) == {3, ~s(the service answered 503: {"error":"Lean, which compiles data descriptions, is not at /opt/lean"}\\n)}
         end

         test "--json prints the service's answer as it came" do
       ''')])

3. The code, for the same records: `block 3 >$P/code.py; python3 $P/code.py`, and the commands of step 2 give 8 tests, 0 failures and 442 tests, 0 failures (11 excluded), the second being the whole suite of recs_db.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       lib = 'service/lib/recs_service/'

       swap(lib + 'data_descriptions.ex', [
       ('''  alias RecsService.{Lean, Ordering, Relate, Rules}
       ''', '''  alias RecsService.{Lean, Ordering, Reads, Relate, Rules}
       '''),
       ('''  def check(_tx, _params, _handles, _lean), do: {:ok, []}
       ''', '''  def check(_tx, _params, _handles, _lean), do: {:ok, []}

         @check_within 100_000
         @now %{"version" => "9999-12-31T23:59:59.999999999Z", "proposal" => "", "supersedes" => [], "retires" => [], "moves" => []}

         # UC-284 §4, §5, §5a1: Take the recs-db and the service of a newer release
         # UI-162 §1, §2: The reply that says which data descriptions Lean does not compile
         def check_standing(conn, lean \\\\ []) do
           all = held(conn, @now)
           titles = for %{"id" => id, "title" => title} <- Reads.projection(conn, "DD"), is_map_key(all, id), into: %{}, do: {id, title}
           # DD-63: Identifier
           ordered = in_order(all, titles |> Map.keys() |> Enum.sort_by(&Ordering.key/1))
           lean = Keyword.put_new(lean, :within, @check_within)

           with false <- titles == %{},
                {:ok, said} <- ordered |> Enum.map(&{&1, all[&1].lean}) |> Lean.compile(lean),
                {:ok, version} <- Lean.version(lean) do
             not_compiled =
               for id <- ordered,
                   is_map_key(titles, id),
                   says = if(all[id].block?, do: said[id], else: ["its text holds no Lean block"]),
                   says != [],
                   do: %{"id" => id, "title" => titles[id], "says" => says}

             {:ok, %{"standing" => map_size(titles), "lean" => version, "not_compiled" => not_compiled}}
           else
             true -> {:ok, %{"standing" => 0, "lean" => nil, "not_compiled" => []}}
             {:error, why} -> {:error, why}
           end
         end
       '''),
       ])
       swap(lib + 'lean.ex', [('''  defp in_folder(fun) do
       ''', '''  # UI-162: The reply that says which data descriptions Lean does not compile
         def version(opts \\\\ []) do
           bin = Keyword.get_lazy(opts, :bin, &Config.lean_bin/0)

           case System.cmd(bin, ["--version"], stderr_to_stdout: true) do
             {said, 0} -> {:ok, said |> String.replace(~r/\\ALean \\(version ([^,)]+)[,)].*\\z/s, "\\\\1") |> String.trim()}
             {said, status} -> {:error, "Lean did not say its version: it ended with status #{status}: #{String.trim(said)}"}
           end
         end

         defp in_folder(fun) do
       ''')])
       swap(lib + 'web.ex', [
       ('''  alias RecsService.{CheckCopy, Reads, Vectors, Writer}
       ''', '''  alias RecsService.{CheckCopy, DataDescriptions, Reads, Vectors, Writer}
       '''),
       ('''      model: Keyword.get(opts, :model)
       ''', '''      model: Keyword.get(opts, :model),
             lean: Keyword.get(opts, :lean, [])
       '''),
       ('''  defp route(conn, "POST", ["read"], o) do
       ''', '''  # UC-284 §4, §4b: Take the recs-db and the service of a newer release
         defp route(conn, "GET", ["checks", "compile"], o) do
           case DataDescriptions.check_standing(o.relate, o.lean) do
             {:ok, answer} -> reply(conn, 200, answer)
             {:error, why} -> reply(conn, 503, %{"error" => why})
           end
         end

         defp route(conn, "POST", ["read"], o) do
       '''),
       ])
       swap('recs_db/lib/recs_db/cli.ex', [
       ('''    check copy          whether the copy''', '''    check compile       standing data descriptions the service's Lean does not
                               compile
           check copy          whether the copy'''),
       ('''    "check copy" => []
       ''', '''    "check compile" => [],
           "check copy" => []
       '''),
       ('''  # UC-289 §8, §8a: Agree to a proposal
       ''', '''  # UC-284 §4, §5, §5a1: Take the recs-db and the service of a newer release
         # UI-162: The reply that says which data descriptions Lean does not compile
         # IO-179: recs-db's answer under --json
         # IO-182 §0, §1: Exit statuses and streams of recs-db
         defp command(["check", "compile"], f, http) do
           case http.(:get, "/checks/compile", nil) do
             {:ok, 200, %{"not_compiled" => not_compiled} = answer} ->
               {if(not_compiled == [], do: 0, else: 1), if(is_map_key(f, :json), do: JSON.encode!(answer) <> "\\n", else: compiled(answer))}

             other ->
               failed(other, f)
           end
         end

         # UC-289 §8, §8a: Agree to a proposal
       '''),
       ('''  defp status_note("Accepted"), do: ""
       ''', '''  # UI-162 §1, §2, §3: The reply that says which data descriptions Lean does not compile
         # SG-31: A record name in a reply recs-db gives
         defp compiled(%{"standing" => 0}), do: "No data description stands.\\n"
         defp compiled(%{"lean" => lean, "not_compiled" => []}), do: "Lean #{lean} compiles every standing data description.\\n"

         defp compiled(%{"lean" => lean, "not_compiled" => not_compiled}) do
           Enum.map_join(not_compiled, "", fn d ->
             "Lean #{lean} does not compile #{name(d["id"], d["title"])}:\\n" <> Enum.map_join(d["says"], "", &"  #{one_line(&1)}\\n")
           end)
         end

         defp status_note("Accepted"), do: ""
       '''),
       ])
       swap('README.md', [('''checks with `check form FILE` and `check citations`.
       ''', '''checks with `check form FILE`, `check citations`, `check compile` and
       `check copy`.
       ''')])

4. The service's whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "874 tests, 0 failures (6 excluded)", in some five to ten minutes; where a merge brought more tests, more. Run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- service/test/recs_service/check_compile_test.exs
       git diff HEAD --name-only -z -- service recs_db README.md | xargs -0 git commit -q -m "recs-db check compile: which standing data descriptions the service's Lean does not compile (BR-286, UI-162, UC-284)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
