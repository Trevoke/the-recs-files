---
carried-out: 76c0d6bd922fd8917d11542cd376c50280238e4d
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the test, for `BR-221 §1: recs-db writes the identifiers the service drew into the file`, and see it fail: `block 1 >$P/test.patch; git apply $P/test.patch; (cd recs_db && mix test)` gives one failure, of the mode of the file.

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 34e14cc5..bf8f60dd 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -366,6 +366,18 @@ defmodule RecsDb.ProposalFileTest do
            assert Bitwise.band(File.stat!(p).mode, 0o777) == 0o444, "the read-only file's mode is as it was"
          end
        
       +  test "write_pairs keeps the mode of the file it writes into" do
       +    for mode <- [0o600, 0o664, 0o755] do
       +      p = file("#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: SG\n:END:\nx\n")
       +      File.chmod!(p, mode)
       +      assert :ok = ProposalFile.write_pairs(p, "TRF-2", %{"?a" => "SG-4"})
       +
       +      # BR-221 §1: recs-db writes the identifiers the service drew into the file
       +      assert {File.read!(p) =~ ":IDENTIFIER: SG-4\n", Bitwise.band(File.stat!(p).mode, 0o777)} == {true, mode},
       +             "the file holds the identifier, and its mode is #{Integer.to_string(mode, 8)} still"
       +    end
       +  end
       +
          test "write_pairs gives no IDENTIFIER to a record whose handle the ids do not hold" do
            p =
              file(

2. Mend it, for the same: `block 2 >$P/mend.patch; git apply $P/mend.patch; (cd recs_db && mix test)` gives no failure.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index 7bb89edd..6e445d77 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -318,7 +318,8 @@ defmodule RecsDb.ProposalFile do
                 written = Enum.join(out, "\n"),
                 true <- written != contents,
                 :ok <- writable(path),
       -         :ok <- replace(path, written) do
       +         {:ok, %{mode: mode}} <- File.stat(path),
       +         :ok <- replace(path, written, Bitwise.band(mode, 0o7777)) do
              :ok
            else
              # BR-221: recs-db writes the identifiers the service drew into the file
       @@ -394,10 +395,14 @@ defmodule RecsDb.ProposalFile do
            with {:ok, file} <- File.open(path, [:append]), do: File.close(file)
          end
        
       -  defp replace(path, contents) do
       +  # BR-221: recs-db writes the identifiers the service drew into the file
       +  defp replace(path, contents, mode \\ nil) do
            temporary = "#{path}.#{System.unique_integer([:positive])}.tmp"
        
       -    with :ok <- File.write(temporary, contents),
       +    with :ok <- File.touch(temporary),
       +         :ok <- give_mode(temporary, mode && 0o600),
       +         :ok <- File.write(temporary, contents),
       +         :ok <- give_mode(temporary, mode),
                 :ok <- File.rename(temporary, path) do
              :ok
            else
       @@ -407,6 +412,9 @@ defmodule RecsDb.ProposalFile do
            end
          end
        
       +  defp give_mode(_path, nil), do: :ok
       +  defp give_mode(path, mode), do: File.chmod(path, mode)
       +
          defp pair_line({line, i}, st, proposal, ids, spans) do
            block = RecsDb.RecordText.in_block?(spans, i)
        

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add recs_db/lib/recs_db/proposal_file.ex recs_db/test/recs_db/proposal_file_test.exs
       git commit -q -m "recs-db: a file it writes the identifiers into keeps its mode (BR-221)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 2 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
