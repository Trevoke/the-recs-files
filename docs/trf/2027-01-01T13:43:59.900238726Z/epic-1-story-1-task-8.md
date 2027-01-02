---
carried-out: 6794f8ba
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-first-wrong-line in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-8.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `UI-188: The reply recs-db gives when it refuses a file`, which has recs-db say what is wrong, and `BR-316 §6: A file or object is read in any case or order only where this rule says`: a use case whose "Stakeholders and interests" is empty, and written again with an interest under it, is refused at the second heading. Where neither holds one, it has no interest, and the first is given.
   - For `BR-309: A file or object not wholly in its form is refused whole` and `IO-224: A proposal file`: a line of a move above its `:PROPERTIES:`, an empty one too, or under its `:END:`, is refused, in a proposal file and in a revision file, and the first wrong line is still the one given. Empty lines under `:END:`, which IO-224 shows, are read; that test passes at once.
   - For `BR-309: A file or object not wholly in its form is refused whole`, `IO-224: A proposal file`, `IO-203: A revision file` and `BR-316 §2: A file or object is read in any case or order only where this rule says`: each keyword written twice is refused at the second, whatever its case; and the first is the one read.

   `(. $P/env.sh; tests red recs_db test/recs_db/proposal_file_test.exs)` ends with `72 tests, 3 failures`: "a use case's interests written under a second heading …", "a line of a move outside its edges …" and "a keyword written twice …".

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 1d9bb7b6..ef0c923d 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -313,6 +313,71 @@ defmodule RecsDb.ProposalFileTest do
            end
          end
        
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  # IO-216: The text of a use case
       +  # BR-316 §6: A file or object is read in any case or order only where this rule says
       +  test "a use case's interests written under a second heading are refused at that heading, not as none" do
       +    head = "#+TITLE: T\n#+SOURCE_RECORD: ?lend\n\n* ?lend Lend\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Stakeholders and interests\n** Stakeholders and interests\n"
       +    scenario = "** Main success scenario\n1. x\n"
       +    p = file(head <> "- i1. Borrower – wants to keep the book.\n" <> scenario)
       +    assert ProposalFile.read(p) == {:error, "#{p}:15: Stakeholders and interests is written twice"}, "the second heading is the wrong line, as an interest stands under it"
       +    p = file(head <> scenario)
       +    assert ProposalFile.read(p) == {:error, "#{p}:14: this use case has no interest, and its level is User goal"}, "where neither holds an interest, the first heading is the wrong line"
       +  end
       +
       +  # IO-224: A proposal file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  test "a line of a move outside its edges is refused at that line, in a proposal file and in a revision file" do
       +    above = "this line stands between the move's heading and its :PROPERTIES:"
       +    below = "a move has no text under its edges"
       +
       +    for {read, head, to} <- [{:read, "#+TITLE: T\n#+SOURCE_RECORD: EX-4\n\n* Retire EX-4 Use pub/sub\nGone.\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n\n", "?a"}, {:read_revision, "#+REVISES: TRF-1\n\n", "EX-9"}],
       +        edges = ":PROPERTIES:\n:CITES: EX-3 to #{to}\n:END:\n",
       +        {said, under, at, given} <- [
       +          {"words above the edges", "Stray words.\n" <> edges, 1, above},
       +          {"an empty line above the edges", "\n" <> edges, 1, above},
       +          {"words under the edges", edges <> "Stray words.\n", 4, below},
       +          {"words under the edges, after an empty line", edges <> "\nStray words.\n", 5, below},
       +          {"edges a second time", edges <> edges, 4, below},
       +          {"words above the edges and a wrong edge", "Stray words.\n" <> String.replace(edges, "CITES", "KIND"), 1, above},
       +          {"words under a wrong edge", String.replace(edges, "CITES", "KIND") <> "Stray words.\n", 2, "KIND is no edge a move moves"}
       +        ] do
       +      p = file(head <> "* Move EX-5 Return a book\n" <> under)
       +      line = length(String.split(head, "\n")) + at
       +      assert apply(ProposalFile, read, [p]) == {:error, "#{p}:#{line}: #{given}"}, "#{read} of a move with #{said} points at line #{line}"
       +    end
       +  end
       +
       +  # IO-224: A proposal file
       +  # IO-203: A revision file
       +  test "empty lines after a move's edges are read" do
       +    move = "* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:END:\n"
       +    assert_match {:ok, %{payload: %{"moves" => [_, _]}}} = ProposalFile.read_revision(file("#+REVISES: TRF-1\n\n" <> move <> "\n\n" <> String.replace(move, "EX-5", "EX-6") <> "\n")), "both moves are read"
       +  end
       +
       +  # IO-224: A proposal file
       +  # IO-203: A revision file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # BR-316 §2: A file or object is read in any case or order only where this rule says
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  test "a keyword written twice is refused at the second, in a proposal file and in a revision file, whatever its case" do
       +    record = "\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n"
       +
       +    for {read, keywords, given} <- [
       +          {:read, "#+TITLE: U\n#+TITLE: T\n#+SOURCE_RECORD: ?a\n", "2: TITLE is written twice in this file"},
       +          {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+title: T\n", "3: TITLE is written twice in this file"},
       +          {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?a\n#+SOURCE_RECORD: ?a\n", "3: SOURCE_RECORD is written twice in this file"},
       +          {:read, "#+TITLE: T\n#+SOURCE_RECORD: ?b\n#+SOURCE_RECORD: ?a\n", "2: ?b is the handle of no record of this file, and the identifier of none it retires"},
       +          {:read_revision, "#+REVISES: TRF-1\n#+REVISES: TRF-2\n", "2: REVISES is written twice in this file"},
       +          {:read_revision, "#+REVISES: first\n#+REVISES: TRF-2\n", "1: first is no identifier"},
       +          {:read_revision, "#+REVISES: TRF-1\n#+TITLE: U\n#+TITLE: T\n", "3: TITLE is written twice in this file"}
       +        ] do
       +      p = file(keywords <> record)
       +      assert apply(ProposalFile, read, [p]) == {:error, "#{p}:#{given}"}, "#{read} of #{inspect(keywords)} gives #{given}"
       +    end
       +  end
       +
          # BR-309: A file or object not wholly in its form is refused whole
          # IO-232 §kind: A record in a file
          # UI-188: The reply recs-db gives when it refuses a file

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`.
   - record_text.ex: `uc_no_interest` reads what stands under every "Stakeholders and interests" together.
   - proposal_file.ex: `move_parts` parts a move's lines into those above its edges, its edges and those under them; `outside_edges` gives the wrong ones to the list `first_refused` chooses the lowest line of. `keywords` gives a keyword it holds already to the same list, and keeps the first.

   The command of step 2, with `green` for `red`, ends with `72 tests, 0 failures`. Then the whole suite: `(. $P/env.sh; tests all recs_db)` ends with `474 tests, 0 failures (11 excluded)`. Nothing under service/ changes.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index b38a12df..612cc1cf 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -70,7 +70,7 @@ defmodule RecsDb.ProposalFile do
              unread(sent) ++
              added_with_identifier(outlines) ++
              List.wrap(RecordInFile.handle_fault(outlines)) ++
       -      List.wrap(RecordInFile.edge_given_twice(outlines)) ++ moves_to_fault(chunks, outlines, op)
       +      List.wrap(RecordInFile.edge_given_twice(outlines)) ++ outside_edges(chunks) ++ moves_to_fault(chunks, outlines, op)
          end
        
          # IO-224: A proposal file
       @@ -162,6 +162,7 @@ defmodule RecsDb.ProposalFile do
                    name not in allowed -> {acc, faults ++ [{i + 1, "#{name} is no keyword this file reads"}]}
                    # BR-310 §1: recs-db does not send a file twice
                    name == "PROPOSAL" -> {acc, faults ++ [{i + 1, "this file was sent already, as #{value}; a change to #{value} goes in a revision file"}]}
       +            is_map_key(acc, name) -> {acc, faults ++ [{i + 1, "#{name} is written twice in this file"}]}
                    true -> {Map.put(acc, name, %{value: value, line: i + 1}), faults}
                  end
        
       @@ -261,12 +262,10 @@ defmodule RecsDb.ProposalFile do
        
          # IO-224: A proposal file
          # BR-309: A file or object not wholly in its form is refused whole
       -  defp move_lines(%{lines: lines}, id) do
       -    lines
       -    |> Enum.drop_while(fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
       -    |> Enum.drop(1)
       -    |> Enum.take_while(fn {l, _} -> String.upcase(l) != ":END:" end)
       -    |> Enum.map(fn {line, i} ->
       +  defp move_lines(c, id) do
       +    {_above, edges, _below} = move_parts(c)
       +
       +    Enum.map(edges, fn {line, i} ->
              with [_, name, value] <- Regex.run(~r/^:([A-Za-z_]+):\s(.*)$/, line),
                   rel = String.upcase(name),
                   true <- rel in @moved || {:not_moved, rel},
       @@ -281,6 +280,24 @@ defmodule RecsDb.ProposalFile do
            end)
          end
        
       +  # IO-224: A proposal file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp outside_edges(chunks) do
       +    Enum.flat_map(Enum.filter(chunks, &move?/1), fn c ->
       +      {above, _edges, below} = move_parts(c)
       +
       +      for({_, i} <- above, do: {i + 1, "this line stands between the move's heading and its :PROPERTIES:"}) ++
       +        for({line, i} <- below, String.trim(line) != "", do: {i + 1, "a move has no text under its edges"})
       +    end)
       +  end
       +
       +  # IO-224: A proposal file
       +  defp move_parts(%{lines: lines}) do
       +    {above, from} = Enum.split_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
       +    {edges, below} = from |> Enum.drop(1) |> Enum.split_while(fn {l, _} -> String.upcase(l) != ":END:" end)
       +    {above, edges, Enum.drop(below, 1)}
       +  end
       +
          defp moved(value, record, rel) do
            value
            |> String.split("; ")
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index 135878ea..0dbf5e07 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -1065,8 +1065,9 @@ defmodule RecsDb.RecordText do
          # IO-216: The text of a use case
          # BR-309: A file or object not wholly in its form is refused whole
          defp uc_no_interest(headings) do
       -    for %{name: "Stakeholders and interests"} = s <- headings, above_subfunction?(headings), not Enum.any?(s.body, fn {line, _, block} -> not block and String.trim(line) != "" end),
       -        do: {:error, s.at, no_interest(headings)}
       +    held = Enum.filter(headings, &(&1.name == "Stakeholders and interests"))
       +    written? = Enum.any?(held, fn s -> Enum.any?(s.body, fn {line, _, block} -> not block and String.trim(line) != "" end) end)
       +    for s <- Enum.take(held, 1), above_subfunction?(headings), not written?, do: {:error, s.at, no_interest(headings)}
          end
        
          defp uc_interests(headings) do

4. What is answered otherwise, and that no proposal or revision file of this system is: `block 4 >$P/changed.exs; mkdir $P/old; for f in record_text record_in_file proposal_file; do git show HEAD:recs_db/lib/recs_db/$f.ex | sed -E 's/RecsDb\.(RecordText|RecordInFile|ProposalFile)/Old.\1/g' >$P/old/$f.ex; done; cp $P/changed.exs recs_db/test/recs_db/changed_test.exs; (. $P/env.sh; tests changed recs_db test/recs_db/changed_test.exs); rm recs_db/test/recs_db/changed_test.exs; grep -E 'CHANGED|REAL|UNSENT|DIFF' $P/out/changed`. It reads, with the code as it was and as it is, three files each broken at one line and at two, and the files under the main checkout as they stand and with what recs-db writes into a sent one taken out of a copy. It ends with `2 tests, 0 failures`; each of the three lines CHANGED ends `otherwise 0`, REAL and UNSENT each end `changed 0`, and no line DIFF is given. Where a DIFF is given, edit no file: stop and report it. It takes some four minutes; `git status --short` then lists no changed_test.exs.

       defmodule RecsDb.ChangedTest do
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
         @muts [end: ":END:", props: ":PROPERTIES:", title: "#+title: U", source: "#+SOURCE_RECORD: ?a", revises: "#+REVISES: TRF-2", held: "** Stakeholders and interests", junk: "nope, ]", edge: "a [[bad", hand: "a [[?zz]]", head: "** Bogus", blank: "", cite: ":USE: x", id: ":IDENTIFIER: UL-3", hid: "* UL-3 Fine", hbad: "* fine Fine", hb: "* ?b B", ret: "* Retire UL-3 x", mv: "* Move UL-3 x", rem: "* Remove UL-3", file: "[[file:gone.png][it]]", png: "[[file:here.png][it]]", open: "#+begin_src html", prop: "#+PROPOSAL: TRF-1", mvl: ":CITES: ADR-7 to ?zz", twice: ":CITES: ADR-1; ADR-1"]
         test "a file is answered otherwise only for the lines now refused" do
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
             new = ["is written twice in this file", "stands between the move's heading and its :PROPERTIES:", "a move has no text under its edges"]
             said = fn {_, now} -> line.(now) and is_binary(elem(now, 1)) and String.contains?(elem(now, 1), new) end
             changed = Enum.filter(all, fn {was, now} -> was != now end)
             refused = Enum.count(changed, fn {was, now} = pair -> ok.(was) and not ok.(now) and said.(pair) end)
             earlier = Enum.count(changed, fn {was, now} = pair -> line.(was) and said.(pair) and elem(now, 0) <= elem(was, 0) end)
             first = Enum.count(changed, fn {was, now} -> line.(was) and line.(now) and elem(now, 0) < elem(was, 0) and elem(now, 0) <= 3 and not said.({was, now}) end)
             twice = Enum.count(changed, fn {was, now} -> line.(was) and line.(now) and elem(was, 1) =~ "has no interest" and elem(now, 0) > elem(was, 0) end)
             other = length(changed) - refused - earlier - first - twice
             IO.puts("CHANGED #{k}: files #{length(all)}, accepted by both alike #{Enum.count(all, fn {was, now} -> ok.(was) and was == now end)}, refused now for a line the forms do not allow #{refused}, pointed now at such a line above the one before #{earlier}, at a first keyword that counts for nothing before #{first}, no longer said to have no interest #{twice}, otherwise #{other}")
             assert other == 0
           end
         end

         def answer(mod, fun, p), do: (case apply(mod, fun, [p]) do {:error, m} -> String.replace(m, p, ""); {:ok, r} -> {:ok, :erlang.phash2(r)} end)
         test "the proposal and revision files of this system are answered as they were, sent or not" do
           root = "/home/stag/src/workbench/recs-files-relatedb/"
           files = Path.wildcard(root <> "{rework-material,evals,reports,recs_db,docs,skills,research_notes}/**/*") |> Enum.filter(&(File.regular?(&1) and not String.contains?(&1, ["/deps/", "/_build/"]) and File.stat!(&1).size < 2_000_000)) |> Enum.filter(&(File.read!(&1) =~ ~r/\A\s*#\+(TITLE|REVISES|SOURCE_RECORD)/i))
           got = for p <- files, fun <- [:read, :read_revision], do: {p, fun, answer(Old.ProposalFile, fun, p), answer(RecsDb.ProposalFile, fun, p)}
           IO.puts("REAL files #{length(files)}, readings #{length(got)}, accepted alike #{Enum.count(got, fn {_, _, o, w} -> match?({:ok, _}, o) and o == w end)}, changed #{Enum.count(got, fn {_, _, o, w} -> o != w end)}")
           for {p, fun, o, w} <- got, o != w, do: IO.puts("DIFF #{fun} #{String.replace_prefix(p, root, "")} | #{inspect(o)} | #{inspect(w)}")
           tmp = Path.join(System.fetch_env!("P"), "unsent.org")
           un = for p <- files, fun <- [:read, :read_revision] do
             File.write!(tmp, File.read!(p) |> String.split("\n") |> Enum.reject(&(&1 =~ ~r/^(#\+PROPOSAL:|:IDENTIFIER:)/i)) |> Enum.join("\n"))
             {p, fun, answer(Old.ProposalFile, fun, tmp), answer(RecsDb.ProposalFile, fun, tmp)}
           end
           IO.puts("UNSENT readings #{length(un)}, accepted alike #{Enum.count(un, fn {_, _, o, w} -> match?({:ok, _}, o) and o == w end)}, changed #{Enum.count(un, fn {_, _, o, w} -> o != w end)}")
           for {p, fun, o, w} <- un, o != w, do: IO.puts("DIFF unsent #{fun} #{String.replace_prefix(p, root, "")} | #{inspect(o)} | #{inspect(w)}")
           assert Enum.all?(got ++ un, fn {_, _, o, w} -> o == w end)
         end
       end

5. Commit: `git commit -q -m "recs-db refuses a line of a move outside its edges and a keyword written twice, and says of interests under a second heading that the heading is written twice" -- recs_db`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. recs_db/recs-db is built anew only once the change is merged; the service needs no new start.
