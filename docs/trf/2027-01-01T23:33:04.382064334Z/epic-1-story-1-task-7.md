---
carried-out: 63781034
---
Every command is run in bash, never zsh, from the root of a worktree with the work of task 6 in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:33:04.382064334Z/epic-1-story-1-task-7.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs; sed -i '/service\/deps/d' $P/env.sh`, as only recs_db is tested.
2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`. Each is for `UI-188: The reply recs-db gives when it refuses a file`, which has recs-db point at a line of the file, and `BR-309: A file or object not wholly in its form is refused whole`.
   - `IO-232: A record in a file` and `IO-224: A proposal file`: edges with no `:END:` are refused at the last edge, with and without a line end at the file's end, and with empty lines after them, at the file's end or before the next heading.
   - `IO-232 §text: A record in a file`: a text missing where the file ends with the record's edges is refused at the file's last line. The test of task 5 that gave the heading, or a line past the last, for such a file gives that line.
   - `IO-203: A revision file` and `IO-224 §title: A proposal file`: an empty `#+TITLE:` is refused at its line, in the words a proposal file's is. The test of task 5 that gave "this revision changes no record" for a file with an empty title sends it with none.
   - No refusal of a file cut after any of its lines names a line past the last.
   - See five fail: `(. $P/env.sh; tests t7 recs_db)` says `488 tests, 5 failures (11 excluded)`.

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 6fd5283b..0c7931f0 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -916,13 +916,13 @@ defmodule RecsDb.ProposalFileTest do
            # IO-232 §text: A record in a file
            # BR-309: A file or object not wholly in its form is refused whole
            # UI-188: The reply recs-db gives when it refuses a file
       -    test "a record with no text is refused at the line its text would open on, or at its heading where no line follows its edges" do
       -      for {after_edges, line} <- [{"", 7}, {"\n\n", 7}, {"\n* ?b B\n#{@drawer}x\n", 7}, {"* ?b B\n#{@drawer}x\n", 3}],
       +    test "a record with no text is refused where its text would open, at the last line where the file ends with its edges, else at its heading" do
       +      for {after_edges, line} <- [{"", 6}, {"\n", 7}, {"\n\n\n", 7}, {"\n* ?b B\n#{@drawer}x\n", 7}, {"* ?b B\n#{@drawer}x\n", 3}],
                  do: assert refused("#+REVISES: TRF-7\n\n* ?q Q\n#{@drawer}#{after_edges}") == "#{line}: this record has no text"
        
       -      assert refused("#+REVISES: TRF-7\n\n* ?q Q\n" <> String.trim(@drawer)) == "3: this record has no text"
       +      assert refused("#+REVISES: TRF-7\n\n* ?q Q\n" <> String.trim(@drawer)) == "6: this record has no text"
              p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n#{@drawer}")
       -      assert ProposalFile.read(p) == {:error, "#{p}:8: this record has no text"}
       +      assert ProposalFile.read(p) == {:error, "#{p}:7: this record has no text"}
            end
        
            # IO-232: A record in a file
       @@ -953,7 +953,7 @@ defmodule RecsDb.ProposalFileTest do
            # UI-188: The reply recs-db gives when it refuses a file
            test "a revision file that gives no title, and no record, retirement, move or removal, is refused at its last keyword" do
              assert refused("#+REVISES: TRF-7\n") == "1: this revision changes no record"
       -      assert refused("\n#+REVISES: TRF-7\n#+TITLE:\n\n") == "3: this revision changes no record"
       +      assert refused("\n#+REVISES: TRF-7\n\n") == "2: this revision changes no record"
              assert refused("#+TITLE:\n") == "1: this file has no #+REVISES"
            end
        
       @@ -989,5 +989,73 @@ defmodule RecsDb.ProposalFileTest do
              p = file("#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Old\nGone.\n\n* Move EX-5\n#{drawer}")
              assert ProposalFile.read(p) == {:error, "#{p}:7: this move has no title"}
            end
       +
       +    @endings ["", "\n", "\n\n\n"]
       +
       +    # IO-232: A record in a file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a record whose edges have no :END: is refused at its last edge, however the file ends and whatever empty lines follow it" do
       +      edges = "* ?q Q\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2"
       +
       +      for ending <- @endings do
       +        assert refused("#+REVISES: TRF-7\n\n" <> edges <> ending) == "6: this record has no :END:", "the file ends #{inspect(ending)}"
       +        assert refused("#+REVISES: TRF-7\n\n" <> edges <> ending <> "\n\n* ?b B\n#{@drawer}x\n") == "6: this record has no :END:", "empty lines #{inspect(ending)} stand before the next record"
       +        p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n" <> edges <> ending)
       +        assert ProposalFile.read(p) == {:error, "#{p}:7: this record has no :END:"}, "the proposal file ends #{inspect(ending)}"
       +      end
       +    end
       +
       +    # IO-224: A proposal file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a move whose edges have no :END: is refused at its last edge, however the file ends and whatever empty lines follow it" do
       +      move = "* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:USES: EX-4 to EX-9"
       +
       +      for ending <- @endings do
       +        assert refused("#+REVISES: TRF-7\n\n" <> move <> ending) == "6: this move has no :END:", "the file ends #{inspect(ending)}"
       +        assert refused("#+REVISES: TRF-7\n\n" <> move <> ending <> "\n\n* Remove EX-8\n") == "6: this move has no :END:", "empty lines #{inspect(ending)} stand before the next heading"
       +        p = file("#+TITLE: T\n#+SOURCE_RECORD: ?n\n\n* ?n N\n#{@drawer}x\n\n" <> String.replace(move, "EX-9", "?n") <> ending)
       +        assert ProposalFile.read(p) == {:error, "#{p}:13: this move has no :END:"}, "the proposal file ends #{inspect(ending)}"
       +      end
       +    end
       +
       +    # IO-203: A revision file
       +    # IO-224 §title: A proposal file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a revision file whose title keyword gives no title is refused at that line, whatever else the file holds" do
       +      for ending <- @endings do
       +        assert refused("#+REVISES: TRF-7\n#+TITLE:\n\n* Remove EX-4" <> ending) == "2: this file has no #+TITLE"
       +        assert refused("#+TITLE:  \n#+REVISES: TRF-7\n\n* Remove EX-4" <> ending) == "1: this file has no #+TITLE"
       +        assert refused("#+REVISES: TRF-7\n#+TITLE:" <> ending) == "2: this file has no #+TITLE"
       +      end
       +    end
       +
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "no refusal names a line past the file's last" do
       +      files = [
       +        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nA",
       +        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: ADR\n:END:\n** Context\nc",
       +        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: IO\n:END:\nD.\n\nFormat: F.\n\nEach rule:",
       +        "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n:PROPERTIES:\n:KIND: DD\n:END:\n#+begin_src lean\nx\n#+end_src",
       +        "#+REVISES: TRF-7\n\n* ?a A\n:PROPERTIES:\n:KIND: BR\n:END:\nRule: R.\n\n* Retire EX-4 Old\nGone.\n\n* Move EX-5 T\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:END:\nx",
       +        "#+REVISES: TRF-7\n\n* ?a A\n:PROPERTIES:\n:KIND: UI\n:END:\n* Move EX-5 T\n* Retire EX-4 Old\n* Remove EX-8"
       +      ]
       +
       +      past =
       +        for text <- files, kept <- 1..length(String.split(text, "\n")), ending <- ["", "\n"], read <- [:read, :read_revision],
       +            cut = text |> String.split("\n") |> Enum.take(kept) |> Enum.join("\n"),
       +            p = file(cut <> ending),
       +            {:error, message} <- [apply(ProposalFile, read, [p])],
       +            [line] = Regex.run(~r/\A#{Regex.escape(p)}:(\d+):/, message, capture: :all_but_first),
       +            parts = String.split(cut <> ending, "\n"),
       +            lines = max(1, length(parts) - if(List.last(parts) == "", do: 1, else: 0)),
       +            String.to_integer(line) > lines,
       +            do: {read, cut <> ending, message}
       +
       +      assert past == [], "each refusal names a line the file has"
       +    end
          end
        end

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`. `(. $P/env.sh; tests t7 recs_db)` ends with `488 tests, 0 failures (11 excluded)`.
   - proposal_file.ex: `lines` leaves out what follows the file's last line end, for every fault at once; `new_title` refuses an empty title of a revision file.
   - record_in_file.ex: `unended_trimmed` leaves the empty lines under edges with no `:END:` out of them; `unopened` gives the line of a text with none to open on.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index b7098c87..d36c6461 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -38,7 +38,7 @@ defmodule RecsDb.ProposalFile do
              faults =
                RecordInFile.unended(lines) ++
                  keyword_faults ++
       -          errors([revises(kept)]) ++
       +          errors([revises(kept), new_title(kept)]) ++
                  faults(chunks, outlines, item_faults, sent, :revise) ++ named_twice(chunks) ++ revises_nothing(preamble, chunks)
        
              with :ok <- first_refused(faults, path) do
       @@ -46,8 +46,8 @@ defmodule RecsDb.ProposalFile do
        
                base =
                  case kept["TITLE"] do
       -            %{value: t} when t != "" -> %{"op" => "revise", "proposal" => revises, "title" => t}
       -            _ -> %{"op" => "revise", "proposal" => revises}
       +            %{value: t} -> %{"op" => "revise", "proposal" => revises, "title" => t}
       +            nil -> %{"op" => "revise", "proposal" => revises}
                  end
        
                read = read_of(base, with_attachments(items, sent))
       @@ -117,6 +117,13 @@ defmodule RecsDb.ProposalFile do
        
          defp revises(_), do: {:error, {1, "this file has no #+REVISES"}}
        
       +  # IO-203: A revision file
       +  # IO-224 §title: A proposal file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp new_title(%{"TITLE" => %{value: "", line: line}}), do: {:error, {line, "this file has no #+TITLE"}}
       +  defp new_title(_), do: :ok
       +
          # IO-203: A revision file
          # BR-309: A file or object not wholly in its form is refused whole
          # UI-188: The reply recs-db gives when it refuses a file
       @@ -152,13 +159,16 @@ defmodule RecsDb.ProposalFile do
          defp removal?(%{heading: "* Remove " <> _}), do: true
          defp removal?(_), do: false
        
       +  # UI-188: The reply recs-db gives when it refuses a file
          defp lines(path) do
            case File.read(path) do
       -      {:ok, contents} -> {:ok, String.split(contents, "\n")}
       +      {:ok, contents} -> {:ok, contents |> String.split("\n") |> without_last_end()}
              {:error, reason} -> {:cannot_read, "cannot read #{path}: #{:file.format_error(reason)}"}
            end
          end
        
       +  defp without_last_end(parts), do: if(List.last(parts) == "", do: Enum.drop(parts, -1), else: parts)
       +
          defp keywords(preamble, allowed) do
            Enum.reduce(preamble, {%{}, []}, fn {line, i}, {acc, faults} ->
              case Regex.run(~r/^#\+([A-Za-z_]+):\s?(.*)$/, line) do
       @@ -327,7 +337,7 @@ defmodule RecsDb.ProposalFile do
          defp move_parts(%{lines: lines}) do
            {above, from} = Enum.split_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
            {edges, below} = from |> Enum.drop(1) |> Enum.split_while(fn {l, _} -> String.upcase(l) != ":END:" end)
       -    {above, edges, Enum.drop(below, 1)}
       +    {above, RecordInFile.unended_trimmed(edges, below), Enum.drop(below, 1)}
          end
        
          defp moved(value, record, rel) do
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index 8dde70a4..d50da75b 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -37,6 +37,12 @@ defmodule RecsDb.RecordInFile do
                end
              end)
        
       +    chunks =
       +      case chunks do
       +        [last | rest] -> [Map.put(last, :ends_file, true) | rest]
       +        [] -> []
       +      end
       +
            {Enum.reverse(preamble), chunks |> Enum.reverse() |> Enum.map(&%{&1 | lines: Enum.reverse(&1.lines)})}
          end
        
       @@ -61,7 +67,7 @@ defmodule RecsDb.RecordInFile do
          def refusal(path, line, message),
            do: message |> List.wrap() |> Enum.map_join("\n", &"#{path}:#{line}: #{&1}")
        
       -  def read_fault(%{at: at, heading: "* " <> heading, lines: lines}) do
       +  def read_fault(%{at: at, heading: "* " <> heading, lines: lines} = chunk) do
            {name, title} =
              case String.split(heading, " ", parts: 2) do
                [n, t] -> {n, t}
       @@ -72,7 +78,7 @@ defmodule RecsDb.RecordInFile do
            lacks = lacks(title, lines, at)
        
            with {:ok, kind, cites, supersedes} <- earliest(fault, kind(edges, at), cites(edges), lacks),
       -         {:ok, fields, sections} <- form(kind, text_lines, cites, at) do
       +         {:ok, fields, sections} <- form(kind, text_lines, cites, unopened(chunk)) do
              named = if handle?(name), do: %{"handle" => name}, else: %{"id" => name}
        
              {:ok,
       @@ -93,6 +99,11 @@ defmodule RecsDb.RecordInFile do
            end
          end
        
       +  # IO-232 §text: A record in a file
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp unopened(%{ends_file: true, lines: [_ | _] = lines}), do: elem(List.last(lines), 1) + 1
       +  defp unopened(%{at: at}), do: at + 1
       +
          # IO-232 §title: A record in a file
          # BR-309: A file or object not wholly in its form is refused whole
          # UI-188: The reply recs-db gives when it refuses a file
       @@ -107,9 +118,15 @@ defmodule RecsDb.RecordInFile do
          # IO-224: A proposal file
          def unended_edges(lines) do
            from = Enum.drop_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
       -    if from != [] and not Enum.any?(from, fn {l, _} -> String.upcase(l) == ":END:" end), do: elem(List.last(from), 1) + 1
       +    if from != [] and not Enum.any?(from, fn {l, _} -> String.upcase(l) == ":END:" end), do: elem(List.last(unended_trimmed(from, [])), 1) + 1
          end
        
       +  # IO-232: A record in a file
       +  # IO-224: A proposal file
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  def unended_trimmed(edges, [] = _from_end), do: edges |> Enum.reverse() |> Enum.drop_while(&(String.trim(elem(&1, 0)) == "")) |> Enum.reverse()
       +  def unended_trimmed(edges, _from_end), do: edges
       +
          def outline(%{at: at, heading: "* " <> heading, lines: lines}) do
            [name | _] = String.split(heading, " ", parts: 2)
            {edges, _fault, text_lines} = drawer(lines)
       @@ -243,7 +260,7 @@ defmodule RecsDb.RecordInFile do
            if String.upcase(first) == ":PROPERTIES:" do
              {inside, after_end} = Enum.split_while(rest, fn {l, _} -> String.upcase(l) != ":END:" end)
        
       -      {edges, fault} = edge_lines(inside)
       +      {edges, fault} = inside |> unended_trimmed(after_end) |> edge_lines()
              {edges, fault, Enum.drop(after_end, 1)}
            else
              {[], nil, lines}
       @@ -328,7 +345,7 @@ defmodule RecsDb.RecordInFile do
          defp text_given({:ok, _, _} = read, text_lines), do: if(text(text_lines) == "", do: {:error, 0, "this record has no text"}, else: read)
          defp text_given(fault, _text_lines), do: fault
        
       -  defp form(kind, text_lines, cites, at) do
       +  defp form(kind, text_lines, cites, unopened) do
            # IO-232 §text: A record in a file
            text_lines = with [] <- Enum.drop_while(text_lines, &(elem(&1, 0) == "")), do: text_lines
            lines = Enum.map(text_lines, &elem(&1, 0))
       @@ -343,7 +360,7 @@ defmodule RecsDb.RecordInFile do
                line =
                  case Enum.at(text_lines, i) do
                    {_, n} -> n + 1
       -            nil -> at + 1
       +            nil -> unopened
                  end
        
                {:error, {line, message}}

4. The replay: step 5 of task 5, its second test alone, with the code before this task as the old. `REAL` ends `changed 0`. `UNSENT` ends `changed 1`: the copy of recs_db/test/fixtures/sent-twice with its `#+PROPOSAL:` line taken out has 8 lines, and was refused at line 9, which it does not have; it is refused at line 8.
5. Mend inference 1 of inferences.md, and reification checks 6 and 7 of epic-1-story-1-checks.md, to say what step 2 gives.
6. Commit: `git add recs_db docs/trf && git commit -q -m "recs-db names no line past a file's last, and refuses a revision file's empty title"`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
7. Found by a second review of the branch: a proposal file's `#+TITLE:` or `#+SOURCE_RECORD:` that is there and empty was refused at line 1, whatever line it stands on. For `IO-224 §title, §source-record: A proposal file`, `BR-309: A file or object not wholly in its form is refused whole` and `UI-188: The reply recs-db gives when it refuses a file`, the first wrong line is given. The test and the code, on the work of step 6: `block 7 >$P/empty.patch; git apply --include='recs_db/test/*' $P/empty.patch`, see it fail, `(. $P/env.sh; tests t7 recs_db)` saying `489 tests, 1 failure (11 excluded)`; then `git apply --include='recs_db/lib/*' $P/empty.patch`, and it ends with `489 tests, 0 failures (11 excluded)`. The replay of step 4, with the code before this step as the old, ends `changed 0` in both its lines. Commit the two with this step.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index d36c6461..e00d32b4 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -182,7 +182,7 @@ defmodule RecsDb.ProposalFile do
                    # BR-310 §1: recs-db does not send a file twice
                    name == "PROPOSAL" -> {acc, faults ++ [{i + 1, "this file was sent already, as #{value}; a change to #{value} goes in a revision file"}]}
                    is_map_key(acc, name) ->
       -              kept = if acc[name].value == "", do: Map.put(acc, name, %{value: value, line: i + 1}), else: acc
       +              kept = if acc[name].value == "" and value != "", do: Map.put(acc, name, %{value: value, line: i + 1}), else: acc
                      {kept, faults ++ [{i + 1, "#{name} is written twice in this file"}]}
                    true -> {Map.put(acc, name, %{value: value, line: i + 1}), faults}
                  end
       @@ -204,10 +204,14 @@ defmodule RecsDb.ProposalFile do
              else: {:error, {line, "#{s} is the handle of no record of this file, and the identifier of none it retires"}}
          end
        
       -  defp source_record(_, _chunks, _outlines), do: {:error, {1, "this file has no #+SOURCE_RECORD"}}
       +  defp source_record(kept, _chunks, _outlines), do: {:error, {empty_at(kept, "SOURCE_RECORD"), "this file has no #+SOURCE_RECORD"}}
        
          defp title(%{"TITLE" => %{value: t}}) when t != "", do: {:ok, t}
       -  defp title(_), do: {:error, {1, "this file has no #+TITLE"}}
       +  defp title(kept), do: {:error, {empty_at(kept, "TITLE"), "this file has no #+TITLE"}}
       +
       +  # IO-224 §title, §source-record: A proposal file
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp empty_at(kept, name), do: if(is_map_key(kept, name), do: kept[name].line, else: 1)
        
          defp items(chunks, op) do
            results = Enum.map(chunks, &item(&1, op))
       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 0c7931f0..e3ef9d70 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -1057,5 +1057,24 @@ defmodule RecsDb.ProposalFileTest do
        
              assert past == [], "each refusal names a line the file has"
            end
       +
       +    # IO-224 §title, §source-record: A proposal file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "an empty title or source record keyword is refused at the line it stands on, the first wrong line first" do
       +      record = "\n* ?a A\n#{@drawer}x\n"
       +
       +      for {keywords, given} <- [
       +            {"#+SOURCE_RECORD: ?a\n#+TITLE:\n", "2: this file has no #+TITLE"},
       +            {"#+TITLE: T\n#+SOURCE_RECORD:\n", "2: this file has no #+SOURCE_RECORD"},
       +            {"\n#+TITLE:  \n#+SOURCE_RECORD: ?a\n", "2: this file has no #+TITLE"},
       +            {"#+TITLE:\n#+SOURCE_RECORD:\n", "1: this file has no #+TITLE"},
       +            {"#+SOURCE_RECORD:\n#+TITLE:\n", "1: this file has no #+SOURCE_RECORD"},
       +            {"#+AUTHOR: Ola\n#+TITLE:\n#+SOURCE_RECORD: ?a\n", "1: AUTHOR is no keyword this file reads"}
       +          ] do
       +        p = file(keywords <> record)
       +        assert ProposalFile.read(p) == {:error, "#{p}:#{given}"}, "#{inspect(keywords)} gives #{given}"
       +      end
       +    end
          end
        end
