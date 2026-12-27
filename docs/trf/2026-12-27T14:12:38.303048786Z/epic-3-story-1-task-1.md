---
carried-out: 9fd94590cdebe91a5229fba009e5df7bca0f2f0d
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-citation-sections in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints a script of the plan it names, whose tools these are. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

The write rule goes by the edges the record holds once the change is written, as the others do, and by what `EdgeMoves.brackets/1` finds in its text, which gives the sections of each citation in place of whether it has any.
1. The tools: `first 1 >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.
2. The tests, for `BR-279 §1, §2, §3, §4, §5, §6, §7, §8, §9: A proposed record's text cites the sections its edges mean`, `BR-224: A proposed record's text cites only records it has an edge to`, `BR-244: A proposed record's text cites a record with no words of its own` and `ADR-195 §Consequences: Move an edge to a superseded record's successor, in place`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/rules/*text_cites* test/recs_service/edge_moves_test.exs test/recs_service/rules_test.exs test/recs_service/ordering_test.exs)` gives 108 tests, 12 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       rules = 'service/test/rules/a_proposed_records_text_cites_'
       moves = 'service/test/recs_service/edge_moves_test.exs'
       for path in [rules + 'a_record_with_no_words_of_its_own_test.exs', rules + 'in_double_brackets_only_records_it_has_an_edge_to_test.exs', moves]:
           text = open(path, encoding='utf-8').read()
           open(path, 'w', encoding='utf-8').write(text.replace('"gives_sections" => false', '"cited_sections" => []').replace('"gives_sections" => true', '"cited_sections" => ["1"]'))

       swap('service/test/recs_service/ordering_test.exs', [('|referenced_section|', '|referenced_section|cited_sections|')])
       swap(moves, [
       ('''  test "each bracket outside a block is given once, with the section that holds it and whether it has words" do''',
        '''  test "each bracket outside a block is given once, with the section that holds it, whether it has words and the sections it cites" do'''),
       ('''with words as having words and giving sections"
         end
       ''', '''with words as having words and with the sections it cites"
         end

         # BR-279 §4: A proposed record's text cites the sections its edges mean
         # IO-164: An edge in a record's text
         test "a citation of two sections is given with both, and apart from a citation of one of them" do
           record = %{"id" => "UI-2", "text" => "See [[ADR-4 §Decision, §Consequences]] and [[ADR-4 §Decision]].\\n", "sections" => []}

           assert record |> EdgeMoves.brackets() |> Enum.map(& &1["cited_sections"]) == [["Decision", "Consequences"], ["Decision"]],
                  "the first citation is given with Decision and Consequences, the second with Decision alone"
         end
       '''),
       ])
       swap(rules + 'a_record_with_no_words_of_its_own_test.exs', [
       ('''    # BR-244: A proposed record's text cites a record with no words of its own
           assert propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "3. #{step}\\n",
                                                      "sections" => [%{"kind" => "Step", "key" => "3", "text" => step}],
                                                      "cites" => [%{"to" => "UC-1", "rel" => "CALLS", "from" => "3"}]})) ==
                    {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?return", "section" => "3", "cited" => "UC-1"}]}]},
                  "the proposal is refused for ?return alone, whose step 3 cites a section of UC-1 with words of its own"
       ''', '''    # BR-244: A proposed record's text cites a record with no words of its own
           # BR-279 §3: A proposed record's text cites the sections its edges mean
           assert propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "3. #{step}\\n",
                                                      "sections" => [%{"kind" => "Step", "key" => "3", "text" => step}],
                                                      "cites" => [%{"to" => "UC-1", "rel" => "CALLS", "from" => "3"}]})) ==
                    {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?return", "section" => "3", "cited" => "UC-1"}]},
                                %{rule: "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean",
                                  title: "A proposed record's text cites the sections its edges mean",
                                  rows: [%{"record" => "?return", "section" => "3", "cited" => "UC-1", "cited_sections" => ["2"]}]}]},
                  "the proposal is refused for ?return alone, whose step 3 cites a section of UC-1 with words of its own, and whose edge means the whole of UC-1"
       '''),
       ])

       open(rules + 'in_double_brackets_the_sections_its_edges_mean_test.exs', 'w', encoding='utf-8').write('''# BR-279: A proposed record's text cites the sections its edges mean
       defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsTheSectionsItsEdgesMeanTest do
         use RecsService.RelateCase, async: false

         alias RecsService.{EdgeMoves, Reads}

         @rule "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean"
         @title "A proposed record's text cites the sections its edges mean"

         setup %{writer: w} do
           http = decision("?http", %{"title" => "Serve the catalogue over HTTP"})
           %{"?http" => "ADR-1"} = standing!(w, [http | use_case_leading_to([http])])
           :ok
         end

         defp decision(handle, overrides) do
           sections = [%{"kind" => "Section", "key" => "Decision", "text" => "We will."}, %{"kind" => "Section", "key" => "Consequences", "text" => "It is."}]
           draft("ADR", handle, Map.merge(%{"text" => "** Decision\\nWe will.\\n** Consequences\\nIt is.\\n", "sections" => sections}, overrides))
         end

         defp screen(text, cites, overrides \\\\ %{}),
           do: draft("UI", "?screen", Map.merge(%{"title" => "The loan screen", "text" => text, "cites" => cites}, overrides))

         defp led(record), do: [record | use_case_leading_to([record])]

         defp steps(handle, texts, cites, outside \\\\ "") do
           sections = for {text, n} <- Enum.with_index(texts, 1), do: %{"kind" => "Step", "key" => "#{n}", "text" => text}
           draft("UC", handle, %{"title" => "Return a book", "text" => Enum.map_join(sections, &"#{&1["key"]}. #{&1["text"]}\\n") <> outside, "sections" => sections, "cites" => cites})
         end

         defp refused(rows), do: {:refused, [%{rule: @rule, title: @title, rows: rows}]}
         defp row(record, section, cited_sections), do: %{"record" => record, "section" => section, "cited" => "ADR-1", "cited_sections" => cited_sections}

         test "the one where the text cites the section the edge means", %{writer: w} do
           # BR-279 §1: A proposed record's text cites the sections its edges mean
           assert match?({:ok, _}, propose(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", [%{"to" => "ADR-1", "sections" => ["Decision"]}])))),
                  "the proposal of the UI record citing the section its edge means is made"
         end

         test "the one where the edge means a section and the text cites the whole record", %{writer: w} do
           # BR-279 §2: A proposed record's text cites the sections its edges mean
           assert propose(w, led(screen("As [[ADR-1]] gives.\\n", [%{"to" => "ADR-1", "sections" => ["Decision"]}]))) == refused([row("?screen", nil, [])]),
                  "the proposal is refused, naming ?screen and ADR-1 with no section"
         end

         test "the one where the edge means the whole record and the text cites a section", %{writer: w} do
           # BR-279 §3: A proposed record's text cites the sections its edges mean
           assert propose(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", [%{"to" => "ADR-1"}]))) == refused([row("?screen", nil, ["Decision"])]),
                  "the proposal is refused, naming ?screen and the section Decision of ADR-1"
         end

         test "the one where the edge means two sections and the text cites one", %{writer: w} do
           # BR-279 §4: A proposed record's text cites the sections its edges mean
           assert propose(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", [%{"to" => "ADR-1", "sections" => ["Decision", "Consequences"]}]))) ==
                    refused([row("?screen", nil, ["Decision"])]),
                  "the proposal is refused, naming ?screen and the section Decision of ADR-1"
         end

         test "the one where another step has the edge", %{writer: w} do
           steps = ["Ola hands it in.", "The library takes it, as [[ADR-1 §Decision]] gives.", "It is shown, as [[ADR-1 §Decision]] gives."]

           # BR-279 §5: A proposed record's text cites the sections its edges mean
           assert propose(w, steps("?return", steps, [%{"to" => "ADR-1", "sections" => ["Decision"], "from" => "2"}])) == refused([row("?return", "3", ["Decision"])]),
                  "the proposal is refused, naming step 3 of ?return and the section Decision of ADR-1"
         end

         test "the one where a section cites what the whole record's edge means", %{writer: w} do
           text = "It is served, as [[ADR-1 §Decision]] gives."
           held = %{"sections" => [%{"kind" => "Section", "key" => "1", "text" => text}]}

           # BR-279 §6: A proposed record's text cites the sections its edges mean
           assert match?({:ok, _}, propose(w, led(screen("1. #{text}\\n", [%{"to" => "ADR-1", "sections" => ["Decision"]}], held)))),
                  "the proposal of the UI record whose section 1 cites what the whole record's edge means is made"
         end

         test "the one where the business rules of a use case cite what a step's edge means", %{writer: w} do
           twice = draft("BR", "?twice", %{"title" => "A loan renews twice"})
           %{"?twice" => "BR-1"} = standing!(w, led(twice))

           # BR-279 §7: A proposed record's text cites the sections its edges mean
           assert match?({:ok, _}, propose(w, steps("?renew", ["Ola asks.", "The library renews, as [[BR-1]] says."], [%{"to" => "BR-1", "from" => "2"}], "- 2: [[BR-1]]\\n"))),
                  "the proposal of the use case whose list of business rules cites what its step 2's edge means is made"
         end

         test "the one where a revision changes the citation alone", %{writer: w} do
           cites = [%{"to" => "ADR-1", "sections" => ["Decision"]}]
           {:ok, %{proposal: ola, ids: %{"?screen" => "UI-1"}}} = propose(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", cites)))
           revised = "As [[ADR-1]] gives.\\n" |> screen(cites) |> Map.delete("handle") |> Map.put("id", "UI-1")

           # BR-279 §8: A proposed record's text cites the sections its edges mean
           assert revise(w, ola, %{"records" => [revised]}) == refused([row("UI-1", nil, [])]),
                  "the revision is refused, naming UI-1 and ADR-1 with no section"
         end

         test "the one where a standing record's text cites other sections than its edge means", %{writer: w, conn: c} do
           cites = [%{"to" => "ADR-1", "sections" => ["Decision"]}]
           %{"?screen" => "UI-1"} = standing!(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", cites)))
           rows!(c, "MATCH (r:Record {id: 'UI-1'}) SET r.text = 'As [[ADR-1]] gives.\\n'")

           # BR-279 §9: A proposed record's text cites the sections its edges mean
           assert match?({:ok, _}, propose(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", cites, %{"title" => "The renewal screen"})))),
                  "the proposal of another UI record, whose text cites the section its edge means, is made"
         end

         # IO-164: An edge in a record's text
         test "a citation gives the sections of one edge, in any order", %{writer: w} do
           cites = [%{"to" => "ADR-1", "sections" => ["Decision", "Consequences"]}, %{"to" => "ADR-1"}]

           # BR-279: A proposed record's text cites the sections its edges mean
           assert match?({:ok, _}, propose(w, led(screen("As [[ADR-1 §Consequences, §Decision]] and [[ADR-1]] give.\\n", cites)))),
                  "the proposal citing both sections of one edge, the last first, and the whole record another edge means, is made"

           # BR-279: A proposed record's text cites the sections its edges mean
           assert propose(w, led(screen("As [[ADR-1 §Decision]] and [[ADR-1 §Consequences]] give.\\n", cites))) ==
                    refused([row("?screen", nil, ["Consequences"]), row("?screen", nil, ["Decision"])]),
                  "the proposal citing the two sections one edge means apart is refused for each citation"
         end

         test "a section with an edge of its own, and the text outside every section, cite what the nearest edge means", %{writer: w} do
           cites = [%{"to" => "ADR-1", "sections" => ["Decision"]}, %{"to" => "ADR-1", "sections" => ["Consequences"], "from" => "1"}]

           # BR-279: A proposed record's text cites the sections its edges mean
           assert propose(w, steps("?return", ["As [[ADR-1 §Decision]] gives."], cites, "- 1: [[ADR-1 §Consequences]]\\n")) ==
                    refused([row("?return", "1", ["Decision"]), row("?return", nil, ["Consequences"])]),
                  "the proposal is refused for step 1, which has an edge of its own to other sections, and for the text outside it, as the whole record has one"
         end

         # BR-224: A proposed record's text cites only records it has an edge to
         test "a citation of a record with no edge to it, and one inside a block, break no rule here", %{writer: w} do
           # BR-279: A proposed record's text cites the sections its edges mean
           assert {:refused, [%{title: "A proposed record's text cites only records it has an edge to"}]} = propose(w, led(screen("As [[ADR-1 §Decision]] gives.\\n", [])))

           text = "As [[ADR-1 §Decision]] gives.\\n#+begin_example\\n[[ADR-1]]\\n#+end_example\\n"

           # BR-279: A proposed record's text cites the sections its edges mean
           assert match?({:ok, _}, propose(w, led(screen(text, [%{"to" => "ADR-1", "sections" => ["Decision"]}])))),
                  "the proposal whose text cites the whole of ADR-1 inside a block alone is made"
         end

         test "each citation the rule lets through is rewritten as its edge moves, and still gives the sections its edge means", %{writer: w, conn: c} do
           whole = %{"to" => "ADR-1", "sections" => ["Decision"]}
           first = steps("?first", ["As [[ADR-1 §Decision]] gives.", "As [[ADR-1 §Consequences, §Decision]] and [[ADR-1]] give."],
                         [whole, %{"to" => "ADR-1", "sections" => ["Decision", "Consequences"], "from" => "2"}, %{"to" => "ADR-1", "from" => "2"}], "- 1: [[ADR-1 §Decision]]\\n")
           second = steps("?second", ["As [[ADR-1 §Decision]] gives.", "As [[ADR-1]] gives."],
                          [Map.put(whole, "from", "1"), %{"to" => "ADR-1", "from" => "2"}], "- 1: [[ADR-1 §Decision]]\\n- 2: [[ADR-1]]\\n")
           ids = standing!(w, [first, second])

           move = fn record, edge_sections, from, sections ->
             %{"record" => record, "edge" => %{"to" => "ADR-1", "rel" => "CITES", "sections" => edge_sections, "from" => from}, "successor" => "?socket", "sections" => sections}
           end

           moves = [
             %{"record" => "UC-1", "edge" => %{"to" => "ADR-1", "rel" => "CITES", "sections" => [], "from" => "1"}, "successor" => "?socket", "sections" => []},
             move.(ids["?first"], ["Decision"], nil, ["Consequences"]),
             move.(ids["?first"], ["Decision", "Consequences"], "2", ["Decision"]),
             move.(ids["?first"], [], "2", ["Decision", "Consequences"]),
             move.(ids["?second"], ["Decision"], "1", []),
             move.(ids["?second"], [], "2", ["Decision"])
           ]

           %{"?socket" => "ADR-2"} = standing!(w, decision("?socket", %{"title" => "Serve it over a socket", "supersedes" => ["ADR-1"]}), moves: moves)

           texts = for handle <- ["?first", "?second"] do
             {:ok, %{record: record, sections: sections}} = Reads.show(c, ids[handle])
             {record["text"], EdgeMoves.brackets(Map.put(record, "sections", sections))}
           end

           # ADR-195 §Consequences: Move an edge to a superseded record's successor, in place
           assert Enum.map(texts, &elem(&1, 0)) == [
                    "1. As [[ADR-2 §Consequences]] gives.\\n2. As [[ADR-2 §Decision]] and [[ADR-2 §Decision, §Consequences]] give.\\n- 1: [[ADR-2 §Consequences]]\\n",
                    "1. As [[ADR-2]] gives.\\n2. As [[ADR-2 §Decision]] gives.\\n- 1: [[ADR-2]]\\n- 2: [[ADR-2 §Decision]]\\n"
                  ],
                  "each citation of ADR-1 is one of ADR-2, with the sections its edge moved to"

           # BR-279: A proposed record's text cites the sections its edges mean
           assert rule_rows(c, @rule, %{"brackets" => Enum.flat_map(texts, &elem(&1, 1))}) == [], "the rule finds nothing in the texts as the moves left them"
         end

         test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
           for id <- ~w(UL-10 BR-12 UL-9 UC-11 UL-20 BR-14 UL-8 UC-13), do: seed_standing(c, id)
           rows!(c, "MATCH (r:Record), (t:Record) WHERE r.id IN ['UL-10', 'BR-12', 'UL-9', 'UC-11'] AND t.id IN ['UL-20', 'BR-14', 'UL-8', 'UC-13'] CREATE (r)-[:CITES {sections: []}]->(t)")

           rows = rule_rows(c, @rule, %{"brackets" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"record" => r, "section" => nil, "cited" => t, "described" => false, "cited_sections" => ["1"]})})

           # DD-63: Identifier
           assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
                  "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
         end
       end
       ''')

