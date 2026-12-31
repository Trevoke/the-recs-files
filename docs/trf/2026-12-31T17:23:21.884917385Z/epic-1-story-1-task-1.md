---
carried-out: 09b7300d
---
Every command is run in bash from the root of a worktree with this plan in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2026-12-31T17:23:21.884917385Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-31T17:23:21.884917385Z/epic-1-story-1-task-1.md; block $1); }

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; tests before service $near)` says `109 tests, 0 failures`; the first run compiles for some minutes.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(ls -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() { said=$P/out/$1; part=$2; shift 2; (cd $part && own_network nice mix test "$@" >$said 2>&1); grep -E '^ +[0-9]+\) test|tests, ' $said; }
       near="test/recs_service/change_test.exs test/recs_service/edge_moves_propose_test.exs test/recs_service/edge_moves_test.exs"

2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`. For `BR-309 §8: A file or object not wholly in its form is refused whole`, `DD-68 §v4: Proposed record` and `BR-316 §8: A file or object is read in any case or order only where this rule says`, an edge held twice is refused in a proposal and in a revision, and edges that differ are not. For `IO-204: The text of an architectural decision`, a heading with nothing under it is refused. For `IO-181 §section: The text of an I/O record`, an entry is found on its own line. `(. $P/env.sh; tests red service $near)` lists 3 tests that fail and ends `113 tests, 3 failures`; `(. $P/env.sh; tests red-db recs_db)` lists 1 and ends `462 tests, 1 failure (11 excluded)`.

       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index b6d5af3f..9c689392 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -318,6 +318,19 @@ defmodule RecsDb.RecordTextTest do
                     form("ADR", "** Context\nx\n** Context\ny\n** Decision\nz\n** Consequences\nw\n")
          end
        
       +  # IO-204: The text of an architectural decision
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  test "an architectural decision with nothing, or blank lines alone, under a heading is refused at the first such heading" do
       +    for {text, at, name} <- [
       +          {"** Context\n** Decision\ny\n** Consequences\nz\n", 0, "Context"},
       +          {"** Context\nx\n** Decision\n\n  \n** Consequences\nz\n", 2, "Decision"},
       +          {"** Context\nx\n** Decision\ny\n** Consequences\n", 4, "Consequences"},
       +          {"** Context\nx\n** Decision\n** Consequences\n", 2, "Decision"}
       +        ] do
       +      assert form("ADR", text) == {:error, at, "#{name} has nothing under it"}, "#{inspect(text)} is refused at #{name}"
       +    end
       +  end
       +
          # BR-201: recs-db reads no line of a block as a heading, edge or section
          test "a business rule's example holding a block with a blank line and a numbered line stays whole" do
            text =
       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index a430d59d..435e0d5a 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -358,6 +358,49 @@ defmodule RecsService.ChangeTest do
            assert [%{"sections" => [%{"key" => "1", "kind" => "Step", "order" => 0}]}] = change.records
          end
        
       +  # BR-309 §8: A file or object not wholly in its form is refused whole
       +  # DD-68 §v4: Proposed record
       +  # IO-197 §malformed: The service's answer to a record change
       +  test "an edge a proposed record holds twice is malformed, in a proposal and in a revision, at its second place" do
       +    step = %{"to" => "UC-1", "sections" => ["4"], "from" => "2"}
       +
       +    for {edges, at} <- [
       +          {%{"cites" => [step, step]}, "cites[1]"},
       +          {%{"cites" => [step, %{"to" => "UL-1", "rel" => "USES"}, Map.put(step, "rel", "CITES")]}, "cites[2]"},
       +          {%{"cites" => [%{"to" => "UL-1", "rel" => "USES"}, %{"to" => "UL-1", "rel" => "USES", "sections" => []}]}, "cites[1]"},
       +          {%{"cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}, %{"to" => "BC-1", "rel" => "BELONGS_TO"}]}, "cites[1]"},
       +          {%{"supersedes" => ["UC-3", "UC-3"]}, "supersedes[1]"},
       +          # BR-316 §8: A file or object is read in any case or order only where this rule says
       +          {%{"cites" => [%{step | "sections" => ["3", "4"]}, %{step | "sections" => ["4", "3"]}]}, "cites[1]"}
       +        ] do
       +      proposal = %{"op" => "propose", "title" => "t", "source" => "?n", "records" => [draft("?m"), Map.merge(draft("?n"), edges)]}
       +      revision = %{"op" => "revise", "proposal" => "TRF-1", "records" => [draft("?m"), draft("UC-2") |> Map.delete("handle") |> Map.put("id", "UC-2") |> Map.merge(edges)]}
       +
       +      for op <- [proposal, revision] do
       +        assert Change.parse_op(op) == {:malformed, [%{at: "change.records[1].#{at}", problem: "no edge is held twice"}]},
       +               "#{op["op"]} names the second of #{inspect(edges)}"
       +      end
       +    end
       +  end
       +
       +  # DD-67: Edge
       +  # DD-68 §v4: Proposed record
       +  test "two edges that differ in their kind, their record, their sections or the section they are held from are two edges" do
       +    cites = [
       +      %{"to" => "UC-1", "sections" => ["4"], "from" => "2"},
       +      %{"to" => "UC-1", "sections" => ["4"], "from" => "3"},
       +      %{"to" => "UC-1", "sections" => ["4"]},
       +      %{"to" => "UC-1", "sections" => ["3", "4"], "from" => "2"},
       +      %{"to" => "UC-1", "from" => "2"},
       +      %{"to" => "UC-1", "rel" => "CALLS", "from" => "2"},
       +      %{"to" => "UC-3", "sections" => ["4"], "from" => "2"}
       +    ]
       +
       +    twice_named = [Map.put(draft("?a"), "cites", cites), Map.put(draft("?b"), "cites", cites)]
       +    assert {:ok, %{records: [%{"cites" => held}, %{"cites" => held}]}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => twice_named})
       +    assert length(held) == length(cites), "each of two records holds every one of them"
       +  end
       +
          # BR-309 §7: A file or object not wholly in its form is refused whole
          # IO-230: A proposal as sent to the service
          test "a member the service does not read is refused in a record, a section, an edge, a retirement and a move" do
       diff --git a/service/test/recs_service/edge_moves_propose_test.exs b/service/test/recs_service/edge_moves_propose_test.exs
       index 8319084e..a36ce98e 100644
       --- a/service/test/recs_service/edge_moves_propose_test.exs
       +++ b/service/test/recs_service/edge_moves_propose_test.exs
       @@ -157,6 +157,25 @@ defmodule RecsService.EdgeMovesProposeTest do
            assert [%{"edge_sections" => ["4", "3"]}] = held(c, "TRF-2")
          end
        
       +  # BR-309 §8: A file or object not wholly in its form is refused whole
       +  # DD-68 §v4: Proposed record
       +  test "a proposal, or a revision, one of whose records holds an edge twice is malformed, and nothing is written", %{writer: w, conn: c} do
       +    library!(w)
       +    step = "A reserved book is refused, as [[UC-1 §4]] says."
       +    cite = %{"to" => "UC-1", "sections" => ["4"], "from" => "2"}
       +    held = draft("UC", "?hold", %{"title" => "Hold a book", "text" => "2. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => step}], "cites" => [cite]})
       +    twice = %{"cites" => [cite, cite]}
       +    refused = {:malformed, [%{at: "change.records[0].cites[1]", problem: "no edge is held twice"}]}
       +
       +    assert propose(w, Map.merge(held, twice)) == refused, "the proposal is refused"
       +    assert Reads.show(c, "UC-3") == :not_found, "no record is written"
       +
       +    assert {:ok, %{proposal: "TRF-2", ids: %{"?hold" => "UC-3"}}} = propose(w, held), "the same record with the edge once is proposed"
       +    revised = held |> Map.delete("handle") |> Map.merge(%{"id" => "UC-3", "title" => "Reserve a book"}) |> Map.merge(twice)
       +    assert revise(w, "TRF-2", %{"records" => [revised]}) == refused, "the revision is refused"
       +    assert {:ok, %{record: %{"title" => "Hold a book"}, cites: [_]}} = Reads.show(c, "UC-3"), "the proposed record is as it was"
       +  end
       +
          # BR-316 §9: A file or object is read in any case or order only where this rule says
          # DD-64 §v7: Proposal
          # IO-197: The service's answer to a record change
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index 06c694e1..a1f36caa 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -421,6 +421,19 @@ defmodule RecsService.EdgeMovesTest do
            assert Enum.map(r.sections, & &1["text"]) == ["As [[UC-1]] gives.", "As [[UC-1]] gives.", "More. As [[UC-3]] gives."]
          end
        
       +  # IO-181 §section: The text of an I/O record
       +  # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
       +  test "an entry whose whole text stands in the prose before it too is found on its own line, and its move leaves the prose to the whole record's edge" do
       +    prose = "The day is written. As [[UC-1]] gives."
       +
       +    for {line, keys} <- [{"- day: As [[UC-1]] gives.", ["day"]}, {"- [[UL-9][due date]], day: As [[UC-1]] gives.", ["due-date", "day"]}, {"- day:  As [[UC-1]] gives.", ["day"]}] do
       +      record = io([prose, "", line, "- last: As [[UC-1]] gives."], Enum.map(keys ++ ["last"], &{&1, "As [[UC-1]] gives."}))
       +      {r, _} = EdgeMoves.rewrite(record, %{@cites | "from" => "day"}, ["day"], true)
       +
       +      assert r.text == "#{prose}\n\n#{String.replace(line, "UC-1", "UC-3")}\n- last: As [[UC-1]] gives.\n", "the move of day in #{inspect(line)} rewrites its own line"
       +    end
       +  end
       +
          # BR-279: A proposed record's text cites the sections its edges mean
          # IO-181 §section: The text of an I/O record
          test "brackets gives no citation outside every section where an entry of two keys is followed by one ending with the same words" do

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`. In change.ex, held_twice/2 looks at a record only once it is in its form, for `DD-68 §v4: Proposed record`, a supersession among its edges as `DD-67: Edge` has it. `(. $P/env.sh; tests green service $near)` says `113 tests, 0 failures`, and `(. $P/env.sh; tests green-db recs_db)` says `462 tests, 0 failures (11 excluded)`.

       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index 9b06710e..a0874637 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -265,8 +265,12 @@ defmodule RecsDb.RecordText do
            with {:ok, sections} <- h2_sections(lines),
                 nil <- named_once(sections, @adr, "an architectural decision") do
              names = Enum.map(sections, & &1.name)
       +      empty = Enum.find(sections, &(body_text(&1.body) == ""))
        
              cond do
       +        names == @adr and empty != nil ->
       +          {:error, empty.at, "#{empty.name} has nothing under it"}
       +
                names == @adr ->
                  {:ok, %{},
                   Enum.map(
       diff --git a/service/lib/recs_service/change.ex b/service/lib/recs_service/change.ex
       index d1ebef28..449da73a 100644
       --- a/service/lib/recs_service/change.ex
       +++ b/service/lib/recs_service/change.ex
       @@ -375,14 +375,31 @@ defmodule RecsService.Change do
                  [%{at: at, problem: "a record is named by its identifier, or by a handle if it is new"}]
              end
        
       -    case name_errors ++ body_errors(record, at) do
       -      [] -> {:ok, normalize(record) |> Map.put("handle", record["handle"])}
       +    with [] <- name_errors ++ body_errors(record, at),
       +         [] <- held_twice(record, at) do
       +      {:ok, normalize(record) |> Map.put("handle", record["handle"])}
       +    else
              errors -> {:error, errors}
            end
          end
        
          defp proposed_record(_, at, _), do: {:error, [%{at: at, problem: "a record is an object"}]}
        
       +  # BR-309 §8: A file or object not wholly in its form is refused whole
       +  # DD-68 §v4: Proposed record
       +  # BR-316 §8: A file or object is read in any case or order only where this rule says
       +  defp held_twice(record, at) do
       +    held =
       +      for {cite, i} <- Enum.with_index(Map.get(record, "cites", [])) do
       +        edge = normalize_cite(cite, nil)
       +        {Map.update!(edge, "sections", &Enum.sort/1), "#{at}.cites[#{i}]"}
       +      end
       +
       +    superseded = for {id, i} <- Enum.with_index(Map.get(record, "supersedes", [])), do: {id, "#{at}.supersedes[#{i}]"}
       +    edges = held ++ superseded
       +    for {_edge, twice_at} <- edges -- Enum.uniq_by(edges, &elem(&1, 0)), do: %{at: twice_at, problem: "no edge is held twice"}
       +  end
       +
          defp body_errors(record, at) do
            []
            |> need_string(record, "title", at)
       diff --git a/service/lib/recs_service/edge_moves.ex b/service/lib/recs_service/edge_moves.ex
       index d3890da8..0f07f036 100644
       --- a/service/lib/recs_service/edge_moves.ex
       +++ b/service/lib/recs_service/edge_moves.ex
       @@ -76,13 +76,23 @@ defmodule RecsService.EdgeMoves do
            if shared && key in entry_keys(text, elem(shared, 0)) do
              shared
            else
       -      case :binary.match(text, s, scope: {cursor, byte_size(text) - cursor}) do
       +      case on_its_line(text, s, key, cursor) || :binary.match(text, s, scope: {cursor, byte_size(text) - cursor}) do
                {a, len} -> {a, a + len}
                :nomatch -> shared
              end
            end
          end
        
       +  # IO-181 §section: The text of an I/O record
       +  defp on_its_line(text, s, key, cursor) do
       +    ~r/^- .+?:\s+/mu
       +    |> Regex.scan(text, return: :index, offset: cursor)
       +    |> Enum.find_value(fn [{at, len}] ->
       +      from = at + len
       +      if key in entry_keys(text, from) and String.starts_with?(binary_part(text, from, byte_size(text) - from), s), do: {from, byte_size(s)}
       +    end)
       +  end
       +
          # IO-181 §section: The text of an I/O record
          defp entry_keys(text, at) do
            line = text |> binary_part(0, at) |> String.split("\n") |> List.last()

4. The whole of the service's tests, some 13 minutes, in the background: `(. $P/env.sh; tests whole service)` says `1028 tests, 0 failures (7 excluded)`. Where the test of two starts at once in start_copy_test.exs alone fails, make the whole run again: it tests a race, and the record keeper has ruled that it is not looked into.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only HEAD -- service recs_db >$P/files
       git commit -q -m "An edge held twice, and an architectural decision with an empty section, are refused; an entry is found on its own line" --pathspec-from-file=$P/files
