---
carried-out: d2fe48cb2d052410fed2d4a4d129d18d15200932
---
Every command is run in bash from the root of a worktree with the branch trf-2027-01-01-migration-over in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T01:12:44.056968729Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives. The first run, in step 2, compiles for some minutes.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(command ls --color=never -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() { said=$P/out/$1; part=$2; shift 2; (cd $part && own_network nice mix test "$@" >$said 2>&1); grep -E '^ +[0-9]+\) test|tests, ' $said; }
       near="test/recs_service/ordering_test.exs test/recs_service/change_test.exs test/recs_service/edge_moves_test.exs test/recs_service/store_check_test.exs test/recs_service/start_test.exs test/recs_service/former_id_test.exs test/recs_service/proposals_test.exs test/recs_service/reads_test.exs test/recs_service/check_copy_test.exs test/recs_service/relate_process_test.exs test/rules"

2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `IO-231: A handle or an identifier in a file` and `BR-309: A file or object not wholly in its form is refused whole`, a file that names a record by an identifier with a date is refused at its line, in each edge, in the text, and in a retirement, a move and a record of a revision file; the service finds such a name out of its form at each place a change gives one, as `IO-230: A proposal as sent to the service` and `IO-191: A revision as sent to the service` do.
   - For `DD-63: Identifier`, the order of identifiers is by prefix and number alone. The tests of that order in the service's reads hold numbered identifiers, and lose none of their checks.
   - For `UI-158: The reply the service gives when a start fails`, a records store in the earlier shape is refused in words that name nothing gone.
   - The test of the rule's table gives the table it expects, for `BR-308: A record has edges only to its category and those it points to`, where it took it from the migration.
   - with_store, which the migration and the tests alone used, is the tests' own, in test/support/relate_case.ex.

   `(. $P/env.sh; tests red service $near)` lists 6 tests that fail and ends `509 tests, 6 failures`; `(. $P/env.sh; tests red-db recs_db)` lists 3 and ends `466 tests, 3 failures (11 excluded)`.

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index bfd1a959..9c639657 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -605,6 +605,25 @@ defmodule RecsDb.ProposalFileTest do
            assert {:error, "#{p}:2: quote is no identifier"} == ProposalFile.read_revision(p)
          end
        
       +  # IO-231: A handle or an identifier in a file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  test "a retirement, a move or a replaced record named by a dated identifier is refused at its line" do
       +    proposal = fn item -> "#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n\n#{item}" end
       +    move = fn id, moved -> "* Move #{id} Lend a book\n:PROPERTIES:\n:CITES: #{moved}\n:END:\n" end
       +
       +    for {item, line, fault} <- [
       +          {"* Retire UL-20261015-jvrn Term\nGone.\n", 10, "UL-20261015-jvrn is no identifier"},
       +          {move.("UC-20261205-h9yd", "EX-3 §1 to ?q"), 10, "UC-20261205-h9yd is no identifier"},
       +          {move.("UC-1", "EX-20261205-h9yd §1 to ?q"), 12, "EX-20261205-h9yd is no handle and no identifier"}
       +        ] do
       +      p = file(proposal.(item))
       +      assert {:error, "#{p}:#{line}: #{fault}"} == ProposalFile.read(p)
       +    end
       +
       +    p = file("#+REVISES: TRF-7\n\n* UL-20261015-jvrn Term\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
       +    assert {:error, "#{p}:3: UL-20261015-jvrn is no handle and no identifier"} == ProposalFile.read_revision(p)
       +  end
       +
          test "a removal of a name that is no identifier is refused at its line" do
            p = file("#+REVISES: TRF-7\n\n* Remove ?x\n")
            assert {:error, "#{p}:3: ?x is no identifier"} == ProposalFile.read_revision(p)
       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index 751092e7..653b997d 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -257,9 +257,21 @@ defmodule RecsDb.RecordInFileTest do
                     RecordInFile.check_handles(rs, "f.org")
          end
        
       -  test "a handle in an edge is read as the text reads it" do
       -    rs = records("* ?e E\n:PROPERTIES:\n:KIND: UL\n:USES: x?quote\n:END:\ny\n")
       -    assert :ok = RecordInFile.check_handles(rs, "f.org")
       +  # IO-231: A handle or an identifier in a file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  test "a name in an edge that is no handle and no identifier is refused at its line, and is not read as the handle it holds" do
       +    for {edge, name} <- [{":USES: x?quote", "x?quote"}, {":CITES: EX-2; UL-20261015-jvrn §1 from 2", "UL-20261015-jvrn"}, {":CALLS: ?Loan", "?Loan"}, {":BELONGS_TO: bc-1", "bc-1"}] do
       +      assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n#{edge}\n:END:\ny\n") == "f.org:4: #{name} is no handle and no identifier"
       +    end
       +
       +    assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n:SUPERSEDES: EX-3, EX-20261015-jvrn\n:END:\ny\n") == "f.org:4: EX-20261015-jvrn is no identifier"
       +  end
       +
       +  # IO-225: An edge in a record's text
       +  # IO-231: A handle or an identifier in a file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  test "an edge in the text that names a record by a dated identifier is refused at its line" do
       +    assert refused("* ?e E\n:PROPERTIES:\n:KIND: UL\n:END:\ny\nAs [[UL-20261015-jvrn §1]] says.\n") == "f.org:6: [[UL-20261015-jvrn §1]] is no edge recs-db reads"
          end
        
          # IO-229: A record in a file
       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index 435e0d5a..2b0aedcd 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -260,8 +260,30 @@ defmodule RecsService.ChangeTest do
          # IO-201: A handle or an identifier in a file
          # IO-197: The service's answer to a record change
          test "a revision's successor that is neither an identifier nor a handle is malformed" do
       -    assert {:malformed, [%{at: "change.moves[0].successor"}]} =
       -             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => "uc-3"})]})
       +    for successor <- ["uc-3", "UC-20261205-h9yd"] do
       +      assert {:malformed, [%{at: "change.moves[0].successor"}]} =
       +               Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => successor})]})
       +    end
       +  end
       +
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-231: A handle or an identifier in a file
       +  # IO-230: A proposal as sent to the service
       +  # IO-191: A revision as sent to the service
       +  # IO-197: The service's answer to a record change
       +  test "a name that is no identifier, and in an edge no handle either, is malformed at each place a change names a record" do
       +    proposing = fn change -> Change.parse_op(Map.merge(%{"op" => "propose", "title" => "T", "source" => "?q"}, change)) end
       +    revising = fn change -> Change.parse_op(Map.merge(%{"op" => "revise", "proposal" => "TRF-2"}, change)) end
       +    drafted = fn overrides -> proposing.(%{"records" => [Map.merge(draft("?q"), overrides)]}) end
       +
       +    for name <- ["UL-20261015-jvrn", "ul-3"] do
       +      assert {:malformed, [%{at: "change.records[0].cites[0].to"}]} = drafted.(%{"cites" => [%{"to" => name}]})
       +      assert {:malformed, [%{at: "change.records[0].supersedes[1]"}]} = drafted.(%{"supersedes" => ["UL-1", name]})
       +      assert {:malformed, [%{at: "change.retires[0].id"}]} = proposing.(%{"source" => name, "retires" => [%{"id" => name, "reason" => "Gone."}]})
       +      assert {:malformed, [%{at: "change.retires[0].id"}]} = revising.(%{"retires" => [%{"id" => name, "reason" => "Gone."}]})
       +      assert {:malformed, [%{at: "change.remove[0]"}]} = revising.(%{"remove" => [name]})
       +      assert {:malformed, [%{at: "change.records[0].id"}]} = revising.(%{"records" => [draft(nil) |> Map.delete("handle") |> Map.put("id", name)]})
       +    end
          end
        
          # BR-309: A file or object not wholly in its form is refused whole
       diff --git a/service/test/recs_service/check_copy_test.exs b/service/test/recs_service/check_copy_test.exs
       index a45cc434..938b7ad9 100644
       --- a/service/test/recs_service/check_copy_test.exs
       +++ b/service/test/recs_service/check_copy_test.exs
       @@ -3,7 +3,7 @@ defmodule RecsService.CheckCopyTest do
        
          import Plug.Test
        
       -  alias RecsService.{CheckCopy, Config, RelateProcess, Web, Writer}
       +  alias RecsService.{CheckCopy, Config, Web, Writer}
        
          @lock_files [".cypherlite.lock", "wal/.cypherlite.lock"]
          @held_files @lock_files ++ [".cypherlite.writer", "wal/.cypherlite.writer"]
       @@ -23,7 +23,7 @@ defmodule RecsService.CheckCopyTest do
        
          defp write_into!(copy, title) do
            {:ok, _} =
       -      RelateProcess.with_store(copy, fn conn ->
       +      with_store(copy, fn conn ->
                {:ok, writer} = Writer.start_link(conn: conn, name: nil)
        
                try do
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index eeb3b91f..bd94d6ef 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -514,10 +514,10 @@ defmodule RecsService.EdgeMovesTest do
        
          # BR-316: A file or object is read in any case or order only where this rule says
          # IO-201: A handle or an identifier in a file
       -  test "brackets gives the record a bracket names by a handle in the form a file gives it or by either form of identifier, and no other" do
       +  test "brackets gives the record a bracket names by a handle in the form a file gives it or by an identifier, and no other" do
            text = "[[?expiry]] [[EX-20261203-tjhx]] [[ex-5]] [[?Expiry]] [[EXAMPL-5]] [[EX-20261203-TJHX]] [[EX-12]]\n"
            record = %{"id" => "X-1", "text" => text, "sections" => []}
       -    assert ["?expiry", "EX-20261203-tjhx", "EX-12"] == record |> EdgeMoves.brackets() |> Enum.map(& &1["cited"]) |> Enum.uniq()
       +    assert ["?expiry", "EX-12"] == record |> EdgeMoves.brackets() |> Enum.map(& &1["cited"]) |> Enum.uniq()
          end
        
          # BR-307 §5: A proposed record's text cites only records it has an edge to
       diff --git a/service/test/recs_service/former_id_test.exs b/service/test/recs_service/former_id_test.exs
       index 84df801f..6a2d91da 100644
       --- a/service/test/recs_service/former_id_test.exs
       +++ b/service/test/recs_service/former_id_test.exs
       @@ -23,6 +23,7 @@ defmodule RecsService.FormerIdTest do
            :ok
          end
        
       +  # UI-185 §5: The reply that shows a record
          test "show of an old identifier answers for the renumbered record, saying so", ctx do
            assert {200, %{"record" => %{"id" => "UL-1"}, "renumbered_from" => "UL-20261015-jvrn"}} = get(ctx, "/records/UL-20261015-jvrn")
          end
       @@ -35,6 +36,7 @@ defmodule RecsService.FormerIdTest do
            assert [%{"id" => "UL-1"} | _] = Reads.search(c, "UL-20261015-jvrn", all: true)
          end
        
       +  # UI-185 §5: The reply that shows a record
          test "show of a current identifier carries no renumbered_from", ctx do
            {200, body} = get(ctx, "/records/UL-1")
            refute Map.has_key?(body, "renumbered_from")
       diff --git a/service/test/recs_service/ordering_test.exs b/service/test/recs_service/ordering_test.exs
       index 3d287b9e..6200793c 100644
       --- a/service/test/recs_service/ordering_test.exs
       +++ b/service/test/recs_service/ordering_test.exs
       @@ -3,12 +3,9 @@ defmodule RecsService.OrderingTest do
        
          alias RecsService.{Ordering, Reads, Relate, Rules}
        
       -  test "key of a dated identifier is the place of its prefix, its prefix, its number and its suffix" do
       -    assert Ordering.key("UC-20261205-h9yd") == {2, "UC", 20261205, "h9yd"}
       -  end
       -
       -  test "key of an undated identifier is the place of its prefix, its prefix, its number and an empty suffix" do
       -    assert Ordering.key("EX-12") == {13, "EX", 12, ""}
       +  # DD-63: Identifier
       +  test "key of an identifier is the place of its prefix, its prefix and its number" do
       +    assert Ordering.key("EX-12") == {13, "EX", 12}
          end
        
          @ordered ~w(BC-2 UL-1 UC-10 BR-9 BR-10 UI-3 SG-4 IO-5 DD-6 ADR-7 PERF-1)
       @@ -27,38 +24,38 @@ defmodule RecsService.OrderingTest do
                   "a query sorts identifiers of the ten categories by prefix, BC first and PERF last, then by number"
          end
        
       -  test "identifiers of any other prefix come after PERF, and dated ones by their suffix", %{conn: c} do
       -    ordered = ~w(PERF-2 F-1 F-2 UW-1 MSG-1 EX-2 TRF-1 TRF-20261205-aaaa TRF-20261205-bbbb)
       -    shuffled = ~w(TRF-20261205-bbbb EX-2 MSG-1 F-2 TRF-1 UW-1 TRF-20261205-aaaa PERF-2 F-1)
       +  test "identifiers of any other prefix come after PERF", %{conn: c} do
       +    ordered = ~w(PERF-2 F-1 F-2 UW-1 MSG-1 EX-2 TRF-1 TRF-20)
       +    shuffled = ~w(TRF-20 EX-2 MSG-1 F-2 TRF-1 UW-1 PERF-2 F-1)
        
            assert Enum.sort_by(shuffled, &Ordering.key/1) == ordered,
       -           "the key sorts F, UW and MSG after PERF, then any other prefix, and dated identifiers by their suffix"
       +           "the key sorts F, UW and MSG after PERF, then any other prefix, each by its number"
        
            assert queried(c, shuffled) == ordered,
       -           "a query sorts F, UW and MSG after PERF, then any other prefix, and dated identifiers by their suffix"
       +           "a query sorts F, UW and MSG after PERF, then any other prefix, each by its number"
          end
        
       -  test "uses lists the citing dated identifiers in order", %{conn: c} do
       -    for id <- ["UL-20261205-aaaa", "UL-20261205-cccc", "UL-20261205-bbbb"],
       +  test "uses lists the citing records in the order of their identifiers", %{conn: c} do
       +    for id <- ["UL-9", "UL-11", "UL-10"],
                do: seed_chain(c, id, ["Proposed", "Accepted"])
        
       -    for s <- ["UL-20261205-cccc", "UL-20261205-bbbb"],
       +    for s <- ["UL-11", "UL-10"],
                do:
                  rows!(
                    c,
       -            "MATCH (a:Record {id: $s}), (b:Record {id: 'UL-20261205-aaaa'}) CREATE (a)-[:USES]->(b)",
       +            "MATCH (a:Record {id: $s}), (b:Record {id: 'UL-9'}) CREATE (a)-[:USES]->(b)",
                    %{"s" => s}
                  )
        
       -    assert Enum.map(Reads.uses(c, "UL-20261205-aaaa", all: true), & &1["from"]) ==
       -             ["UL-20261205-bbbb", "UL-20261205-cccc"]
       +    assert Enum.map(Reads.uses(c, "UL-9", all: true), & &1["from"]) ==
       +             ["UL-10", "UL-11"]
          end
        
       -  test "a projection orders dated identifiers of one kind and date by suffix", %{conn: c} do
       -    for id <- ["UL-20261205-bbbb", "UL-20261205-aaaa"], do: seed_chain(c, id, ["Proposed", "Accepted"])
       +  test "a projection lists its records in the order of their identifiers", %{conn: c} do
       +    for id <- ["UL-10", "UL-9"], do: seed_chain(c, id, ["Proposed", "Accepted"])
        
            assert Enum.map(Reads.projection(c, "UL", all: true), & &1["id"]) ==
       -             ["UL-20261205-aaaa", "UL-20261205-bbbb"]
       +             ["UL-9", "UL-10"]
          end
        
          test "no write rule's file orders by an identifier but as Ordering does" do
       diff --git a/service/test/recs_service/proposals_test.exs b/service/test/recs_service/proposals_test.exs
       index 34ebafbe..342488f7 100644
       --- a/service/test/recs_service/proposals_test.exs
       +++ b/service/test/recs_service/proposals_test.exs
       @@ -83,12 +83,12 @@ defmodule RecsService.ProposalsTest do
            standing_adr!(c)
        
            assert {:ok, %{proposal: "TRF-1"}} =
       -             propose(w, [], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], title: "Stop serving over HTTP")
       +             propose(w, [], retires: [%{"id" => "ADR-11", "reason" => "No longer holds."}], title: "Stop serving over HTTP")
        
            assert [%{"reason" => "No longer holds."}] =
       -             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->(:Record {id: 'ADR-20261015-aaaa'}) RETURN e.reason AS reason")
       +             rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->(:Record {id: 'ADR-11'}) RETURN e.reason AS reason")
        
       -    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
       +    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-11")
          end
        
          # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
       @@ -104,8 +104,8 @@ defmodule RecsService.ProposalsTest do
            do: rows!(c, "MATCH (n {id: $id})-[:STATUS_CHANGE]->(s) RETURN s.status AS status, toString(s.at) AS at ORDER BY s.at", %{"id" => id})
        
          defp standing_adr!(c) do
       -    seed_record(c, "ADR-20261015-aaaa", "ADR", 1)
       -    seed_status(c, "ADR-20261015-aaaa", "Accepted", 2)
       +    seed_record(c, "ADR-11", "ADR", 1)
       +    seed_status(c, "ADR-11", "Accepted", 2)
          end
        
          # BR-202 §1: A proposal is accepted or abandoned once
       @@ -126,9 +126,9 @@ defmodule RecsService.ProposalsTest do
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "agreeing supersedes what the proposal's records supersede", %{writer: w, conn: c} do
            standing_adr!(c)
       -    {:ok, _} = propose(w, [draft("ADR", "?n", %{"supersedes" => ["ADR-20261015-aaaa"]}) | use_case_leading_to([draft("ADR", "?n")])])
       +    {:ok, _} = propose(w, [draft("ADR", "?n", %{"supersedes" => ["ADR-11"]}) | use_case_leading_to([draft("ADR", "?n")])])
            {:ok, %{version: v}} = agree(w, "TRF-1")
       -    assert %{"status" => "Superseded", "at" => at} = List.last(statuses(c, "ADR-20261015-aaaa"))
       +    assert %{"status" => "Superseded", "at" => at} = List.last(statuses(c, "ADR-11"))
            assert RecsService.Stamp.nine(at) == v
          end
        
       @@ -136,9 +136,9 @@ defmodule RecsService.ProposalsTest do
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "agreeing retires what the proposal retires, with the reason", %{writer: w, conn: c} do
            standing_adr!(c)
       -    {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], title: "Stop it")
       +    {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-11", "reason" => "No longer holds."}], title: "Stop it")
            {:ok, _} = agree(w, "TRF-1")
       -    assert {:ok, %{status: "Retired", history: history}} = Reads.show(c, "ADR-20261015-aaaa")
       +    assert {:ok, %{status: "Retired", history: history}} = Reads.show(c, "ADR-11")
            # UI-181 §2: The reply that shows a record
            assert %{"status" => "Retired", "reason" => "No longer holds."} = List.last(history)
          end
       @@ -155,11 +155,11 @@ defmodule RecsService.ProposalsTest do
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "abandoning marks the proposal and every record it proposes Abandoned, and a retired record still stands", %{writer: w, conn: c} do
            standing_adr!(c)
       -    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
       +    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-11", "reason" => "Gone."}])
            assert {:ok, %{proposal: "TRF-1", abandoned: [%{"id" => "UL-1", "title" => "Title of ?a"}, %{"id" => "UC-1", "title" => "Title of ?use-case"}]}} = abandon(w, "TRF-1")
            assert %{"status" => "Abandoned"} = List.last(statuses(c, "TRF-1"))
            assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "UL-1")
       -    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
       +    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-11")
          end
        
          # BR-213: An abandoned record keeps its text and its identifier
       @@ -216,20 +216,20 @@ defmodule RecsService.ProposalsTest do
          test "a revision adds or rewords a retirement, on one edge", %{writer: w, conn: c} do
            standing_adr!(c)
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
       -    {:ok, _} = revise(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "First."}]})
       -    {:ok, _} = revise(w, "TRF-1", %{"retires" => [%{"id" => "ADR-20261015-aaaa", "reason" => "Second."}]})
       +    {:ok, _} = revise(w, "TRF-1", %{"retires" => [%{"id" => "ADR-11", "reason" => "First."}]})
       +    {:ok, _} = revise(w, "TRF-1", %{"retires" => [%{"id" => "ADR-11", "reason" => "Second."}]})
            assert [%{"reason" => "Second."}] = rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e.reason AS reason")
          end
        
          # IO-203: A revision file
          test "a retirement a revision removes leaves the record standing, with no edge", %{writer: w, conn: c} do
            standing_adr!(c)
       -    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
       -    {:ok, _} = revise(w, "TRF-1", %{"remove" => ["ADR-20261015-aaaa"]})
       +    {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-11", "reason" => "Gone."}])
       +    {:ok, _} = revise(w, "TRF-1", %{"remove" => ["ADR-11"]})
            assert [] == rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e")
            {:ok, _} = agree(w, "TRF-1")
            # BR-303 §3: A record a revision removes from its proposal is abandoned
       -    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
       +    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-11")
          end
        
          # IO-203: A revision file
       diff --git a/service/test/recs_service/relate_process_test.exs b/service/test/recs_service/relate_process_test.exs
       index 6a509411..4bbfcff4 100644
       --- a/service/test/recs_service/relate_process_test.exs
       +++ b/service/test/recs_service/relate_process_test.exs
       @@ -118,7 +118,7 @@ defmodule RecsService.RelateProcessTest do
              stop.(relate_serve!(script, store))
        
              assert gone?.(store), "no relate serve holds the records store #{said}"
       -      assert {:ok, :ok} = RecsService.RelateProcess.with_store(store, fn _ -> :ok end), "the records store opens #{said}"
       +      assert {:ok, :ok} = with_store(store, fn _ -> :ok end), "the records store opens #{said}"
            end
          end
        
       diff --git a/service/test/recs_service/start_copy_test.exs b/service/test/recs_service/start_copy_test.exs
       index 182e7e02..e08b5759 100644
       --- a/service/test/recs_service/start_copy_test.exs
       +++ b/service/test/recs_service/start_copy_test.exs
       @@ -31,7 +31,7 @@ defmodule RecsService.StartCopyTest do
          # BR-315 §1: A proposed record's text cites a record with no words of its own
          defp write_rules!(store, titles) do
            {:ok, ids} =
       -      RelateProcess.with_store(store, fn conn ->
       +      with_store(store, fn conn ->
                {:ok, writer} = Writer.start_link(conn: conn, name: nil)
        
                try do
       @@ -106,7 +106,7 @@ defmodule RecsService.StartCopyTest do
            [
              @did_not_start <>
                copy <>
       -        ": the store holds sections in the earlier shape (label :Part); stop the service and run `mix recs.migrate_sections --store <path>`"
       +        ": the store holds sections in the earlier shape (label :Part), which this release does not read"
            ]
          end
        
       @@ -138,7 +138,7 @@ defmodule RecsService.StartCopyTest do
        
          defp store_with_part_node!(title) do
            store = store_with!([title])
       -    {:ok, _} = RelateProcess.with_store(store, fn conn -> rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})") end)
       +    {:ok, _} = with_store(store, fn conn -> rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})") end)
            store
          end
        
       @@ -341,7 +341,7 @@ defmodule RecsService.StartCopyTest do
        
          defp rule_id(store) do
            {:ok, id} =
       -      RelateProcess.with_store(store, fn conn ->
       +      with_store(store, fn conn ->
                [%{"id" => id}] = rows!(conn, "MATCH (r:Record:BR) RETURN r.id AS id")
                id
              end)
       @@ -435,7 +435,7 @@ defmodule RecsService.StartCopyTest do
            store = store_as_copied!(base)
            {folder, copy} = worktree!(base)
        
       -    {:ok, [line]} = RelateProcess.with_store(store, fn _conn -> refused_lines(run_service(%{"RECS_STORE" => store}, folder)) end)
       +    {:ok, [line]} = with_store(store, fn _conn -> refused_lines(run_service(%{"RECS_STORE" => store}, folder)) end)
        
            assert String.starts_with?(line, @did_not_start <> "storage locked: ")
            refute File.exists?(Path.join(copy, ".cypherlite.lock")), "the copy holds no lock file"
       @@ -780,7 +780,7 @@ defmodule RecsService.StartCopyTest do
          test "a records store of data files whose manifest.json, written after, names none, is refused" do
            refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
              take_names!(store)
       -      {:ok, :ok} = RelateProcess.with_store(store, fn _ -> :ok end)
       +      {:ok, :ok} = with_store(store, fn _ -> :ok end)
              {store, store}
            end)
          end
       @@ -953,7 +953,7 @@ defmodule RecsService.StartCopyTest do
            empty_store = store_with!([])
        
            named_none = take_names!(store_as_copied!(base))
       -    {:ok, :ok} = RelateProcess.with_store(named_none, fn _ -> :ok end)
       +    {:ok, :ok} = with_store(named_none, fn _ -> :ok end)
        
            cases = [
              {"data files its manifest.json does not name", named_none, nil, &unnamed_line/1},
       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 6a31f920..882e6fc5 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -147,7 +147,7 @@ defmodule RecsService.StartTest do
        
            assert assert_refused(run_service(%{"RECS_STORE" => store})) ==
                     @did_not_start <>
       -               "the store holds sections in the earlier shape (label :Part); stop the service and run `mix recs.migrate_sections --store <path>`"
       +               "the store holds sections in the earlier shape (label :Part), which this release does not read"
        
            relate =
              start_supervised!(
       diff --git a/service/test/recs_service/store_check_test.exs b/service/test/recs_service/store_check_test.exs
       index 7f8c8085..13ffc122 100644
       --- a/service/test/recs_service/store_check_test.exs
       +++ b/service/test/recs_service/store_check_test.exs
       @@ -7,8 +7,8 @@ defmodule RecsService.StoreCheckTest do
            rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})")
        
            assert {:error, message} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
       -    assert message =~ "earlier shape"
       -    assert message =~ "mix recs.migrate_sections --store"
       +    # UI-158: The reply the service gives when a start fails
       +    assert message == "the store holds sections in the earlier shape (label :Part), which this release does not read"
            # UC-308 §i2: Start the records service
            assert [%{"n" => 1}] = rows!(conn, "MATCH (p:Part) RETURN count(p) AS n")
          end
       diff --git a/service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs b/service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs
       index 9467d8fb..6651d96c 100644
       --- a/service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs
       +++ b/service/test/rules/a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to_test.exs
       @@ -39,7 +39,7 @@ defmodule RecsService.Rules.ARecordHasEdgesOnlyToItsOwnCategoryAndTheCategoriesI
          end
        
          # BR-308: A record has edges only to its category and those it points to
       -  test "the rule's table is the migration's table" do
       +  test "the rule's table gives each category the categories it points to" do
            source = File.read!(Path.join(RecsService.Rules.dir(), @rule <> ".cypher"))
            [_, body] = Regex.run(~r/\{(UC: .*?BC: \[\])\} AS points_to/s, source)
        
       @@ -48,7 +48,18 @@ defmodule RecsService.Rules.ARecordHasEdgesOnlyToItsOwnCategoryAndTheCategoriesI
                {kind, list |> String.split(~r/[^A-Z]+/, trim: true)}
              end)
        
       -    assert table == RecsService.Migration.points_to()
       +    assert table == %{
       +             "UC" => ~w(UI BR PERF IO DD ADR UL),
       +             "UI" => ~w(SG IO DD ADR UL),
       +             "BR" => ~w(UI IO DD ADR UL),
       +             "IO" => ~w(DD ADR UL),
       +             "DD" => ~w(ADR UL),
       +             "SG" => ~w(UL),
       +             "PERF" => ~w(UL),
       +             "ADR" => ~w(UL),
       +             "UL" => ~w(BC),
       +             "BC" => []
       +           }
          end
        
          test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index 80e0bd80..21d3cdb0 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -27,6 +27,13 @@ defmodule RecsService.RelateCase do
            %{conn: conn, writer: writer, relate: relate, store: store}
          end
        
       +  def with_store(store, fun) do
       +    RecsService.RelateProcess.while_held(store, fn conn ->
       +      :ok = RecsService.Schema.ensure(conn)
       +      fun.(conn)
       +    end)
       +  end
       +
          def make_folder!(name) do
            dir = Path.join(System.tmp_dir!(), "#{name}-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}")
            on_exit(fn -> File.rm_rf(dir) end)

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`. Then the migration's files, which ADR-223's retirement has removed: `git rm -q service/lib/recs_service/migration.ex service/lib/recs_service/section_migration.ex service/lib/mix/tasks/recs.migrate.ex service/lib/mix/tasks/recs.migrate_sections.ex service/test/mix/tasks/recs.migrate_test.exs service/test/mix/tasks/recs.migrate_sections_test.exs service/test/recs_service/migration_plan_test.exs service/test/recs_service/migration_run_test.exs service/test/recs_service/section_migration_test.exs service/test/support/migration_store.ex`. Their 102 tests test that code alone; by `BR-238: A test is removed or loosened only where a record it cites was withdrawn` they may go, as ADR-223 is withdrawn.
   - In recs-db, a name that is neither a handle nor an identifier, as `IO-231: A handle or an identifier in a file` gives them, is refused at its line, by name_fault/1 and identifier_fault/1, wherever `IO-224: A proposal file`, `IO-203: A revision file` and `IO-229: A record in a file` have one.
   - In the service, change.ex and edge_moves.ex take an identifier in that one form; change.ex asks it of each name a change gives, by need_identifier/4 and need_name/4, where it asked it of a move alone; and ordering.ex orders by prefix and number, for `DD-63: Identifier`.
   - In store_check.ex, the line says what is so, and no longer names the mix task.
   - with_store/2 goes from relate_process.ex, and EdgeMoves.blocks/1 and Moves.make/4 are private: nothing else calls them now.
   - resolve/2 in reads.ex, its index in schema.ex and the search by an identifier a record had stay, for `UI-185 §5: The reply that shows a record`.

   `(. $P/env.sh; tests green service $near)` says `509 tests, 0 failures`, and `(. $P/env.sh; tests green-db recs_db)` says `466 tests, 0 failures (11 excluded)`. `grep -nE 'unused|undefined' $P/out/green` says nothing. `git grep -niE 'RecsService\.(Section)?Migration|MigrationStore|recs\.migrate|with_store' -- service/lib recs_db` says nothing.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index 1d59769e..fafacf9b 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -868,7 +868,7 @@ defmodule RecsDb.CLI do
          @words ~w(reason says title)
        
          # IO-201: A handle or an identifier in a file
       -  @named ~r/\A[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4})\z/
       +  @named ~r/\A[A-Z]{1,4}-\d+\z/
        
          # BR-278: recs-db points the service's refusal at the named record's heading
          # IO-197 §refused: The service's answer to a record change
       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index af9ad476..fb755025 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -205,18 +205,29 @@ defmodule RecsDb.ProposalFile do
            end
          end
        
       -  defp item(%{heading: "* Retire " <> rest} = c, _op), do: retirement(c, rest)
       +  defp item(%{heading: "* Retire " <> rest} = c, _op), do: unnamed(c, rest) || retirement(c, rest)
        
       -  defp item(%{heading: "* Move " <> rest} = c, _op), do: move(c, rest)
       +  defp item(%{heading: "* Move " <> rest} = c, _op), do: unnamed(c, rest) || move(c, rest)
        
          defp item(c, op) do
            with {:ok, r} <- RecordInFile.read_fault(c) do
       -      if op == :propose and not RecordInFile.handle?(r.name),
       -        do: {:error, {r.line, "a record of a proposal file is headed by a handle"}},
       -        else: {:ok, {:record, r}}
       +      named = RecordInFile.name_fault(r.name)
       +
       +      cond do
       +        op == :propose and not RecordInFile.handle?(r.name) -> {:error, {r.line, "a record of a proposal file is headed by a handle"}}
       +        named -> {:error, {r.line, named}}
       +        true -> {:ok, {:record, r}}
       +      end
            end
          end
        
       +  # IO-224: A proposal file
       +  # IO-231: A handle or an identifier in a file
       +  defp unnamed(%{at: at}, rest) do
       +    fault = rest |> String.split(" ", parts: 2) |> hd() |> RecordInFile.identifier_fault()
       +    if fault, do: {:error, {at + 1, fault}}
       +  end
       +
          defp retirement(%{at: at, lines: lines}, rest) do
            [id | title] = String.split(rest, " ", parts: 2)
        
       @@ -256,10 +267,12 @@ defmodule RecsDb.ProposalFile do
              with [_, name, value] <- Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line),
                   rel = String.upcase(name),
                   true <- rel in @moved || {:not_moved, rel},
       -           {:ok, moves} <- moved(value, id, rel) do
       +           {:ok, moves} <- moved(value, id, rel),
       +           nil <- Enum.find_value(moves, &(RecordInFile.name_fault(&1["edge"]["to"]) || RecordInFile.name_fault(&1["successor"]))) do
                {:cont, {:ok, acc ++ Enum.map(moves, &Map.put(&1, :line, i + 1))}}
              else
                {:not_moved, rel} -> {:halt, {:error, {i + 1, "#{rel} is no edge a move moves"}}}
       +        fault when is_binary(fault) -> {:halt, {:error, {i + 1, fault}}}
                _ -> {:halt, {:error, {i + 1, "this line is no move of an edge"}}}
              end
            end)
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index 53cf4c6a..40c93393 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -5,11 +5,17 @@ defmodule RecsDb.RecordInFile do
        
          @rels ~w(CITES USES CALLS IMPORTS)
          @handle ~r/^\?[a-z0-9-]+$/
       -  @identifier ~r/^[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4})$/
       +  @identifier ~r/^[A-Z]{1,4}-\d+$/
        
          def handle?(name), do: name =~ @handle
          def identifier?(name), do: name =~ @identifier
        
       +  # IO-231: A handle or an identifier in a file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-125: The reply recs-db gives when it refuses a file
       +  def name_fault(name), do: if(not handle?(name) and not identifier?(name), do: "#{name} is no handle and no identifier")
       +  def identifier_fault(name), do: if(not identifier?(name), do: "#{name} is no identifier")
       +
          # BR-201: recs-db reads no line of a block as a heading, edge or section
          # BR-309 §2: A file or object not wholly in its form is refused whole
          def split(lines, path) do
       @@ -254,11 +260,12 @@ defmodule RecsDb.RecordInFile do
        
          defp cites(edges) do
            Enum.reduce_while(edges, {:ok, [], []}, fn
       -      %{name: "SUPERSEDES", value: v}, {:ok, c, _} ->
       -        {:cont, {:ok, c, String.split(v, ", ")}}
       +      %{name: "SUPERSEDES", value: v, line: line}, {:ok, c, _} ->
       +        named = String.split(v, ", ")
       +        in_form(Enum.find_value(named, &identifier_fault/1), line, {:ok, c, named})
        
       -      %{name: "BELONGS_TO", value: v}, {:ok, c, s} ->
       -        {:cont, {:ok, c ++ [%{"to" => v, "rel" => "BELONGS_TO"}], s}}
       +      %{name: "BELONGS_TO", value: v, line: line}, {:ok, c, s} ->
       +        in_form(name_fault(v), line, {:ok, c ++ [%{"to" => v, "rel" => "BELONGS_TO"}], s})
        
              %{name: rel, value: v, line: line}, {:ok, c, s} when rel in @rels ->
                v
       @@ -267,7 +274,7 @@ defmodule RecsDb.RecordInFile do
                |> then(fn list ->
                  if :error in list,
                    do: {:halt, {:error, {line, "#{rel} holds a citation recs-db cannot read"}}},
       -            else: {:cont, {:ok, c ++ Enum.map(list, fn {:ok, ci} -> Map.put(ci, "rel", rel) end), s}}
       +            else: in_form(Enum.find_value(list, fn {:ok, ci} -> name_fault(ci["to"]) end), line, {:ok, c ++ Enum.map(list, fn {:ok, ci} -> Map.put(ci, "rel", rel) end), s})
                end)
        
              _, acc ->
       @@ -275,6 +282,9 @@ defmodule RecsDb.RecordInFile do
            end)
          end
        
       +  defp in_form(nil, _line, read), do: {:cont, read}
       +  defp in_form(fault, line, _read), do: {:halt, {:error, {line, fault}}}
       +
          defp text(lines) do
            lines
            |> Enum.map(&elem(&1, 0))
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index a0874637..98c95357 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -41,7 +41,7 @@ defmodule RecsDb.RecordText do
          @ui_condition ~r/^(\d+)\. (.+)$/u
          @uses_edge ~r/\[\[[^\s\[\]§]+\]\[([^\[\]\r\n]+)\]\]/u
          @io_key_edge ~r/\[\[[^\[\]\r\n]+\](?:\[[^\[\]\r\n]+\])?\]/u
       -  @io_name ~r/^(?:\?[a-z0-9-]+|[A-Z]{1,4}-(?:\d+|\d{8}-[a-z0-9]{4}))$/
       +  @io_name ~r/^(?:\?[a-z0-9-]+|[A-Z]{1,4}-\d+)$/
          @io_uses_edge ~r/^\[\[[^\s\[\]§]+\]\[[^\[\]\r\n]+\]\]$/u
          @step ~r/^ *(\d+(?:[a-z]+\d+)*)\. (.*)$/
          @extension ~r/^ *(\d+(?:[a-z]+\d+)*[a-z]+)\. (.*)$/
       diff --git a/service/lib/recs_service/change.ex b/service/lib/recs_service/change.ex
       index 449da73a..84426520 100644
       --- a/service/lib/recs_service/change.ex
       +++ b/service/lib/recs_service/change.ex
       @@ -6,7 +6,8 @@ defmodule RecsService.Change do
          # IO-230: A proposal as sent to the service
          @section_kinds ~w(Step Extension Variation Interest Example Violation Section)
          @rels ~w(CITES USES CALLS IMPORTS BELONGS_TO)
       -  @identifier ~r/^[A-Z]+-(\d+|\d{8}-[0-9a-z]{4})$/
       +  @identifier ~r/^[A-Z]{1,4}-\d+$/
       +  @identifier_form "an identifier is a category's prefix in capitals, - and its number"
          @handle ~r/^\?[a-z0-9-]+$/
        
          def kinds, do: @kinds
       @@ -190,9 +191,15 @@ defmodule RecsService.Change do
            end
          end
        
       -  defp retirement(%{"id" => id, "reason" => reason}, _at)
       -       when is_binary(id) and id != "" and is_binary(reason) and reason != "",
       -       do: {:ok, %{"id" => id, "reason" => reason}}
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-230: A proposal as sent to the service
       +  defp retirement(%{"id" => id, "reason" => reason} = retirement, at)
       +       when is_binary(id) and id != "" and is_binary(reason) and reason != "" do
       +    case need_identifier([], retirement, "id", at) do
       +      [] -> {:ok, %{"id" => id, "reason" => reason}}
       +      errors -> {:error, errors}
       +    end
       +  end
        
          defp retirement(_, at),
            do: {:error, [%{at: at, problem: "a retirement names a record and gives its reason"}]}
       @@ -239,7 +246,7 @@ defmodule RecsService.Change do
              id when is_binary(id) ->
                if id =~ @identifier,
                  do: errors,
       -          else: [%{at: "#{at}.#{key}", problem: "an identifier is a category's prefix in capitals, - and its number"} | errors]
       +          else: [%{at: "#{at}.#{key}", problem: @identifier_form} | errors]
        
              _ ->
                [%{at: "#{at}.#{key}", problem: "an identifier is a non-empty string"} | errors]
       @@ -353,7 +360,11 @@ defmodule RecsService.Change do
        
          defp successor_problem(:revise), do: "the successor is an identifier, or the handle of a record the revision adds"
        
       -  defp removal(id, _at, :revise) when is_binary(id) and id != "", do: {:ok, id}
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-191: A revision as sent to the service
       +  defp removal(id, at, :revise) when is_binary(id) and id != "",
       +    do: if(id =~ @identifier, do: {:ok, id}, else: {:error, [%{at: at, problem: @identifier_form}]})
       +
          defp removal(_, at, :revise), do: {:error, [%{at: at, problem: "an identifier is a non-empty string"}]}
          defp removal(_, at, :propose), do: {:error, [%{at: at, problem: "a new proposal removes nothing"}]}
        
       @@ -366,7 +377,7 @@ defmodule RecsService.Change do
                    else: [%{at: "#{at}.handle", problem: "a handle is a ? and lowercase letters, digits and hyphens"}]
        
                {:revise, nil, id} when is_binary(id) and id != "" ->
       -          []
       +          need_identifier([], record, "id", at)
        
                {:propose, _, _} ->
                  [%{at: "#{at}.handle", problem: "a new record is named by a handle"}]
       @@ -458,6 +469,16 @@ defmodule RecsService.Change do
            end
          end
        
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-230: A proposal as sent to the service
       +  defp need_name(errors, map, key, at) do
       +    with ^errors <- need_string(errors, map, key, at) do
       +      if map[key] =~ @handle or map[key] =~ @identifier,
       +        do: errors,
       +        else: [%{at: "#{at}.#{key}", problem: "an edge names a record by its handle or its identifier"} | errors]
       +    end
       +  end
       +
          defp need_member(errors, map, key, allowed, at) do
            if map[key] in allowed,
              do: errors,
       @@ -551,7 +572,7 @@ defmodule RecsService.Change do
                |> Enum.reduce(errors, fn
                  {cite, i}, acc when is_map(cite) ->
                    cat = "#{at}.cites[#{i}]"
       -            acc = need_string(acc, cite, "to", cat)
       +            acc = need_name(acc, cite, "to", cat)
        
                    acc =
                      if Map.get(cite, "rel", "CITES") in @rels,
       @@ -594,11 +615,15 @@ defmodule RecsService.Change do
            end
          end
        
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-230: A proposal as sent to the service
          defp check_supersedes(errors, record, at) do
            case Map.get(record, "supersedes", []) do
              s when is_list(s) ->
       +        out_of_form = for {id, i} <- Enum.with_index(s), is_binary(id), not (id =~ @identifier), do: %{at: "#{at}.supersedes[#{i}]", problem: @identifier_form}
       +
                if Enum.all?(s, &(is_binary(&1) and &1 != "")),
       -          do: errors,
       +          do: Enum.reverse(out_of_form) ++ errors,
                  else: [%{at: "#{at}.supersedes", problem: "identifiers are non-empty strings"} | errors]
        
              _ ->
       diff --git a/service/lib/recs_service/edge_moves.ex b/service/lib/recs_service/edge_moves.ex
       index 5e58bafe..e23a9f97 100644
       --- a/service/lib/recs_service/edge_moves.ex
       +++ b/service/lib/recs_service/edge_moves.ex
       @@ -15,7 +15,7 @@ defmodule RecsService.EdgeMoves do
          # ADR-169 §Consequences: Hold the write rules in the records service
          @bracket Regex.compile!("\\[\\[(?:(#{@edge_name})(#{@sections})|(#{@edge_name})(#{@sections})\\]\\[(#{@description}))\\]\\]", "u")
          @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
       -  @name ~r/^(\?[a-z0-9-]+|[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4}))$/
       +  @name ~r/^(\?[a-z0-9-]+|[A-Z]{1,4}-\d+)$/
          @described Regex.compile!("^\\[\\[#{@edge_name}\\]\\[(#{@description})\\]\\]$", "u")
        
          # IO-225: An edge in a record's text
       @@ -315,7 +315,7 @@ defmodule RecsService.EdgeMoves do
          defp sections(""), do: []
          defp sections(" §" <> rest), do: String.split(rest, ", §")
        
       -  def blocks(s) do
       +  defp blocks(s) do
            {ranges, open, _} =
              s
              |> String.split("\n")
       diff --git a/service/lib/recs_service/ordering.ex b/service/lib/recs_service/ordering.ex
       index 4686bd60..f4f1d031 100644
       --- a/service/lib/recs_service/ordering.ex
       +++ b/service/lib/recs_service/ordering.ex
       @@ -10,13 +10,12 @@ defmodule RecsService.Ordering do
            prefix = "split(#{expr}, '-')[0]"
            digits = "ltrim(split(#{expr}, '-')[1], '0')"
        
       -    "CASE #{prefix} #{@whens} ELSE #{length(@prefixes)} END, #{prefix}, " <>
       -      "size(#{digits}), #{digits}, coalesce(split(#{expr}, '-')[2], '')"
       +    "CASE #{prefix} #{@whens} ELSE #{length(@prefixes)} END, #{prefix}, size(#{digits}), #{digits}"
          end
        
          # DD-63: Identifier
          def key(id) do
       -    [prefix, number | rest] = String.split(id, "-", parts: 3)
       -    {Map.get(@places, prefix, length(@prefixes)), prefix, String.to_integer(number), List.first(rest, "")}
       +    [prefix, number] = String.split(id, "-")
       +    {Map.get(@places, prefix, length(@prefixes)), prefix, String.to_integer(number)}
          end
        end
       diff --git a/service/lib/recs_service/proposals/moves.ex b/service/lib/recs_service/proposals/moves.ex
       index 36060d0f..ee7aac79 100644
       --- a/service/lib/recs_service/proposals/moves.ex
       +++ b/service/lib/recs_service/proposals/moves.ex
       @@ -173,7 +173,7 @@ defmodule RecsService.Proposals.Moves do
                do: %{at: "proposal.moves[#{order}]", problem: "the record holds the edge and the successor stands"}
          end
        
       -  def make(tx, move, order, version) do
       +  defp make(tx, move, order, version) do
            if shift_edge(tx, move) == [] do
              [order]
            else
       diff --git a/service/lib/recs_service/relate_process.ex b/service/lib/recs_service/relate_process.ex
       index 69eb76cc..c81f33cd 100644
       --- a/service/lib/recs_service/relate_process.ex
       +++ b/service/lib/recs_service/relate_process.ex
       @@ -2,7 +2,7 @@ defmodule RecsService.RelateProcess do
          use GenServer, shutdown: 12_000
          require Logger
        
       -  alias RecsService.{Relate, Schema}
       +  alias RecsService.Relate
        
          # docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org: A shell that waits for its standard input to close ends the relate serve beside it by SIGKILL, however the VM that holds the input ends
          # docs/knowledge-base/relate-serve-read-only-lets-a-transaction-delete-and-never-commit-it-beside-the-stores-writer.org: relate serve --read-only lets a transaction delete and never commit it, beside the store's writer
       @@ -33,20 +33,6 @@ defmodule RecsService.RelateProcess do
        
          def address(server), do: GenServer.call(server, :address)
        
       -  def with_store(store, fun) do
       -    result =
       -      while_held(store, fn conn ->
       -        :ok = Schema.ensure(conn)
       -        fun.(conn)
       -      end)
       -
       -    case result do
       -      {:error, {:relate_serve_did_not_start, output}} -> {:error, not_started(store, output)}
       -      {:error, other} -> {:error, "relate serve did not start: #{inspect(other)}"}
       -      ok -> ok
       -    end
       -  end
       -
          def while_held(store, fun) do
            trapping = Process.flag(:trap_exit, true)
        
       @@ -97,12 +83,6 @@ defmodule RecsService.RelateProcess do
        
          def refusal(path, cause), do: path <> ": " <> to_string(:file.format_error(cause))
        
       -  defp not_started(store, output) do
       -    if output =~ ~r/storage locked/i,
       -      do: "#{store}: storage locked; a running service holds it, stop it first",
       -      else: "relate serve did not start: #{output}"
       -  end
       -
          # docs/knowledge-base/system-cmd-raises-for-a-program-that-is-missing-or-not-executable-and-gives-only-an-exit-status-for-one-the-system-cannot-run.org: System.cmd raises for a program that is missing or not executable, and gives only an exit status for one the system cannot run
          def runs?(bin), do: not match?({"", status} when status != 0, run(bin, ["--version"]))
        
       diff --git a/service/lib/recs_service/store_check.ex b/service/lib/recs_service/store_check.ex
       index 1132dd1b..6332e2bf 100644
       --- a/service/lib/recs_service/store_check.ex
       +++ b/service/lib/recs_service/store_check.ex
       @@ -11,7 +11,7 @@ defmodule RecsService.StoreCheck do
          end
        
          def earlier_shape_line,
       -    do: "the store holds sections in the earlier shape (label :Part); stop the service and run `mix recs.migrate_sections --store <path>`"
       +    do: "the store holds sections in the earlier shape (label :Part), which this release does not read"
        
          @impl true
          def init(opts) do

4. The whole of the service's tests, some 15 minutes, in the background: `(. $P/env.sh; tests whole service)` says `935 tests, 0 failures (7 excluded)`. Where the test of two starts at once in start_copy_test.exs alone fails, make the whole run again: it tests a race, and the record keeper has ruled that it is not looked into. Where the test that no Lean is left running alone fails, run `(. $P/env.sh; tests lean service test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs)`, which says `19 tests, 0 failures`: it looks at every process of the machine, and so finds the Lean of another suite or service.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message.

       git diff --name-only HEAD -- service recs_db >$P/files
       git commit -q -m "The code that migrated the records is gone, and a file names a record by its one identifier (IO-231, DD-63; ADR-223 retired)" --pathspec-from-file=$P/files

6. The service's answers, before and after: `block 6 >$P/answers.py`.

       import json, sys, time, urllib.error, urllib.parse, urllib.request
       SERVICE, T = "http://127.0.0.1:4970", "2026-12-20T00:00:00Z"
       q = urllib.parse.quote
       def ask(path, sent=None):
           data = None if sent is None else json.dumps(sent).encode()
           request = urllib.request.Request(SERVICE + path, data=data, headers={"content-type": "application/json"})
           try:
               with urllib.request.urlopen(request, timeout=300) as answer: return answer.status, answer.read().decode()
           except urllib.error.HTTPError as refused: return refused.code, refused.read().decode()
       for _ in range(600):
           try: ask("/projections/BC"); break
           except OSError: time.sleep(1)
       _, held = ask("/read", {"cypher": "MATCH (r:Record) RETURN r.id AS id, r.former_id AS former ORDER BY id", "all": True})
       records = json.loads(held)["rows"]
       assert records, "the service holds no records: it did not take the copy"
       paths, former = [], 0
       for r in records:
           paths += [f"/records/{r['id']}{rest}" for rest in ("?led_to_by=true", "/cites", "/cited-by?all=true", "/lineage", f"/cites?as_of={T}")]
           if r["former"]:
               former += 1
               paths += [f"/records/{q(r['former'])}{rest}" for rest in ("", "/lineage")] + [f"/search?q={q(r['former'])}&all=true"]
       for kind in "UC BR UI IO SG DD PERF UL BC ADR F UW".split():
           paths += [f"/projections/{kind}{rest}" for rest in ("", "?all=true", f"?as_of={T}")]
       paths += [f"/search?q={q(words)}{rest}" for words in ("citation", "edge moves", "identifier") for rest in ("", f"&all=true&as_of={T}")]
       paths += ["/checks/citations", f"/checks/citations?as_of={T}", "/proposals", f"/since?since={T}"]
       paths += [f"/proposals/TRF-{n}?text=true" for n in range(1, 290)]
       with open(sys.argv[1], "w", encoding="utf-8") as out:
           for path in paths:
               status, answer = ask(path)
               out.write(f"{status} {path} {answer}\n")
           for cypher in ("MATCH (r:Record) RETURN r.id AS id, r.text AS text, r.status AS status ORDER BY id",
                          "MATCH (r:Record)-[e]->(t:Record) RETURN r.id AS a, type(e) AS e, t.id AS b, e.sections AS s ORDER BY a, e, b, s"):
               status, answer = ask("/read", {"cypher": cypher, "all": True})
               out.write(f"{status} read {answer}\n")
       print(len(records), "records,", former, "with an earlier identifier,", len(paths) + 2, "answers")

7. `block 7 >$P/answers.sh; bash $P/answers.sh`, some 8 minutes, in the background. It starts two services, each in a network, a home and a store of its own, from the copy of the records store this repository holds: one of 90ae9039, one of this branch. It asks each for every record, its edges and its lineage, now and as of 2026-12-20, every record by the identifier it had, the projections, searches, proposals and checks. Each service says `1591 records, 369 with an earlier identifier, 9399 answers`; then the script says "so: each answer is the same" and `"renumbered_from":"UL-20261015-hw61"`. Both services end with it.

       model=$(command ls --color=never -d ~/.cache/the-recs-files-model/F2LLM*)
       . $P/env.sh
       mkdir -p $P/home/.local/share/the-recs-files
       ln -sfn $model $P/home/.local/share/the-recs-files/${model##*/}
       answers() {
         git init -q $P/$1 && git archive $2 service records/store | tar -x -C $P/$1 && cp -a service/deps $P/$1/service/deps
         (cd $P/$1/service && RECS_STORE=$P/$1/kept RECS_PLACE=http://127.0.0.1:4970 unshare --user --net --pid --fork --kill-child --map-current-user --keep-caps sh -c '
           ip link set lo up
           nice mix run --no-halt </dev/null >'$P/out/service-$1' 2>&1 &
           python3 '$P/answers.py' '$P/out/answers-$1)
       }
       answers before 90ae9039 & answers after HEAD & wait
       if cmp $P/out/answers-before $P/out/answers-after; then echo "so: each answer is the same"; else echo "not so: an answer is another"; fi
       grep '/records/UL-20261015-hw61 ' $P/out/answers-after | grep -o '"renumbered_from":"[^"]*"'

8. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
