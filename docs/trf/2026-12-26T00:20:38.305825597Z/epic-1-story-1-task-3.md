---
carried-out: 2ae20636ff4605ba70d3e345399eb9dd56f0b22e
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-gaps-epic-1, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-1-story-1-task-3.md
       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-cannot-come-back-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }
       names='UC-194|UC-198|UC-236|BR-260|UI-131|UI-132|UI-144|IO-159|DD-56|DD-62'
       cited() { git grep -nwE "$names" -- service recs_db README.md | wc -l; }
       move() {
         sed -i -E '/^ *(#|\/\/) /{
           s/\bUC-194\b/UC-246/; s/\bUC-198\b/UC-247/; s/\bUC-236\b/UC-243/; s/\bBR-260\b/BR-266/
           s/\bUI-131\b/UI-147/; s/\bUI-132\b/UI-148/; s/\bUI-144\b/UI-146/; s/\bDD-56\b/DD-65/; s/\bDD-62\b/DD-64/
           s/\bIO-159: The service.s answer to a proposal$/IO-190: The service'"'"'s answer to a record change/
         }' $(git grep -lwE "$names" -- service recs_db)
         sed -i 's/`UC-236: Send a proposal` and `UC-194: Agree to a proposal`/`UC-243: Send a proposal` and `UC-246: Agree to a proposal`/' README.md
       }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. Move each citation of a withdrawn record to its successor, its sections as they are, for the successors epics.md names; from inferences 255 and 256. `cited` gives 310; then `move`; then `cited` gives 0, `git diff --shortstat` gives "35 files changed, 310 insertions(+), 310 deletions(-)", and comments alone have changed, but for the line of README.md: this prints nothing:

       git diff -U0 -- service recs_db | /usr/bin/grep -E '^[-+]' | /usr/bin/grep -vE '^(---|\+\+\+) ' | /usr/bin/grep -vE '^[-+] *(#|//) '

