---
carried-out: ec9a32fbff494cca362212e771274d47dbf04f5c
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, as 119be7c left it, task 1 being carried out, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-3-task-2.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       changed() { git diff --name-only --relative -- test; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. Make two scratch clones, before, whose tests stay as task 1 left them, and after, whose tests step 2 changes:

       for at in before after; do git clone -q --no-hardlinks . $P/$at && cp -r service/deps $P/$at/service/; done

2. Have 36 check messages and 6 test names, in 14 test files, say what is asserted, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`, by which a check's message says what the check asserts and the record it rests on is cited on a line above it, and for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`; from inferences 155, 194 to 197 and 205 to 208. The record each message named is cited above its check already, so no citation is added. By file:
   - service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs, 9 messages: what was refused is refused for one record alone, to which no use case would lead, in the words of `BR-245 §2, §3, §4, §6: A use case leads to each record a proposal adds or would cut off`.
   - service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs, 6: it is refused for one record alone, whose step cites another record, or a section of it, with words of its own, in the words of `BR-244 §2: A proposed record's text cites a record with no words of its own`. Where two rules refuse, the message says both reasons, the other being that the record has no edge to what it cites, from `BR-224 §2: A proposed record's text cites only records it has an edge to`.
   - service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs, 1: both reasons.
   - service/test/recs_service/web_test.exs, 3: the dry run is answered 409, refused for one record alone, for the reason of the business rule cited above it.
   - recs_db/test/recs_db/place_test.exs, 5, and service/test/recs_service/config_test.exs, 6: which place is given, and in which case.
   - service/test/recs_service/start_copy_test.exs, 3: the start is refused in one line, and what the line gives.
   - service/test/recs_service/relate_process_test.exs, 2: the holding gives what its function gave, and in which case.
   - service/test/rules/status_move_test.exs, 1: the rows that refuse the move are one. Its check, an assert PATTERN = expression, becomes assert match?(PATTERN, value), and its message ends with the value, as inference 195 has it.
   - 6 names, as the table of epic-2-story-3.md has them: 2 in service/test/recs_service/change_test.exs, and 1 in each of edge_moves_test.exs, store_check_test.exs and writer_test.exs beside it and of service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs.

   `git apply` takes the difference once the 7 spaces before each line are gone. Apply it here and in after:

       difference() { sed -n '/^       diff --git/,/^3\. /p' $plan | sed -n 's/^       //p'; }
       difference | git apply && difference | git -C $P/after apply

   The difference:

       diff --git a/recs_db/test/recs_db/place_test.exs b/recs_db/test/recs_db/place_test.exs
       index 94d4e32..33b90c7 100644
       --- a/recs_db/test/recs_db/place_test.exs
       +++ b/recs_db/test/recs_db/place_test.exs
       @@ -20,15 +20,15 @@ defmodule RecsDb.PlaceTest do
          test "with no other place named the service's place is the usual one" do
            folder = checkout!(nil)
        
       -    assert Place.place(folder) == @usual_place, "a worktree with no such file"
       +    assert Place.place(folder) == @usual_place, "the place is the usual one in a worktree with no docs/records-service.place"
        
            File.rmdir!(Path.join(folder, "docs"))
        
       -    assert Place.place(folder) == @usual_place, "a worktree with no docs"
       +    assert Place.place(folder) == @usual_place, "the place is the usual one in a worktree with no docs"
        
            File.write!(Path.join(folder, "docs"), "")
        
       -    assert Place.place(folder) == @usual_place, "a worktree whose docs is a file"
       +    assert Place.place(folder) == @usual_place, "the place is the usual one in a worktree whose docs is a file"
          end
        
          # BR-259 §4: A committed file names another place for a system's service
       @@ -45,8 +45,8 @@ defmodule RecsDb.PlaceTest do
            under = Path.join(folder, "service/lib")
            File.mkdir_p!(under)
        
       -    assert Place.place(folder) == {:ok, "http://127.0.0.1:4800"}, "from the root"
       -    assert Place.place(under) == {:ok, "http://127.0.0.1:4800"}, "from a folder under it"
       +    assert Place.place(folder) == {:ok, "http://127.0.0.1:4800"}, "from the root of the worktree the place is the one its file holds"
       +    assert Place.place(under) == {:ok, "http://127.0.0.1:4800"}, "from a folder under the root the place is the one the worktree's file holds"
          end
        
          # BR-259 §1, §2: A committed file names another place for a system's service
       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index 36fac90..2c34df4 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -187,7 +187,7 @@ defmodule RecsService.ChangeTest do
          # BR-229: A file or object not wholly in its form is refused whole
          # IO-167: A proposal as sent to the service
          # IO-159: The service's answer to a proposal
       -  test "a BELONGS_TO edge has no sections and no from" do
       +  test "a BELONGS_TO edge with sections and no from is malformed" do
            assert {:malformed, [%{at: "change.moves[0].edge"}]} =
                     moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "BELONGS_TO", "sections" => ["1"]}})])
          end
       @@ -241,7 +241,7 @@ defmodule RecsService.ChangeTest do
          # BR-229: A file or object not wholly in its form is refused whole
          # IO-167: A proposal as sent to the service
          # IO-159: The service's answer to a proposal
       -  test "an identifier is a prefix and a number or a dated number" do
       +  test "a move whose record is no identifier is malformed" do
            assert {:malformed, [%{at: "change.moves[0].record"}]} = moving([mv(%{"record" => "UC-abc"})])
          end
        
       diff --git a/service/test/recs_service/config_test.exs b/service/test/recs_service/config_test.exs
       index 989b210..8d3fc02 100644
       --- a/service/test/recs_service/config_test.exs
       +++ b/service/test/recs_service/config_test.exs
       @@ -196,15 +196,15 @@ defmodule RecsService.ConfigTest do
          test "with no other place named the service's place is the usual one" do
            folder = checkout!("recs-test-checkout", nil)
        
       -    assert place_in(folder) == @usual_place, "a worktree with no such file"
       +    assert place_in(folder) == @usual_place, "the place is the usual one in a worktree with no docs/records-service.place"
        
            File.rmdir!(Path.join(folder, "docs"))
        
       -    assert place_in(folder) == @usual_place, "a worktree with no docs"
       +    assert place_in(folder) == @usual_place, "the place is the usual one in a worktree with no docs"
        
            File.write!(Path.join(folder, "docs"), "")
        
       -    assert place_in(folder) == @usual_place, "a worktree whose docs is a file"
       +    assert place_in(folder) == @usual_place, "the place is the usual one in a worktree whose docs is a file"
          end
        
          # BR-259: A committed file names another place for a system's service
       @@ -222,8 +222,8 @@ defmodule RecsService.ConfigTest do
            File.mkdir_p!(start)
            named = %{place: "http://127.0.0.1:4800", host: "127.0.0.1", port: 4800, named_by: @place_file}
        
       -    assert place_in(folder) == named, "from the root"
       -    assert place_in(start) == named, "from a folder under it"
       +    assert place_in(folder) == named, "from the root of the worktree the place is the one its file holds"
       +    assert place_in(start) == named, "from a folder under the root the place is the one the worktree's file holds"
          end
        
          # BR-259 §1, §2: A committed file names another place for a system's service
       @@ -348,7 +348,7 @@ defmodule RecsService.ConfigTest do
              file = Path.join(folder, @place_file)
              before = File.read(file)
        
       -      assert place_in(folder, "http://127.0.0.1:4900") == named, "whatever the file holds, #{inspect(content)}"
       +      assert place_in(folder, "http://127.0.0.1:4900") == named, "the place is the one RECS_PLACE names, the file holding #{inspect(content)}"
              assert File.read(file) == before, "the file is left as it was"
            end
          end
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index d1fec7d..c846223 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -233,7 +233,7 @@ defmodule RecsService.EdgeMovesTest do
        
          # ADR-191 §Consequences: Keep a node for each move of an edge
          # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
       -  test "versions differing only in the width of their fraction are compared as instants" do
       +  test "versions whose fractions differ in width are compared as instants" do
            moves = [hist("2026-12-07T10:00:00.5Z", 0, "UC-1", ["4"], "UC-3", ["5"]), hist("2026-12-07T10:00:00.500000001Z", 0, "UC-3", ["5"], "UC-5", ["2"])]
            edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
            assert {[%{"to" => "UC-3", "sections" => ["5"]}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-07T10:00:00.5Z")
       diff --git a/service/test/recs_service/relate_process_test.exs b/service/test/recs_service/relate_process_test.exs
       index 6872721..f538224 100644
       --- a/service/test/recs_service/relate_process_test.exs
       +++ b/service/test/recs_service/relate_process_test.exs
       @@ -336,9 +336,9 @@ defmodule RecsService.RelateProcessTest do
            end
        
            store = Path.join(make_folder!("recs-test-killed-while-held"), "store")
       -    assert RecsService.RelateProcess.while_held(store, done.(store)) == {:ok, :done}, "ended by the close of its standard input"
       +    assert RecsService.RelateProcess.while_held(store, done.(store)) == {:ok, :done}, "the holding gives what its function gave, :done, where it is to end its relate serve by the close of its standard input"
        
            store = Path.join(make_folder!("recs-test-killed-while-held"), "store")
       -    assert RecsService.RelateProcess.while_held(store, done.(store), ends_by_kill: true) == {:ok, :done}, "ended by kill"
       +    assert RecsService.RelateProcess.while_held(store, done.(store), ends_by_kill: true) == {:ok, :done}, "the holding gives what its function gave, :done, where it is to end its relate serve by kill"
          end
        end
       diff --git a/service/test/recs_service/start_copy_test.exs b/service/test/recs_service/start_copy_test.exs
       index 1829fe6..400ae40 100644
       --- a/service/test/recs_service/start_copy_test.exs
       +++ b/service/test/recs_service/start_copy_test.exs
       @@ -1429,7 +1429,7 @@ defmodule RecsService.StartCopyTest do
              {place_before, aside_before} = {snapshot(store), kept(aside)}
        
              assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> aside <> ": storage error: expected value at line 1 column 1"],
       -             "Relate's line for the records store set aside, place #{place?}"
       +             "the start is refused in one line, what Relate says of the records store set aside, place #{place?}"
        
              assert {snapshot(store), kept(aside)} == {place_before, aside_before}, "both are as they were, place #{place?}"
              assert Enum.sort(File.ls!(parent)) == Enum.sort(if(place?, do: ["store"], else: []) ++ [Path.basename(aside)]), "only what was there is there, place #{place?}"
       @@ -1450,7 +1450,7 @@ defmodule RecsService.StartCopyTest do
            aside_before = kept(aside)
        
            assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": io error: Not a directory (os error 20)"],
       -           "Relate's line for the file"
       +           "the start is refused in one line, what Relate says of the file at the records store's place"
        
            assert kept(aside) == aside_before, "the records store set aside is as it was"
            assert File.read!(store) == "a file", "the file is as it was"
       @@ -1491,7 +1491,7 @@ defmodule RecsService.StartCopyTest do
            aside_before = kept(aside)
            closed!(parent)
        
       -    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": permission denied"], "the path and the system's words"
       +    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": permission denied"], "the start is refused in one line, the path of the records store's place and permission denied"
            assert kept(aside) == aside_before, "the records store set aside is as it was"
        
            {folder, _} = worktree!()
       diff --git a/service/test/recs_service/store_check_test.exs b/service/test/recs_service/store_check_test.exs
       index fd2c200..02647b5 100644
       --- a/service/test/recs_service/store_check_test.exs
       +++ b/service/test/recs_service/store_check_test.exs
       @@ -14,7 +14,7 @@ defmodule RecsService.StoreCheckTest do
          end
        
          # UC-239 §4: Start the records service
       -  test "a migrated store starts", %{conn: conn} do
       +  test "a store with no sections in the earlier shape starts", %{conn: conn} do
            assert {:ok, pid} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
            assert Process.alive?(pid)
          end
       diff --git a/service/test/recs_service/web_test.exs b/service/test/recs_service/web_test.exs
       index fdd8060..2e3fb38 100644
       --- a/service/test/recs_service/web_test.exs
       +++ b/service/test/recs_service/web_test.exs
       @@ -594,7 +594,7 @@ defmodule RecsService.WebTest do
            # BR-245 §2: A use case leads to each record a proposal adds or would cut off
            # IO-159: The service's answer to a proposal
            assert {409, refusal} == call(ctx, :post, "/changes", dry_run(body)),
       -           "the dry run is answered 409, refused by BR-245's rule alone, naming ?late"
       +           "the dry run is answered 409, refused for ?late alone, to which no use case would lead"
        
            # UC-236 §var 2: Send a proposal
            assert {200, []} == call(ctx, :get, "/proposals"), "the service makes no proposal"
       @@ -619,7 +619,7 @@ defmodule RecsService.WebTest do
            # BR-244 §2: A proposed record's text cites a record with no words of its own
            # IO-159: The service's answer to a proposal
            assert {409, refusal} == call(ctx, :post, "/changes", dry_run(body)),
       -           "the dry run is answered 409, refused by BR-244's rule alone, naming ?fine, its step 2 and BR-1"
       +           "the dry run is answered 409, refused for ?fine alone, whose step 2 cites BR-1 with words of its own"
        
            # UC-236 §var 2: Send a proposal
            assert {200, proposals} == call(ctx, :get, "/proposals"), "the service makes no proposal"
       @@ -644,7 +644,7 @@ defmodule RecsService.WebTest do
            # BR-245: A use case leads to each record a proposal adds or would cut off
            # IO-159: The service's answer to a proposal
            assert {409, refusal} == call(ctx, :post, "/changes", dry_run(body)),
       -           "the dry run of the revision is answered 409, refused by BR-245's rule alone, naming ?late"
       +           "the dry run of the revision is answered 409, refused for ?late alone, to which no use case would lead"
        
            # UC-236 §var 2: Send a proposal
            assert {200, proposal} == call(ctx, :get, "/proposals/TRF-1"), "TRF-1 is as it was"
       diff --git a/service/test/recs_service/writer_test.exs b/service/test/recs_service/writer_test.exs
       index 75e0603..93f51da 100644
       --- a/service/test/recs_service/writer_test.exs
       +++ b/service/test/recs_service/writer_test.exs
       @@ -180,7 +180,7 @@ defmodule RecsService.WriterTest do
          end
        
          # ADR-185 §Consequences: Send each record change as its smallest unique representation
       -  test "a malformed change is refused before it reaches the store", %{writer: w} do
       +  test "a malformed change is refused", %{writer: w} do
            assert {:malformed, [_ | _]} = Writer.apply_change(w, %{"op" => "frobnicate"})
            # BR-229: A file or object not wholly in its form is refused whole
            assert {:malformed, [_ | _]} = propose(w, term("?term", %{"kind" => "Nope"}))
       diff --git a/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs b/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
       index 364b018..6c2b4f0 100644
       --- a/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
       +++ b/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
       @@ -32,7 +32,7 @@ defmodule RecsService.Rules.AProposedRecordBelongsToOneProposalTest do
        
          # BR-205: A proposed record belongs to one proposal
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       -  test "removing a record no proposal proposes, and this one does not retire, is refused", %{writer: w} do
       +  test "removing a record an abandoned proposal proposes, and this one does not retire, is refused", %{writer: w} do
            {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
            {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
            {:ok, _} = abandon(w, "TRF-1")
       diff --git a/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs b/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs
       index 4b41255..94a408e 100644
       --- a/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs
       +++ b/service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs
       @@ -24,7 +24,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
            # UC-236 §2b1: Send a proposal
            assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]")) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]},
       -           "the proposal is refused by BR-244's rule alone, naming ?fine, its step 2 and BR-1"
       +           "the proposal is refused for ?fine alone, whose step 2 cites BR-1 with words of its own"
          end
        
          test "the one where a term is cited with the word its sentence says", %{writer: w} do
       @@ -55,7 +55,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
            # UC-236 §2b1: Send a proposal
            assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1 §1][the fine rule]]", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"], "from" => "2"}]})) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]},
       -           "the proposal is refused by BR-244's rule alone, naming ?fine, its step 2 and BR-1"
       +           "the proposal is refused for ?fine alone, whose step 2 cites a section of BR-1 with words of its own"
          end
        
          test "a bracket with words outside every section, for a term only a section uses, is made", %{writer: w} do
       @@ -83,7 +83,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
            assert propose(w, [late | use_case_leading_to([late])]) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?late", "section" => nil, "cited" => "UL-1"}]},
                                 %{rule: @edge_rule, rows: [%{"record" => "?late", "cited" => "UL-1"}]}]},
       -           "the proposal is refused by BR-244's rule, naming ?late with no section and UL-1, and by BR-224's"
       +           "the proposal is refused for ?late alone, as its text cites UL-1 with words of its own, outside every section, and as it has no edge to UL-1"
          end
        
          test "a step calling a use case in double brackets with the words the step says is made", %{writer: w} do
       @@ -110,7 +110,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
                                                       "sections" => [%{"kind" => "Step", "key" => "3", "text" => step}],
                                                       "cites" => [%{"to" => "UC-1", "rel" => "CALLS", "from" => "3"}]})) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?return", "section" => "3", "cited" => "UC-1"}]}]},
       -           "the proposal is refused by BR-244's rule alone, naming ?return, its step 3 and UC-1"
       +           "the proposal is refused for ?return alone, whose step 3 cites a section of UC-1 with words of its own"
          end
        
          test "a revision whose record cites a business rule with words is refused and leaves the proposal as it was", %{writer: w, conn: c} do
       @@ -122,7 +122,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
            # UC-236 §2b1: Send a proposal
            assert revise(w, "TRF-2", %{"records" => [fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]", %{"handle" => nil, "id" => "UC-2"})]}) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "cited" => "BR-1"}]}]},
       -           "the revision is refused by BR-244's rule alone, naming UC-2, its step 2 and BR-1"
       +           "the revision is refused for UC-2 alone, whose step 2 cites BR-1 with words of its own"
        
            # BR-244: A proposed record's text cites a record with no words of its own
            assert Reads.show(c, "UC-2") == proposed,
       @@ -140,7 +140,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnT
            assert propose(w, [due | use_case_leading_to([due])]) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?due-date", "section" => nil, "cited" => "UL-1"}]},
                                 %{rule: @edge_rule, rows: [%{"record" => "?due-date", "cited" => "UL-1"}]}]},
       -           "the proposal is refused by BR-244's rule and BR-224's, each naming ?due-date and UL-1"
       +           "the proposal is refused for ?due-date alone, as its text cites UL-1 with words of its own and as it has no edge to UL-1"
          end
        
          test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
       diff --git a/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs b/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs
       index 997ab2a..0bb09c3 100644
       --- a/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs
       +++ b/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs
       @@ -39,7 +39,7 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsOnlyRecords
                     {:refused, [%{rule: "a_proposed_records_text_cites_a_record_with_no_words_of_its_own",
                                   rows: [%{"record" => "?expiry", "section" => nil, "cited" => q}]},
                                 %{rule: @rule, rows: [%{"record" => "?expiry", "cited" => q}]}]},
       -           "the proposal is refused by BR-224's rule and BR-244's, each naming ?expiry and the term it cites with the word quote"
       +           "the proposal is refused for ?expiry alone, as it has no edge to the term its text cites and as it cites that term with words of its own"
          end
        
          # BR-224 §3: A proposed record's text cites only records it has an edge to
       diff --git a/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs b/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       index ece3af5..ebee4c6 100644
       --- a/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       +++ b/service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       @@ -25,7 +25,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # BR-245 §2: A use case leads to each record a proposal adds or would cut off
            assert propose(w, draft("BR", "?late", %{"title" => "A late book is fined"})) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?late"}]}]},
       -           "the proposal is refused by BR-245's rule alone, naming ?late"
       +           "the proposal is refused for ?late alone, to which no use case would lead"
          end
        
          test "the one where a successor drops the last edge to a standing rule", %{writer: w} do
       @@ -35,7 +35,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # BR-245 §3: A use case leads to each record a proposal adds or would cut off
            assert propose(w, draft("UC", "?renew2", %{"title" => "Renew a loan", "supersedes" => ["UC-1"]})) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
       -           "the proposal is refused by BR-245's rule alone, naming BR-1"
       +           "the proposal is refused for BR-1 alone, to which no use case would lead"
          end
        
          test "the one where a use case is retired with the only rule it cites", %{writer: w} do
       @@ -46,7 +46,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            assert propose(w, [], retires: [%{"id" => "UC-1", "reason" => "Loans are no longer renewed."},
                                            %{"id" => "BR-1", "reason" => "Loans are no longer renewed."}]) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
       -           "the proposal is refused by BR-245's rule alone, naming BR-1"
       +           "the proposal is refused for BR-1 alone, to which no use case would lead"
          end
        
          test "the one where the proposal moves the edge to the successor of a cited rule", %{writer: w} do
       @@ -67,14 +67,14 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # BR-245 §6: A use case leads to each record a proposal adds or would cut off
            assert propose(w, draft("BR", "?21", %{"title" => "A loan lasts 21 days", "supersedes" => ["BR-1"]})) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?21"}]}]},
       -           "the proposal is refused by BR-245's rule alone, naming ?21"
       +           "the proposal is refused for ?21 alone, to which no use case would lead"
          end
        
          test "a proposal of a use case of level Subfunction that no use case calls is refused, naming it", %{writer: w} do
            # BR-245: A use case leads to each record a proposal adds or would cut off
            assert propose(w, draft("UC", "?check", %{"title" => "Check a loan", "fields" => %{"level" => "Subfunction"}})) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?check"}]}]},
       -           "the proposal is refused by BR-245's rule alone, naming ?check"
       +           "the proposal is refused for ?check alone, to which no use case would lead"
          end
        
          test "a proposal of a use case of level User goal is made, the use case leading to itself", %{writer: w} do
       @@ -117,7 +117,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # BR-245: A use case leads to each record a proposal adds or would cut off
            assert propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Late books are no longer fined."}]) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "UL-1"}]}]},
       -           "the proposal is refused by BR-245's rule alone, naming UL-1"
       +           "the proposal is refused for UL-1 alone, to which no use case would lead"
          end
        
          test "a revision adding a record no use case leads to is refused and leaves the proposal as it was", %{writer: w, conn: c} do
       @@ -128,7 +128,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # UC-236 §2b1: Send a proposal
            assert revise(w, "TRF-1", %{"records" => [draft("BR", "?late", %{"title" => "A late book is fined"})]}) ==
                     {:refused, [%{rule: @rule, rows: [%{"record" => "?late"}]}]},
       -           "the revision is refused by BR-245's rule alone, naming ?late"
       +           "the revision is refused for ?late alone, to which no use case would lead"
        
            # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
            assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],
       @@ -148,7 +148,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # BR-245 §3: A use case leads to each record a proposal adds or would cut off
            # UC-194 §5b1: Agree to a proposal
            assert agree(w, "TRF-2") == {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
       -           "agreeing to the proposal is refused by BR-245's rule alone, naming BR-1"
       +           "agreeing to the proposal is refused for BR-1 alone, to which no use case would lead"
        
            # UC-194 §i1: Agree to a proposal
            assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],
       @@ -173,7 +173,7 @@ defmodule RecsService.Rules.AUseCaseLeadsToEachRecordAProposalAddsOrWouldCutOffT
            # BR-245 §4: A use case leads to each record a proposal adds or would cut off
            # UC-194 §5b1: Agree to a proposal
            assert agree(w, "TRF-2") == {:refused, [%{rule: @rule, rows: [%{"record" => "BR-1"}]}]},
       -           "agreeing to the proposal is refused by BR-245's rule alone, naming BR-1"
       +           "agreeing to the proposal is refused for BR-1 alone, to which no use case would lead"
        
            # UC-194 §i1: Agree to a proposal
            assert match?({:ok, %{"history" => [], "records" => [], "moves" => [],
       diff --git a/service/test/rules/status_move_test.exs b/service/test/rules/status_move_test.exs
       index 0eed8e5..5975d90 100644
       --- a/service/test/rules/status_move_test.exs
       +++ b/service/test/rules/status_move_test.exs
       @@ -64,9 +64,10 @@ defmodule RecsService.Rules.StatusMoveTest do
              id = "UL-#{n}"
              seed_chain(c, id, ["Proposed", "Abandoned", op])
        
       -      assert [%{"record" => ^id, "before" => "Abandoned", "status" => ^op}] =
       -               rule_rows(c, "status_move", %{"stamp" => stamp(3)}) |> Enum.filter(&(&1["record"] == id)),
       -             op
       +      rows = rule_rows(c, "status_move", %{"stamp" => stamp(3)}) |> Enum.filter(&(&1["record"] == id))
       +
       +      assert match?([%{"record" => ^id, "before" => "Abandoned", "status" => ^op}], rows),
       +             "the rows that refuse #{id} are one, of its move from Abandoned to #{op}, and not #{inspect(rows)}"
            end
          end
        

3. No test comes or goes, and those of the changed files pass, for `BR-241: Work is reported done only on checks run after its last change`. start_copy_test.exs, whose tests take most of the time, is left to steps 4 and 7:

       for f in $(git diff --name-only); do [ $(git show HEAD:$f | grep -c '^ *test "') = $(grep -c '^ *test "' $f) ] || echo $f; done
       for in in recs_db service; do (cd $in && own_network mix test $(changed | grep -v start_copy_test) 2>&1 | grep -E '^ +[0-9]+\) test |^[0-9]+ tests?, '); done

   The first gives nothing. The second gives 11 tests, 0 failures, for recs_db, and 247 tests, 0 failures, for service.

4. See each of the 36 messages as a reader of the failing check sees it, in after and never here, from inference 207. Each check whose message changed is turned to its opposite, refute for assert, one in each test at a time, as a test ends at its first failing check; so there are 3 rounds:

       turned() {
         for f in $(changed); do
           said=$(git blame -s $f | grep -nE '^0+ .*"$' | cut -d: -f1 | tr '\n' ' ')
           awk -v n=$1 -v f=$f -v said="$said" '
             BEGIN { split(said, s, " "); for (i in s) message[s[i]] }
             { line[NR] = $0 }
             /^ *test "/ { test = NR; k = 0 }
             /^ *assert / { check = NR }
             NR in message && ++k == n { turn[check]; print f ":" test }
             END { for (i = 1; i <= NR; i++) { if (i in turn) sub(/assert /, "refute ", line[i]); print line[i] > (f ".turned") } }' $f
         done
       }
       seen() {
         for in in recs_db service; do (
           cd $P/after/$in || exit
           all=$(changed) tests=$(turned $1)
           for f in $all; do mv $f $f.kept; mv $f.turned $f; done
           echo "== round $1, $in"
           own_network mix test $tests >$P/out 2>&1
           sed -nE '/^ +[0-9]+\) test /{n;n;p}; /^[0-9]+ tests?, /p' $P/out
           for f in $all; do mv $f.kept $f; done
         ); done
       }
       seen 1; seen 2; seen 3

   Every test run fails, with the changed message as what ExUnit says: 29 in the first round, 2 of recs_db and 27 of service; 5 in the second, 2 and 3; and 2 in the third, 1 and 1.

5. See the changed check of status_move_test.exs find what it found, and say more, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`, from inferences 195 and 198. In both clones the rule comes to let an abandoned record move:

       for at in before after; do (
         cd $P/$at/service || exit
         sed -i "s/^  OR (before = 'Accepted' AND .*/&\n  OR (before = 'Abandoned')/" priv/rules/status_move.cypher
         echo "== $at: $(git diff --name-only --relative -- priv)"
         own_network mix test test/rules/status_move_test.exs >$P/out 2>&1
         sed -n '/^ *1) test/,/stacktrace:/p; /^[0-9]* tests, /p' $P/out
         git checkout -q -- priv && touch priv/rules/status_move.cypher
       ); done

   Each gives 9 tests, 1 failure, "refuses any move out of an abandoned record". In before it says "no match of right hand side value:" and [], and not the message; in after, "the rows that refuse UL-1 are one, of its move from Abandoned to Accepted, and not []".

6. Show that messages, names and that one check are all that changed, and that no message names a record of the system:

       said() { sed -E 's/"[^"]*"$/""/; s/^( *test )"[^"]*"/\1""/'; }
       for f in $(git diff --name-only); do diff <(git show HEAD:$f | said) <(said <$f); done
       git diff -U0 | grep -cE '^\+.*"$'
       git diff -U0 | grep -E '^[-+] +test "'
       git diff -U0 | grep -E '^[-+] *#'
       cited() {
         for f in $(git ls-files '*_test.exs'); do
           ids=$(sed -nE 's/^ *# ([A-Z]+-[0-9]+)[ :].*/\1/p' $f | sort -u | paste -sd'|')
           [ -z "$ids" ] || grep -HnE '(^ +|, )".*\b('"$ids"')\b.*"$' $f | grep -v ' test "'
         done
       }
       cited
       (cd $P/before && cited) | wc -l

   The first gives the check of status_move_test.exs alone. The second gives 36, the third the 6 names before and after, and the fourth nothing, no citation being added or gone. cited gives each message that names a record a comment of its file cites: none here, and 19 in before.

7. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `own_network mix test` from recs_db/, 416 tests, 0 failures, and from service/, about 10 minutes, 839 tests, 0 failures. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
8. `git status --short` names the 14 files of step 2 alone, and no file of service/lib/, service/priv/ or recs_db/lib/. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 14 files changed, 45 insertions(+), 44 deletions(-), with this message above the attribution lines your session gives you:

       service, recs_db: 36 check messages and 6 test names say what is asserted

       A message says what was refused, and no longer by which business rule, or
       what is asserted of the case it named alone; the record it rests on is
       cited above it. The check of a move out of an abandoned record shows its
       message when it fails, with the value it got. No assertion says less, and
       no test is added or removed.

       ADR-182 §Decision: A comment in code or a test is a citation and nothing else
