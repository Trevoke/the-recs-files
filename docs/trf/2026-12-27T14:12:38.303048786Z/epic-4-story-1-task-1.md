---
carried-out: db1b720d4ff7123f4b4e2758587de9ac75485bc1
---
Every command is run in bash from the root of a worktree of its own, on a branch off congruence once epic 3 of this folder is merged there, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch step N holds; run it as the step says, so that nothing is copied by hand. service/deps is in place, and RECS_RELATE_BIN and RECS_LEAN_BIN, exported, name the relate and the Lean of the main checkout or of ~/.local/share/the-recs-files. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed or merged. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-4-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the tests of recs-db, for `IO-156: The text of a UI record`, `IO-126: A record in a file`, `BR-201: recs-db reads no line of a block as a heading, edge or section`, `BR-229: A file or object not wholly in its form is refused whole` and `UI-125: The reply recs-db gives when it refuses a file`, and see them fail. Three older tests, which send a UI record out of its form for another reason than its form, send a style guide record in its place, and assert what they did. `block 1 >$P/tests.patch; git apply $P/tests.patch; (cd recs_db && mix test)` gives 439 tests, 4 of them failing, 3 of record_text_test.exs and 1 of record_in_file_test.exs, each naming a UI record; where congruence has gained tests since, more tests and the same 4.

       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index ba0bcae7..360c72e9 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -39,7 +39,7 @@ defmodule RecsDb.RecordInFileTest do
          test "each edge becomes the record's cites and supersedes, sections without their §, the section after from" do
            {:ok, r} =
              read(
       -        "* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UI\n:SUPERSEDES: EX-3, EX-4\n:CITES: EX-12 §1, §3 from 3a1\n:USES: EX-7; ?loan\n:END:\n"
       +        "* ?renew Renew a loan\n:PROPERTIES:\n:KIND: SG\n:SUPERSEDES: EX-3, EX-4\n:CITES: EX-12 §1, §3 from 3a1\n:USES: EX-7; ?loan\n:END:\n"
              )
        
            assert r["supersedes"] == ["EX-3", "EX-4"]
       @@ -68,7 +68,7 @@ defmodule RecsDb.RecordInFileTest do
          # BR-201: recs-db reads no line of a block as a heading, edge or section
          test "the text runs to the next heading outside a block, its trailing blank lines left out" do
            text =
       -      "* ?screen The review screen\n:PROPERTIES:\n:KIND: UI\n:END:\nIt lists:\n#+begin_src html\n* not a heading\n#+end_src\n\n" <>
       +      "* ?screen The review screen\n:PROPERTIES:\n:KIND: SG\n:END:\nIt lists:\n#+begin_src html\n* not a heading\n#+end_src\n\n" <>
                "* ?next Next\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n"
        
            {:ok, _, [first, _second]} = RecordInFile.split(String.split(text, "\n"), "f.org")
       @@ -178,7 +178,7 @@ defmodule RecsDb.RecordInFileTest do
          test "a handle in the text that heads no record of the file is refused at its line, but not inside a block" do
            rs =
              records(
       -        "* ?e E\n:PROPERTIES:\n:KIND: UI\n:END:\n#+begin_src html\n<a href=\"?q\">\n#+end_src\nSee [[?quote]].\n"
       +        "* ?e E\n:PROPERTIES:\n:KIND: SG\n:END:\n#+begin_src html\n<a href=\"?q\">\n#+end_src\nSee [[?quote]].\n"
              )
        
            assert {:error, "f.org:8: ?quote heads no record of this file"} =
       @@ -340,4 +340,20 @@ defmodule RecsDb.RecordInFileTest do
            assert refused(text) == "f.org:5: this I/O record's text has no decision",
                   "the record with no text is refused at line 5, where its text would open, as having no decision"
          end
       +
       +  test "a UI record's conditions are read as its sections, and one of them holds the edge that names it after from" do
       +    {:ok, r} =
       +      read(
       +        "* ?renewal-refused The reply that tells a borrower a renewal is refused\n:PROPERTIES:\n:KIND: UI\n:USES: EX-36 from 1\n:END:\n" <>
       +          "The library's desk refuses a renewal. Say 'No.'\n\n1. Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'\n\nExample:\n\n    No.\n"
       +      )
       +
       +    # IO-126: A record in a file
       +    # IO-156: The text of a UI record
       +    # IO-167: A proposal as sent to the service
       +    assert {r["sections"], r["cites"]} ==
       +             {[%{"kind" => "Section", "key" => "1", "text" => "Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'"}],
       +              [%{"to" => "EX-36", "rel" => "USES", "from" => "1"}]},
       +           "the record is sent with §1, which holds the uses edge"
       +  end
        end
       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index 0caf6a4a..9fe23cc2 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -994,4 +994,94 @@ defmodule RecsDb.RecordTextTest do
                     "#{opener}, the text's last line, is refused at its own line as having nothing under it"
            end
          end
       +
       +  @renewal_refused """
       +  The reply the library's desk gives a borrower whose renewal it refuses names the book and the day it is due back. Say '[title of the book] cannot be renewed; it is due back on [due date].'
       +
       +  1. Where another borrower has reserved the book, say 'Another borrower has reserved it.'
       +  2. Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'
       +
       +  It then ends as [[EX-31 §2]] gives.
       +
       +  Each due date in it is written as [[EX-20]] gives.
       +
       +  Example:
       +
       +      Dune cannot be renewed; it is due back on 4 June 2027. Ask at the desk for help.
       +
       +  Example, where another borrower has reserved the book:
       +
       +      Dune cannot be renewed; it is due back on 4 June 2027. Another borrower has reserved it. Ask at the desk for help.
       +  """
       +
       +  test "a UI record's conditions are its sections, each keyed by its number, its text the rest of its line" do
       +    # IO-156: The text of a UI record
       +    assert form("UI", @renewal_refused) ==
       +             {:ok, %{},
       +              [
       +                %{"kind" => "Section", "key" => "1", "text" => "Where another borrower has reserved the book, say 'Another borrower has reserved it.'"},
       +                %{
       +                  "kind" => "Section",
       +                  "key" => "2",
       +                  "text" => "Where the [[EX-36][loan]] was renewed three times already, say 'It was renewed three times already.'"
       +                }
       +              ]},
       +           "the sections are §1 and §2, each with the text after its number"
       +  end
       +
       +  defp ui(head, examples \\ "Example:\n\n    z\n"), do: form("UI", head <> "\n\n" <> examples)
       +
       +  test "a UI record with no conditions has no sections" do
       +    # IO-156: The text of a UI record
       +    assert ui("The desk's reply. Say 'Yes.'\nIt is one line.\n\nIt is as [[EX-22]] gives.") == {:ok, %{}, []},
       +           "a text of an opening and prose is read with no section"
       +  end
       +
       +  test "a UI record's conditions in two paragraphs are numbered on" do
       +    # IO-156: The text of a UI record
       +    assert {:ok, %{}, [%{"key" => "1"}, %{"key" => "2"}, %{"key" => "3"}]} = ui("R.\n\n1. a.\n2. b.\n\nProse.\n\n3. c."),
       +           "the condition after the prose is §3"
       +  end
       +
       +  test "no section is read from a UI record's example or from a line inside a block" do
       +    # IO-156: The text of a UI record
       +    # BR-201: recs-db reads no line of a block as a heading, edge or section
       +    assert ui("R.\n#+begin_example\n1. x\n#+end_example", "Example:\n\n    1. y\n\n    2. z\n\nExample, in a block:\n\n#+begin_example\n1. x\n\nz\n#+end_example\n") ==
       +             {:ok, %{}, []},
       +           "no numbered line of a block or of an example is a section"
       +  end
       +
       +  test "a UI record's text out of its form is refused at the first line that is out of it" do
       +    example = "Example:\n\n    z"
       +
       +    for {text, at, sentence} <- [
       +          {"", 0, "this UI record's text is empty"},
       +          {"\nR.\n\n" <> example, 0, "this line is blank where the text opens with who gives the reply and when"},
       +          {"1. a.\n\n" <> example, 0, "this line opens no text that says who gives the reply and when"},
       +          {example, 0, "this line opens no text that says who gives the reply and when"},
       +          {"R.\n1. a.\n\n" <> example, 1, "this condition follows a line that is none, with no blank line between"},
       +          {"R.\n\nProse.\n1. a.\n\n" <> example, 3, "this condition follows a line that is none, with no blank line between"},
       +          {"R.\n\n1. a.\n3. b.\n\n" <> example, 3, "this condition's key is 3 where the next number is 2"},
       +          {"R.\n\n1. a.\n1. b.\n\n" <> example, 3, "this condition's key is 1 where the next number is 2"},
       +          {"R.\n\n01. a.\n\n" <> example, 2, "this condition's key is 01 where the next number is 1"},
       +          {"R.\n\n1. a,\n   on two lines.\n\n" <> example, 3, ~s(this line is no condition: a number, ". " and its text, on one line)},
       +          {"R.\n\n1. \n\n" <> example, 2, ~s(this line is no condition: a number, ". " and its text, on one line)},
       +          {"R.\n\n\n1. a.\n\n" <> example, 2, "this line is blank where a paragraph opens: one blank line parts two paragraphs"},
       +          {"R.\n\n1. a.", 0, "this UI record's text has no example"},
       +          {"R.\n\nExample: z", 2, ~s(this line holds text after "Example:")},
       +          {"R.\n\nExample:", 2, "this example shows no reply"},
       +          {"R.\n\nExample:\n    z", 3, "this line follows the line opening the example with no blank line between"},
       +          {"R.\n\nExample:\n\nz", 4, "this line is no text the example shows: that is indented four spaces or in a block"},
       +          {"R.\n\nExample:\n\n    z\ny", 5, "this line follows the text the example shows with no blank line between"},
       +          {"R.\n\nExample:\n\n    z\n\n1. a.", 6, "this paragraph is no example, and the examples come last"},
       +          {"R.\n\nExample:\n\n#+begin_example\nz\n#+end_example\n\n\nExample:\n\n    z", 8,
       +           "this line is blank where a paragraph opens: one blank line parts two paragraphs"},
       +          {"R.\n\n1. a.\n3. b.\n\nExample: z", 3, "this condition's key is 3 where the next number is 2"}
       +        ] do
       +      # IO-156: The text of a UI record
       +      # UI-125: The reply recs-db gives when it refuses a file
       +      # BR-229: A file or object not wholly in its form is refused whole
       +      assert form("UI", text) == {:error, at, sentence}, "#{inspect(text)} is refused at line #{at}, saying #{inspect(sentence)}"
       +    end
       +  end
        end

