---
carried-out: 7484c04ea375275595fc8b71e5d077fb720e4ffd
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-refusals in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. `first N` prints a script of the plan of task 2. These lines come first:

       plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh`, as in task 2, and `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7.
2. The tests, for `UI-156: The reply recs-db gives when the service refuses a record change`, `BR-278: recs-db points the service's refusal at the named record's heading`, `IO-182 §1: Exit statuses and streams of recs-db`, `SG-28: Citation`, `SG-31: A record name in a reply recs-db gives` and `SG-34: A proposal named in a reply`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd recs_db && own_network mix test)` gives 428 tests, 5 failures (11 excluded).

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('recs_db/test/recs_db/cli_test.exs', [
       ('''    assert out =~ "    proposal: TRF-7, retired: EX-4, status: Retired\\n      #{path}:11\\n"
       ''', '''    assert out =~ "    proposal: TRF-7, retired: EX-4: Use pub/sub for job notifications, status: Retired\\n      #{path}:11\\n"
       '''),
       ('''  # IO-158: A proposal file
         # IO-197 §refused: The service's answer to a record change
         test "a refusal gives a retirement's reason without the line end that ends it, and its other line ends as they are" do
           for {reason, given} <- [{"Gone.\\n", "Gone."}, {"Gone.", "Gone."}, {"Sent by email,\\n\\nand by no broker.\\n", "Sent by email,\\n\\nand by no broker."}] do
       ''', '''  # UI-156: The reply recs-db gives when the service refuses a record change
         test "a refusal gives a retirement's reason on one line, each line end in it as one space, and one that ends it left out" do
           for {reason, given} <- [{"Gone.\\n", "Gone."}, {"Gone.", "Gone."}, {"Gone. \\r\\n\\n", "Gone."}, {"Sent by email, \\n\\n  and by no broker.\\n", "Sent by email, and by no broker."}] do
       '''),
       ('''    assert out =~ "    cited: EX-12, record: ?renew §5: Renew a loan, rel: CITES, section: 5\\n      #{path}:4\\n"
         end
       ''', '''    assert out =~ "    cited: EX-12, record: ?renew §5: Renew a loan, rel: CITES, section: 5\\n      #{path}:4\\n"
         end

         # UI-156: The reply recs-db gives when the service refuses a record change
         test "a refusal gives each rule by its title, and each thing found on one line, its records by their record names and its empty fields left out" do
           path = copy("move-proposal")

           held =
             for {id, title} <- [{"EX-3", "Renew a loan"}, {"EX-5", "Return a book"}, {"EX-15", "Renew a loan for a fixed period"}, {"EX-59", "Lend a book"}],
                 do: {{:get, "/records/#{id}"}, {200, %{"record" => %{"id" => id, "title" => title}}}}

           refused = %{"refused" => [
             %{"rule" => "a_move_of_an_edge_acts_on_a_standing_record", "title" => "A proposal moves each standing record's edge to what it supersedes",
               "rows" => [%{"record" => "EX-3", "section" => "2", "rel" => "CITES", "to" => "EX-59", "edge_sections" => ["4", "4a"], "successor" => "?renew", "sections" => ["5"],
                            "status" => "Superseded", "version" => "2026-11-30T09:12:00.000000000Z", "reason" => nil, "successors" => ["EX-15", "?renew"]}]},
             %{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record",
               "rows" => [%{"proposal" => nil, "retired" => "EX-5", "status" => "Retired", "reason" => "EX-3\\nsays it.", "successors" => []},
                          %{"proposal" => "TRF-9", "retired" => "EX-99", "status" => "Proposed", "reason" => "", "successors" => []},
                          %{"proposal" => "TRF-8", "retired" => "EX-99"}]}]}

           trf9 = {{:get, "/proposals/TRF-9"}, {200, %{"id" => "TRF-9", "title" => "Close the desk"}}}

           # IO-182 §1: Exit statuses and streams of recs-db
           # SG-28: Citation
           # SG-31: A record name in a reply recs-db gives
           # SG-34: A proposal named in a reply
           # BR-278: recs-db points the service's refusal at the named record's heading
           assert CLI.run(["propose", path], fake([trf9 | held] ++ [{{:post, "/changes"}, {409, refused}}])) ==
                    {1, """
                    The service refused the change:
                      A proposal moves each standing record's edge to what it supersedes
                        edge_sections: 4, 4a, record: EX-3 §2: Renew a loan, rel: CITES, section: 2, sections: 5, status: Superseded, successor: ?renew: Renew a loan, successors: EX-15: Renew a loan for a fixed period, ?renew: Renew a loan, to: EX-59: Lend a book, version: 2026-11-30T09:12:00.000000000Z
                          #{path}:4
                      A proposal retires only a standing record
                        reason: EX-3 says it., retired: EX-5: Return a book, status: Retired
                        proposal: TRF-9: Close the desk, retired: EX-99, status: Proposed
                        proposal: TRF-8, retired: EX-99
                    """},
                  "each rule is given by its title, the line of ?renew's heading is given once, and EX-99 and TRF-8, which the store does not hold, as the service names them"
         end

         # UI-156: The reply recs-db gives when the service refuses a record change
         test "a refusal gives what Lean says over several lines on one line" do
           refused = %{"refused" => [%{"rule" => "a_proposals_data_descriptions_compile_with_those_that_rest_on_them",
                                       "title" => "A proposal's data descriptions compile, with those that rest on them",
                                       "rows" => [%{"record" => "?quote", "says" => "8:17: Type mismatch\\n  loan\\nhas type\\n  LoanId\\nbut is expected to have type\\n  Nat\\n"}]}]}
           path = copy("define-a-quote")
           {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))

           assert out == "The service refused the change:\\n  A proposal's data descriptions compile, with those that rest on them\\n" <>
                           "    record: ?quote: Quote, says: 8:17: Type mismatch loan has type LoanId but is expected to have type Nat\\n      #{path}:4\\n",
                  "what Lean says is on the line of the record it says it of"
         end
       '''),
       ('''  test "a refused accept prints the rule that refused it and what it found" do
           refused = %{"refused" => [%{"rule" => "a_proposal_is_accepted_or_abandoned_once", "rows"''', '''  test "a refused accept prints the title of the rule that refused it and what it found" do
           refused = %{"refused" => [%{"rule" => "a_proposal_is_accepted_or_abandoned_once", "title" => "A proposal is accepted or abandoned once", "rows"'''),
       ('''"The service refused the change:\\n  a_proposal_is_accepted_or_abandoned_once\\n    proposal: TRF-14''', '''"The service refused the change:\\n  A proposal is accepted or abandoned once\\n    proposal: TRF-14'''),
       ])

       swap('recs_db/test/recs_db/main_test.exs', [
       ('''fn :post, "/changes", _ -> {:ok, 409, JSON.encode!(refused)} end),
                    "propose sent''', '''fn _, _, _ -> {:ok, 409, JSON.encode!(refused)} end),
                    "propose sent'''),
       ('port = serve(JSON.encode!(refused), "409 Conflict")', 'port = serve_bytes([answer(JSON.encode!(refused), "409 Conflict"), answer(~s({"error":"no record EX-4"}), "404 Not Found")])'),
       ])

3. The code, for `UI-156: The reply recs-db gives when the service refuses a record change`, `BR-278: recs-db points the service's refusal at the named record's heading` and `IO-197 §refused: The service's answer to a record change`: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 428 tests, 0 failures (11 excluded), which is the whole suite, for `BR-241: Work is reported done only on checks run after its last change`. Once a record change is refused, recs-db asks the service for the title of each record and proposal the refusal names; one the records store does not hold, or whose title cannot be read then, is given as the service names it. A service that gives no title, being older, has its rule given by the write rule's name, as inference 602 says.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       path = 'recs_db/lib/recs_db/cli.ex'
       text = open(path, encoding='utf-8').read()
       start = text.index('  # BR-278: recs-db points the service\'s refusal at the named record\'s heading\n')
       end = text.index('  defp malformed(problems) do\n')
       text = text[:start] + '''  @words ~w(reason says title)

         # IO-157: A handle or an identifier in a file
         @named ~r/\\A[A-Z]{1,4}-(\\d+|\\d{8}-[a-z0-9]{4})\\z/

         # BR-278: recs-db points the service's refusal at the named record's heading
         # IO-197 §refused: The service's answer to a record change
         # UI-156: The reply recs-db gives when the service refuses a record change
         defp refused(refusals, file, headings, handle_titles, http) do
           titles = Map.merge(titles(refusals, http), handle_titles)

           "The service refused the change:\\n" <>
             Enum.map_join(refusals, "", fn refusal ->
               "  #{refusal["title"] || refusal["rule"]}\\n" <> Enum.map_join(refusal["rows"], "", &found(&1, file, headings, titles))
             end)
         end

         defp found(row, file, headings, titles) do
           fields = for {field, held} <- Enum.sort(row), held = List.wrap(held), held != [], do: {field, held}
           said = for {field, held} <- fields, words = Enum.map_join(held, ", ", &one_line(named(field, &1, row, titles))), words != "", do: "#{field}: #{words}"
           lines = for {_, held} <- fields, name <- held, is_map_key(headings, name), uniq: true, do: "      #{file}:#{headings[name]}\\n"

           "    #{Enum.join(said, ", ")}\\n#{lines}"
         end

         # SG-28: Citation
         # SG-31: A record name in a reply recs-db gives
         # SG-34: A proposal named in a reply
         defp named(field, value, row, titles) when is_map_key(titles, value) and field not in @words do
           name("#{value}#{if field == "record", do: sections(List.wrap(row["section"]))}", titles[value])
         end

         defp named(_field, value, _row, _titles), do: value

         defp one_line(value), do: value |> to_string() |> String.replace(~r/\\s*[\\r\\n]\\s*\\z/, "") |> String.replace(~r/\\s*[\\r\\n]\\s*/, " ")

         defp titles(refusals, http) do
           ids =
             for %{"rows" => rows} <- refusals, row <- rows, {field, held} <- row, field not in @words, id <- List.wrap(held), is_binary(id) and id =~ @named, uniq: true, do: id

           for id <- ids, {:ok, title} <- [title(id, http)], into: %{}, do: {id, title}
         end

         defp title("TRF-" <> _ = id, http) do
           case http.(:get, "/proposals/#{seg(id)}", nil) do
             {:ok, 200, %{"title" => title}} -> {:ok, title}
             _ -> :none
           end
         end

         defp title(id, http), do: lookup(http).(id)

       ''' + text[end:]
       open(path, 'w', encoding='utf-8').write(text)

       swap(path, [
       ('Keyword.get(opts, :handle_titles, %{}))}', 'Keyword.get(opts, :handle_titles, %{}), http)}'),
       ])

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "recs-db: a refusal gives each rule by its title, each record by its record name and each thing found on one line (UI-156, BR-278)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs recs_db/test/recs_db/main_test.exs