3. The code, for `BR-279: A proposed record's text cites the sections its edges mean` and `IO-197 §refused: The service's answer to a record change`: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 108 tests, 0 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       rules = 'service/priv/rules/a_proposed_records_text_cites_'
       open(rules + 'in_double_brackets_the_sections_its_edges_mean.cypher', 'w', encoding='utf-8').write('''// BR-279: A proposed record's text cites the sections its edges mean
       UNWIND $brackets AS b
       MATCH (r:Record {id: b.record})-[:HAS_SECTION*0..1]->(src)-[e]->(:Record {id: b.cited})
       WHERE type(e) IN ['SUPERSEDES', 'CITES', 'USES', 'CALLS', 'IMPORTS', 'BELONGS_TO']
       WITH b, r, collect({from: CASE WHEN src:Section THEN src.key ELSE null END, sections: coalesce(e.sections, [])}) AS edges
       WITH b, r, edges, [x IN edges WHERE x.from IS NULL] AS whole, [x IN edges WHERE x.from = b.section] AS own
       WITH b, r, CASE WHEN size(own) > 0 THEN own WHEN b.section IS NULL AND size(whole) = 0 THEN edges ELSE whole END AS meant
       WHERE NOT any(x IN meant WHERE all(s IN x.sections WHERE s IN b.cited_sections) AND all(s IN b.cited_sections WHERE s IN x.sections))
       RETURN DISTINCT r.id AS record, b.section AS section, b.cited AS cited, b.cited_sections AS cited_sections
       ORDER BY Ordering.cypher(record), section, Ordering.cypher(cited), cited_sections
       ''')
       swap(rules + 'a_record_with_no_words_of_its_own.cypher', [('b.gives_sections OR', 'size(b.cited_sections) > 0 OR')])
       swap('service/lib/recs_service/rules.ex', [('''"A proposed record's text cites only records it has an edge to",
       ''', '''"A proposed record's text cites only records it has an edge to",
           "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean" => "A proposed record's text cites the sections its edges mean",
       ''')])
       swap('service/lib/recs_service/edge_moves.ex', [
       ('''  # BR-244: A proposed record's text cites a record with no words of its own
         def brackets(''', '''  # BR-244: A proposed record's text cites a record with no words of its own
         # BR-279: A proposed record's text cites the sections its edges mean
         def brackets('''),
       ('''      for {at, name, described, gives_sections} <- scan(text), not in_ranges?(held_spans, at),
                 do: bracket(id, name, nil, described, gives_sections)
       ''', '''      for {at, name, described, cited_sections} <- scan(text), not in_ranges?(held_spans, at),
                 do: bracket(id, name, nil, described, cited_sections)
       '''),
       ('''          {_, name, described, gives_sections} <- scan(section["text"] || ""),
                 do: bracket(id, name, key, described, gives_sections)
       ''', '''          {_, name, described, cited_sections} <- scan(section["text"] || ""),
                 do: bracket(id, name, key, described, cited_sections)
       '''),
       ('''  defp bracket(id, name, section, described, gives_sections),
           do: %{"record" => id, "cited" => name, "section" => section, "described" => described, "gives_sections" => gives_sections}
       ''', '''  defp bracket(id, name, section, described, cited_sections),
           do: %{"record" => id, "cited" => name, "section" => section, "described" => described, "cited_sections" => cited_sections}
       '''),
       ('''      [{at, _}, {n, nl}, {_, sl} | _] when n >= 0 -> {at, binary_part(text, n, nl), false, sl > 0}
             [{at, _}, _, _, {n, nl}, {_, sl} | _] -> {at, binary_part(text, n, nl), true, sl > 0}
       ''', '''      [{at, _}, {n, nl}, {s, sl} | _] when n >= 0 -> {at, binary_part(text, n, nl), false, sections(binary_part(text, s, sl))}
             [{at, _}, _, _, {n, nl}, {s, sl} | _] -> {at, binary_part(text, n, nl), true, sections(binary_part(text, s, sl))}
       '''),
       ])

