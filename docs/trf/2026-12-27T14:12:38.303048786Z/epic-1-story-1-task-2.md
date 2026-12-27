---
carried-out: 81757dc9872e4bed673d62a16a09ef5ef635aa82
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-refusals in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

Each write rule's title stands in service/lib/recs_service/rules.ex. A test holds each to a citation in the write rule's own file, so that once a withdrawn record's citation there is moved to a successor with another title, the test fails until the title follows; step 4 holds each to the records that stand.
1. The tools, with the Lean 4.37.1 that is on this machine already. `block 1 >$P/env.sh` once; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.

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

2. The tests, for `IO-197 §refused: The service's answer to a record change`, `BR-223: No citation joins a missing record or section`, `BR-209: A successor replaces only a standing record`, `BR-210: A proposal retires only a standing record`, `BR-264: A record change names only what the records store holds`, `BR-213: An abandoned record keeps its text and its identifier` and `ADR-176: Every change to what an accepted record says supersedes it`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/rules test/recs_service/rules_test.exs test/recs_service/web_test.exs test/recs_service/proposals_test.exs test/recs_service/edge_moves_propose_test.exs test/recs_service/edge_moves_revise_test.exs)` gives 325 tests, 38 failures.

       import re

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       rules = 'service/test/rules/'
       none = 'No citation joins a missing record or section'
       held = 'A record change names only what the records store holds'
       led = 'A use case leads to each record a proposal adds or would cut off'
       words = "A proposed record's text cites a record with no words of its own"
       edge = "A proposed record's text cites only records it has an edge to"

       def titled(name, title, more=()):
           path = rules + name + '_test.exs'
           text = open(path, encoding='utf-8').read()
           text, made = re.subn(r'^  @rule .*\n', lambda m: m[0] + f'  @title "{title}"\n', text, flags=re.M)
           assert made == 1, path
           text = re.sub(r'^(?: +| .* == )\{:refused, \[%\{rule: @rule, ', lambda m: m[0] + 'title: @title, ', text, flags=re.M)
           open(path, 'w', encoding='utf-8').write(text)
           swap(path, more)

       titled('a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off', led)
       titled('a_proposals_data_descriptions_compile_with_those_that_rest_on_them', "A proposal's data descriptions compile, with those that rest on them")
       titled('a_proposed_records_text_cites_a_record_with_no_words_of_its_own', words)
       path = rules + 'a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs'
       text = open(path, encoding='utf-8').read()
       assert text.count('%{rule: @edge_rule, rows') == 2
       text = text.replace('%{rule: @edge_rule, rows', '%{rule: @edge_rule, title: @edge_title, rows')
       text, made = re.subn(r'^  @edge_rule .*\n', lambda m: m[0] + f'  @edge_title "{edge}"\n', text, flags=re.M)
       assert made == 1
       open(path, 'w', encoding='utf-8').write(text)

       swap(rules + 'a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs', [
       ('''{:refused, [%{rule: "a_proposed_records_text_cites_a_record_with_no_words_of_its_own",
       ''', f'''{{:refused, [%{{rule: "a_proposed_records_text_cites_a_record_with_no_words_of_its_own", title: "{words}",
       '''),
       ('''                         %{rule: @rule, rows: [%{"record" => "?expiry", "cited" => q}]}]},
       ''', f'''                         %{{rule: @rule, title: "{edge}", rows: [%{{"record" => "?expiry", "cited" => q}}]}}]}},
       '''),
       ])

       big = '"UL-9223372036854775808"'
       swap(rules + 'referenced_record_exists_test.exs', [
       ('''                rows: [%{"record" => "?uc", "referenced" => "BR-404"}]
       ''', f'''                title: "{none}",
                       rows: [%{{"record" => "?uc", "referenced" => "BR-404", "rel" => "CITES"}}]
       '''),
       (f'''"cites" => [%{{"to" => {big}}}]}})) ==
                    {{:refused, [%{{rule: "referenced_record_exists", rows: [%{{"record" => "?uc", "referenced" => {big}}}]''',
        f'''"cites" => [%{{"to" => {big}}}]}})) ==
                    {{:refused, [%{{rule: "referenced_record_exists", title: "{none}", rows: [%{{"record" => "?uc", "referenced" => {big}, "rel" => "CITES"}}]'''),
       (f'''"supersedes" => [{big}]}})) ==
                    {{:refused, [%{{rule: "referenced_record_exists", rows: [%{{"record" => "?uc", "referenced" => {big}}}]''',
        f'''"supersedes" => [{big}]}})) ==
                    {{:refused, [%{{rule: "referenced_record_exists", title: "A successor replaces only a standing record", rows: [%{{"record" => "?uc", "referenced" => {big}, "rel" => "SUPERSEDES"}}]'''),
       (f'''rule: "referenced_record_exists", rows: [%{{"record" => nil, "referenced" => {big}}}]''',
        f'''rule: "referenced_record_exists", title: "A proposal retires only a standing record", rows: [%{{"record" => nil, "referenced" => {big}, "rel" => "RETIRES"}}]'''),
       (f'''rule: "referenced_record_exists", rows: [%{{"record" => "TRF-1", "referenced" => {big}}}]''',
        f'''rule: "referenced_record_exists", title: "{held}", rows: [%{{"record" => "TRF-1", "referenced" => {big}, "rel" => nil}}]'''),
       ('''  # BR-220: A proposal's records rest only on standing ones and one another
       ''', f'''  # IO-197 §refused: The service's answer to a record change
         # BR-223 §3: No citation joins a missing record or section
         # BR-210: A proposal retires only a standing record
         test "a proposal that cites and retires records not in the store is refused once for each business rule", %{{writer: w}} do
           uc = draft("UC", "?uc", %{{"cites" => [%{{"to" => "BR-404"}}]}})

           assert propose(w, uc, retires: [%{{"id" => "UL-404", "reason" => "Gone."}}]) ==
                    {{:refused,
                     [
                       %{{rule: "referenced_record_exists", title: "{none}", rows: [%{{"record" => "?uc", "referenced" => "BR-404", "rel" => "CITES"}}]}},
                       %{{rule: "referenced_record_exists", title: "A proposal retires only a standing record", rows: [%{{"record" => nil, "referenced" => "UL-404", "rel" => "RETIRES"}}]}}
                     ]}},
                  "the write rule is given twice, each time with the title of one business rule and what breaks that one"
         end

         # BR-220: A proposal's records rest only on standing ones and one another
       '''),
       ])

       swap(rules + 'revise_only_proposed_test.exs', [
       ('''%{rule: "revise_only_proposed", rows: [%{"record" => "UL-1", "status" => "Accepted"}]}
       ''', '''%{rule: "revise_only_proposed", title: "Every change to what an accepted record says supersedes it", rows: [%{"record" => "UL-1", "status" => "Accepted"}]}
       '''),
       ('''    # BR-213 §3: An abandoned record keeps its text and its identifier
           assert ["a_proposal_is_accepted_or_abandoned_once", "revise_only_proposed"] == broken_rules(revise(w, "TRF-1", %{"records" => [revised("UL-1")]}))
       ''', '''    # BR-213 §3: An abandoned record keeps its text and its identifier
           assert {:refused, [%{title: "A proposal is accepted or abandoned once"}, %{rule: "revise_only_proposed", title: "An abandoned record keeps its text and its identifier"}]} =
                    revise(w, "TRF-1", %{"records" => [revised("UL-1")]})
       '''),
       ('''%{rule: "revise_only_proposed", rows: [%{"record" => "UL-404", "status" => nil}]}
       ''', f'''%{{rule: "revise_only_proposed", title: "{held}", rows: [%{{"record" => "UL-404", "status" => nil}}]}}
       '''),
       (f'''%{{rule: "referenced_record_exists", rows: [%{{"record" => "TRF-1", "referenced" => {big}}}]}},
       ''', f'''%{{rule: "referenced_record_exists", title: "{held}", rows: [%{{"record" => "TRF-1", "referenced" => {big}, "rel" => nil}}]}},
       '''),
       (f'''%{{rule: "revise_only_proposed", rows: [%{{"record" => {big}, "status" => nil}}]}}
       ''', f'''%{{rule: "revise_only_proposed", title: "{held}", rows: [%{{"record" => {big}, "status" => nil}}]}}
       '''),
       ])

       swap(rules + 'cited_section_exists_test.exs', [
       ('''                rows: [%{"record" => "?uc", "referenced" => "BR-1", "section" => "2"}]
       ''', f'''                title: "{none}",
                       rows: [%{{"record" => "?uc", "referenced" => "BR-1", "referenced_section" => "2"}}]
       '''),
       ('"record" => "?more", "referenced" => "BR-1", "section" => "2"', '"record" => "?more", "referenced" => "BR-1", "referenced_section" => "2"'),
       ])
       swap('service/test/recs_service/edge_moves_propose_test.exs', [
       ('"record" => "UC-2", "referenced" => "?renew2", "section" => "9"', '"record" => "UC-2", "referenced" => "?renew2", "referenced_section" => "9"'),
       ])
       swap('service/test/recs_service/edge_moves_revise_test.exs', [
       ('''    assert %{rows: [%{"record" => "?r", "referenced" => "UC-98"}, %{"record" => "TRF-2", "referenced" => "UC-99"}]} =
                    Enum.find(refusals, &(&1.rule == "referenced_record_exists"))
       ''', '''    # IO-197 §refused: The service's answer to a record change
           assert [%{title: "A successor replaces only a standing record", rows: [%{"record" => "?r", "referenced" => "UC-98"}]},
                   %{title: "A proposal retires only a standing record", rows: [%{"record" => "TRF-2", "referenced" => "UC-99"}]}] =
                    Enum.filter(refusals, &(&1.rule == "referenced_record_exists"))
       '''),
       ])
       swap('service/test/recs_service/ordering_test.exs', [
       ('|section|\\w+\\.at DESC)$/ end) == [],', '|section|rel|\\w+\\.at DESC)$/ end) == [],'),
       ("is Ordering's order of an identifier, a section's key or a version", "is Ordering's order of an identifier, a section's key, an edge's name or a version"),
       ])
       swap('service/test/recs_service/proposals_test.exs', [
       ('[%{rule: "referenced_record_exists", rows: [%{"record" => "TRF-9", "referenced" => "TRF-9"}]}]',
        f'[%{{rule: "referenced_record_exists", title: "{held}", rows: [%{{"record" => "TRF-9", "referenced" => "TRF-9", "rel" => nil}}]}}]'),
       ])

       path = 'service/test/recs_service/web_test.exs'
       text = open(path, encoding='utf-8').read()
       for rule, title, count in [('a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off', led, 2),
                                  ('a_proposed_records_text_cites_a_record_with_no_words_of_its_own', words, 1)]:
           assert text.count(f'"rule" => "{rule}",') == count
           text = text.replace(f'"rule" => "{rule}",', f'"rule" => "{rule}", "title" => "{title}",')
       open(path, 'w', encoding='utf-8').write(text)
       swap(path, [
       ('''    assert {409, %{"refused" => [%{"rule" => "referenced_record_exists"}]}} =
       ''', f'''    # IO-197 §refused: The service's answer to a record change
           assert {{409, %{{"refused" => [%{{"rule" => "referenced_record_exists", "title" => "{none}", "rows" => [_]}}]}}}} =
       '''),
       ])

       open('service/test/recs_service/rules_test.exs', 'x', encoding='utf-8').write('''defmodule RecsService.RulesTest do
         use ExUnit.Case, async: true

         alias RecsService.Rules

         @compile_rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"

         defp cited(source), do: for([_, title] <- Regex.scan(~r/^ *(?:\\/\\/|#) (?:BR|ADR)-\\d+(?: §[^:]*)?: (.+)$/m, source), do: title)

         test "each title a write rule can give is that of a business rule or an architectural decision its file cites" do
           files = for {rule, _} <- Rules.load(), do: {rule, Path.join(Rules.dir(), rule <> ".cypher")}

           for {rule, file} <- [{@compile_rule, "lib/recs_service/data_descriptions.ex"} | files],
               rel <- [nil, "CITES", "USES", "SUPERSEDES", "RETIRES", "MOVES"],
               status <- [nil, "Accepted", "Superseded", "Retired", "Abandoned"] do
             title = Rules.title(rule, %{"rel" => rel, "status" => status})

             # IO-197 §refused: The service's answer to a record change
             assert title in cited(File.read!(file)), "#{rule} gives the title #{title}, of a record #{file} cites"
           end
         end
       end
       ''')

3. The code, for `IO-197 §refused: The service's answer to a record change`: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 325 tests, 0 failures. The two write rules that hold more than one record whose title they may give take it from the row: referenced_record_exists from the new `rel`, the name of the edge that names what is missing, empty where the record change itself names it, and revise_only_proposed from `status`. cited_section_exists gives the section the cited record lacks as `referenced_section`, since `section` is, in every other write rule, the section where the thing was found, which recs-db writes in the record's name.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/lib/recs_service/rules.ex', [
       ('''  def check(tx, rules, params, handles \\\\ %{}) do
           for {name, cypher} <- rules,
               rows = Relate.query!(tx, cypher, params),
               rows != [],
               do: %{rule: name, rows: Enum.map(rows, &spell(&1, handles))}
         end
       ''', '''  def check(tx, rules, params, handles \\\\ %{}) do
           for {name, cypher} <- rules,
               refusal <- refusals(name, tx |> Relate.query!(cypher, params) |> Enum.map(&spell(&1, handles))),
               do: refusal
         end

         # IO-197 §refused: The service's answer to a record change
         def refusals(rule, rows) do
           for title <- rows |> Enum.map(&title(rule, &1)) |> Enum.uniq(),
               do: %{rule: rule, title: title, rows: Enum.filter(rows, &(title(rule, &1) == title))}
         end

         @no_missing_record "No citation joins a missing record or section"
         @held_alone "A record change names only what the records store holds"
         @standing_superseded "A successor replaces only a standing record"
         @standing_retired "A proposal retires only a standing record"
         @kept_abandoned "An abandoned record keeps its text and its identifier"
         @supersedes_to_change "Every change to what an accepted record says supersedes it"
         @edge_moves "A proposal moves each standing record's edge to what it supersedes"

         @titles %{
           "a_move_of_an_edge_acts_on_a_standing_record" => @edge_moves,
           "a_proposal_is_accepted_or_abandoned_once" => "A proposal is accepted or abandoned once",
           "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes" => @edge_moves,
           "a_proposal_retires_only_a_standing_record" => @standing_retired,
           "a_proposals_data_descriptions_compile_with_those_that_rest_on_them" => "A proposal's data descriptions compile, with those that rest on them",
           "a_proposals_records_rest_only_on_standing_records_and_on_one_another" => "A proposal's records rest only on standing ones and one another",
           "a_proposed_record_belongs_to_one_proposal" => "A proposed record belongs to one proposal",
           "a_proposed_records_text_cites_a_record_with_no_words_of_its_own" => "A proposed record's text cites a record with no words of its own",
           "a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls" =>
             "A proposed record's text cites each term used and use case called",
           "a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to" => "A proposed record's text cites only records it has an edge to",
           "a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to" =>
             "A record has edges only to its category and those it points to",
           "a_term_belongs_to_one_bounded_context" => "A term belongs to one bounded context",
           "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off" => "A use case leads to each record a proposal adds or would cut off",
           "belongs_to_runs_from_term_to_bounded_context" => "A file or object not wholly in its form is refused whole",
           "cited_section_exists" => @no_missing_record,
           "citing_section_exists" => @no_missing_record,
           "identifier_form" => "Number each category of record, and proposals, in its own sequence",
           "identifier_unique" => @kept_abandoned,
           "no_chain_of_edges_leads_back_to_the_record_it_starts_from" => "No chain of up to eleven edges leads back to its start",
           "no_two_terms_of_one_bounded_context_are_spelled_alike" => "No two terms of one bounded context are spelled alike",
           "one_status_change_per_change" => "One status change per record per record change",
           "retirement_gives_reason" => "A file or object not wholly in its form is refused whole",
           "status_move" => "Only a proposed or an accepted record changes status",
           "supersedes_standing" => @standing_superseded
         }

         # IO-197 §refused: The service's answer to a record change
         # BR-264 §2, §3, §4: A record change names only what the records store holds
         def title("referenced_record_exists", %{"rel" => nil}), do: @held_alone
         # BR-209: A successor replaces only a standing record
         def title("referenced_record_exists", %{"rel" => "SUPERSEDES"}), do: @standing_superseded
         # BR-210: A proposal retires only a standing record
         def title("referenced_record_exists", %{"rel" => "RETIRES"}), do: @standing_retired
         # BR-223 §3: No citation joins a missing record or section
         def title("referenced_record_exists", _row), do: @no_missing_record
         # BR-264 §3: A record change names only what the records store holds
         def title("revise_only_proposed", %{"status" => nil}), do: @held_alone
         # BR-213 §3: An abandoned record keeps its text and its identifier
         def title("revise_only_proposed", %{"status" => "Abandoned"}), do: @kept_abandoned
         # ADR-176 §Decision: Every change to what an accepted record says supersedes it
         def title("revise_only_proposed", _row), do: @supersedes_to_change
         def title(rule, _row), do: Map.fetch!(@titles, rule)
       '''),
       ])

       swap('service/lib/recs_service/data_descriptions.ex', [
       ('alias RecsService.{Lean, Ordering, Relate}', 'alias RecsService.{Lean, Ordering, Relate, Rules}'),
       ('{:ok, if(rows == [], do: [], else: [%{rule: @rule, rows: rows}])}', '{:ok, Rules.refusals(@rule, rows)}'),
       ])

       swap('service/lib/recs_service/proposals.ex', [
       ('''          Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"]}) ++
                 Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"]}) ++
                 Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"]}) ++
       ''', '''          Enum.map(cites, &%{"record" => &1["from"], "referenced" => &1["to"], "rel" => &1["rel"] || "MOVES"}) ++
                 Enum.map(supersedes, &%{"record" => &1["new"], "referenced" => &1["old"], "rel" => "SUPERSEDES"}) ++
                 Enum.map(retires, &%{"record" => proposal, "referenced" => &1["id"], "rel" => "RETIRES"}) ++
       '''),
       ])

       swap('service/priv/rules/referenced_record_exists.cypher', [
       ('WITH DISTINCT ref.record AS record, ref.referenced AS referenced\n', 'WITH DISTINCT ref.record AS record, ref.referenced AS referenced, ref.rel AS rel\n'),
       ('WITH record, referenced, t, q\n', 'WITH record, referenced, rel, t, q\n'),
       ('RETURN record, referenced\n', 'RETURN record, referenced, rel\n'),
       ('Ordering.cypher(referenced)\n', 'Ordering.cypher(referenced), rel\n'),
       ])
       swap('service/priv/rules/cited_section_exists.cypher', [
       ('RETURN c.from AS record, c.to AS referenced, section\n', 'RETURN c.from AS record, c.to AS referenced, section AS referenced_section\n'),
       ])
       swap('service/priv/rules/revise_only_proposed.cypher', [
       ('// ADR-176 §Decision', '// BR-264 §3: A record change names only what the records store holds\n// ADR-176 §Decision'),
       ])

