---
carried-out: 5f9c1650
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-file-forms in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:14:34.066710768Z/epic-1-story-1-task-5.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The sentences. `UI-188: The reply recs-db gives when it refuses a file` has recs-db say in one sentence what is wrong, and no record gives these five, so they wait for the record keeper's agreement. Until each line below holds one after its `=`, this task is not carried out: stop and say so. Each is one line, with no path and no number, and no ", \, | or &. `block 2 >$P/words; grep -c '^[A-Z_]*=.' $P/words` says 5. Then `sed -n 's/^\([A-Z_]*\)=\(.*\)$/s|@\1@|\2|g/p' $P/words >$P/words.sed`, and `said N` prints the patch or script of step N with the sentences in it: `said() { block $1 | sed -f $P/words.sed; }`.
   - RECORD_TITLE: a record's heading gives no title.
   - RECORD_TEXT: a record has no text.
   - RECORD_END: a record's edges have no `:END:`.
   - MOVE_END: a move's edges have no `:END:`.
   - NO_ENTRY: a revision file gives no title, and no record, retirement, move or removal.

       RECORD_TITLE=this record has no title
       RECORD_TEXT=this record has no text
       RECORD_END=this record has no :END:
       MOVE_END=this move has no :END:
       NO_ENTRY=this revision changes no record

