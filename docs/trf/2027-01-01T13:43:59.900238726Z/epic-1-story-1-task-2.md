---
carried-out: af33f49c
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-tests-records-a in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh; block 2 >$P/names.exs`. Each run of tests is in a subshell that reads env.sh first, as its step gives; the first compiles for a minute or two.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(command ls --color=never -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() {
         said=$P/out/$1 part=$2; shift 2
         (cd $part && TESTS_RUN=$said.names own_network taskset -c ${cores:-8-15} nice elixir -r $P/names.exs -S mix test --formatter ExUnit.CLIFormatter --formatter TestsRun "$@" >$said 2>&1)
         grep -E '^ +[0-9]+\) test|^[0-9]+ tests?, |warning:|error:' $said
       }

2. What has each run write its tests' names and states to $P/out/NAME.names; step 1 has put it in its place.

       defmodule TestsRun do
         use GenServer
         def init(_), do: {:ok, File.open!(System.fetch_env!("TESTS_RUN"), [:write, :utf8])}
         def handle_cast({:test_finished, t}, f) do
           state = case t.state do nil -> "passed"; {s, _} -> to_string(s) end
           IO.puts(f, "#{state}\t#{inspect(t.module)}\t#{t.name}\t#{div(t.time, 1000)}")
           {:noreply, f}
         end
         def handle_cast(_, f), do: {:noreply, f}
       end

3. The tests, first: `block 3 >$P/tests.patch; git apply $P/tests.patch`.
   - For `IO-232 §text: A record in a file` and `BR-302: recs-db sends a file's records as the file holds them`: a UI record, an I/O record, a business rule and a UL term whose text opens with empty lines are each read as with none, and their text is sent as the file holds it. A fault in such a text is given at its own line of the file, as `UI-188: The reply recs-db gives when it refuses a file` has it. The two tests of record_text_test.exs on empty lines cite IO-232. Two rows there that had a text with an empty first line refused go, by `BR-326 §1: A test is removed or loosened only where no standing record gives what it checks`: UI-125, which they cited, no longer stands, and IO-232 gives the opposite.
   - For `ADR-230 §Consequences: Build each binary with mix release, started by a program of our own`: binary_test.exs cites it on the test of a HOME that cannot be written to, and on four checks of what is said of a binary not unpacked.
   - Two tests go, by `BR-326 §3: A test is removed or loosened only where no standing record gives what it checks`, as the record keeper agreed: "a dry-run accept prints that the change would be applied", and "the records whose edges move and whose prefix is F, UW or MSG come after PERF, …".

   `(. $P/env.sh; tests red recs_db test/recs_db/record_in_file_test.exs test/recs_db/record_text_test.exs)` names two tests, "empty lines before a record's text are read as no part of its form, …" and "a text after empty lines is refused at the line out of its form, …", and ends `136 tests, 2 failures`.

       diff --git a/recs_db/test/recs_db/binary_test.exs b/recs_db/test/recs_db/binary_test.exs
       index 4d5ad805..73c0f1fa 100644
       --- a/recs_db/test/recs_db/binary_test.exs
       +++ b/recs_db/test/recs_db/binary_test.exs
       @@ -156,11 +156,13 @@ defmodule RecsDb.BinaryTest do
          test "with no HOME it ends 1, saying so, and unpacks nothing" do
            dir = RecsDb.TestTmp.dir()
        
       +    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert ended(open([], nil, dir)) == {1, "recs-db: HOME names no folder to unpack into\n"}
            # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert File.ls!(dir) == [], "nothing is unpacked into the folder it is run in"
          end
        
       +  # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
          test "where HOME cannot be written into it ends 1, saying so in one line" do
            {said, status} = System.cmd(RecsDb.TestBinary.path(), [], env: [{"HOME", "/dev/null"}, {"LC_ALL", "C"}], stderr_to_stdout: true)
        
       @@ -174,6 +176,7 @@ defmodule RecsDb.BinaryTest do
            File.write!(cut, binary_part(File.read!(RecsDb.TestBinary.path()), 0, 4_000_000))
            {said, status} = System.cmd("sh", [cut], env: [{"HOME", home}, {"LC_ALL", "C"}], stderr_to_stdout: true)
        
       +    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert {status, said} == {1, "recs-db: #{cut} could not be unpacked into #{home}/.local/share/the-recs-files/binaries: gzip: stdin: unexpected end of file\n"}
            # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert unpacked(home) == [], "no part of a folder is left"
       @@ -184,7 +187,9 @@ defmodule RecsDb.BinaryTest do
            full = [~s(trap '' XFSZ; ulimit -f 0; exec "$0"), RecsDb.TestBinary.path()]
            {said, status} = System.cmd("sh", ["-c" | full], env: [{"HOME", home}, {"LC_ALL", "C"}], stderr_to_stdout: true)
        
       +    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert {status, length(String.split(said, "\n"))} == {1, 2}, "one line is said, not #{inspect(String.slice(said, 0, 400))}"
       +    # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert said =~ ~r/\Arecs-db: .* could not be unpacked into .*: tar: .*File too large\n\z/, "it names recs-db, and why"
            # ADR-230 §Consequences: Build each binary with mix release, started by a program of our own
            assert unpacked(home) == [], "no part of a folder is left"
       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 495b39e6..bf77a49e 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1558,11 +1558,6 @@ defmodule RecsDb.CLITest do
            assert out =~ "    UL-4: Quote, belongs to it\n"
          end
        
       -  test "a dry-run accept prints that the change would be applied" do
       -    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, %{"dry_run" => true}}}]))
       -    assert out == "The change would be applied; nothing was written.\n"
       -  end
       -
          # UC-311 §5f1: Agree to a proposal
          # BR-202 §3: A proposal is accepted or abandoned once
          test "a refused accept prints the title of the rule that refused it and what it found" do
       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 2afced7c..851ebecc 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -607,11 +607,6 @@ defmodule RecsDb.ProposalFileTest do
                   "the review file lists the moves of records of the ten categories by prefix, BC first and PERF last, then by number"
          end
        
       -  test "the records whose edges move and whose prefix is F, UW or MSG come after PERF, in that order, then those of any other prefix, by prefix" do
       -    assert review_moving(~w(TRF-1 MSG-1 EX-2 F-1 PERF-2 UW-1)) == moves_in_order(~w(PERF-2 F-1 UW-1 MSG-1 EX-2 TRF-1)),
       -           "the review file lists the moves of F, UW and MSG records after PERF's, in that order, then EX's, then TRF's"
       -  end
       -
          # IO-203 §title, §record-headed-by-an-identifier, §removal: A revision file
          # IO-191: A revision as sent to the service
          test "a revision replaces a record by its identifier and removes a retirement, and keeps the title" do
       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index b11429ec..a6b01c54 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -81,6 +81,29 @@ defmodule RecsDb.RecordInFileTest do
            assert r["text"] == "It lists:\n#+begin_src html\n* not a heading\n#+end_src\n"
          end
        
       +  # IO-232 §text: A record in a file
       +  # BR-302: recs-db sends a file's records as the file holds them
       +  test "empty lines before a record's text are read as no part of its form, and the text is sent with them, as the file holds it" do
       +    for {kind, text} <- [
       +          {"UI", "R.\n\nExample:\n\n    z\n"},
       +          {"IO", "D.\n\nFormat: F.\n\nExample:\n\n    z\n\nz.\n"},
       +          {"BR", "Rule: R.\n\n1. The one where a\nx\n"},
       +          {"UL", "A price.\n"}
       +        ] do
       +      {:ok, as_given} = read("* ?r R\n:PROPERTIES:\n:KIND: #{kind}\n:END:\n" <> text)
       +      assert_match {:ok, opened} = read("* ?r R\n:PROPERTIES:\n:KIND: #{kind}\n:END:\n\n\n" <> text), "a #{kind} record with two empty lines before its text is read"
       +      assert RecordInFile.payload(opened) == %{RecordInFile.payload(as_given) | "text" => "\n\n" <> text}, "a #{kind} record is sent with the fields and sections it has with no empty line before its text, and its text as the file holds it"
       +    end
       +  end
       +
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  # IO-232 §text: A record in a file
       +  test "a text after empty lines is refused at the line out of its form, counted in the file" do
       +    assert refused("* ?r R\n:PROPERTIES:\n:KIND: BR\n:END:\n\n\nNo rule.\n") == "f.org:7: a business rule's text opens with \"Rule: \""
       +    assert refused("* ?r R\n:PROPERTIES:\n:KIND: UI\n:END:\n\n1. a.\n\nExample:\n\n    z\n") == "f.org:6: this line opens no text that says who gives the reply and when"
       +    assert refused("* ?r R\n:PROPERTIES:\n:KIND: IO\n:END:\n\nD.\nFormat: F.\n") == "f.org:7: this line follows the decision with no blank line between"
       +  end
       +
          # IO-232 §text: A record in a file
          # IO-230 §fields, §sections: A proposal as sent to the service
          test "a record of a category with no form for fields and sections has none" do
       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index 66fda070..92241a25 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -351,6 +351,7 @@ defmodule RecsDb.RecordTextTest do
            assert context == "x\n#+begin_example\n** Decision\n#+end_example"
          end
        
       +  # IO-232 §text: A record in a file
          test "an architectural decision's section text has no blank line before or after" do
            text = "** Context\n\nx\n\n** Decision\n\ny\n\n** Consequences\n\nz\n\n"
        
       @@ -375,6 +376,7 @@ defmodule RecsDb.RecordTextTest do
                     form("DD", @dd, @imports)
          end
        
       +  # IO-232 §text: A record in a file
          test "blank lines outside the lean block are read as blank" do
            assert {:ok, %{}, [%{"key" => "v1"}]} = form("DD", "\n" <> @dd <> "\n\n", @imports)
          end
       @@ -1039,7 +1041,6 @@ defmodule RecsDb.RecordTextTest do
            for {text, refusal} <- [
                  {"D.\n\nFormat: F.\n\nEach rule: things\n- x: y.\n" <> @io_example_tail, {:error, 4, ~s(this line holds text after "Each rule:")}},
                  {"D.\n\nFormat: \n" <> @io_example_tail, {:error, 2, ~s(this line gives no notation after "Format: ")}},
       -          {"\nD.\n\nFormat: F.\n" <> @io_example_tail, {:error, 0, "this line is blank where the decision opens the text"}},
                  {"D.\n\nFormat: F.\n\nThe writers say.\n" <> @io_example_tail, {:error, 4, ~s(this line opens "The writer" with neither " " nor ":" after it)}},
                  {"D.\n\nFormat: F.\n\nThe writer: writes it.\n" <> @io_example_tail, {:error, 4, ~s(this line holds text after "The writer:")}},
                  {"D.\n\nFormat: F.\n\nThe writer \n" <> @io_example_tail, {:error, 4, ~s(this line holds no words after "The writer ")}},
       @@ -1145,7 +1146,6 @@ defmodule RecsDb.RecordTextTest do
        
            for {text, at, sentence} <- [
                  {"", 0, "this UI record's text is empty"},
       -          {"\nR.\n\n" <> example, 0, "this line is blank where the text opens with who gives the reply and when"},
                  {"1. a.\n\n" <> example, 0, "this line opens no text that says who gives the reply and when"},
                  {example, 0, "this line opens no text that says who gives the reply and when"},
                  {"R.\n1. a.\n\n" <> example, 1, "this condition follows a line that is none, with no blank line between"},

4. The code: `block 4 >$P/code.patch; git apply $P/code.patch`. The empty lines a text opens with are passed over where its form is read, for every category at once, and each line keeps its number in the file; a text of empty lines alone is refused as before. The two replies to an empty first line can then no longer be given, and go. `F UW MSG` goes from the order of a review file, which lists by `DD-63: Identifier`. The line that says "The change would be applied" stays: propose, supersede, revise and check form say it, by `UI-124: The reply recs-db gives to a dry run nothing refuses`.

   `(. $P/env.sh; tests db recs_db)` ends `465 tests, 0 failures (11 excluded)`, with no warning.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index 27a6bb20..87b62f5b 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -412,7 +412,7 @@ defmodule RecsDb.ProposalFile do
          defp sections(s), do: " " <> Enum.map_join(s, ", ", &("§" <> &1))
        
          # DD-63: Identifier
       -  @places ~w(BC UL UC BR UI SG IO DD ADR PERF F UW MSG) |> Enum.with_index() |> Map.new()
       +  @places ~w(BC UL UC BR UI SG IO DD ADR PERF) |> Enum.with_index() |> Map.new()
        
          # DD-63: Identifier
          defp identifier_order(id) do
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index 1615e7d2..f64209a0 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -298,6 +298,8 @@ defmodule RecsDb.RecordInFile do
          end
        
          defp form(kind, text_lines, cites, at) do
       +    # IO-232 §text: A record in a file
       +    text_lines = with [] <- Enum.drop_while(text_lines, &(elem(&1, 0) == "")), do: text_lines
            lines = Enum.map(text_lines, &elem(&1, 0))
        
            edge_fault = earliest_in_text(RecordText.edge_fault(lines), words_fault(lines, cites))
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index 64115a11..eb21989c 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -436,9 +436,6 @@ defmodule RecsDb.RecordText do
        
              [] ->
                {:error, 0, "this I/O record's text has no decision"}
       -
       -      _ ->
       -        {:error, 0, "this line is blank where the decision opens the text"}
            end
          end
        
       @@ -708,9 +705,6 @@ defmodule RecsDb.RecordText do
              lines == [] ->
                {:error, 0, "this UI record's text is empty"}
        
       -      first == "" ->
       -        {:error, 0, "this line is blank where the text opens with who gives the reply and when"}
       -
              Regex.match?(@ui_key, first) or String.starts_with?(first, "Example") ->
                {:error, 0, "this line opens no text that says who gives the reply and when"}
        

5. Commit: `git commit -q -m "recs_db: a record's text may open with empty lines; two tests no record gives go, and binary_test cites ADR-230" -- recs_db`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