2. Read a UI record's text in its form, for the records of step 1. `block 2 >$P/lib.patch; git apply $P/lib.patch; (cd recs_db && mix test)` gives 439 tests and no failure.

       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index 6d793e21..7ff3590e 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -37,6 +37,8 @@ defmodule RecsDb.RecordText do
          @adr ["Context", "Decision", "Consequences"]
          @io_list ~r/^Each (rule|member|section|field|exit status):$/
          @io_example ~r/^Example(, [^\r\n]+)?:$/
       +  @ui_key ~r/^\d+\. /
       +  @ui_condition ~r/^(\d+)\. (.+)$/u
          @uses_edge ~r/\[\[[^\s\[\]§]+\]\[([^\[\]\r\n]+)\]\]/u
          @io_key_edge ~r/\[\[[^\[\]\r\n]+\](?:\[[^\[\]\r\n]+\])?\]/u
          @io_name ~r/^(?:\?[a-z0-9-]+|[A-Z]{1,4}-(?:\d+|\d{8}-[a-z0-9]{4}))$/
       @@ -315,6 +317,33 @@ defmodule RecsDb.RecordText do
            end
          end
        
       +  # IO-156: The text of a UI record
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  def form("UI", lines, _cites) do
       +    lines = lines |> Enum.reverse() |> Enum.drop_while(&(&1 == "")) |> Enum.reverse()
       +    spans = spans(lines)
       +
       +    {head, examples} =
       +      lines
       +      |> io_paragraphs(spans)
       +      |> Enum.split_while(fn [{line, _} | _] -> not String.starts_with?(line, "Example") end)
       +
       +    opens =
       +      case examples do
       +        [[{_, at} | _] | _] -> at
       +        [] -> length(lines)
       +      end
       +
       +    conditions = ui_conditions(head, spans)
       +
       +    [ui_opening(lines), io_one_blank(Enum.take(lines, opens), spans), conditions, ui_example(opens, lines, spans)]
       +    |> Enum.filter(&match?({:error, _, _}, &1))
       +    |> Enum.min_by(&elem(&1, 1), fn ->
       +      {:ok, sections} = conditions
       +      {:ok, %{}, sections}
       +    end)
       +  end
       +
          def form(_kind, _lines, _cites), do: {:ok, %{}, []}
        
          defp io_paragraphs(lines, spans) do
       @@ -631,6 +660,114 @@ defmodule RecsDb.RecordText do
            end
          end
        
       +  # IO-156: The text of a UI record
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  defp ui_opening(lines) do
       +    first = List.first(lines, "")
       +
       +    cond do
       +      lines == [] ->
       +        {:error, 0, "this UI record's text is empty"}
       +
       +      first == "" ->
       +        {:error, 0, "this line is blank where the text opens with who gives the reply and when"}
       +
       +      Regex.match?(@ui_key, first) or String.starts_with?(first, "Example") ->
       +        {:error, 0, "this line opens no text that says who gives the reply and when"}
       +
       +      true ->
       +        :ok
       +    end
       +  end
       +
       +  # IO-156: The text of a UI record
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  defp ui_conditions(paragraphs, spans) do
       +    Enum.reduce_while(paragraphs, {:ok, []}, fn [{first, at} | _] = paragraph, {:ok, sections} ->
       +      if at > 0 and Regex.match?(@ui_key, first) do
       +        case ui_sections(paragraph, sections) do
       +          {:ok, sections} -> {:cont, {:ok, sections}}
       +          error -> {:halt, error}
       +        end
       +      else
       +        case Enum.find(tl(paragraph), fn {line, i} -> Regex.match?(@ui_key, line) and not in_block?(spans, i) end) do
       +          nil -> {:cont, {:ok, sections}}
       +          {_, i} -> {:halt, {:error, i, "this condition follows a line that is none, with no blank line between"}}
       +        end
       +      end
       +    end)
       +  end
       +
       +  # IO-156: The text of a UI record
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  defp ui_sections(paragraph, before) do
       +    Enum.reduce_while(paragraph, {:ok, before}, fn {line, i}, {:ok, sections} ->
       +      next = Integer.to_string(length(sections) + 1)
       +
       +      case Regex.run(@ui_condition, line) do
       +        [_, ^next, text] ->
       +          {:cont, {:ok, sections ++ [%{"kind" => "Section", "key" => next, "text" => text}]}}
       +
       +        [_, key, _] ->
       +          {:halt, {:error, i, "this condition's key is #{key} where the next number is #{next}"}}
       +
       +        nil ->
       +          {:halt, {:error, i, ~s(this line is no condition: a number, ". " and its text, on one line)}}
       +      end
       +    end)
       +  end
       +
       +  # IO-156: The text of a UI record
       +  # IO-107: A block in a record's text
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  defp ui_example(at, lines, _spans) when at >= length(lines),
       +    do: {:error, 0, "this UI record's text has no example"}
       +
       +  defp ui_example(at, lines, spans) do
       +    [opener | rest] = Enum.drop(lines, at)
       +
       +    cond do
       +      not String.starts_with?(opener, "Example") ->
       +        {:error, at, "this paragraph is no example, and the examples come last"}
       +
       +      not Regex.match?(@io_example, opener) ->
       +        {:error, at, io_example_out_of_form(opener)}
       +
       +      rest == [] ->
       +        {:error, at, "this example shows no reply"}
       +
       +      hd(rest) != "" ->
       +        {:error, at + 1, "this line follows the line opening the example with no blank line between"}
       +
       +      true ->
       +        with {:ok, shown} <- io_shown(at + 2, Enum.drop(rest, 1), spans), do: ui_next_example(shown, lines, spans)
       +    end
       +  end
       +
       +  # IO-156: The text of a UI record
       +  # IO-107: A block in a record's text
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  defp ui_next_example(shown, lines, spans) do
       +    {from, block?} =
       +      case shown do
       +        {:block, e} -> {e, true}
       +        {:indented, i} -> {i, false}
       +      end
       +
       +    next =
       +      Enum.find(from..(length(lines) - 1)//1, fn i ->
       +        line = Enum.at(lines, i)
       +        line != "" and (block? or not io_shown_line?(line))
       +      end)
       +
       +    cond do
       +      next == nil -> :ok
       +      Enum.at(lines, next - 1) != "" -> {:error, next, "this line follows the text the example shows with no blank line between"}
       +      block? and next > from + 1 -> {:error, from + 1, io_second_blank()}
       +      true -> ui_example(next, lines, spans)
       +    end
       +  end
       +
          # IO-181 §section: The text of an I/O record
          defp io_entry("- " <> entry) do
            masked = Regex.replace(@io_key_edge, entry, &String.duplicate("e", String.length(&1)))