3. The tests, first: `said 3 >$P/tests.patch; git apply $P/tests.patch`. Each is for `BR-309: A file or object not wholly in its form is refused whole` and UI-188.
   - `IO-232 §title: A record in a file`, "It has no default": a record with no title is refused at its heading.
   - `IO-232 §text: A record in a file`, "It has no default", and `DD-68 §v2: Proposed record`, "The text is not empty": a record with no text is refused at the line its text would open on, or at its heading where no line follows its edges, as an I/O record with none is now. Where its category's form already says what its text lacks, that is still what is said.
   - `IO-232: A record in a file` and `IO-224: A proposal file`, whose grammars end the edges of a record and of a move with `:END:`: one without it is refused at the last line under its `:PROPERTIES:`. A wrong line above it, or that line itself, is given first, in the words it has now.
   - `IO-203: A revision file`, whose grammar has one record, retirement, move or removal at least: a revision file that gives none, and no title either, is refused at its last keyword. One that gives a title alone is read as it is now: whether it is refused waits for the record keeper, and no test here says either.
   - "each edge becomes the record's cites and supersedes, …" of record_in_file_test.exs reads a record with no text. It gets one, and checks what it checked.
   - See five fail: `(. $P/env.sh; tests t5 recs_db)` says `479 tests, 5 failures (11 excluded)`, the five of "what a record, a move or a revision file must hold and does not".

       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 4b1528dd..e2499ebc 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -870,4 +870,66 @@ defmodule RecsDb.ProposalFileTest do
            p = file("#+REVISES: TRF-7\n\n* Remove ?x\nBecause.\n")
            assert {:error, "#{p}:3: ?x is no identifier"} == ProposalFile.read_revision(p)
          end
       +  describe "what a record, a move or a revision file must hold and does not" do
       +    @drawer ":PROPERTIES:\n:KIND: UL\n:END:\n"
       +
       +    defp refused(text) do
       +      p = file(text)
       +      {:error, message} = ProposalFile.read_revision(p)
       +      String.replace_prefix(message, p <> ":", "")
       +    end
       +
       +    # IO-232 §title: A record in a file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a record with no title is refused at its heading, in a proposal file and in a revision file" do
       +      for heading <- ["* ?q", "* ?q ", "* ?q  "], do: assert refused("#+REVISES: TRF-7\n\n#{heading}\n#{@drawer}x\n") == "3: @RECORD_TITLE@"
       +      p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q\n#{@drawer}x\n")
       +      assert ProposalFile.read(p) == {:error, "#{p}:4: @RECORD_TITLE@"}
       +    end
       +
       +    # IO-232 §text: A record in a file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a record with no text is refused at the line its text would open on, or at its heading where no line follows its edges" do
       +      for {after_edges, line} <- [{"", 7}, {"\n\n", 7}, {"\n* ?b B\n#{@drawer}x\n", 7}, {"* ?b B\n#{@drawer}x\n", 3}],
       +          do: assert refused("#+REVISES: TRF-7\n\n* ?q Q\n#{@drawer}#{after_edges}") == "#{line}: @RECORD_TEXT@"
       +
       +      assert refused("#+REVISES: TRF-7\n\n* ?q Q\n" <> String.trim(@drawer)) == "3: @RECORD_TEXT@"
       +      p = file("#+TITLE: T\n#+SOURCE_RECORD: ?q\n\n* ?q Q\n#{@drawer}")
       +      assert ProposalFile.read(p) == {:error, "#{p}:8: @RECORD_TEXT@"}
       +    end
       +
       +    # IO-232: A record in a file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a record whose edges have no :END: is refused at the last line under its :PROPERTIES:, unless a line above it is wrong" do
       +      edges = "#+REVISES: TRF-7\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2"
       +      assert refused(edges) == "6: @RECORD_END@"
       +      assert refused(edges <> "\n* ?b B\n#{@drawer}x\n") == "6: @RECORD_END@"
       +      assert refused(edges <> "\nA price.\n") == "7: this line is no edge"
       +      assert refused(String.replace(edges, ":KIND:", ":KIN:")) == "3: this record has no KIND"
       +      assert refused("#+REVISES: TRF-7\n\n* ?q Q\n:PROPERTIES:\n:KIND: UC") == "5: @RECORD_END@", "what the text of a use case lacks is not said where its edges have no end"
       +    end
       +
       +    # IO-224: A proposal file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a move whose edges have no :END: is refused at the last line under its :PROPERTIES:, unless a line above it is wrong" do
       +      move = "#+REVISES: TRF-7\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 to EX-9\n:USES: EX-4 to EX-9"
       +      assert refused(move) == "6: @MOVE_END@"
       +      assert refused(move <> "\n* Remove EX-8\n") == "6: @MOVE_END@"
       +      assert refused(move <> "\nx\n") == "7: this line is no move of an edge"
       +      assert refused(String.replace(move, "EX-4 to EX-9", "EX-4 to ?x")) == "6: ?x heads no record of this file"
       +    end
       +
       +    # IO-203: A revision file
       +    # BR-309: A file or object not wholly in its form is refused whole
       +    # UI-188: The reply recs-db gives when it refuses a file
       +    test "a revision file that gives no title and nothing it replaces, adds or removes is refused at its last keyword" do
       +      assert refused("#+REVISES: TRF-7\n") == "1: @NO_ENTRY@"
       +      assert refused("\n#+REVISES: TRF-7\n#+TITLE:\n\n") == "3: @NO_ENTRY@"
       +      assert refused("#+TITLE:\n") == "1: this file has no #+REVISES"
       +    end
       +  end
        end
       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index d926195c..c65c52ce 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -41,7 +41,7 @@ defmodule RecsDb.RecordInFileTest do
          test "each edge becomes the record's cites and supersedes, sections without their §, the section after from" do
            {:ok, r} =
              read(
       -        "* ?renew Renew a loan\n:PROPERTIES:\n:KIND: SG\n:SUPERSEDES: EX-3, EX-4\n:CITES: EX-12 §1, §3 from 3a1\n:USES: EX-7; ?loan\n:END:\n"
       +        "* ?renew Renew a loan\n:PROPERTIES:\n:KIND: SG\n:SUPERSEDES: EX-3, EX-4\n:CITES: EX-12 §1, §3 from 3a1\n:USES: EX-7; ?loan\n:END:\nIn a reminder, name the loan.\n\nRecommended:\n\n    Dune\n\nNot recommended:\n\n    A book, with no title\n"
              )
        
            assert r["supersedes"] == ["EX-3", "EX-4"]