4. See that each title is that of a standing record: `block 4 >$P/titles.sh; bash $P/titles.sh` says "23 titles" alone. It reads the service at 127.0.0.1:4790.

       cat >$P/titles.exs <<'END'
       [held, file] = System.argv()
       held = held |> File.read!() |> String.split("\n") |> MapSet.new()
       {_, said} =
         file
         |> File.read!()
         |> Code.string_to_quoted!()
         |> Macro.prewalk([], fn node, all -> {node, if(is_binary(node) and node =~ ~r/^[A-Z][a-z]* .* /, do: [node | all], else: all)} end)
       titles = Enum.uniq(said)
       for title <- titles, title not in held, do: IO.puts("no standing record has the title: #{title}")
       IO.puts("#{length(titles)} titles")
       END
       (cd recs_db && for kind in BR ADR; do /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db projection $kind </dev/null | sed -E 's/^[A-Z]+-[0-9]+: //'; done) >$P/held
       root=$PWD; (cd recs_db && elixir $P/titles.exs $P/held $root/service/lib/recs_service/rules.ex)

5. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(block 1; block 5) >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "806 tests, 0 failures (6 excluded)", in some five minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
       tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; grep -h -A6 '^ *[0-9]*) ' $P/out/one.txt $P/out/two.txt $P/out/three.txt | cut -c1-250

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- service/test/recs_service/rules_test.exs
       git diff HEAD --name-only -z -- service | xargs -0 git commit -q -m "service: a refusal gives, beside the write rule's name, the title of the business rule or architectural decision it holds (IO-197)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
