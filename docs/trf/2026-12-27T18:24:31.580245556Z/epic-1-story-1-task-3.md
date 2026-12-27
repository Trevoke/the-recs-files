---
carried-out: caacb039d4fd0e981d0b76e9ade90f5d95253513
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. service/deps is in place, and RECS_RELATE_BIN, exported, names the relate of the main checkout, by its absolute path. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the test, for `IO-203: A revision file`, `IO-191: A revision as sent to the service` and `BR-229: A file or object not wholly in its form is refused whole`, and see it fail: `block 1 >$P/test.patch; git apply $P/test.patch; (cd service && mix test test/recs_service/change_test.exs)` gives one failure, of a revision that names a record twice.

       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index 27e33b00..567fbd8b 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -124,6 +124,38 @@ defmodule RecsService.ChangeTest do
            assert {:malformed, [%{at: "change.op"}]} = Change.parse_op(%{"op" => "accept", "id" => "UL-3"})
          end
        
       +  test "a revision that names a record twice, in what it replaces, retires, moves an edge of and removes, is out of its form at the second" do
       +    loan = Map.put(draft(nil), "id", "UL-3")
       +    retirement = %{"id" => "UL-3", "reason" => "No longer said."}
       +    move = %{"record" => "UL-3", "edge" => %{"to" => "UL-9", "rel" => "USES"}, "successor" => "?n"}
       +
       +    for {op, at} <- [
       +          {%{"records" => [loan], "remove" => ["UL-4", "UL-3"]}, "change.remove[1]"},
       +          {%{"records" => [loan, loan]}, "change.records[1]"},
       +          {%{"records" => [loan], "retires" => [retirement]}, "change.retires[0]"},
       +          {%{"retires" => [retirement], "remove" => ["UL-3"]}, "change.remove[0]"},
       +          {%{"records" => [Map.put(draft("?n"), "supersedes", ["UL-9"])], "moves" => [move], "remove" => ["UL-3"]}, "change.remove[0]"},
       +          {%{"remove" => ["UL-3", "UL-3"]}, "change.remove[1]"}
       +        ] do
       +      # IO-203: A revision file
       +      # IO-191: A revision as sent to the service
       +      # BR-229: A file or object not wholly in its form is refused whole
       +      assert Change.parse_op(Map.merge(%{"op" => "revise", "proposal" => "TRF-2"}, op)) ==
       +               {:malformed, [%{at: at, problem: "a revision names a record once"}]},
       +             "#{inspect(Map.keys(op))} is refused at #{at}, and nowhere else"
       +    end
       +  end
       +
       +  test "a revision moves several edges of one record" do
       +    move = &%{"record" => "UL-3", "edge" => %{"to" => &1, "rel" => "USES"}, "successor" => "?n"}
       +
       +    # IO-203: A revision file
       +    # IO-191: A revision as sent to the service
       +    assert {:ok, %{moves: [_, _]}} =
       +             Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "records" => [Map.put(draft("?n"), "supersedes", ["UL-8", "UL-9"])], "moves" => [move.("UL-8"), move.("UL-9")]}),
       +           "the two moves of edges of UL-3 name it once"
       +  end
       +
          defp succ(handle, supersedes), do: Map.merge(draft(handle), %{"kind" => "UC", "supersedes" => supersedes})
        
          defp mv(overrides \\ %{}),

2. Mend it, for the same: `block 2 >$P/mend.patch; git apply $P/mend.patch; (cd service && mix test test/recs_service/change_test.exs)` gives no failure, and `(cd service && mix test test/recs_service/revise_test.exs test/recs_service/edge_moves_revise_test.exs test/recs_service/proposals_test.exs)` none.

       diff --git a/service/lib/recs_service/change.ex b/service/lib/recs_service/change.ex
       index bc615b02..4ca1eee6 100644
       --- a/service/lib/recs_service/change.ex
       +++ b/service/lib/recs_service/change.ex
       @@ -65,9 +65,10 @@ defmodule RecsService.Change do
            source_errors = if tag == :propose, do: source_errors(op["source"], records, retires, record_errors ++ retire_errors == []), else: []
        
            member_errors = if tag == :propose, do: unread_members(op), else: []
       +    twice_errors = if tag == :revise, do: named_twice(op), else: []
        
            case title_errors ++ proposal_errors ++ source_errors ++ record_errors ++ retire_errors ++ remove_errors ++ move_errors ++ empty ++
       -           member_errors ++ unheaded_handles(op) do
       +           member_errors ++ unheaded_handles(op) ++ twice_errors do
              [] ->
                {:ok,
                 %{
       @@ -119,6 +120,20 @@ defmodule RecsService.Change do
        
          defp each(_, _at, _fun), do: []
        
       +  # IO-203: A revision file
       +  # IO-191: A revision as sent to the service
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  defp named_twice(op) do
       +    named =
       +      each(op["records"], "change.records", &[{&1["id"], &2}]) ++
       +        each(op["retires"], "change.retires", &[{&1["id"], &2}]) ++
       +        Enum.uniq_by(each(op["moves"], "change.moves", &[{&1["record"], &2}]), &elem(&1, 0)) ++
       +        if(is_list(op["remove"]), do: for({id, i} <- Enum.with_index(op["remove"]), do: {id, "change.remove[#{i}]"}), else: [])
       +
       +    named = Enum.filter(named, fn {id, _at} -> is_binary(id) end)
       +    for {_id, at} <- named -- Enum.uniq_by(named, &elem(&1, 0)), do: %{at: at, problem: "a revision names a record once"}
       +  end
       +
          # BR-229 §8: A file or object not wholly in its form is refused whole
          # DD-64 §v5: Proposal
          defp unheaded_handles(op) do

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add service/lib/recs_service/change.ex service/test/recs_service/change_test.exs
       git commit -q -m "service: a revision names a record once (IO-203, IO-191, BR-229)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 3 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