4. The code: `said 4 >$P/code.patch; git apply $P/code.patch`. `(. $P/env.sh; tests t5 recs_db)` ends with `479 tests, 0 failures (11 excluded)`.
   - record_in_file.ex: `lacks` gives a title and an `:END:` that are not there to `earliest`, which chooses the lowest line; `text_given` gives a text that is not there once its category's form has nothing to say of it.
   - proposal_file.ex: `unended_moves` and `revises_nothing` give theirs to the list `first_refused` chooses the lowest line of, last, so that another fault at the same line is given before them.

       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index f0100efa..437c55b2 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -38,7 +38,8 @@ defmodule RecsDb.ProposalFile do
              faults =
                RecordInFile.unended(lines) ++
                  keyword_faults ++
       -          errors([revises(kept)]) ++ faults(chunks, outlines, item_faults, sent, :revise) ++ named_twice(chunks)
       +          errors([revises(kept)]) ++
       +          faults(chunks, outlines, item_faults, sent, :revise) ++ named_twice(chunks) ++ revises_nothing(kept, preamble, chunks)
        
              with :ok <- first_refused(faults, path) do
                {:ok, %{value: revises}} = revises(kept)
       @@ -70,7 +71,7 @@ defmodule RecsDb.ProposalFile do
              unread(sent) ++
              added_with_identifier(outlines) ++
              List.wrap(RecordInFile.handle_fault(outlines)) ++
       -      List.wrap(RecordInFile.edge_given_twice(outlines)) ++ outside_edges(chunks) ++ moves_to_fault(chunks, outlines, op)
       +      List.wrap(RecordInFile.edge_given_twice(outlines)) ++ outside_edges(chunks) ++ moves_to_fault(chunks, outlines, op) ++ unended_moves(chunks)
          end
        
          # IO-224: A proposal file
       @@ -116,6 +117,16 @@ defmodule RecsDb.ProposalFile do
        
          defp revises(_), do: {:error, {1, "this file has no #+REVISES"}}
        
       +  # IO-203: A revision file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp revises_nothing(%{"TITLE" => %{value: t}}, _preamble, _chunks) when t != "", do: []
       +
       +  defp revises_nothing(_kept, preamble, []),
       +    do: for({_, i} <- Enum.take(Enum.reject(preamble, fn {l, _} -> String.trim(l) == "" end), -1), do: {i + 1, "@NO_ENTRY@"})
       +
       +  defp revises_nothing(_kept, _preamble, _chunks), do: []
       +
          defp named_twice(chunks) do
            chunks
            |> Enum.map(fn c -> {c.heading |> String.replace(~r/^\* ((Retire|Move|Remove) )?/, "") |> String.split(" ") |> hd(), c.at + 1} end)
       @@ -293,6 +304,12 @@ defmodule RecsDb.ProposalFile do
            end)
          end
        
       +  # IO-224: A proposal file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp unended_moves(chunks),
       +    do: for(c <- chunks, move?(c), line = RecordInFile.unended_edges(c.lines), do: {line, "@MOVE_END@"})
       +
          # IO-224: A proposal file
          defp move_parts(%{lines: lines}) do
            {above, from} = Enum.split_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index aaba934c..9ef3213a 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -69,8 +69,9 @@ defmodule RecsDb.RecordInFile do
              end
        
            {edges, fault, text_lines} = drawer(lines)
       +    lacks = lacks(title, lines, at)
        
       -    with {:ok, kind, cites, supersedes} <- earliest(fault, kind(edges, at), cites(edges)),
       +    with {:ok, kind, cites, supersedes} <- earliest(fault, kind(edges, at), cites(edges), lacks),
                 {:ok, fields, sections} <- form(kind, text_lines, cites, at) do
              named = if handle?(name), do: %{"handle" => name}, else: %{"id" => name}
        
       @@ -92,6 +93,23 @@ defmodule RecsDb.RecordInFile do
            end
          end
        
       +  # IO-232 §title: A record in a file
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp lacks(title, lines, at) do
       +    open = unended_edges(lines)
       +
       +    if(String.trim(title) == "", do: [{at + 1, "@RECORD_TITLE@"}], else: []) ++
       +      if(open, do: [{open, "@RECORD_END@"}], else: [])
       +  end
       +
       +  # IO-232: A record in a file
       +  # IO-224: A proposal file
       +  def unended_edges(lines) do
       +    from = Enum.drop_while(lines, fn {l, _} -> String.upcase(l) != ":PROPERTIES:" end)
       +    if from != [] and not Enum.any?(from, fn {l, _} -> String.upcase(l) == ":END:" end), do: elem(List.last(from), 1) + 1
       +  end
       +
          def outline(%{at: at, heading: "* " <> heading, lines: lines}) do
            [name | _] = String.split(heading, " ", parts: 2)
            {edges, _fault, text_lines} = drawer(lines)
       @@ -207,8 +225,8 @@ defmodule RecsDb.RecordInFile do
          end
        
          # UI-188: The reply recs-db gives when it refuses a file
       -  defp earliest(fault, kind, cites) do
       -    faults = for({:error, line, message} <- [kind], do: {line, message}) ++ List.wrap(fault) ++ for({:error, held} <- [cites], do: held)
       +  defp earliest(fault, kind, cites, lacks) do
       +    faults = for({:error, line, message} <- [kind], do: {line, message}) ++ List.wrap(fault) ++ for({:error, held} <- [cites], do: held) ++ lacks
        
            case Enum.min_by(faults, &elem(&1, 0), fn -> nil end) do
              nil ->
       @@ -305,6 +323,11 @@ defmodule RecsDb.RecordInFile do
            end
          end
        
       +  # IO-232 §text: A record in a file
       +  # UI-188: The reply recs-db gives when it refuses a file
       +  defp text_given({:ok, _, _} = read, text_lines), do: if(text(text_lines) == "", do: {:error, 0, "@RECORD_TEXT@"}, else: read)
       +  defp text_given(fault, _text_lines), do: fault
       +
          defp form(kind, text_lines, cites, at) do
            # IO-232 §text: A record in a file
            text_lines = with [] <- Enum.drop_while(text_lines, &(elem(&1, 0) == "")), do: text_lines
       @@ -312,7 +335,7 @@ defmodule RecsDb.RecordInFile do
        
            edge_fault = earliest_in_text(RecordText.edge_fault(lines), words_fault(lines, cites))
        
       -    case earliest_in_text(RecordText.form(kind, lines, cites), edge_fault) do
       +    case text_given(earliest_in_text(RecordText.form(kind, lines, cites), edge_fault), text_lines) do
              {:ok, fields, sections} ->
                {:ok, fields, sections}
        