3. Hold what the service does with a UI record's sections, for `IO-156: The text of a UI record`, `UI-119: The reply that shows a record`, `BR-223 §1, §2: No citation joins a missing record or section`, `BR-279 §2: A proposed record's text cites the sections its edges mean` and `ADR-195 §Decision: Move an edge to a superseded record's successor, in place`. These tests pass as they are written, since the service takes the sections of a record of any category; where one fails, stop. `block 3 >$P/service.patch; git apply $P/service.patch; (cd service && mix test test/recs_service/ui_sections_test.exs)` gives 4 tests and no failure.

       diff --git a/service/test/recs_service/ui_sections_test.exs b/service/test/recs_service/ui_sections_test.exs
       new file mode 100644
       index 00000000..cd4bc962
       --- /dev/null
       +++ b/service/test/recs_service/ui_sections_test.exs
       @@ -0,0 +1,95 @@
       +defmodule RecsService.UiSectionsTest do
       +  use RecsService.RelateCase, async: false
       +
       +  alias RecsService.Reads
       +
       +  @reserved "Where another borrower has reserved the book, say as [[?catalogue]] gives."
       +  @three_times "Where the loan was renewed three times already, say 'It was renewed three times already.'"
       +
       +  defp catalogue, do: draft("ADR", "?catalogue", %{"title" => "Serve the catalogue over HTTP"})
       +
       +  defp refusal(overrides \\ %{}) do
       +    draft(
       +      "UI",
       +      "?refusal",
       +      Map.merge(
       +        %{
       +          "title" => "The reply that tells a borrower a renewal is refused",
       +          "text" => "The library's desk refuses a renewal. Say 'No.'\n\n1. #{@reserved}\n2. #{@three_times}\n\nExample:\n\n    No.\n",
       +          "sections" => [
       +            %{"kind" => "Section", "key" => "1", "text" => @reserved},
       +            %{"kind" => "Section", "key" => "2", "text" => @three_times}
       +          ],
       +          "cites" => [%{"to" => "?catalogue", "from" => "1"}]
       +        },
       +        overrides
       +      )
       +    )
       +  end
       +
       +  defp desk(sections) do
       +    named = Enum.map_join(sections, ", ", &"§#{&1}")
       +    draft("UI", "?desk", %{"title" => "The reply of the desk", "text" => "It ends as [[?refusal #{named}]] gives.", "cites" => [%{"to" => "?refusal", "sections" => sections}]})
       +  end
       +
       +  defp proposed(w, records), do: propose(w, records ++ use_case_leading_to(records), source: "?refusal")
       +
       +  test "the service keeps a UI record's sections, one of them holding an edge, and gives them with the record", %{writer: w, conn: c} do
       +    assert {:ok, %{ids: %{"?refusal" => id, "?catalogue" => cited}}} = proposed(w, [refusal(), catalogue()])
       +    {:ok, shown} = Reads.show(c, id)
       +
       +    # IO-156: The text of a UI record
       +    # UI-119: The reply that shows a record
       +    assert [%{"kind" => "Section", "key" => "1"}, %{"kind" => "Section", "key" => "2", "text" => @three_times}] = shown.sections,
       +           "the record is shown with its two conditions, in its order"
       +
       +    # IO-126: A record in a file
       +    assert [%{"to" => ^cited, "from" => "1"}] = shown.cites, "§1 holds the edge"
       +  end
       +
       +  test "a record cites a UI record's condition by its key, and is refused one the record lacks", %{writer: w} do
       +    # BR-223 §1: No citation joins a missing record or section
       +    assert {:ok, _} = proposed(w, [refusal(), catalogue(), desk(["2"])]), "a citation of §2 is proposed"
       +
       +    # BR-223 §2: No citation joins a missing record or section
       +    assert {:refused, refusals} = proposed(w, [refusal(), catalogue(), desk(["3"])])
       +
       +    # BR-223 §2: No citation joins a missing record or section
       +    assert Enum.any?(refusals, &(&1.rule == "cited_section_exists")), "a citation of §3, which the record lacks, is refused"
       +  end
       +
       +  test "a citation in a UI record's condition is held to the edge of that condition", %{writer: w} do
       +    decision = %{"kind" => "Section", "key" => "Decision", "text" => "We will serve it over HTTP."}
       +    screen = refusal(%{"cites" => [%{"to" => "?catalogue", "sections" => ["Decision"], "from" => "1"}]})
       +
       +    # BR-279 §2: A proposed record's text cites the sections its edges mean
       +    # IO-156: The text of a UI record
       +    assert {:refused, refusals} = proposed(w, [screen, Map.put(catalogue(), "sections", [decision])])
       +
       +    # BR-279 §2: A proposed record's text cites the sections its edges mean
       +    assert [%{"record" => "?refusal", "section" => "1"}] =
       +             for(%{rule: "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean", rows: rows} <- refusals, row <- rows, do: Map.take(row, ["record", "section"])),
       +           "§1, which cites the whole record where its edge means Decision, is the one refused"
       +  end
       +
       +  test "an edge a condition holds is rewritten, as it moves, in that condition and in the record's text", %{writer: w, conn: c} do
       +    assert %{"?refusal" => id, "?catalogue" => old} = standing!(w, [refusal(), catalogue()] ++ use_case_leading_to([refusal(), catalogue()]))
       +    new = draft("ADR", "?new", %{"title" => "Serve the catalogue over HTTPS", "supersedes" => [old]})
       +    moves = [
       +      %{"record" => id, "edge" => %{"to" => old, "rel" => "CITES", "from" => "1"}, "successor" => "?new", "sections" => []},
       +      leading_move("UC-1", old, "?new", "2")
       +    ]
       +
       +    assert %{"?new" => moved} = standing!(w, [new], moves: moves)
       +    {:ok, shown} = Reads.show(c, id)
       +
       +    # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +    assert [%{"to" => ^moved, "from" => "1"}] = shown.cites, "§1 holds the edge to the successor"
       +
       +    # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +    assert hd(shown.sections)["text"] == String.replace(@reserved, "?catalogue", moved), "§1 names the successor"
       +
       +    # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +    assert shown.record["text"] =~ "1. " <> String.replace(@reserved, "?catalogue", moved), "the record's text names it too"
       +  end
       +end