2. Cite the new records and sections where the code and the tests already do what they say, and test what no test held, for `BR-264 §2, §3, §4: A record change names only what the records store holds`, `BR-265 §1, §2: An identifier takes the place of a handle only inside an edge`, `UI-146 §5: The reply recs-db gives when the service cannot be reached or fails`, `UI-149: The reply that lists each edge to a record that no longer stands`, `IO-191: A revision as sent to the service` and `IO-192: An agreement or an abandonment as sent to the service`; from inferences 257 and 258. `difference 2 | git apply`. Beside the citations:
   - cli_test.exs: check citations leaves out the section where the whole record holds the edge, and what supersedes where nothing does; and says so where every standing record cites only standing records.
   - proposals_test.exs: the test of agreeing to a proposal that does not exist holds abandoning and revising one too.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index f1fc6ef..b8382ed 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -242,6 +242,7 @@ defmodule RecsDb.CLI do
            do: send_proposal_file(file, f, http, Map.get(f, :dry_run, false), cmd == "supersede")
        
          # IO-160: A revision file
       +  # IO-191: A revision as sent to the service
          # UC-199 §4, §4c: Revise a proposal
          # BR-214: A record a revision removes from its proposal is abandoned
          # BR-229: A file or object not wholly in its form is refused whole
       @@ -268,6 +269,7 @@ defmodule RecsDb.CLI do
        
          # UC-246 §5, §6: Agree to a proposal
          # UC-247 §2: Abandon a proposal
       +  # IO-192: An agreement or an abandonment as sent to the service
          # ADR-185 §Consequences: Send each record change as its smallest unique representation
          defp command([move, trf], f, http) when move in ~w(accept abandon) do
            op = if move == "accept", do: "agree", else: "abandon"
       @@ -313,6 +315,7 @@ defmodule RecsDb.CLI do
          defp command(["proposal", trf], f, http) when not is_map_key(f, :file),
            do: get(http, "/proposals/#{seg(trf)}", f, [], &proposal/1)
        
       +  # UI-149 §3: The reply that lists each edge to a record that no longer stands
          defp command(["check", "citations"], f, http) do
            case http.(:get, path("/checks/citations", read_q(f)), nil) do
              {:ok, 200, rows} when is_map_key(f, :json) -> {if(rows == [], do: 0, else: 1), JSON.encode!(rows) <> "\n"}
       @@ -562,6 +565,7 @@ defmodule RecsDb.CLI do
            from <> rel <> " " <> r["to"] <> sections(r["sections"]) <> ": " <> r["title"] <> status_note(r["status"])
          end
        
       +  # UI-149 §1, §2: The reply that lists each edge to a record that no longer stands
          defp stale(r) do
            at = if r["section"], do: ", at #{r["section"]}", else: ""
            succ = if r["successors"] == [], do: "", else: "; superseded by " <> Enum.join(r["successors"], ", ")
       diff --git a/recs_db/lib/recs_db/place.ex b/recs_db/lib/recs_db/place.ex
       index a93d3d5..6795cf6 100644
       --- a/recs_db/lib/recs_db/place.ex
       +++ b/recs_db/lib/recs_db/place.ex
       @@ -14,7 +14,7 @@ defmodule RecsDb.Place do
                     do: {:error, file <> " does not name a place: " <> why}
        
              {:error, cause} when cause not in [:enoent, :enotdir] ->
       -        # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-146 §5: The reply recs-db gives when the service cannot be reached or fails
                {:error, file <> ": " <> to_string(:file.format_error(cause))}
        
              _ ->
       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index 913e3cb..1ccac5b 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -32,6 +32,7 @@ defmodule RecsDb.ProposalFile do
          end
        
          # IO-160: A revision file
       +  # IO-191: A revision as sent to the service
          # BR-229: A file or object not wholly in its form is refused whole
          def read_revision(path) do
            with {:ok, lines} <- lines(path),
       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 5d203a3..66634c0 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -320,6 +320,7 @@ defmodule RecsDb.CLITest do
                   "projection XYZ ends 2 with the one line 'XYZ is a prefix that is no category's.'"
          end
        
       +  # IO-191: A revision as sent to the service
          test "revise sends the revision file as one revise operation and prints its name, version and what it abandoned" do
            path = copy("revision-replace")
            answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
       @@ -1341,6 +1342,7 @@ defmodule RecsDb.CLITest do
          end
        
          # UC-246 §5: Agree to a proposal
       +  # IO-192: An agreement or an abandonment as sent to the service
          test "accept sends the agreement of one proposal and prints its name and version" do
            answer = %{"version" => "2026-12-03T09:58:01.204117350Z", "proposal" => "TRF-14", "title" => "Define a quote", "attention" => []}
            {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
       @@ -1391,6 +1393,7 @@ defmodule RecsDb.CLITest do
          end
        
          # UC-247 §2: Abandon a proposal
       +  # IO-192: An agreement or an abandonment as sent to the service
          test "abandon sends the abandonment of one proposal and names each record abandoned" do
            answer = %{"version" => "V", "proposal" => "TRF-14", "title" => "Define a quote", "abandoned" => [%{"id" => "UL-36", "title" => "Quote"}, %{"id" => "UL-37", "title" => "Offer"}]}
            {0, out} = CLI.run(["abandon", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
       @@ -1433,6 +1436,7 @@ defmodule RecsDb.CLITest do
            assert out =~ "record: UL-bad"
          end
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          test "check citations lists each standing record citing one no longer standing, with its successors" do
            rows = [
              %{"from" => "UC-20261128-aaaa", "title" => "Rename a term", "section" => "3", "rel" => "CITES", "sections" => ["2"],
       @@ -1444,6 +1448,27 @@ defmodule RecsDb.CLITest do
            assert out =~ "UC-20261128-aaaa: Rename a term, at 3, cites F-20261014-bhn8 §2: A superseded record names its successor (Superseded; superseded by F-20261027-jtb9)"
          end
        
       +  test "check citations leaves out the section where the whole record holds the edge, and what supersedes where nothing does" do
       +    rows = [
       +      %{"from" => "EX-53", "title" => "The loan screen", "section" => nil, "rel" => "CITES", "sections" => [], "to" => "EX-3", "to_title" => "Renew a loan",
       +        "status" => "Superseded", "successors" => ["EX-15"]},
       +      %{"from" => "EX-5", "title" => "Return a book", "section" => "4", "rel" => "CITES", "sections" => [], "to" => "EX-16",
       +        "to_title" => "Print a receipt for every loan", "status" => "Retired", "successors" => []}
       +    ]
       +
       +    # UI-149 §1, §2: The reply that lists each edge to a record that no longer stands
       +    assert CLI.run(["check", "citations"], fake([]) |> always(200, rows)) ==
       +             {1, "EX-53: The loan screen, cites EX-3: Renew a loan (Superseded; superseded by EX-15)\n" <>
       +                   "EX-5: Return a book, at 4, cites EX-16: Print a receipt for every loan (Retired)\n"},
       +           "check citations ends 1 with one line for each edge"
       +  end
       +
       +  test "check citations of standing records that cite only standing records says so" do
       +    # UI-149 §3: The reply that lists each edge to a record that no longer stands
       +    assert CLI.run(["check", "citations"], fake([]) |> always(200, [])) == {0, "Every standing record cites only standing records.\n"},
       +           "check citations ends 0 with the one line that says so"
       +  end
       +
          test "--json prints the service's answer as it came" do
            {0, out} = CLI.run(["show", "UL-20261015-jvrn", "--json"], fake([]) |> always(200, @term))
            assert JSON.decode!(out) == @term
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 90a22ad..45e28cc 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -557,7 +557,7 @@ defmodule RecsDb.MainTest do
                dir = RecsDb.TestTmp.dir()
                port = serve_proposals()
        
       -        # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-146 §5: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ ["proposals"], {:place, at(port) <> "\n"}, dir, [], "chmod 0 docs/records-service.place; ") ==
                         {"3\n", "", "cannot reach the service: #{dir}/docs/records-service.place: permission denied\n"},
       diff --git a/recs_db/test/recs_db/place_test.exs b/recs_db/test/recs_db/place_test.exs
       index 76dd24c..919c17b 100644
       --- a/recs_db/test/recs_db/place_test.exs
       +++ b/recs_db/test/recs_db/place_test.exs
       @@ -164,7 +164,7 @@ defmodule RecsDb.PlaceTest do
            assert Place.named("") == {:error, "--service does not name a place: it is empty"}
          end
        
       -  # UI-146: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-146 §5: The reply recs-db gives when the service cannot be reached or fails
          # BR-259: A committed file names another place for a system's service
          test "a file for the place that cannot be read is refused with its path and the system's words for the cause" do
            folder = checkout!("http://127.0.0.1:4800\n")
       diff --git a/service/lib/recs_service/change.ex b/service/lib/recs_service/change.ex
       index 9fdc3f2..bc615b0 100644
       --- a/service/lib/recs_service/change.ex
       +++ b/service/lib/recs_service/change.ex
       @@ -12,6 +12,8 @@ defmodule RecsService.Change do
          def rels, do: @rels
        
          # ADR-185 §Consequences: Send each record change as its smallest unique representation
       +  # IO-191: A revision as sent to the service
       +  # IO-192: An agreement or an abandonment as sent to the service
          def parse_op(%{"op" => "propose"} = op), do: proposal_op(op, :propose)
          def parse_op(%{"op" => "revise"} = op), do: proposal_op(op, :revise)
          def parse_op(%{"op" => "agree"} = op), do: close_op(op, :agree)
       diff --git a/service/lib/recs_service/handles.ex b/service/lib/recs_service/handles.ex
       index 648f4b6..48b40de 100644
       --- a/service/lib/recs_service/handles.ex
       +++ b/service/lib/recs_service/handles.ex
       @@ -4,6 +4,7 @@ defmodule RecsService.Handles do
          # IO-157: A handle or an identifier in a file
          @edge Regex.compile!(RecsService.EdgeMoves.edge_pattern("\\?"), "u")
        
       +  # BR-265 §1, §2: An identifier takes the place of a handle only inside an edge
          # IO-126: A record in a file
          # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          # IO-107: A block in a record's text
       diff --git a/service/priv/rules/referenced_record_exists.cypher b/service/priv/rules/referenced_record_exists.cypher
       index 3a876d4..2cda7bf 100644
       --- a/service/priv/rules/referenced_record_exists.cypher
       +++ b/service/priv/rules/referenced_record_exists.cypher
       @@ -1,6 +1,7 @@
        // BR-209: A successor replaces only a standing record
        // BR-210: A proposal retires only a standing record
        // BR-223 §3: No citation joins a missing record or section
       +// BR-264 §2, §3, §4: A record change names only what the records store holds
        UNWIND $references AS ref
        WITH DISTINCT ref.record AS record, ref.referenced AS referenced
        OPTIONAL MATCH (t:Record {id: referenced})
       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index eeec78e..6b19258 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -104,6 +104,7 @@ defmodule RecsService.ChangeTest do
          end
        
          # ADR-185 §Consequences: Send each record change as its smallest unique representation
       +  # IO-192: An agreement or an abandonment as sent to the service
          test "an agreement and an abandonment name the proposal" do
            assert {:ok, %{op: :agree, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "agree", "proposal" => "TRF-2"})
            assert {:ok, %{op: :abandon, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "abandon", "proposal" => "TRF-2"})
       @@ -111,6 +112,7 @@ defmodule RecsService.ChangeTest do
          end
        
          # IO-160: A revision file
       +  # IO-191: A revision as sent to the service
          test "a revision names records by identifier or handle, and what it removes" do
            assert {:ok, %{op: :revise, proposal: "TRF-2", title: nil, records: [a, b], remove: ["UL-9"]}} =
                     Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2",
       diff --git a/service/test/recs_service/edge_moves_reads_test.exs b/service/test/recs_service/edge_moves_reads_test.exs
       index fcdd099..2000a4a 100644
       --- a/service/test/recs_service/edge_moves_reads_test.exs
       +++ b/service/test/recs_service/edge_moves_reads_test.exs
       @@ -225,6 +225,7 @@ defmodule RecsService.EdgeOrderReadsTest do
            do: %{"from" => "UC-2", "title" => "Return a book", "section" => section, "rel" => rel, "sections" => sections, "to" => to,
                  "to_title" => "t", "status" => "Retired", "successors" => []}
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          # DD-63: Identifier
          # ADR-191 §Consequences: Keep a node for each move of an edge
          # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
       @@ -241,6 +242,7 @@ defmodule RecsService.EdgeOrderReadsTest do
                   "check citations as of a version before a move gives a section's edges to one record by the edge's name"
          end
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          # ADR-191 §Consequences: Keep a node for each move of an edge
          # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
          test "check citations gives edges alike but for the sections they mean by those sections, now and as of a version before a move", %{writer: w, conn: c} do
       @@ -400,6 +402,7 @@ defmodule RecsService.EdgeOrderReadsTest do
                   "cited-by of all gives the record with the moved edge as Retired, once it is retired"
          end
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          test "the standing records that cite one no longer standing come in the order of identifiers, now and as of a version before a move", %{writer: w, conn: c} do
            for id <- ~w(UL-7 BR-7 ADR-7), do: seed_record(c, id, id |> String.split("-") |> hd(), 1)
            for id <- ~w(UL-7 BR-7 ADR-7), {status, n} <- [{"Accepted", 1}, {"Superseded", 2}], do: seed_status(c, id, status, n)
       diff --git a/service/test/recs_service/handles_test.exs b/service/test/recs_service/handles_test.exs
       index adc5bc2..9e881b8 100644
       --- a/service/test/recs_service/handles_test.exs
       +++ b/service/test/recs_service/handles_test.exs
       @@ -3,6 +3,7 @@ defmodule RecsService.HandlesTest do
        
          alias RecsService.Handles
        
       +  # BR-265 §1, §2: An identifier takes the place of a handle only inside an edge
          # IO-164: An edge in a record's text
          # IO-107: A block in a record's text
          # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
       @@ -14,6 +15,7 @@ defmodule RecsService.HandlesTest do
                     Handles.replace_edges(text, ids)
          end
        
       +  # BR-265 §1, §2: An identifier takes the place of a handle only inside an edge
          # IO-164: An edge in a record's text
          # IO-107: A block in a record's text
          # IO-126: A record in a file
       diff --git a/service/test/recs_service/proposals_test.exs b/service/test/recs_service/proposals_test.exs
       index 4e5cea9..788e384 100644
       --- a/service/test/recs_service/proposals_test.exs
       +++ b/service/test/recs_service/proposals_test.exs
       @@ -143,8 +143,12 @@ defmodule RecsService.ProposalsTest do
            assert %{"status" => "Retired", "reason" => "No longer holds."} = List.last(history)
          end
        
       -  test "agreeing to a proposal that does not exist names it", %{writer: w} do
       -    assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "TRF-9"}]}]} = agree(w, "TRF-9")
       +  # BR-264 §2: A record change names only what the records store holds
       +  test "agreeing to, abandoning or revising a proposal that does not exist is refused, naming it", %{writer: w} do
       +    for {done, refused} <- [agree: agree(w, "TRF-9"), abandon: abandon(w, "TRF-9"), revise: revise(w, "TRF-9", %{"title" => "Define a loan"})] do
       +      assert refused == {:refused, [%{rule: "referenced_record_exists", rows: [%{"record" => "TRF-9", "referenced" => "TRF-9"}]}]},
       +             "#{done} of TRF-9 is refused, naming TRF-9"
       +    end
          end
        
          # UC-247 §2: Abandon a proposal
       diff --git a/service/test/recs_service/reads_test.exs b/service/test/recs_service/reads_test.exs
       index 6558fc8..0a6db27 100644
       --- a/service/test/recs_service/reads_test.exs
       +++ b/service/test/recs_service/reads_test.exs
       @@ -372,6 +372,7 @@ defmodule RecsService.ReadsTest do
                   "since names no record where the two versions are one"
          end
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          test "check_citations finds standing records that cite a record no longer standing", %{
            writer: w,
            conn: c
       @@ -386,6 +387,7 @@ defmodule RecsService.ReadsTest do
                     Reads.check_citations(c)
          end
        
       +  # UI-149: The reply that lists each edge to a record that no longer stands
          test "check_citations gives the section that cites a record no longer standing", %{writer: w, conn: c} do
            old = draft("UI", "?old")
            standing!(w, [old | use_case_leading_to([old])])
       diff --git a/service/test/rules/referenced_record_exists_test.exs b/service/test/rules/referenced_record_exists_test.exs
       index 00f3fc3..c823841 100644
       --- a/service/test/rules/referenced_record_exists_test.exs
       +++ b/service/test/rules/referenced_record_exists_test.exs
       @@ -67,6 +67,7 @@ defmodule RecsService.Rules.ReferencedRecordExistsTest do
          test "refuses a revision removing a record not in the store whose number is past 64 bits", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, draft("UC", "?uc"))
        
       +    # BR-264 §4: A record change names only what the records store holds
            # IO-190: The service's answer to a record change
            assert revise(w, "TRF-1", %{"remove" => ["UL-9223372036854775808"]}) ==
                     {:refused, [%{rule: "referenced_record_exists", rows: [%{"record" => "TRF-1", "referenced" => "UL-9223372036854775808"}]}]},
       diff --git a/service/test/rules/revise_only_proposed_test.exs b/service/test/rules/revise_only_proposed_test.exs
       index 13a0451..2401c05 100644
       --- a/service/test/rules/revise_only_proposed_test.exs
       +++ b/service/test/rules/revise_only_proposed_test.exs
       @@ -44,6 +44,7 @@ defmodule RecsService.Rules.ReviseOnlyProposedTest do
            assert ["a_proposal_is_accepted_or_abandoned_once", "revise_only_proposed"] == broken_rules(revise(w, "TRF-2", %{"records" => [revised("UL-2")]}))
          end
        
       +  # BR-264 §3: A record change names only what the records store holds
          # IO-190: The service's answer to a record change
          test "refuses revising a record that does not exist", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
       @@ -68,6 +69,7 @@ defmodule RecsService.Rules.ReviseOnlyProposedTest do
          test "refuses revising a record that does not exist whose number is past 64 bits", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
        
       +    # BR-264 §3: A record change names only what the records store holds
            # IO-190: The service's answer to a record change
            assert revise(w, "TRF-1", %{"records" => [revised("UL-9223372036854775808")]}) ==
                     {:refused,

3. The three tests of step 2 that are new or changed pass at once, as the code did this already: `(cd recs_db && own_network mix test test/recs_db/cli_test.exs)` gives 178 tests, 0 failures, and `(cd service && own_network mix test test/recs_service/proposals_test.exs)` 29 tests, 0 failures. See each fail where the code does not, for `BR-242 §3: Code is written only after a failing test of it`; in a clone, never here:

       git clone -q . $P/w && git diff | git -C $P/w apply && cp -r service/deps $P/w/service/
       sed -i 's/^WHERE t IS NULL AND q IS NULL$/WHERE false/' $P/w/service/priv/rules/referenced_record_exists.cypher
       sed -i 's/if r\["successors"\] == \[\], do: ""/if r["successors"] == nil, do: ""/; s/{:ok, 200, \[\]} -> {0, "Every standing/{:ok, 200, [:never]} -> {0, "Every standing/' $P/w/recs_db/lib/recs_db/cli.ex
       (cd $P/w/recs_db && own_network mix test test/recs_db/cli_test.exs)
       (cd $P/w/service && own_network mix test test/recs_service/proposals_test.exs)

   The first gives 178 tests, 2 failures, the two new tests of check citations; the second 29 tests, 2 failures, "agreeing to, abandoning or revising a proposal that does not exist…" and "a refused proposal draws no number", which rests on the same rule.
4. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)`, 414 tests, 0 failures, and `(cd service && own_network mix test)`, about 11 minutes, in the background, waiting for its end: 844 tests, 0 failures.
5. `git status --short` names the files of steps 1 and 2, 40 in all, and nothing else but service/deps, where it is not ignored. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service, recs_db, README: the citations follow the records of TRF-235