5. What is answered otherwise, and that no proposal or revision file of this system is: `said 5 >$P/changed.exs; mkdir $P/old; for f in record_text record_in_file proposal_file; do git show HEAD:recs_db/lib/recs_db/$f.ex | sed -E 's/RecsDb\.(RecordText|RecordInFile|ProposalFile)/Old.\1/g' >$P/old/$f.ex; done; cp $P/changed.exs recs_db/test/recs_db/changed_test.exs; (. $P/env.sh; tests changed recs_db test/recs_db/changed_test.exs); rm recs_db/test/recs_db/changed_test.exs; grep -E 'CHANGED|REAL|UNSENT|DIFF' $P/out/changed`. It reads, with the code as it was and as it is, three files each cut short after each line and broken at one line and at two, and the files under the main checkout as they stand and with what recs-db writes into a sent one taken out of a copy. It ends with `2 tests, 0 failures`; each of the three lines CHANGED ends `otherwise 0`, REAL and UNSENT each end `changed 0`, and no line DIFF is given. Of the files broken, some are no longer said to lack what the text of a use case, a decision or a data description holds, as their edges have no end: inference 4. Where a DIFF is given, edit no file: stop and report it. It takes some minutes; `git status --short` then lists no changed_test.exs.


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
         @muts [cut: :cut, bare: "* ?b", bareid: "* UL-3", end: ":END:", props: ":PROPERTIES:", title: "#+title: U", source: "#+SOURCE_RECORD: ?a", revises: "#+REVISES: TRF-2", held: "** Stakeholders and interests", junk: "nope, ]", edge: "a [[bad", hand: "a [[?zz]]", head: "** Bogus", blank: "", cite: ":USE: x", id: ":IDENTIFIER: UL-3", hid: "* UL-3 Fine", hbad: "* fine Fine", hb: "* ?b B", ret: "* Retire UL-3 x", mv: "* Move UL-3 x", rem: "* Remove UL-3", file: "[[file:gone.png][it]]", png: "[[file:here.png][it]]", open: "#+begin_src html", prop: "#+PROPOSAL: TRF-1", mvl: ":CITES: ADR-7 to ?zz", twice: ":CITES: ADR-1; ADR-1"]
         test "a file is answered otherwise only for what it lacks" do
           dir = Path.dirname(RecsDb.TestTmp.path("p")); p = Path.join(dir, "fuzz.org"); File.write!(Path.join(dir, "here.png"), "p")
           for {{fun, text}, k} <- Enum.with_index(@files) do
             base = String.split(text, "\n"); n = length(base)
             run = fn lines -> File.write!(p, Enum.join(lines, "\n")); {g(Old.ProposalFile, fun, p), g(RecsDb.ProposalFile, fun, p)} end
             put = fn lines, i, l -> if l == :cut, do: Enum.take(lines, i), else: List.replace_at(lines, i - 1, l) end
             assert {{:ok, read}, {:ok, read}} = run.(base)
             single = for i <- 1..(n - 1), {m, l} <- @muts, do: {i, m, l, run.(put.(base, i, l))}
             pairs = for {i, m, l, {_, a}} <- single, {j, m2, l2, {_, b}} <- single, i < j, is_integer(elem(a, 0)), is_integer(elem(b, 0)), rem(:erlang.phash2({i, m, j, m2}), 4) == 0,
                       do: {i, m, j, m2, a, b, run.(base |> put.(j, l2) |> put.(i, l))}
             all = Enum.map(single, &elem(&1, 3)) ++ Enum.map(pairs, &elem(&1, 6))
             ok = &match?({:ok, _}, &1)
             line = &is_integer(elem(&1, 0))
             new = ["@RECORD_TITLE@", "@RECORD_TEXT@", "@RECORD_END@", "@MOVE_END@", "@NO_ENTRY@"]
             said = fn {_, now} -> line.(now) and is_binary(elem(now, 1)) and elem(now, 1) in new end
             changed = Enum.filter(all, fn {was, now} -> was != now end)
             refused = Enum.count(changed, fn {was, now} = pair -> ok.(was) and not ok.(now) and said.(pair) end)
             earlier = Enum.count(changed, fn {was, now} = pair -> line.(was) and said.(pair) and elem(now, 0) <= elem(was, 0) end)
             hidden = ["this use case has no Primary actor", "this architectural decision has no Context", "a data description's text is one lean block"]
             ended = Enum.count(changed, fn {was, now} = pair -> line.(was) and line.(now) and elem(was, 1) in hidden and (elem(now, 0) == elem(was, 0) and not said.(pair) or elem(now, 0) > elem(was, 0) and elem(now, 1) == "@RECORD_END@") end)
             other = length(changed) - refused - earlier - ended
             IO.puts("CHANGED #{k}: files #{length(all)}, accepted by both alike #{Enum.count(all, fn {was, now} -> ok.(was) and was == now end)}, refused now for what they lack #{refused}, pointed now at that in place of a line at or under it #{earlier}, no longer said to lack what its text holds, where its edges have no end #{ended}, otherwise #{other}")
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


6. Commit: `git commit -q -m "recs-db refuses a record with no title or no text, edges with no :END:, and a revision file that changes nothing" -- recs_db`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. recs_db/recs-db is built anew only once the change is merged; the service needs no new start.
