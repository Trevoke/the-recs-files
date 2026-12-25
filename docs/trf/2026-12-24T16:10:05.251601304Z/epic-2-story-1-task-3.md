---
carried-out: 34708579712d401b49ca4282780a16b6399cf875
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-1-task-3.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }

1. Change the 21 places of epic-2-story-1.md's task 3, in 7 test files of service/, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`; from inferences 149, 150, 154 and 157 to 160. No test is new and none changes, as no behaviour does, so `BR-238: A test is removed or loosened only where a record it cites was withdrawn` holds.
   - 12 cite the section that carries the claim in place of the whole record: 2 in edge_moves_reads_test.exs, 4 in web_test.exs, 3 in reads_test.exs, 1 in edge_moves_agree_test.exs and 2 in a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs.
   - 8 cite the record that carries the claim in place of a reply no one gives there: `ADR-175 §Consequences: Manage concurrent access to the records through a service we ship` 4 times and `ADR-175 §Decision: Manage concurrent access to the records through a service we ship` once, `UC-194 §i1: Agree to a proposal` twice, and `BR-244: A proposed record's text cites a record with no words of its own` once. At 4 of the 5 of ADR-175, 3 in relate_test.exs and 1 in web_test.exs, `IO-182 §3: Exit statuses and streams of recs-db`, the line under the reply, goes with it.
   - 1 in a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs goes, `UI-106: The reply that says why a write rule refused a record change`; `BR-244 §2: A proposed record's text cites a record with no words of its own` stands two lines above it.

   `git apply` takes the difference once the 7 spaces before each line are gone:

       sed -n '/^       diff --git/,/^2\. /p' $plan | sed -n 's/^       //p' | git apply

   The difference:

       diff --git a/service/test/recs_service/edge_moves_agree_test.exs b/service/test/recs_service/edge_moves_agree_test.exs
       index 712e38e..f7e6835 100644
       --- a/service/test/recs_service/edge_moves_agree_test.exs
       +++ b/service/test/recs_service/edge_moves_agree_test.exs
       @@ -188,7 +188,7 @@ defmodule RecsService.EdgeMovesAgreeTest do
            assert text == "The last day on which a [[#{quote}][quote]] can be accepted.\n"
          end
        
       -  # UC-198: Abandon a proposal
       +  # UC-198 §2: Abandon a proposal
          test "abandoning the proposal moves nothing", %{writer: w, conn: c} do
            {:ok, _} = abandon(w, "TRF-2")
            assert [%{"to" => "UC-1"}] = Reads.cites(c, "UC-2")
       diff --git a/service/test/recs_service/edge_moves_reads_test.exs b/service/test/recs_service/edge_moves_reads_test.exs
       index d983e8a..87077d4 100644
       --- a/service/test/recs_service/edge_moves_reads_test.exs
       +++ b/service/test/recs_service/edge_moves_reads_test.exs
       @@ -317,7 +317,7 @@ defmodule RecsService.EdgeOrderReadsTest do
            assert Reads.cites(c, "UC-2", as_of: made) == [edge("2", "CITES", "UC-1", "Renew a loan", ["4"]) | named],
                   "cites as of a version before a move gives each record an edge names with the status it had then"
        
       -    # UI-131: The reply that lists a record's edges
       +    # UI-131 §2: The reply that lists a record's edges
            assert Reads.cites(c, "UC-3") == [edge(nil, "CITES", "UC-1", "Renew a loan", [], "Superseded")],
                   "cites gives the record the moved edge named as Superseded, once its successor stands"
          end
       @@ -344,7 +344,7 @@ defmodule RecsService.EdgeOrderReadsTest do
        
            :ok = retire!(w, "UC-2", "Books are no longer returned.")
        
       -    # UI-132: The reply that lists the records with an edge to a record
       +    # UI-132 §2: The reply that lists the records with an edge to a record
            assert Reads.cited_by(c, "UC-4", all: true) == [citing("UC-2", "2", "CITES", "Return a book", ["5"], "Retired")],
                   "cited-by of all gives the record with the moved edge as Retired, once it is retired"
          end
       diff --git a/service/test/recs_service/reads_test.exs b/service/test/recs_service/reads_test.exs
       index c2f5f22..6558fc8 100644
       --- a/service/test/recs_service/reads_test.exs
       +++ b/service/test/recs_service/reads_test.exs
       @@ -345,7 +345,7 @@ defmodule RecsService.ReadsTest do
                     "since names each record as it stood at the later version given"
          end
        
       -  # UI-130: The reply that names each record standing at one version and not the other
       +  # UI-130 §1: The reply that names each record standing at one version and not the other
          test "since names no record where none stands at one version and not the other", %{writer: w, conn: c} do
            {_v1, v2, v3} = since_seed(w)
            assert {:ok, %{version: ^v3, records: []}} = Reads.since(c, v2), "since names no record where none differs"
       @@ -358,14 +358,14 @@ defmodule RecsService.ReadsTest do
                     "since gives both versions with nine digits of fraction"
          end
        
       -  # UI-130: The reply that names each record standing at one version and not the other
       +  # UI-130 §2: The reply that names each record standing at one version and not the other
          test "since refuses a later version earlier than the other, naming both", %{writer: w, conn: c} do
            {v1, v2, _v3} = since_seed(w)
            assert {:earlier, %{version: ^v1, since: ^v2}} = Reads.since(c, v2, as_of: v1),
                   "since names both versions where the later is earlier than the other"
          end
        
       -  # UI-130: The reply that names each record standing at one version and not the other
       +  # UI-130 §1: The reply that names each record standing at one version and not the other
          test "since against the same version names no record", %{writer: w, conn: c} do
            {v1, _v2, _v3} = since_seed(w)
            assert {:ok, %{version: ^v1, records: []}} = Reads.since(c, v1, as_of: v1),
       diff --git a/service/test/recs_service/relate_test.exs b/service/test/recs_service/relate_test.exs
       index 60f2734..20113fd 100644
       --- a/service/test/recs_service/relate_test.exs
       +++ b/service/test/recs_service/relate_test.exs
       @@ -83,8 +83,7 @@ defmodule RecsService.RelateTest do
              for refused <- [&Relate.query(&1, unquote(cypher)), &Reads.read(&1, unquote(cypher))] do
                assert [{:error, _}, {:error, _}] = on_every_connection(c, refused)
        
       -        # UI-144: The reply recs-db gives when the service cannot be reached or fails
       -        # IO-182 §3: Exit statuses and streams of recs-db
       +        # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
                assert [{:ok, [%{"n" => 1}]}, {:ok, [%{"n" => 1}]}] == on_every_connection(c, &Relate.query(&1, "RETURN 1 AS n")),
                       "each connection answers the read after the refused statement"
              end
       @@ -96,8 +95,7 @@ defmodule RecsService.RelateTest do
              assert {:error, _} = Reads.read(c, unquote(cypher))
              assert {:error, _} = Relate.query(c, unquote(cypher))
        
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       +      # ADR-175 §Decision: Manage concurrent access to the records through a service we ship
              assert match?({:ok, %{proposal: _}}, propose(w, use_case_leading_to([draft("BR", "?late")]) ++ [draft("BR", "?late")])),
                     "the record change after the refused reads is made"
            end
       @@ -126,8 +124,7 @@ defmodule RecsService.RelateTest do
                assert {:error, _} = Reads.read(c, unquote(cypher))
                assert {:error, _} = Relate.query(c, unquote(cypher))
        
       -        # UI-144: The reply recs-db gives when the service cannot be reached or fails
       -        # IO-182 §3: Exit statuses and streams of recs-db
       +        # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
                assert {:ok, [%{"n" => n}]} == Reads.read(c, "RETURN #{n} AS n"), "the read after #{2 * n} refused statements is answered"
              end
        
       diff --git a/service/test/recs_service/web_test.exs b/service/test/recs_service/web_test.exs
       index b036645..fdd8060 100644
       --- a/service/test/recs_service/web_test.exs
       +++ b/service/test/recs_service/web_test.exs
       @@ -98,7 +98,7 @@ defmodule RecsService.WebTest do
        
          test "an identifier no record or proposal holds, asked for percent-encoded, is said as the identifier asked for", ctx do
            for {segment, id} <- [{"%3Floan", "?loan"}, {"%C3%A9-1", "é-1"}, {"BR%201", "BR 1"}, {"BR%2F1", "BR/1"}, {"%2525", "%25"}, {"BR+1", "BR+1"}] do
       -      # UI-119: The reply that shows a record
       +      # UI-119 §4: The reply that shows a record
              assert {404, %{"error" => "no record #{id}"}} == call(ctx, :get, "/records/#{segment}"),
                     "/records/#{segment} is answered 404, saying no record #{id}"
        
       @@ -179,8 +179,7 @@ defmodule RecsService.WebTest do
              assert {400, %{"error" => _}} = call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETRUN r"})
              assert_raise RuntimeError, fn -> call(ctx, :get, "/records/BC-99?as_of=2026-13-40") end
        
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       -      # IO-182 §3: Exit statuses and streams of recs-db
       +      # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
              assert match?({200, %{"record" => %{"id" => "BC-99"}}}, call(ctx, :get, "/records/BC-99")), "the record is answered after #{2 * n} refused reads"
            end
          end
       @@ -281,7 +280,7 @@ defmodule RecsService.WebTest do
            for prefix <- ~w(F UW MSG), path <- ["/projections/#{prefix}", "/projections/#{prefix}?proposed=true"] do
              # DD-54: Category
              # IO-182 §2: Exit statuses and streams of recs-db
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §5: The reply recs-db gives when it is called wrongly
              assert {404, %{"error" => error}} = call(ctx, :get, path),
                     "#{path} is answered 404, as the projection of a prefix that is no category's"
        
       @@ -303,13 +302,13 @@ defmodule RecsService.WebTest do
                     call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}"),
                   "since answers 200 with the latest version, and the term and the use case that stand since"
        
       -    # UI-130: The reply that names each record standing at one version and not the other
       +    # UI-130 §1: The reply that names each record standing at one version and not the other
            assert {200, %{"version" => ^before, "records" => []}} =
                     call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}&as_of=#{URI.encode_www_form(before)}"),
                   "since answers 200 with no record where the later version given is the other"
          end
        
       -  # UI-130: The reply that names each record standing at one version and not the other
       +  # UI-130 §2: The reply that names each record standing at one version and not the other
          test "since refuses a later version earlier than the other with 422, naming both", ctx do
            assert {422, %{"version" => "2026-12-03T00:00:00.100000000Z", "since" => "2026-12-03T00:00:00.200000000Z"}} =
                     call(ctx, :get, "/since?since=2026-12-03T00%3A00%3A00.2Z&as_of=2026-12-03T00%3A00%3A00.1Z"),
       diff --git a/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs b/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs
       index 2df23db..4b41255 100644
       --- a/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs
       +++ b/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs
       @@ -22,7 +22,6 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
        
            # BR-244 §2: A proposed record's text cites a record with no words of its own
            # UC-236 §2b1: Send a proposal
       -    # UI-106: The reply that says why a write rule refused a record change
            assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]")) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]},
                   "the proposal is refused by BR-244's rule alone, naming ?fine, its step 2 and BR-1"
       @@ -125,7 +124,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
                     {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "cited" => "BR-1"}]}]},
                   "the revision is refused by BR-244's rule alone, naming UC-2, its step 2 and BR-1"
        
       -    # UI-96: The end of a reply that refuses a record change
       +    # BR-244: A proposed record's text cites a record with no words of its own
            assert Reads.show(c, "UC-2") == proposed,
                   "UC-2 is as it was proposed"
          end
       diff --git a/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs b/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       index d7797ed..ece3af5 100644
       --- a/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       +++ b/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       @@ -130,7 +130,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?late"}]}]},
                   "the revision is refused by BR-245's rule alone, naming ?late"
        
       -    # UI-96: The end of a reply that refuses a record change
       +    # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
            assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],
                                  "records" => [%{"id" => "UC-1", "status" => "Proposed"}, %{"id" => "BR-1", "status" => "Proposed"}]}},
                          Reads.proposal(c, "TRF-1")),
       @@ -150,13 +150,13 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            assert agree(w, "TRF-2") == {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
                   "agreeing to the proposal is refused by BR-245's rule alone, naming BR-1"
        
       -    # UI-96: The end of a reply that refuses a record change
       +    # UC-194 §i1: Agree to a proposal
            assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],
                                  "records" => [%{"id" => "UC-3", "status" => "Proposed"}]}},
                          Reads.proposal(c, "TRF-2")),
                   "the proposal is still open, proposing UC-3 alone, with no retirement and no move"
        
       -    # UC-194: Agree to a proposal
       +    # UC-194 §i1: Agree to a proposal
            assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-1")),
                   "UC-1, which the proposal supersedes, still stands"
          end
       @@ -175,13 +175,13 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            assert agree(w, "TRF-2") == {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
                   "agreeing to the proposal is refused by BR-245's rule alone, naming BR-1"
        
       -    # UI-96: The end of a reply that refuses a record change
       +    # UC-194 §i1: Agree to a proposal
            assert match?({:ok, %{"history" => [], "records" => [], "moves" => [],
                                  "retires" => [%{"id" => "UC-1"}, %{"id" => "BR-1"}]}},
                          Reads.proposal(c, "TRF-2")),
                   "the proposal is still open, retiring UC-1 and BR-1 alone, with no record and no move"
        
       -    # UC-194: Agree to a proposal
       +    # UC-194 §i1: Agree to a proposal
            assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-1")) and match?({:ok, %{status: "Accepted"}}, Reads.show(c, "BR-1")),
                   "UC-1 and BR-1, which the proposal retires, still stand"
          end

2. Show that comments alone changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Elixir's own reader says which lines of each file, at HEAD and as it is now, hold a comment and nothing else; with those lines put aside, the rest is compared as text. As 5 comments go, the lines after them move, so the lines' numbers are not compared:

       elixir -e '
         {files, 0} = System.cmd("git", ~w(diff --name-only HEAD))

         read = fn text ->
           {_, comments} = Code.string_to_quoted_with_comments!(text)
           said = Map.new(comments, &{&1.line, &1.text})
           numbered = text |> String.split("\n") |> Enum.with_index(1)
           {for({line, n} <- numbered, String.trim(line) != said[n], do: line), length(comments)}
         end

         for f <- String.split(files, "\n", trim: true) do
           {before, 0} = System.cmd("git", ["show", "HEAD:" <> f])
           {{rest, n}, {rest_now, n_now}} = {read.(before), read.(File.read!(f))}
           IO.puts("#{Path.basename(f)}: #{if rest == rest_now, do: "the same but for its comments", else: "MORE CHANGED"}, #{n} comments before, #{n_now} after")
         end'

   It gives "the same but for its comments" of each of 7 files, with these comments before and after: edge_moves_agree_test.exs 39 and 39, edge_moves_reads_test.exs 33 and 33, reads_test.exs 24 and 24, relate_test.exs 10 and 7, web_test.exs 97 and 96, a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs 23 and 22, a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs 26 and 26. `git diff --shortstat` gives 7 files changed, 20 insertions(+), 25 deletions(-), and `git diff --check` gives nothing.
3. Show that each new citation is the record's own name and holds sections the record has, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. It only reads, from the service at 127.0.0.1:4790, so it is not run in a network of its own:

       cited() (
         root=$PWD
         cd /home/stag/src/workbench/recs-files-relatedb/recs_db || exit
         git -C "$root" diff -U0 HEAD | sed -nE 's/^\+ *# //p' | sort | uniq -c | while read -r n c; do
           said=right
           id=${c%%[ :]*}
           shown=$(./recs-db show "$id")
           sed -n 1p <<<"$shown" | grep -qxF "$id: ${c#*: }" || said=WRONG
           sed -n 2p <<<"$shown" | grep -q '^Accepted since ' || said=WRONG
           for k in $(sed -E 's/^[^ :]+([^:]*):.*/\1/; s/[§,]//g' <<<"$c"); do grep -qE "^((- )?$k\.|Section $k:) " <<<"$shown" || said=WRONG; done
           echo "$n $said: $c"
         done
       )
       cited

   It gives these 11 lines, whose numbers add up to 20:

       4 right: ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
       1 right: ADR-175 §Decision: Manage concurrent access to the records through a service we ship
       1 right: BR-244: A proposed record's text cites a record with no words of its own
       4 right: UC-194 §i1: Agree to a proposal
       1 right: UC-198 §2: Abandon a proposal
       1 right: UI-119 §4: The reply that shows a record
       1 right: UI-126 §5: The reply recs-db gives when it is called wrongly
       3 right: UI-130 §1: The reply that names each record standing at one version and not the other
       2 right: UI-130 §2: The reply that names each record standing at one version and not the other
       1 right: UI-131 §2: The reply that lists a record's edges
       1 right: UI-132 §2: The reply that lists the records with an edge to a record

   `git diff -U0 HEAD | grep -cE '^- .*# (IO-182 §3|UI-106): '` gives 5, the comments that go.
4. Run the suite of the service after the last change, for `BR-241: Work is reported done only on checks run after its last change`. First see that `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Then, from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures. recs_db is not touched, so its suite is not run. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
5. `git status --short` names the 7 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 7 files changed, 20 insertions(+), 25 deletions(-), with this message above the attribution lines your session gives you:

       service: each comment of the tests leads to what carries its claim

       12 comments cite the section that carries the claim, where they cited
       the whole record, 8 cite the record it rests on in place of a reply no
       one gives there, and 5 go: 4 beside such a reply, and 1 whose claim the
       business rule above it carries alone. No line but a comment changes.

       ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else
