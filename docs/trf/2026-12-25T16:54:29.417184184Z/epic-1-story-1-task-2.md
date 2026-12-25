---
carried-out: b00ef25d805c115d16cd14f5bfc3f8b2a192726a
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-edge-sections-epic-1, task 1 being committed, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service; step 3 reads records from it, with show alone. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-25T16:54:29.417184184Z/epic-1-story-1-task-2.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       difference() { sed -n '/^1\. /,/^2\. /p' $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }
       recs() { (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db "$@"); }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. Put the citations right, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`; from inferences 226 to 228. 16 lines come and 10 go, in 16 files. The line numbers are those after task 1, which moves none of them:
   - In service/priv/rules/, 8 lines that cite a step of `UC-236 §2b1: Send a proposal` or `UC-194 §5b1: Agree to a proposal` go from 6 files, whose business rule stays at line 1; and 6 files with no comment get 10 citations, of `BR-152: Only a proposed or an accepted record changes status`, `BR-196: One status change per record per record change`, `BR-209: A successor replaces only a standing record`, `BR-210: A proposal retires only a standing record`, `BR-213 §3: An abandoned record keeps its text and its identifier`, `BR-223 §2, §3: No citation joins a missing record or section`, `BR-229: A file or object not wholly in its form is refused whole`, `DD-61: Edge` and `ADR-176 §Decision: Every change to what an accepted record says supersedes it`, as the table of epic-1-story-1.md gives them.
   - service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs lines 24 and 30: BR-229 above DD-61.
   - service/test/recs_service/edge_moves_propose_test.exs line 71: `IO-159: The service's answer to a proposal`, by which a dry run writes nothing, goes down one line, above the check that no move is held.
   - recs_db/lib/recs_db/cli.ex: `UI-126 §5: The reply recs-db gives when it is called wrongly` comes after line 213, and `UI-119 §5: The reply that shows a record` before line 602.
   - recs_db/lib/recs_db/http.ex line 7: `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`, in place of UI-144 whole.

   `difference | git apply`, the difference being:

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index c131721..5de76b1 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -211,6 +211,7 @@ defmodule RecsDb.CLI do
          defp command(["context", id], f, http), do: get(http, "/records/#{seg(id)}/context", f, read_q(f), &context/1)
        
          # DD-54: Category
       +  # UI-126 §5: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp command(["projection", prefix], _f, _http) when not is_map_key(@categories, prefix),
            do: {2, "#{prefix} is a prefix that is no category's.\n"}
       @@ -599,6 +600,7 @@ defmodule RecsDb.CLI do
            |> Kernel.<>("\n")
          end
        
       +  # UI-119 §5: The reply that shows a record
          # ADR-193 §Consequences: Migrate the records once, in place
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          defp show(s) do
       diff --git a/recs_db/lib/recs_db/http.ex b/recs_db/lib/recs_db/http.ex
       index 21ecbb8..a92530c 100644
       --- a/recs_db/lib/recs_db/http.ex
       +++ b/recs_db/lib/recs_db/http.ex
       @@ -4,7 +4,7 @@ defmodule RecsDb.HTTP do
          def request(service, method, path, body),
            do: if(address?(service), do: send_request(service, method, path, body), else: {:error, {service, :einval}})
        
       -  # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp address?(service) do
            %URI{host: host, port: port} = URI.parse(service)
       diff --git a/service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher b/service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher
       index 1eb0e93..a46f4a0 100644
       --- a/service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher
       +++ b/service/priv/rules/a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher
       @@ -1,5 +1,4 @@
        // BR-225: A proposal moves each standing record's edge to what it supersedes
       -// UC-194 §5b1: Agree to a proposal
        UNWIND CASE WHEN $op = 'agree' THEN $supersedes ELSE [] END AS s
        MATCH (old:Record {id: s.old})
        MATCH (r:Record)-[:HAS_SECTION*0..1]->(src)-[e]->(old)
       diff --git a/service/priv/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own.cypher b/service/priv/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own.cypher
       index 19a909d..1f48441 100644
       --- a/service/priv/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own.cypher
       +++ b/service/priv/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own.cypher
       @@ -1,5 +1,4 @@
        // BR-244: A proposed record's text cites a record with no words of its own
       -// UC-236 §2b1: Send a proposal
        UNWIND $brackets AS b
        WITH b
        WHERE b.described
       diff --git a/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher b/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher
       index e0ce1df..382ba13 100644
       --- a/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher
       +++ b/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher
       @@ -1,5 +1,4 @@
        // BR-198: A proposed record's text cites each term used and use case called
       -// UC-236 §2b1: Send a proposal
        MATCH (r:Record) WHERE r.id IN $ids + $revised
        MATCH (r)-[:HAS_SECTION*0..1]->(src)-[e]->(t:Record)
        WHERE type(e) IN ['USES', 'CALLS']
       diff --git a/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher b/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher
       index b7d7cf9..d242974 100644
       --- a/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher
       +++ b/service/priv/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher
       @@ -1,5 +1,4 @@
        // BR-224: A proposed record's text cites only records it has an edge to
       -// UC-236 §2b1: Send a proposal
        UNWIND $brackets AS b
        MATCH (r:Record {id: b.record})
        WHERE NOT EXISTS {
       diff --git a/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher b/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       index 0856847..5a51d6d 100644
       --- a/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       +++ b/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       @@ -1,6 +1,4 @@
        // BR-245: A use case leads to each record a proposal adds or would cut off
       -// UC-236 §2b1: Send a proposal
       -// UC-194 §5b1: Agree to a proposal
        MATCH (p:Proposal {id: $proposal}) WHERE $op IN ['propose', 'revise', 'agree']
        MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)
        WHERE x.at <= datetime($version)
       diff --git a/service/priv/rules/belongs_to_runs_from_term_to_bounded_context.cypher b/service/priv/rules/belongs_to_runs_from_term_to_bounded_context.cypher
       index 0a826a6..fbe1f82 100644
       --- a/service/priv/rules/belongs_to_runs_from_term_to_bounded_context.cypher
       +++ b/service/priv/rules/belongs_to_runs_from_term_to_bounded_context.cypher
       @@ -1,3 +1,5 @@
       +// BR-229: A file or object not wholly in its form is refused whole
       +// DD-61: Edge
        UNWIND $cites AS c
        WITH c WHERE c.rel = 'BELONGS_TO'
        MATCH (f:Record {id: c.from})
       diff --git a/service/priv/rules/cited_section_exists.cypher b/service/priv/rules/cited_section_exists.cypher
       index 875ce8c..e89fa5f 100644
       --- a/service/priv/rules/cited_section_exists.cypher
       +++ b/service/priv/rules/cited_section_exists.cypher
       @@ -1,3 +1,4 @@
       +// BR-223 §2: No citation joins a missing record or section
        UNWIND $cites AS c
        MATCH (t:Record {id: c.to})
        UNWIND c.sections AS section
       diff --git a/service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher b/service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher
       index fe2cf92..d317428 100644
       --- a/service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher
       +++ b/service/priv/rules/no_two_terms_of_one_bounded_context_are_spelled_alike.cypher
       @@ -1,7 +1,5 @@
        // BR-215: No two terms of one bounded context are spelled alike
        // ADR-162 §Decision: Each term and each bounded context is a record of its own
       -// UC-236 §2b1: Send a proposal
       -// UC-194 §5b1: Agree to a proposal
        MATCH (p:Proposal {id: $proposal})
        CALL (p) {
          OPTIONAL MATCH (p)-[:PROPOSES]->(n:Record)
       diff --git a/service/priv/rules/one_status_change_per_change.cypher b/service/priv/rules/one_status_change_per_change.cypher
       index d690ad3..06edace 100644
       --- a/service/priv/rules/one_status_change_per_change.cypher
       +++ b/service/priv/rules/one_status_change_per_change.cypher
       @@ -1,3 +1,4 @@
       +// BR-196: One status change per record per record change
        MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange)
        WHERE s.at = datetime($stamp)
        WITH r, collect(s.status) AS statuses
       diff --git a/service/priv/rules/referenced_record_exists.cypher b/service/priv/rules/referenced_record_exists.cypher
       index 23cfa98..3a876d4 100644
       --- a/service/priv/rules/referenced_record_exists.cypher
       +++ b/service/priv/rules/referenced_record_exists.cypher
       @@ -1,3 +1,6 @@
       +// BR-209: A successor replaces only a standing record
       +// BR-210: A proposal retires only a standing record
       +// BR-223 §3: No citation joins a missing record or section
        UNWIND $references AS ref
        WITH DISTINCT ref.record AS record, ref.referenced AS referenced
        OPTIONAL MATCH (t:Record {id: referenced})
       diff --git a/service/priv/rules/revise_only_proposed.cypher b/service/priv/rules/revise_only_proposed.cypher
       index 36d83c6..db4b7dc 100644
       --- a/service/priv/rules/revise_only_proposed.cypher
       +++ b/service/priv/rules/revise_only_proposed.cypher
       @@ -1,3 +1,5 @@
       +// BR-213 §3: An abandoned record keeps its text and its identifier
       +// ADR-176 §Decision: Every change to what an accepted record says supersedes it
        UNWIND $revised AS id
        OPTIONAL MATCH (r:Record {id: id})
        CALL (r) {
       diff --git a/service/priv/rules/status_move.cypher b/service/priv/rules/status_move.cypher
       index c0cb2ab..bb4acec 100644
       --- a/service/priv/rules/status_move.cypher
       +++ b/service/priv/rules/status_move.cypher
       @@ -1,3 +1,4 @@
       +// BR-152: Only a proposed or an accepted record changes status
        MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange)
        WHERE s.at = datetime($stamp)
        CALL (r) {
       diff --git a/service/test/recs_service/edge_moves_propose_test.exs b/service/test/recs_service/edge_moves_propose_test.exs
       index d15c0c7..4221fe7 100644
       --- a/service/test/recs_service/edge_moves_propose_test.exs
       +++ b/service/test/recs_service/edge_moves_propose_test.exs
       @@ -68,8 +68,8 @@ defmodule RecsService.EdgeMovesProposeTest do
          # UC-236 §var 2: Send a proposal
          test "a dry run holds no move", %{writer: w, conn: c} do
            _ = library!(w)
       -    # IO-159: The service's answer to a proposal
            {:ok, %{dry_run: true}} = propose(w, renew_successor(), moves: [return_move()], dry_run: true)
       +    # IO-159: The service's answer to a proposal
            assert [] = rows!(c, "MATCH (m:EdgeMove) RETURN m", %{})
          end
        
       diff --git a/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs b/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs
       index ceb4ffa..a7f3d9c 100644
       --- a/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs
       +++ b/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs
       @@ -21,12 +21,14 @@ defmodule RecsService.Rules.BelongsToRunsFromTermToBoundedContextTest do
            assert [%{"from" => "UL-1", "rel" => "BELONGS_TO"}] = Reads.cited_by(c, "BC-1")
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
          # DD-61: Edge
          test "refuses a belongs-to edge from a record that is not a term", %{writer: w} do
            assert ["belongs_to_runs_from_term_to_bounded_context"] ==
                     broken_rules(propose(w, [draft("BC", "?bc"), draft("BC", "?other", belongs("?bc")) | use_case_leading_to([draft("BC", "?bc"), draft("BC", "?other")])]))
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
          # DD-61: Edge
          test "refuses a belongs-to edge to a record that is not a bounded context", %{writer: w} do
            assert ["belongs_to_runs_from_term_to_bounded_context"] ==

2. See that comments alone changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `BR-242 §2: Code is written only after a failing test of it`. The code of each changed file, its comments taken away, is the same before and after, an Elixir file being read as Elixir reads it:

       cat >$P/code.exs <<'EOF'
       for file <- System.argv() do
         text = File.read!(file)
         if String.ends_with?(file, ".cypher"),
           do: text |> String.split("\n") |> Enum.reject(&String.starts_with?(&1, "//")) |> Enum.join("\n") |> IO.puts(),
           else: text |> Code.string_to_quoted!() |> Macro.to_string() |> IO.puts()
       end
       EOF
       files=$(git diff --name-only); mkdir $P/before
       git archive HEAD $files | tar -x -C $P/before
       elixir $P/code.exs $files >$P/code.after; (cd $P/before && elixir $P/code.exs $files) >$P/code.before
       echo $files | wc -w; wc -l <$P/code.after; cmp $P/code.before $P/code.after && echo same
       git diff --numstat | awk '{ come += $1; go += $2 } END { print come, go }'
       git diff -U0 | grep -E '^[-+]' | grep -vE '^(---|\+\+\+) ' | grep -cvE '^[-+](// | *# )'

   They give 16, 1709, same, 16 10 and 0.
3. See that each citation that came is of a record that stands, by its title, and that none of the rules cites a step of a use case or holds no citation, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`:

       git diff -U0 | grep -E '^\+(//| *#) ' | sed -E 's/^\+(\/\/| *#) //' | sort -u | while read -r id rest; do
         id=${id%:}; title=${rest#§*: }; recs show $id </dev/null | head -2 | tr '\n' '|' | grep -qF "$id: $title|Accepted since " && echo "$id stands" || echo "$id: look"
       done
       grep -nE '^// UC-' service/priv/rules/*.cypher; grep -L '^// ' service/priv/rules/*.cypher

   The loop gives 14 lines, each "stands", BR-223 twice; the two greps nothing.
4. The rules load, and their tests pass, for `BR-241: Work is reported done only on checks run after its last change`:

       (cd service && own_network mix test test/rules test/recs_service/ordering_test.exs test/recs_service/edge_moves_propose_test.exs)
       (cd recs_db && own_network mix test test/recs_db/cli_test.exs test/recs_db/main_test.exs)

   The first gives 215 tests, 0 failures, the second 221 tests, 0 failures.
5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `own_network mix test` from recs_db/, 416 tests, 0 failures, and from service/, about 10 minutes, 840 tests, 0 failures, as after task 1. Then delete P, by its name, in a command of its own.
6. `git status --short` names the 16 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 16 files changed, 16 insertions(+), 10 deletions(-), with this message above the attribution lines your session gives you:

       service, recs_db: each write rule cites the record it rests on and no step of a use case, and the citations the reification checks found carry their claim
