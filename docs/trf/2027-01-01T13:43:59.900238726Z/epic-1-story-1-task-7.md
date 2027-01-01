---
carried-out: d187cd39
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-first-wrong-line in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-7.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The test, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `UI-188: The reply recs-db gives when it refuses a file`, whose several wrong lines have the first pointed at, alone: eleven files, each with a wrong line above another, the one given being the first. Each is seen to be given the later line today. By `IO-224: A proposal file`, a heading that is no handle, in front of an edge name and of a level, and a move to a record the file does not hold; by `IO-231: A handle or an identifier in a file`, a heading of a revision file that is no name; by `IO-218 §path: An attachment in a record's text`, an attachment that is not there; an identifier the file names already, in front of an edge name, a removal with text under it and a line that is no move; by `BR-310: recs-db does not send a file twice`, an identifier a record carries already and a second line that says the file was sent; and by `IO-216: The text of a use case`, a "Stakeholders and interests" with nothing under it.

   `(. $P/env.sh; tests red recs_db test/recs_db/proposal_file_test.exs)` ends with `1 failure`: "a wrong line is the one given whatever line after it is wrong, in its record or in its move". The test stops at its first file; each of the eleven was seen to be given another line before.

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 98e63265..1d9bb7b6 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -287,6 +287,32 @@ defmodule RecsDb.ProposalFileTest do
            end
          end
        
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  test "a wrong line is the one given whatever line after it is wrong, in its record or in its move" do
       +    head = "#+TITLE: T\n#+SOURCE_RECORD: ?loan\n\n* ?loan Loan\n:PROPERTIES:\n:KIND: UL\n:END:\nA borrowing.\n\n"
       +    revision = "#+REVISES: TRF-1\n\n* UL-3 Loan\n:PROPERTIES:\n:KIND: UL\n:END:\nA borrowing.\n\n"
       +    term = ":PROPERTIES:\n:KIND: UL\n"
       +    use_case = "** Primary actor\nBorrower\n** Scope\nThe library\n** Level\n"
       +    decision = ":PROPERTIES:\n:KIND: ADR\n:END:\n** Context\n"
       +
       +    for {said, read, text, given} <- [
       +          {"a heading that is an identifier, then an edge name", :read, head <> "* UL-3 Fine\n" <> term <> ":USE: ?loan\n:END:\nx\n", "10: a record of a proposal file is headed by a handle"},
       +          {"a heading that is an identifier, then a level", :read, head <> "* UC-3 Renew\n:PROPERTIES:\n:KIND: UC\n:END:\n" <> use_case <> "Task\n** Main success scenario\n1. x\n", "10: a record of a proposal file is headed by a handle"},
       +          {"a heading that is no name, then an edge name, in a revision file", :read_revision, revision <> "* fine Fine\n" <> term <> ":USE: UL-3\n:END:\nx\n", "9: fine is no handle and no identifier"},
       +          {"an attachment that is not there, then a section's name", :read, head <> "* ?screen Screen\n" <> decision <> "[[file:gone.png][it]]\n** Decision\nx\n** Consequences\nx\n** Notes\nx\n", "15: gone.png is no file recs-db can read: no such file or directory"},
       +          {"an identifier the file names already, then an edge name", :read_revision, revision <> "* UL-3 Loan\n" <> term <> ":USE: UL-4\n:END:\nx\n", "9: UL-3 is named twice in this file"},
       +          {"an identifier the file names already, then a removal with text under it", :read_revision, String.replace(revision, "A borrowing.\n\n", "A borrowing.\n\n* Remove UL-3\n") <> "x\n", "9: UL-3 is named twice in this file"},
       +          {"an identifier the file names already, then a line that is no move", :read_revision, revision <> "* Move UL-3 Loan\n:PROPERTIES:\n:CITES: UL-4\n:END:\n", "9: UL-3 is named twice in this file"},
       +          {"an identifier the record carries already, then an edge name", :read, head <> "* ?fine Fine\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-3\n:USE: ?loan\n:END:\nx\n", "13: ?fine carries an identifier already"},
       +          {"a move to a record the file does not hold, then a line that is no move", :read, head <> "* Move UL-3 Fine\n:PROPERTIES:\n:CITES: ADR-7 to ?card\n:USE: x\n:END:\n", "12: ?card heads no record of this file"},
       +          {"a line that says the file was sent, then another", :read, String.replace(head, "?loan\n\n", "?loan\n#+PROPOSAL: TRF-1\n#+PROPOSAL: TRF-2\n\n"), "3: this file was sent already, as TRF-1; a change to TRF-1 goes in a revision file"},
       +          {"an interest's section with nothing under it, then a step", :read, String.replace(head, "UL", "UC") |> String.replace("A borrowing.\n\n", use_case) |> Kernel.<>("User goal\n** Stakeholders and interests\n** Main success scenario\nx\n"), "14: this use case has no interest, and its level is User goal"}
       +        ] do
       +      path = file(text)
       +      assert apply(ProposalFile, read, [path]) == {:error, "#{path}:#{given}"}, "of #{said}, the line given is #{given}"
       +    end
       +  end
       +
          # BR-309: A file or object not wholly in its form is refused whole
          # IO-232 §kind: A record in a file
          # UI-188: The reply recs-db gives when it refuses a file

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`.
   - proposal_file.ex: the cause is that four checks, and that of a move's successor, were made only on a record or a move read whole. Each now reads the headings, edges and lines that `outline` of record_in_file.ex and `move_lines` give of every one, and `first_refused` chooses the lowest line, for `read` and for `read_revision`. `item` reads a record and judges it no further.
   - Each line that says the file was sent is a wrong line of its own.
   - record_text.ex: a "Stakeholders and interests" with nothing under it is one of the wrong lines of a use case's text; one the text lacks is given last, as before.
   - What `recs-db supersede` asks of a record, that it name what it supersedes, stays in cli.ex, made after the file is read: inference 982.

   The command of step 2, with `green` for `red`, ends with `68 tests, 0 failures`. Then the whole suite: `(. $P/env.sh; tests all recs_db)` ends with `470 tests, 0 failures (11 excluded)`. Nothing under service/ changes.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index 5cf77279..b38a12df 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -6,32 +6,20 @@ defmodule RecsDb.ProposalFile do
          def read(path) do
            with {:ok, lines} <- lines(path) do
              {preamble, chunks} = RecordInFile.split(lines)
       -      kept = keywords(preamble, ~w(TITLE SOURCE_RECORD PROPOSAL))
       +      {kept, keyword_faults} = keywords(preamble, ~w(TITLE SOURCE_RECORD PROPOSAL))
              {items, item_faults} = items(chunks, :propose)
       -
       -      outlines = outlines(chunks)
       -
       -      {items, unread} = with_attachments(items, path)
       +      outlines = outlines(chunks, :propose)
       +      sent = sent(outlines, path)
        
              faults =
                RecordInFile.unended(lines) ++
       -          unread ++
       -          file_faults(kept) ++
       -          errors([source_record(elem(kept, 0), chunks, outlines)]) ++
       -          item_faults ++
       -          added_with_identifier(items) ++
       -          List.wrap(RecordInFile.handle_fault(outlines)) ++
       -          List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(items, outlines, :propose)
       -
       -      case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
       -        nil ->
       -          %{"TITLE" => %{value: title}} = elem(kept, 0)
       -          %{"SOURCE_RECORD" => %{value: source}} = elem(kept, 0)
       -          {:ok, read_of(%{"op" => "propose", "title" => title, "source" => source}, items)}
       +          keyword_faults ++
       +          errors([title(kept), source_record(kept, chunks, outlines)]) ++
       +          faults(chunks, outlines, item_faults, sent, :propose)
        
       -        # UI-188: The reply recs-db gives when it refuses a file
       -        {line, message} ->
       -          {:error, RecordInFile.refusal(path, line, message)}
       +      with :ok <- first_refused(faults, path) do
       +        %{"TITLE" => %{value: title}, "SOURCE_RECORD" => %{value: source}} = kept
       +        {:ok, read_of(%{"op" => "propose", "title" => title, "source" => source}, with_attachments(items, sent))}
              end
            end
          end
       @@ -44,59 +32,81 @@ defmodule RecsDb.ProposalFile do
              {preamble, chunks} = RecordInFile.split(lines)
              {kept, keyword_faults} = keywords(preamble, ~w(REVISES TITLE))
              {items, item_faults} = items(chunks, :revise)
       -      outlines = outlines(chunks)
       -
       -      {items, unread} = with_attachments(items, path)
       +      outlines = outlines(chunks, :revise)
       +      sent = sent(outlines, path)
        
              faults =
                RecordInFile.unended(lines) ++
       -          unread ++
                  keyword_faults ++
       -          errors([revises(kept)]) ++
       -          item_faults ++
       -          named_twice(items) ++
       -          added_with_identifier(items) ++
       -          List.wrap(RecordInFile.handle_fault(outlines)) ++
       -          List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(items, outlines, :revise)
       -
       -      case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
       -        nil ->
       -          {:ok, %{value: revises}} = revises(kept)
       +          errors([revises(kept)]) ++ faults(chunks, outlines, item_faults, sent, :revise) ++ named_twice(chunks)
        
       -          base =
       -            case kept["TITLE"] do
       -              %{value: t} when t != "" -> %{"op" => "revise", "proposal" => revises, "title" => t}
       -              _ -> %{"op" => "revise", "proposal" => revises}
       -            end
       +      with :ok <- first_refused(faults, path) do
       +        {:ok, %{value: revises}} = revises(kept)
        
       -          read = read_of(base, items)
       -          {:ok, put_in(read, [:payload, "remove"], for({:remove, r} <- items, do: r.id))}
       +        base =
       +          case kept["TITLE"] do
       +            %{value: t} when t != "" -> %{"op" => "revise", "proposal" => revises, "title" => t}
       +            _ -> %{"op" => "revise", "proposal" => revises}
       +          end
        
       -        # UI-188: The reply recs-db gives when it refuses a file
       -        {line, message} ->
       -          {:error, RecordInFile.refusal(path, line, message)}
       +        read = read_of(base, with_attachments(items, sent))
       +        {:ok, put_in(read, [:payload, "remove"], for({:remove, r} <- items, do: r.id))}
              end
            end
          end
        
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp first_refused(faults, path) do
       +    case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
       +      nil -> :ok
       +      {line, message} -> {:error, RecordInFile.refusal(path, line, message)}
       +    end
       +  end
       +
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp faults(chunks, outlines, item_faults, sent, op) do
       +    item_faults ++
       +      misnamed(outlines, op) ++
       +      unread(sent) ++
       +      added_with_identifier(outlines) ++
       +      List.wrap(RecordInFile.handle_fault(outlines)) ++
       +      List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(chunks, outlines, op)
       +  end
       +
       +  # IO-224: A proposal file
       +  # IO-231: A handle or an identifier in a file
       +  defp misnamed(outlines, :propose),
       +    do: for(r <- outlines, not RecordInFile.handle?(r.name), do: {r.line, "a record of a proposal file is headed by a handle"})
       +
       +  defp misnamed(outlines, :revise), do: for(r <- outlines, fault = RecordInFile.name_fault(r.name), do: {r.line, fault})
       +
          # IO-218 §sent, §path: An attachment in a record's text
       -  # IO-230 §attachments: A proposal as sent to the service
       +  defp sent(outlines, path) do
       +    for r <- outlines, {given, line} <- RecordInFile.sent(r),
       +        do: %{record: r.line, given: given, line: line, read: File.read(Path.expand(given, Path.dirname(path)))}
       +  end
       +
       +  # IO-218 §path: An attachment in a record's text
          # BR-309: A file or object not wholly in its form is refused whole
       -  defp with_attachments(items, path) do
       -    Enum.map_reduce(items, [], fn
       -      {:record, r}, faults ->
       -        read = for {given, line} <- RecordInFile.sent(r), do: {given, line, File.read(Path.expand(given, Path.dirname(path)))}
       -        attachments = for {given, _, {:ok, bytes}} <- read, into: %{}, do: {given, Base.encode64(bytes)}
       -        unread = for {given, line, {:error, why}} <- read, do: {line, "#{given} is no file recs-db can read: #{:file.format_error(why)}"}
       -        {{:record, if(attachments == %{}, do: r, else: Map.put(r, "attachments", attachments))}, faults ++ unread}
       -
       -      item, faults ->
       -        {item, faults}
       +  defp unread(sent),
       +    do: for(%{read: {:error, why}} = s <- sent, do: {s.line, "#{s.given} is no file recs-db can read: #{:file.format_error(why)}"})
       +
       +  # IO-230 §attachments: A proposal as sent to the service
       +  defp with_attachments(items, sent) do
       +    bytes = for %{read: {:ok, bytes}} = s <- sent, do: {s.record, s.given, Base.encode64(bytes)}
       +
       +    Enum.map(items, fn
       +      {:record, r} ->
       +        attachments = for {line, given, base64} <- bytes, line == r.line, into: %{}, do: {given, base64}
       +        {:record, if(attachments == %{}, do: r, else: Map.put(r, "attachments", attachments))}
       +
       +      item ->
       +        item
            end)
          end
        
       -  defp outlines(chunks),
       -    do: for(c <- chunks, not retirement?(c), not move?(c), not removal?(c), do: RecordInFile.outline(c))
       +  defp outlines(chunks, op),
       +    do: for(c <- chunks, not retirement?(c), not move?(c), op == :propose or not removal?(c), do: RecordInFile.outline(c))
        
          defp revises(%{"REVISES" => %{value: p, line: line} = kept}) when p != "" do
            if RecordInFile.identifier?(p),
       @@ -106,12 +116,10 @@ defmodule RecsDb.ProposalFile do
        
          defp revises(_), do: {:error, {1, "this file has no #+REVISES"}}
        
       -  defp named_twice(items) do
       -    items
       -    |> Enum.flat_map(fn
       -      {:record, r} -> if r["id"], do: [{r["id"], r.line}], else: []
       -      {_, r} -> [{r.id, r.line}]
       -    end)
       +  defp named_twice(chunks) do
       +    chunks
       +    |> Enum.map(fn c -> {c.heading |> String.replace(~r/^\* ((Retire|Move|Remove) )?/, "") |> String.split(" ") |> hd(), c.at + 1} end)
       +    |> Enum.reject(fn {name, _} -> RecordInFile.handle?(name) end)
            |> Enum.reduce({MapSet.new(), []}, fn {id, line}, {seen, faults} ->
              if MapSet.member?(seen, id),
                do: {seen, faults ++ [{line, "#{id} is named twice in this file"}]},
       @@ -121,17 +129,8 @@ defmodule RecsDb.ProposalFile do
          end
        
          # BR-310 §2, §4: recs-db does not send a file twice
       -  defp added_with_identifier(items),
       -    do:
       -      for(
       -        {:record, r} <- items,
       -        r["handle"],
       -        r.identifier,
       -        do: {Enum.find_value(r.edges, &(&1.name == "IDENTIFIER" && &1.line)), "#{r.name} carries an identifier already"}
       -      )
       -
       -  defp file_faults({kept, faults}),
       -    do: faults ++ errors([not_sent(kept), title(kept)])
       +  defp added_with_identifier(outlines),
       +    do: for(%{"handle" => name} = r <- outlines, %{name: "IDENTIFIER", line: line} <- r.edges, do: {line, "#{name} carries an identifier already"})
        
          defp errors(results), do: for({:error, fault} <- results, do: fault)
        
       @@ -157,9 +156,14 @@ defmodule RecsDb.ProposalFile do
                [_, name, value] ->
                  name = String.upcase(name)
        
       -          if name in allowed,
       -            do: {Map.put(acc, name, %{value: String.trim(value), line: i + 1}), faults},
       -            else: {acc, faults ++ [{i + 1, "#{name} is no keyword this file reads"}]}
       +          value = String.trim(value)
       +
       +          cond do
       +            name not in allowed -> {acc, faults ++ [{i + 1, "#{name} is no keyword this file reads"}]}
       +            # BR-310 §1: recs-db does not send a file twice
       +            name == "PROPOSAL" -> {acc, faults ++ [{i + 1, "this file was sent already, as #{value}; a change to #{value} goes in a revision file"}]}
       +            true -> {Map.put(acc, name, %{value: value, line: i + 1}), faults}
       +          end
        
                nil ->
                  if String.trim(line) == "",
       @@ -169,13 +173,6 @@ defmodule RecsDb.ProposalFile do
            end)
          end
        
       -  defp not_sent(%{"PROPOSAL" => %{value: p, line: line}}),
       -    do:
       -      {:error,
       -       {line, "this file was sent already, as #{p}; a change to #{p} goes in a revision file"}}
       -
       -  defp not_sent(_), do: :ok
       -
          defp source_record(%{"SOURCE_RECORD" => %{value: s, line: line}}, chunks, outlines) when s != "" do
            handles = for r <- outlines, r["handle"], do: r["handle"]
            retired = for %{heading: "* Retire " <> rest} <- chunks, do: hd(String.split(rest, " ", parts: 2))
       @@ -211,16 +208,8 @@ defmodule RecsDb.ProposalFile do
        
          defp item(%{heading: "* Move " <> rest} = c, _op), do: unnamed(c, rest) || move(c, rest)
        
       -  defp item(c, op) do
       -    with {:ok, r} <- RecordInFile.read_fault(c) do
       -      named = RecordInFile.name_fault(r.name)
       -
       -      cond do
       -        op == :propose and not RecordInFile.handle?(r.name) -> {:error, {r.line, "a record of a proposal file is headed by a handle"}}
       -        named -> {:error, {r.line, named}}
       -        true -> {:ok, {:record, r}}
       -      end
       -    end
       +  defp item(c, _op) do
       +    with {:ok, r} <- RecordInFile.read_fault(c), do: {:ok, {:record, r}}
          end
        
          # IO-224: A proposal file
       @@ -258,37 +247,38 @@ defmodule RecsDb.ProposalFile do
        
          # IO-224: A proposal file
          # BR-309: A file or object not wholly in its form is refused whole
       -  defp move(%{at: at, lines: lines}, rest) do
       +  defp move(%{at: at} = c, rest) do
            [id | title] = String.split(rest, " ", parts: 2)
       +    read = move_lines(c, id)
       +    moves = for {:ok, moves} <- read, mv <- moves, do: mv
        
       +    case errors(read) do
       +      [first | _] -> {:error, first}
       +      [] when moves == [] -> {:error, {at + 1, "the move of #{id} gives no edge"}}
       +      [] -> {:ok, {:move, %{id: id, name: id, title: List.first(title, ""), line: at + 1, moves: moves}}}
       +    end
       +  end
       +
       +  # IO-224: A proposal file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp move_lines(%{lines: lines}, id) do
            lines
            |> Enum.drop_while(fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
            |> Enum.drop(1)
            |> Enum.take_while(fn {l, _} -> String.upcase(l) != ":END:" end)
       -    |> Enum.reduce_while({:ok, []}, fn {line, i}, {:ok, acc} ->
       +    |> Enum.map(fn {line, i} ->
              with [_, name, value] <- Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line),
                   rel = String.upcase(name),
                   true <- rel in @moved || {:not_moved, rel},
                   {:ok, moves} <- moved(value, id, rel),
                   nil <- Enum.find_value(moves, &(RecordInFile.name_fault(&1["edge"]["to"]) || RecordInFile.name_fault(&1["successor"]))) do
       -        {:cont, {:ok, acc ++ Enum.map(moves, &Map.put(&1, :line, i + 1))}}
       +        {:ok, Enum.map(moves, &Map.put(&1, :line, i + 1))}
              else
       -        {:not_moved, rel} -> {:halt, {:error, {i + 1, "#{rel} is no edge a move moves"}}}
       -        fault when is_binary(fault) -> {:halt, {:error, {i + 1, fault}}}
       -        _ -> {:halt, {:error, {i + 1, "this line is no move of an edge"}}}
       +        {:not_moved, rel} -> {:error, {i + 1, "#{rel} is no edge a move moves"}}
       +        fault when is_binary(fault) -> {:error, {i + 1, fault}}
       +        _ -> {:error, {i + 1, "this line is no move of an edge"}}
              end
            end)
       -    |> case do
       -      {:ok, []} ->
       -        {:error, {at + 1, "the move of #{id} gives no edge"}}
       -
       -      {:ok, moves} ->
       -        {:ok,
       -         {:move, %{id: id, name: id, title: List.first(title, ""), line: at + 1, moves: moves}}}
       -
       -      error ->
       -        error
       -    end
          end
        
          defp moved(value, record, rel) do
       @@ -313,11 +303,12 @@ defmodule RecsDb.ProposalFile do
            end)
          end
        
       -  defp moves_to_fault(items, outlines, op) do
       +  defp moves_to_fault(chunks, outlines, op) do
            headed = for r <- outlines, r["handle"], into: MapSet.new(), do: r["handle"]
        
       -    for {:move, m} <- items,
       -        mv <- m.moves,
       +    for %{heading: "* Move " <> id} = c <- chunks,
       +        {:ok, moves} <- move_lines(c, id),
       +        mv <- moves,
                not MapSet.member?(headed, mv["successor"]),
                not (op == :revise and RecordInFile.identifier?(mv["successor"])),
                do: {mv.line, "#{mv["successor"]} heads no record of this file"}
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index 5a23fcef..aaba934c 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -96,7 +96,7 @@ defmodule RecsDb.RecordInFile do
            [name | _] = String.split(heading, " ", parts: 2)
            {edges, _fault, text_lines} = drawer(lines)
            handle = if handle?(name), do: %{"handle" => name}, else: %{}
       -    Map.merge(handle, %{line: at + 1, edges: edges, text_lines: text_lines})
       +    Map.merge(handle, %{name: name, line: at + 1, edges: edges, text_lines: text_lines})
          end
        
          # IO-218 §sent: An attachment in a record's text
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index 98cecc62..135878ea 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -212,9 +212,9 @@ defmodule RecsDb.RecordText do
                 named = with(:ok <- uc_names(headings), do: uc_required(headings)),
                 read = uc_sections(headings),
                 level = uc_level(headings),
       -         nil <- first_fault([named, read, level]),
       +         nil <- first_fault([named, read, level | uc_no_interest(headings)]),
                 {:ok, sections} = read,
       -         :ok <- uc_interests(headings, sections) do
       +         :ok <- uc_interests(headings) do
              fields =
                @uc_fields
                |> Enum.flat_map(fn {heading, field} ->
       @@ -1064,15 +1064,20 @@ defmodule RecsDb.RecordText do
        
          # IO-216: The text of a use case
          # BR-309: A file or object not wholly in its form is refused whole
       -  defp uc_interests(headings, sections) do
       -    level = headings |> uc_body("Level") |> field_text()
       -    interests = Enum.find(headings, %{at: 0}, &(&1.name == "Stakeholders and interests"))
       +  defp uc_no_interest(headings) do
       +    for %{name: "Stakeholders and interests"} = s <- headings, above_subfunction?(headings), not Enum.any?(s.body, fn {line, _, block} -> not block and String.trim(line) != "" end),
       +        do: {:error, s.at, no_interest(headings)}
       +  end
        
       -    if level in @above_subfunction and not Enum.any?(sections, &(&1["kind"] == "Interest")),
       -      do: {:error, interests.at, "this use case has no interest, and its level is #{level}"},
       +  defp uc_interests(headings) do
       +    if above_subfunction?(headings) and not Enum.any?(headings, &(&1.name == "Stakeholders and interests")),
       +      do: {:error, 0, no_interest(headings)},
              else: :ok
          end
        
       +  defp above_subfunction?(headings), do: field_text(uc_body(headings, "Level")) in @above_subfunction
       +  defp no_interest(headings), do: "this use case has no interest, and its level is #{field_text(uc_body(headings, "Level"))}"
       +
          defp uc_sections(headings) do
            headings
            |> Enum.filter(&Map.has_key?(@uc_lines, &1.name))

4. That no file accepted before is refused after, or the other way: `block 4 >$P/same.exs; mkdir $P/old; for f in record_text record_in_file proposal_file; do git show HEAD:recs_db/lib/recs_db/$f.ex | sed -E 's/RecsDb\.(RecordText|RecordInFile|ProposalFile)/Old.\1/g' >$P/old/$f.ex; done; cp $P/same.exs recs_db/test/recs_db/same_test.exs; (. $P/env.sh; tests same recs_db test/recs_db/same_test.exs); rm recs_db/test/recs_db/same_test.exs; grep SAME $P/out/same`. It reads three files, each broken at one line and at two, with the code as it was and as it is. Each of the three lines it gives says `accepted by one alone or read otherwise 0` and `pointed at a later line 0`. It takes two minutes; `git status --short` then lists no same_test.exs.

       defmodule RecsDb.SameTest do
         use ExUnit.Case
         @moduletag timeout: :infinity
         for f <- ~w(record_text record_in_file proposal_file), do: Code.require_file(Path.join([System.fetch_env!("P"), "old", f <> ".ex"]))
         def g(mod, fun, p) do
           case apply(mod, fun, [p]) do
             {:error, m} -> [l | _] = String.split(m, "\n"); [_, n, msg] = Regex.run(~r/:(\d+): (.*)$/, String.replace_prefix(l, p, "")); {String.to_integer(n), msg}
             {:ok, r} -> {:ok, :erlang.phash2(r)} end
         rescue e -> {:raise, Exception.message(e) |> String.slice(0, 90)}
         end
         @uc ":PROPERTIES:\n:KIND: UC\n:CITES: ADR-1\n:END:\n** Primary actor\nA\n** Scope\nS\n** Level\nUser goal\n** Stakeholders and interests\n- i1. A – wants\n** Main success scenario\n1. x\n"
         @adr ":PROPERTIES:\n:KIND: ADR\n:CITES: ADR-1\n:END:\n** Context\nc\n** Decision\nd [[ADR-1]]\n** Consequences\ne\n"
         @files [
           {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n" <> @uc <> "\n* ?b B\n:PROPERTIES:\n:KIND: UL\n:USES: ?a\n:END:\nx [[?a][a]]\n\n* Retire ADR-7 Old\nGone.\n\n* Move UL-3 T\n:PROPERTIES:\n:CITES: ADR-7 to ?b\n:USES: UL-8 to ?b\n:END:\n"},
           {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n\n* ?a A\n" <> @adr <> "\n* ?b B\n:PROPERTIES:\n:KIND: DD\n:IMPORTS: ?c\n:END:\n[[?c]]\n#+begin_src lean\n/-- A. -/\nstructure A where\n  /-- P. -/\n  v1 : 1 > 0\n#+end_src\n\n* ?c C\n:PROPERTIES:\n:KIND: DD\n:END:\n#+begin_src lean\nx\n#+end_src\n"},
           {:read_revision, "#+REVISES: TRF-1\n#+TITLE: T\n\n* UC-3 A\n" <> @uc <> "\n* ?b B\n" <> @adr <> "\n* Remove UL-5\n\n* Retire ADR-7 Old\nGone.\n\n* Move UL-3 T\n:PROPERTIES:\n:CITES: ADR-7 to ?b\n:USES: UL-8 to UL-9\n:END:\n"}
         ]
         @muts [junk: "nope, ]", edge: "a [[bad", hand: "a [[?zz]]", head: "** Bogus", blank: "", cite: ":USE: x", id: ":IDENTIFIER: UL-3", hid: "* UL-3 Fine", hbad: "* fine Fine", hb: "* ?b B", ret: "* Retire UL-3 x", mv: "* Move UL-3 x", rem: "* Remove UL-3", file: "[[file:gone.png][it]]", png: "[[file:here.png][it]]", open: "#+begin_src html", prop: "#+PROPOSAL: TRF-1", mvl: ":CITES: ADR-7 to ?zz", twice: ":CITES: ADR-1; ADR-1"]
         test "a file is accepted now exactly where it was" do
           dir = Path.dirname(RecsDb.TestTmp.path("p")); p = Path.join(dir, "fuzz.org"); File.write!(Path.join(dir, "here.png"), "p")
           for {{fun, text}, k} <- Enum.with_index(@files) do
             base = String.split(text, "\n"); n = length(base)
             run = fn lines -> File.write!(p, Enum.join(lines, "\n")); {g(Old.ProposalFile, fun, p), g(RecsDb.ProposalFile, fun, p)} end
             assert {{:ok, read}, {:ok, read}} = run.(base)
             single = for i <- 1..(n - 1), {m, l} <- @muts, do: {i, m, l, run.(List.replace_at(base, i - 1, l))}
             pairs = for {i, m, l, {_, a}} <- single, {j, m2, l2, {_, b}} <- single, i < j, is_integer(elem(a, 0)), is_integer(elem(b, 0)), rem(:erlang.phash2({i, m, j, m2}), 4) == 0,
                       do: {i, m, j, m2, a, b, run.(base |> List.replace_at(i - 1, l) |> List.replace_at(j - 1, l2))}
             all = Enum.map(single, &elem(&1, 3)) ++ Enum.map(pairs, &elem(&1, 6))
             ok = &match?({:ok, _}, &1)
             line = &is_integer(elem(&1, 0))
             apart = Enum.count(all, fn {was, now} -> (ok.(was) or ok.(now)) and was != now end)
             later = Enum.count(all, fn {was, now} -> line.(was) and line.(now) and elem(now, 0) > elem(was, 0) end)
             earlier = Enum.count(all, fn {was, now} -> line.(was) and line.(now) and elem(now, 0) < elem(was, 0) end)
             raised = Enum.count(all, fn {was, now} -> :raise in [elem(was, 0), elem(now, 0)] end)
             IO.puts("SAME #{k}: files #{length(all)}, accepted by both alike #{Enum.count(all, fn {was, now} -> ok.(was) and was == now end)}, accepted by one alone or read otherwise #{apart}, pointed at a later line #{later}, at an earlier #{earlier}, raised #{raised}")
             assert {apart, later, raised} == {0, 0, 0}
           end
         end
       end

5. Commit: `git commit -q -m "recs-db makes each check of a file on every record and move of it, and points at the first wrong line" -- recs_db`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. recs_db/recs-db is built anew only once the change is merged; the service needs no new start.