4. See that no standing record breaks the rule, reckoned apart from the write rule, and that its title is that of a standing record: `block 4 >$P/sweep.sh; bash $P/sweep.sh` names no record, and ends "277 records, 3263 citations", or other numbers where the records have changed since; and `first 4 >$P/titles.sh; bash $P/titles.sh` says "24 titles" alone. Both read the service at 127.0.0.1:4790.

       cat >$P/sweep.exs <<'END'
       get = fn path -> {body, 0} = System.cmd("curl", ["-sf", "http://127.0.0.1:4790/records/" <> path]); JSON.decode!(body) end
       ids = System.argv() |> hd() |> File.read!() |> String.split()
       cited =
         for id <- ids, %{"record" => record, "sections" => sections, "cites" => cites} = get.(id), b <- RecsService.EdgeMoves.brackets(Map.put(record, "sections", sections)) do
           edges = for e <- cites, e["to"] == b["cited"], do: {e["from"], Enum.sort(e["sections"])}
           own = Enum.filter(edges, &(elem(&1, 0) == b["section"]))
           whole = Enum.filter(edges, &(elem(&1, 0) == nil))
           meant = cond do own != [] -> own; b["section"] == nil -> edges; true -> whole end
           if Enum.sort(b["cited_sections"]) not in Enum.map(meant, &elem(&1, 1)), do: IO.puts("#{id} breaks the rule: #{inspect(b)}")
         end
       IO.puts("#{length(ids)} records, #{length(cited)} citations")
       END
       (cd recs_db && for kind in UC BR UI SG IO DD PERF UL BC ADR; do /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db projection $kind </dev/null | /usr/bin/grep -oE '^[A-Z]+-[0-9]+:' | tr -d :; done) >$P/ids
       (. $P/env.sh; cd service && MIX_ENV=test mix run --no-start $P/sweep.exs $P/ids)

5. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "824 tests, 0 failures (6 excluded)", in some five minutes; where a merge brought more tests, more. Run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- service/priv/rules/a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean.cypher service/test/rules/a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean_test.exs
       git diff HEAD --name-only -z -- service | xargs -0 git commit -q -m "service: a proposed record's text cites the sections its edges mean (BR-279)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