4. See that recs-db reads the text of each standing UI record, and refuses none, for `BR-229: A file or object not wholly in its form is refused whole`: `block 4 >$P/standing.sh; bash $P/standing.sh` names no record, and ends with the number of standing UI records.

       cd recs_db
       cat >$P/standing.exs <<'END'
       for id <- System.argv() do
         text = JSON.decode!(File.read!(Path.join(System.fetch_env!("P"), id)))["record"]["text"]
         with {:error, i, why} <- RecsDb.RecordText.form("UI", String.split(text, "\n"), []), do: IO.puts("#{id}, line #{i + 1}: #{why}")
       end
       END
       main=/home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db
       ids=$($main projection UI | sed -n 's/^\(UI-[0-9]*\): .*/\1/p')
       for id in $ids; do $main --json show $id >$P/$id; done
       mix run $P/standing.exs $ids
       echo $ids | wc -w

5. Run both suites whole, `(cd recs_db && mix test)` and `(cd service && mix test)`: no failure. Then commit by name, and the commit in this plan's front matter in a commit of its own, with `block 5 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add recs_db/lib/recs_db/record_text.ex recs_db/test/recs_db/record_text_test.exs recs_db/test/recs_db/record_in_file_test.exs service/test/recs_service/ui_sections_test.exs
       git commit -q -m "recs-db: a UI record's conditions are its sections, and a text out of its form is refused (IO-156, BR-229)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: a UI record's sections, epic 4, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
