---
carried-out: fbac1f9a09594cefeae86ebfa5f029ab3d85eab4
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-by-meaning in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints a script of the plan it names, whose tools these are. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh`, and `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7.
2. The tests, for `UI-157: The reply that lists the records a search finds`, `BR-280: A search gives up to ten standing records nearest in meaning` and `IO-179: recs-db's answer under --json`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd recs_db && own_network mix test)` gives 433 tests, 16 failures (11 excluded).

       import re
       path = 'recs_db/test/recs_db/cli_test.exs'
       text = open(path, encoding='utf-8').read()
       text, n = re.subn(r'("/search\?q=(?:[^"#]|#\{[^}]*\})+)"', r'\1&nearest=true"', text)
       assert n == 11, n
       at = '  describe "a search whose arguments hold no word" do\n'
       assert text.count(at) == 1
       text = text.replace(at, '''  describe "a search the service also answers by meaning" do
           @near_renew %{"id" => "EX-3", "title" => "Renew a loan", "kind" => "UC", "similarity" => 0.7}
           @near_twice %{"id" => "EX-12", "title" => "A loan renews twice", "kind" => "BR", "similarity" => 0.6}
           @found_loan %{"id" => "EX-36", "title" => "Loan", "kind" => "UL", "status" => "Accepted", "score" => 1.0, "sections" => []}

           defp searched(args, answer), do: CLI.run(["search" | args], fake([], {200, Map.merge(%{"found" => [], "nearest" => [], "without_vector" => 0, "standing" => 272}, answer)}))

           test "lists those found by their words, then, under a line of their own, those nearest in meaning, in the service's order" do
             found = [%{"id" => "EX-5", "title" => "Return a book", "sections" => ["1", "3a"]}, @found_loan]

             # UI-157: The reply that lists the records a search finds
             # IO-182 §0: Exit statuses and streams of recs-db
             assert searched(["loan"], %{"found" => found, "nearest" => [@near_renew, @near_twice]}) ==
                      {0, "EX-5: Return a book (at 1, 3a)\\nEX-36: Loan\\n\\nNearest in meaning, though they may not bear on the search:\\nEX-3: Renew a loan\\nEX-12: A loan renews twice\\n"}
           end

           test "lists those nearest in meaning after saying that no record holds a word" do
             for {all, who} <- [{[], "No standing record"}, {["--all"], "No record"}] do
               # UI-157 §2, §3, §4: The reply that lists the records a search finds
               assert searched(["renewl", "overdew" | all], %{"nearest" => [@near_renew, @near_twice]}) ==
                        {0, "#{who} holds renewl or overdew.\\n\\nNearest in meaning, though they may not bear on the search:\\nEX-3: Renew a loan\\nEX-12: A loan renews twice\\n"}
             end
           end

           test "leaves out the line above those nearest in meaning, and the empty line, where none is given" do
             # UI-157 §5: The reply that lists the records a search finds
             assert searched(["loan"], %{"found" => [@found_loan]}) == {0, "EX-36: Loan\\n"}
             # UI-157 §5: The reply that lists the records a search finds
             assert CLI.run(["search", "loan", "--as-of", "2026-12-26T14:19:29Z"], fake([], {200, %{"found" => [@found_loan], "nearest" => []}})) == {0, "EX-36: Loan\\n"},
                    "nor does it say how many cannot be compared where the service compared none"
           end

           test "ends with how many standing records cannot be compared by meaning yet" do
             # UI-157 §5, §6: The reply that lists the records a search finds
             assert searched(["loan"], %{"found" => [@found_loan], "without_vector" => 272}) ==
                      {0, "EX-36: Loan\\n\\n272 of 272 standing records cannot be compared by meaning yet: search again later.\\n"}

             # UI-157 §2, §4, §6: The reply that lists the records a search finds
             assert searched(["prolong"], %{"nearest" => [@near_twice], "without_vector" => 3}) ==
                      {0, "No standing record holds prolong.\\n\\nNearest in meaning, though they may not bear on the search:\\nEX-12: A loan renews twice\\n\\n" <>
                        "3 of 272 standing records cannot be compared by meaning yet: search again later.\\n"}
           end

           test "under --json gives the value the service answered with, on one line" do
             answer = %{"found" => [], "nearest" => [@near_renew], "without_vector" => 0, "standing" => 1}
             {0, line} = CLI.run(["--json", "search", "prolong"], fake([], {200, answer}))
             # IO-179: recs-db's answer under --json
             assert String.ends_with?(line, "}\\n") and JSON.decode!(line) == answer
           end
         end

       ''' + at)
       open(path, 'w', encoding='utf-8').write(text)

3. The code, for `UI-157: The reply that lists the records a search finds` and `BR-280: A search gives up to ten standing records nearest in meaning`: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 433 tests, 0 failures (11 excluded), which is the whole suite, for `BR-241: Work is reported done only on checks run after its last change`. A service that has no model, or is older, answers with the list it gave before, and recs-db then says what it said, as inference 618 says.

       path = 'recs_db/lib/recs_db/cli.ex'
       text = open(path, encoding='utf-8').read()
       def put(old, new):
           global text
           assert text.count(old) == 1, (text.count(old), old)
           text = text.replace(old, new)

       put('''      q = [{"q", Enum.join(given, " ")}] ++ read_q(f) ++ if(f[:limit], do: [{"limit", f[:limit]}], else: [])
             render = fn
               [] -> holds_none(words(given), f)
               hits -> lines(hits, fn h -> name(h["id"], h["title"]) <> sections_hit(h["sections"]) end)
             end

             get(http, "/search", f, q, render)
       ''', '''      q = [{"q", Enum.join(given, " ")}] ++ read_q(f) ++ if(f[:limit], do: [{"limit", f[:limit]}], else: []) ++ [{"nearest", true}]

             get(http, "/search", f, q, fn
               %{"found" => found} = answer -> found(found, given, f) <> nearest(answer["nearest"]) <> not_compared(answer)
               found -> found(found, given, f)
             end)
       ''')
       put('''  # UI-157 §2, §3: The reply that lists the records a search finds
         defp holds_none''', '''  # UI-157 §1, §2, §3: The reply that lists the records a search finds
         defp found([], given, f), do: holds_none(words(given), f)
         defp found(found, _given, _f), do: lines(found, fn h -> name(h["id"], h["title"]) <> sections_hit(h["sections"]) end)

         # UI-157 §4, §5: The reply that lists the records a search finds
         # BR-280: A search gives up to ten standing records nearest in meaning
         defp nearest([]), do: ""
         defp nearest(nearest), do: "\\nNearest in meaning, though they may not bear on the search:\\n" <> lines(nearest, &name(&1["id"], &1["title"]))

         # UI-157 §6: The reply that lists the records a search finds
         defp not_compared(%{"without_vector" => none, "standing" => standing}) when none > 0,
           do: "\\n#{none} of #{standing} standing records cannot be compared by meaning yet: search again later.\\n"

         defp not_compared(_answer), do: ""

         # UI-157 §2, §3: The reply that lists the records a search finds
         defp holds_none''')
       open(path, 'w', encoding='utf-8').write(text)

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "recs-db: a search lists the standing records nearest in meaning (UI-157, BR-280)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs
