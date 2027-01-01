defmodule RecsDb.RecordText do
  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # IO-231: A handle or an identifier in a file
  @name "[^ \\[\\]§\\r\\n]+"
  @section "§[^ ,\\]\\r\\n]+"
  @sections "(?: #{@section}(?:, #{@section})*)?"
  @description "[^\\[\\]\\r\\n]+"
  @one_edge "(?:\\[\\[#{@name}#{@sections}\\]\\]|\\[\\[#{@name}\\]\\[#{@description}\\]\\])"
  @cites_line Regex.compile!("^#{@one_edge}(?:, #{@one_edge})*$", "u")
  @begin ~r/^#\+begin_(src|example|export|quote|verse|center|comment)/i
  @edge Regex.compile!("\\[\\[(?:(#{@name})(#{@sections})|(#{@name})\\]\\[(#{@description}))\\]\\]", "u")

  @uc_fields [
    {"Primary actor", "actor"},
    {"Scope", "scope"},
    {"Level", "level"},
    {"Precondition", "precondition"},
    {"Trigger", "trigger"},
    {"Minimal guarantee", "minimal_guarantee"},
    {"Success guarantee", "success_guarantee"}
  ]
  @uc_lines %{
    "Stakeholders and interests" => [:interest],
    "Main success scenario" => [:step],
    "Extensions" => [:step, :extension],
    "Technology and data variations" => [:variation]
  }
  @uc_sections Enum.map(@uc_fields, &elem(&1, 0)) ++
                 [
                   "Stakeholders and interests",
                   "Main success scenario",
                   "Extensions",
                   "Technology and data variations",
                   "Business rules"
                 ]
  @adr ["Context", "Decision", "Consequences"]
  @io_list ~r/^Each (rule|member|section|field|exit status):$/
  @io_example ~r/^Example(, [^\r\n]+)?:$/
  @ui_key ~r/^\d+\. /
  @ui_condition ~r/^(\d+)\. (.+)$/u
  @uses_edge ~r/\[\[[^\s\[\]§]+\]\[([^\[\]\r\n]+)\]\]/u
  @io_key_edge ~r/\[\[[^\[\]\r\n]+\](?:\[[^\[\]\r\n]+\])?\]/u
  @io_name ~r/^(?:\?[a-z0-9-]+|[A-Z]{1,4}-\d+)$/
  @io_uses_edge ~r/^\[\[[^\s\[\]§]+\]\[[^\[\]\r\n]+\]\]$/u
  @step ~r/^ *(\d+(?:[a-z]+\d+)*)\. (.*)$/
  @extension ~r/^ *(\d+(?:[a-z]+\d+)*[a-z]+)\. (.*)$/
  @interest ~r/^- (i\d+)\. (.+?) – (.*)$/u
  @variation ~r/^var (\d+[a-z]*'*)\. (.*)$/

  # IO-107: A block in a record's text
  def block_spans(lines) do
    lines
    |> Enum.with_index()
    |> Enum.reduce({[], nil}, fn
      {line, i}, {spans, nil} ->
        case Regex.run(@begin, line) do
          [_, name] -> {spans, {String.downcase(name), i}}
          nil -> {spans, nil}
        end

      {line, i}, {spans, {name, b}} ->
        if String.downcase(String.trim_trailing(line)) == "#+end_" <> name,
          do: {[{b, i} | spans], nil},
          else: {spans, {name, b}}
    end)
    |> case do
      {spans, nil} -> {:ok, Enum.reverse(spans)}
      {_, {_, b}} -> {:unclosed, b}
    end
  end

  # IO-107: A block in a record's text
  # UI-188: The reply recs-db gives when it refuses a file
  def spans(lines) do
    case block_spans(lines) do
      {:ok, spans} ->
        spans

      {:unclosed, b} ->
        {:ok, before} = lines |> Enum.take(b) |> block_spans()
        later = lines |> Enum.drop(b + 1) |> spans()
        before ++ [{b, b} | Enum.map(later, fn {from, to} -> {from + b + 1, to + b + 1} end)]
    end
  end

  # IO-225: An edge in a record's text
  def edge_names(line) do
    for match <- Regex.scan(@edge, line) do
      case match do
        [_, "", "", name, _] -> name
        [_, name | _] -> name
      end
    end
  end

  # IO-225: An edge in a record's text
  def described_edges(line) do
    for [pair, "", "", name, _] <- Regex.scan(@edge, line), not attachment?(pair), do: {pair, name}
  end

  # IO-218 §sent, §kept, §shown, §path, §hash, §extension, §words: An attachment in a record's text
  @kept_name "[0-9a-f]{64}(?:\\.[A-Za-z0-9]+)?"
  @words "\\]\\[#{@description}\\]\\]"
  @sent Regex.compile!("\\[\\[file:(#{@description})#{@words}", "u")
  @kept Regex.compile!("\\[\\[attachment:(#{@kept_name}#{@words})", "u")
  @shown Regex.compile!("^\\[\\[http://[^/\\[\\]]+/attachments/(#{@kept_name}#{@words})$", "u")

  # IO-218 §sent: An attachment in a record's text
  def sent(lines) do
    spans = spans(lines)

    for {line, i} <- Enum.with_index(lines), not in_block?(spans, i), [_, path] <- Regex.scan(@sent, line), do: {path, i}
  end

  defp attachment?(pair), do: String.starts_with?(pair, ["[[file:", "[[attachment:"])

  def in_block?(spans, i), do: Enum.any?(spans, fn {a, b} -> i >= a and i <= b end)

  @double_brackets ~r/\[\[(?:.*?\]\]|.*$)/u
  @cited Regex.compile!("^\\[\\[(#{@name})#{@sections}\\]\\]$", "u")
  @described Regex.compile!("^\\[\\[(#{@name})\\]\\[#{@description}\\]\\]$", "u")

  # IO-225: An edge in a record's text
  # ADR-221 §Decision: Write each edge in a record's text with no record name
  # IO-107: A block in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  def edge_fault(lines) do
    spans = spans(lines)

    lines
    |> Enum.with_index()
    |> Enum.reject(fn {_, i} -> in_block?(spans, i) end)
    |> Enum.find_value(fn {line, i} ->
      @double_brackets
      |> Regex.scan(line)
      |> Enum.find_value(fn [pair] ->
        cond do
          not String.ends_with?(pair, "]]") -> {:error, i, "#{pair} opens an edge that does not close on its line"}
          attachment?(pair) -> attachment_fault(pair, i)
          shown = Regex.run(@shown, pair) -> {:error, i, "#{pair} is an attachment as recs-db shows it; a file gives it as [[attachment:#{Enum.at(shown, 1)}"}
          not edge_in_form?(pair) -> {:error, i, "#{pair} is no edge recs-db reads"}
          true -> nil
        end
      end)
    end)
  end

  # IO-218 §sent, §kept: An attachment in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  defp attachment_fault(pair, i) do
    cond do
      Regex.match?(@sent, pair) or Regex.match?(@kept, pair) -> nil
      String.starts_with?(pair, "[[file:") -> {:error, i, "#{pair} is no attachment recs-db reads, which is [[file:its path][words that say what it shows]]"}
      true -> {:error, i, "#{pair} is no attachment recs-db reads, which is [[attachment:the name it is kept under][words that say what it shows]]"}
    end
  end

  defp edge_in_form?(pair) do
    case Regex.run(@cited, pair) || Regex.run(@described, pair) do
      [_, name] -> name?(name)
      nil -> false
    end
  end

  defp name?(name), do: RecsDb.RecordInFile.handle?(name) or RecsDb.RecordInFile.identifier?(name)

  # IO-225: An edge in a record's text
  # ADR-221 §Decision: Write each edge in a record's text with no record name
  # IO-218 §shown: An attachment in a record's text
  def fill(text, edges, place \\ nil)
  def fill(text, _edges, _place) when text in [nil, ""], do: text || ""

  def fill(text, edges, place) do
    titles = Map.new(edges, &{&1["to"], &1["title"]})
    lines = String.split(text, "\n")

    spans =
      case block_spans(lines) do
        {:ok, spans} -> spans
        {:unclosed, b} -> [{b, length(lines)}]
      end

    lines
    |> Enum.with_index()
    |> Enum.map_join("\n", fn {line, i} ->
      if in_block?(spans, i), do: line, else: line |> fill_line(titles) |> show_attachments(place)
    end)
  end

  # IO-218 §shown: An attachment in a record's text
  defp show_attachments(line, nil), do: line
  defp show_attachments(line, place), do: Regex.replace(@kept, line, fn _, kept -> "[[#{place}/attachments/#{kept}" end)

  defp fill_line(line, titles) do
    Regex.replace(@edge, line, fn
      whole, "", "", _name, _description ->
        whole

      whole, name, sections, _, _ ->
        case titles do
          %{^name => title} -> "[[#{name}#{sections}][#{name}#{sections}: #{title}]]"
          _ -> whole
        end
    end)
  end

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  def form("UC", lines, _cites) do
    with {:ok, headings} <- h2_sections(lines),
         named = with(:ok <- uc_names(headings), do: uc_required(headings)),
         read = uc_sections(headings),
         level = uc_level(headings),
         nil <- first_fault([named, read, level | uc_no_interest(headings)]),
         {:ok, sections} = read,
         :ok <- uc_interests(headings) do
      fields =
        @uc_fields
        |> Enum.flat_map(fn {heading, field} ->
          case Enum.find(headings, &(&1.name == heading)) do
            nil -> []
            s -> [{field, field_text(s.body)}]
          end
        end)
        |> Map.new()

      {:ok, fields, sections}
    end
  end

  # IO-228: The text of a business rule
  # BR-309: A file or object not wholly in its form is refused whole
  def form("BR", ["Rule: " <> _ | rest] = lines, _cites) do
    spans = spans(lines)

    rest
    |> Enum.with_index(1)
    |> Enum.chunk_while(
      [],
      fn {line, i}, acc ->
        if String.trim(line) == "" and not in_block?(spans, i),
          do: {:cont, Enum.reverse(acc), []},
          else: {:cont, [{line, i} | acc]}
      end,
      fn acc -> {:cont, Enum.reverse(acc), []} end
    )
    |> Enum.reject(&(&1 == []))
    |> Enum.reduce_while({:ok, []}, fn [{first, i} | more], {:ok, acc} ->
      case Regex.run(~r/^(\d+)\. (The one where .*)$/, first) do
        [_, key, head] ->
          if Enum.any?(acc, &(&1["key"] == key)),
            do: {:halt, {:error, i, "example #{key} is numbered twice"}},
            else:
              {:cont,
               {:ok,
                acc ++
                  [
                    %{
                      "kind" => "Example",
                      "key" => key,
                      "text" => Enum.join([head | Enum.map(more, &elem(&1, 0))], "\n")
                    }
                  ]}}

        nil ->
          {:cont, {:ok, acc}}
      end
    end)
    |> case do
      {:ok, sections} -> {:ok, %{}, sections}
      error -> error
    end
  end

  def form("BR", _lines, _cites), do: {:error, 0, "a business rule's text opens with \"Rule: \""}

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  def form("ADR", lines, _cites) do
    with {:ok, sections} <- h2_sections(lines),
         named = named_once(sections, @adr, "an architectural decision") || adr_order(sections),
         empty = for(s <- sections, s.name in @adr, body_text(s.body) == "", do: {:error, s.at, "#{s.name} has nothing under it"}),
         nil <- first_fault([named | empty]) do
      {:ok, %{}, Enum.map(sections, &%{"kind" => "Section", "key" => &1.name, "text" => body_text(&1.body)})}
    end
  end

  # IO-226: The text of a data description
  # BR-309: A file or object not wholly in its form is refused whole
  def form("DD", lines, _cites) do
    spans = spans(lines)

    outside =
      for {line, i} <- Enum.with_index(lines),
          not in_block?(spans, i),
          String.trim(line) != "",
          do: i

    case spans do
      [] ->
        {:error, 0, "a data description's text is one lean block"}

      [{b, e} | more] ->
        read =
          if String.downcase(String.trim(Enum.at(lines, b))) == "#+begin_src lean",
            do: lean(Enum.slice(lines, (b + 1)..(e - 1)//1), b),
            else: {:error, b, "a data description's text is one lean block"}

        beside =
          for i <- List.wrap(misplaced(lines, outside, b)),
              do: {:error, i, "a data description's text holds nothing outside its lean block but one line of citations before it"}

        second = for {b2, _} <- Enum.take(more, 1), do: {:error, b2, "a data description's text is one lean block"}
        first_fault([read | beside ++ second]) || read
    end
  end

  # IO-181: The text of an I/O record
  # BR-309: A file or object not wholly in its form is refused whole
  def form("IO", lines, _cites) do
    lines = lines |> Enum.reverse() |> Enum.drop_while(&(&1 == "")) |> Enum.reverse()
    spans = spans(lines)
    paragraphs = io_paragraphs(lines, spans)

    {opening, after_format} = Enum.split(paragraphs, 2)

    {head, examples} =
      Enum.split_while(after_format, fn [{line, _} | _] ->
        not String.starts_with?(line, "Example")
      end)

    head = opening ++ head

    opens =
      case examples do
        [[{_, at} | _] | _] -> at
        [] -> length(lines)
      end

    read =
      with :ok <- io_decision(head, lines),
           {:ok, sections} <- io_lists(Enum.drop(head, 2), length(lines)),
           :ok <- io_examples(examples, lines, spans),
           do: {:ok, %{}, sections}

    case {io_one_blank(Enum.take(lines, opens), spans), read} do
      {:ok, {:lacks, i, sentence}} -> {:error, i, sentence}
      {:ok, read} -> read
      {{:error, i, _}, {:error, j, _} = read} when j < i -> read
      {blank, _} -> blank
    end
  end

  # IO-200: The text of a UI record
  # BR-309: A file or object not wholly in its form is refused whole
  def form("UI", lines, _cites) do
    lines = lines |> Enum.reverse() |> Enum.drop_while(&(&1 == "")) |> Enum.reverse()
    spans = spans(lines)

    {head, examples} =
      lines
      |> io_paragraphs(spans)
      |> Enum.split_while(fn [{line, _} | _] -> not String.starts_with?(line, "Example") end)

    opens =
      case examples do
        [[{_, at} | _] | _] -> at
        [] -> length(lines)
      end

    conditions = ui_conditions(head, spans)

    [ui_opening(lines), io_one_blank(Enum.take(lines, opens), spans), conditions, ui_example(opens, lines, spans)]
    |> Enum.filter(&match?({:error, _, _}, &1))
    |> Enum.min_by(&elem(&1, 1), fn ->
      {:ok, sections} = conditions
      {:ok, %{}, sections}
    end)
  end

  def form(_kind, _lines, _cites), do: {:ok, %{}, []}

  defp io_paragraphs(lines, spans) do
    lines
    |> Enum.with_index()
    |> Enum.chunk_while(
      [],
      fn {line, i}, acc ->
        if line == "" and not in_block?(spans, i),
          do: {:cont, Enum.reverse(acc), []},
          else: {:cont, [{line, i} | acc]}
      end,
      fn acc -> {:cont, Enum.reverse(acc), []} end
    )
    |> Enum.reject(&(&1 == []))
  end

  # IO-181: The text of an I/O record
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_one_blank(lines, spans) do
    blank? = fn i -> Enum.at(lines, i) == "" and not in_block?(spans, i) end

    case Enum.find(1..(length(lines) - 1)//1, &(blank?.(&1) and blank?.(&1 - 1))) do
      nil -> :ok
      i -> {:error, i, io_second_blank()}
    end
  end

  defp io_second_blank,
    do: "this line is blank where a paragraph opens: one blank line parts two paragraphs"

  # IO-181: The text of an I/O record
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_decision(head, lines) do
    case head do
      [[{_, 0}], [{"Format: " <> f, 2} | _] | _] when f != "" ->
        :ok

      [[{_, 0}, {_, i} | _] | _] ->
        {:error, i, "this line follows the decision with no blank line between"}

      [[{_, 0}], [{"Format: ", 2} | _] | _] ->
        {:error, 2, ~s(this line gives no notation after "Format: ")}

      [[{_, 0}]] ->
        {:error, 0, ~s(this I/O record's text has no "Format: " line)}

      [[{_, 0}] | _] ->
        {:error, min(2, length(lines) - 1),
         ~s(this line opens no "Format: ", where the form is given after the decision and a blank line)}

      [] ->
        {:error, 0, "this I/O record's text has no decision"}
    end
  end

  # IO-181: The text of an I/O record
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_lists(paragraphs, n) do
    Enum.reduce_while(paragraphs, {:ok, []}, fn [{first, at} | rest], {:ok, acc} ->
      cond do
        Regex.match?(@io_list, first) ->
          case io_entries(rest, acc, first) do
            {:ok, []} when at + 1 >= n -> {:halt, {:error, at, io_nothing_under(first, "entry")}}
            {:ok, []} -> {:halt, {:error, at + 1, io_no_entry(first)}}
            {:ok, sections} -> {:cont, {:ok, acc ++ sections}}
            error -> {:halt, error}
          end

        String.starts_with?(first, "The writer") ->
          case io_writer(first, at, rest, n) do
            :ok -> {:cont, {:ok, acc}}
            error -> {:halt, error}
          end

        Regex.match?(~r/^Each (rule|member|section|field|exit status):./, first) ->
          [opener | _] = String.split(first, ":", parts: 2)
          {:halt, {:error, at, ~s(this line holds text after "#{opener}:")}}

        match = Regex.run(~r/^(Each (?:rule|member|section|field|exit status))(?:$| (.*))/, first) ->
          {:halt, {:error, at, io_no_colon_after(match)}}

        String.starts_with?(first, "Each ") ->
          {:halt,
           {:error, at,
            ~s(this paragraph opens "Each " with no list-word: rule, member, section, field or exit status)}}

        true ->
          {:cont, {:ok, acc}}
      end
    end)
  end

  # IO-181: The text of an I/O record
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_writer("The writer:", at, [], n) when at + 1 >= n,
    do: {:error, at, io_nothing_under("The writer:", "line of the list")}

  defp io_writer("The writer:", at, [], _n),
    do: {:error, at + 1, io_no_writer_line()}

  defp io_writer("The writer:", _at, lines, _n) do
    case Enum.find(lines, fn {line, _} -> not Regex.match?(~r/^- ./, line) end) do
      nil -> :ok
      {_, i} -> {:error, i, io_no_writer_line()}
    end
  end

  defp io_writer("The writer " <> what, _at, rest, _n) when what != "" do
    case rest do
      [] -> :ok
      [{_, i} | _] -> {:error, i, ~s(this line follows the one line "The writer " opens)}
    end
  end

  defp io_writer("The writer:" <> _, at, _rest, _n),
    do: {:error, at, ~s(this line holds text after "The writer:")}

  defp io_writer("The writer ", at, _rest, _n),
    do: {:error, at, ~s(this line holds no words after "The writer ")}

  defp io_writer(_first, at, _rest, _n),
    do: {:error, at, ~s(this line opens "The writer" with neither " " nor ":" after it)}

  defp io_no_colon_after([_, opener, rest]) do
    if String.contains?(rest, ":"),
      do: ~s(this line holds text after "#{opener}" and before its ":"),
      else: ~s(this line holds no ":" after "#{opener}")
  end

  defp io_no_colon_after([_, opener]), do: ~s(this line holds no ":" after "#{opener}")

  defp io_nothing_under(opener, what),
    do: ~s(this line opens a list "#{opener}" with no #{what} under it)

  defp io_no_writer_line,
    do: ~s(this line is no line of the list "The writer:" opens: "- " and what the writer does)

  defp io_no_entry(opener),
    do:
      ~s(this line is no entry of the list "#{opener}" opens: "- ", an entry-key, ": " and its text)

  # IO-181: The text of an I/O record
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_entries(lines, before, opener) do
    lines
    |> Enum.with_index()
    |> Enum.reduce_while({:ok, [], false}, fn {{line, i}, place}, {:ok, acc, passed} ->
      case {String.starts_with?(line, "- "), io_entry(line)} do
        {false, _} when place == 0 ->
          {:halt, {:ok, acc, passed}}

        {false, _} ->
          {:cont, {:ok, acc, true}}

        {true, []} ->
          {:halt, {:error, i, io_no_entry(opener)}}

        {true, {:error, sentence}} ->
          {:halt, {:error, i, sentence}}

        {true, _} when passed ->
          {:halt, {:error, i, "this entry follows a line of the list that is no entry, where the entries come first"}}

        {true, sections} ->
          sections
          |> Enum.with_index()
          |> Enum.find_value(fn {s, k} ->
            cond do
              Enum.any?(before ++ acc, &(&1["key"] == s["key"])) ->
                "#{s["key"]} is the key of an earlier entry"

              Enum.any?(Enum.take(sections, k), &(&1["key"] == s["key"])) ->
                "this entry gives the key #{s["key"]} twice"

              true ->
                nil
            end
          end)
          |> case do
            nil -> {:cont, {:ok, acc ++ sections, passed}}
            sentence -> {:halt, {:error, i, sentence}}
          end
      end
    end)
    |> case do
      {:ok, acc, _} -> {:ok, acc}
      error -> error
    end
  end

  # IO-181: The text of an I/O record
  # IO-107: A block in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_examples([], _lines, _spans), do: {:lacks, 0, "this I/O record's text has no example"}

  defp io_examples([[{_, at} | _] | _], lines, spans) do
    io_example(at, lines, spans)
  end

  defp io_example(at, lines, _spans) when at >= length(lines), do: :ok

  defp io_example(at, lines, spans) do
    [opener | rest] = Enum.drop(lines, at)

    cond do
      not String.starts_with?(opener, "Example") ->
        {:error, at, "this paragraph is no example, and the examples come last"}

      not Regex.match?(@io_example, opener) ->
        {:error, at, io_example_out_of_form(opener)}

      rest == [] ->
        {:error, at, "this example has no text it shows and no paragraph that reads it"}

      hd(rest) != "" ->
        {:error, at + 1,
         "this line follows the line opening the example with no blank line between"}

      true ->
        with {:ok, after_shown} <- io_shown(at + 2, Enum.drop(rest, 1), spans),
             {:ok, next} <- io_reading(at, after_shown, lines, spans) do
          io_example(next, lines, spans)
        end
    end
  end

  defp io_example_out_of_form("Example:" <> _),
    do: ~s(this line holds text after "Example:")

  defp io_example_out_of_form("Example, :"),
    do: ~s(this line gives no words of what the example shows after "Example, ")

  defp io_example_out_of_form("Example, " <> what) do
    if String.contains?(what, ":"),
      do: ~s(this line holds text after its last ":"),
      else: ~s(this line holds no ":" after "Example, " and what it shows)
  end

  defp io_example_out_of_form(_opener),
    do: ~s(this line opens "Example" with neither ":" nor ", " after it)

  defp io_shown(i, [line | _], spans) do
    cond do
      Enum.any?(spans, fn {b, _} -> b == i end) ->
        {_, e} = Enum.find(spans, fn {b, _} -> b == i end)
        {:ok, {:block, e + 1}}

      io_shown_line?(line) ->
        {:ok, {:indented, i}}

      true ->
        {:error, i,
         "this line is no text the example shows: that is indented four spaces or in a block"}
    end
  end

  defp io_shown(i, [], _spans), do: {:ok, {:none, i}}

  # IO-181: The text of an I/O record
  defp io_shown_line?(line), do: String.starts_with?(line, "    ") and byte_size(line) > 4

  # IO-107: A block in a record's text
  defp io_reading(at, shown, lines, spans) do
    n = length(lines)
    blank? = fn j -> Enum.at(lines, j) == "" and not in_block?(spans, j) end

    reading =
      case shown do
        {:block, e} when e < n ->
          cond do
            not blank?.(e) -> {:joined, e}
            e + 1 < n and blank?.(e + 1) -> {:second_blank, e + 1}
            true -> Enum.find(e..(n - 1)//1, &(not blank?.(&1)))
          end

        {:indented, i} ->
          case Enum.find(
                 i..(n - 1)//1,
                 &(not blank?.(&1) and not io_shown_line?(Enum.at(lines, &1)))
               ) do
            nil -> nil
            j -> if blank?.(j - 1), do: j, else: {:joined, j}
          end

        _ ->
          nil
      end

    case reading do
      nil ->
        {:error, at, "this example has no paragraph that reads it"}

      {:joined, j} ->
        {:error, j, "this line follows the text the example shows with no blank line between"}

      {:second_blank, j} ->
        {:error, j, io_second_blank()}

      r ->
        case Enum.find(r..(n - 1)//1, blank?) do
          nil ->
            {:ok, n}

          b ->
            case Enum.find(b..(n - 1)//1, &(not blank?.(&1))) do
              next when next > b + 1 -> {:error, b + 1, io_second_blank()}
              next -> {:ok, next}
            end
        end
    end
  end

  # IO-200: The text of a UI record
  # BR-309: A file or object not wholly in its form is refused whole
  defp ui_opening(lines) do
    first = List.first(lines, "")

    cond do
      lines == [] ->
        {:error, 0, "this UI record's text is empty"}

      Regex.match?(@ui_key, first) or String.starts_with?(first, "Example") ->
        {:error, 0, "this line opens no text that says who gives the reply and when"}

      true ->
        :ok
    end
  end

  # IO-200: The text of a UI record
  # BR-309: A file or object not wholly in its form is refused whole
  defp ui_conditions(paragraphs, spans) do
    Enum.reduce_while(paragraphs, {:ok, []}, fn [{first, at} | _] = paragraph, {:ok, sections} ->
      if at > 0 and Regex.match?(@ui_key, first) do
        case ui_sections(paragraph, sections) do
          {:ok, sections} -> {:cont, {:ok, sections}}
          error -> {:halt, error}
        end
      else
        case Enum.find(tl(paragraph), fn {line, i} -> Regex.match?(@ui_key, line) and not in_block?(spans, i) end) do
          nil -> {:cont, {:ok, sections}}
          {_, i} -> {:halt, {:error, i, "this condition follows a line that is none, with no blank line between"}}
        end
      end
    end)
  end

  # IO-200: The text of a UI record
  # BR-309: A file or object not wholly in its form is refused whole
  defp ui_sections(paragraph, before) do
    Enum.reduce_while(paragraph, {:ok, before}, fn {line, i}, {:ok, sections} ->
      next = Integer.to_string(length(sections) + 1)

      case Regex.run(@ui_condition, line) do
        [_, ^next, text] ->
          {:cont, {:ok, sections ++ [%{"kind" => "Section", "key" => next, "text" => text}]}}

        [_, key, _] ->
          {:halt, {:error, i, "this condition's key is #{key} where the next number is #{next}"}}

        nil ->
          {:halt, {:error, i, ~s(this line is no condition: a number, ". " and its text, on one line)}}
      end
    end)
  end

  # IO-200: The text of a UI record
  # IO-107: A block in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  defp ui_example(at, lines, _spans) when at >= length(lines),
    do: {:error, 0, "this UI record's text has no example"}

  defp ui_example(at, lines, spans) do
    [opener | rest] = Enum.drop(lines, at)

    cond do
      not String.starts_with?(opener, "Example") ->
        {:error, at, "this paragraph is no example, and the examples come last"}

      not Regex.match?(@io_example, opener) ->
        {:error, at, io_example_out_of_form(opener)}

      rest == [] ->
        {:error, at, "this example shows no reply"}

      hd(rest) != "" ->
        {:error, at + 1, "this line follows the line opening the example with no blank line between"}

      true ->
        {from, shown_lines} = ui_after_blanks(at + 2, Enum.drop(rest, 1))
        with {:ok, shown} <- io_shown(from, shown_lines, spans), do: ui_next_example(shown, lines, spans)
    end
  end

  # IO-200: The text of a UI record
  defp ui_after_blanks(at, lines) do
    {blank, rest} = Enum.split_while(lines, &(&1 == ""))
    if rest != [] and io_shown_line?(hd(rest)), do: {at + length(blank), rest}, else: {at, lines}
  end

  # IO-200: The text of a UI record
  # IO-107: A block in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  defp ui_next_example(shown, lines, spans) do
    {from, block?} =
      case shown do
        {:block, e} -> {e, true}
        {:indented, i} -> {i, false}
      end

    next =
      Enum.find(from..(length(lines) - 1)//1, fn i ->
        line = Enum.at(lines, i)
        line != "" and (block? or not io_shown_line?(line))
      end)

    cond do
      next == nil -> :ok
      Enum.at(lines, next - 1) != "" -> {:error, next, "this line follows the text the example shows with no blank line between"}
      block? and next > from + 1 -> {:error, from + 1, io_second_blank()}
      true -> ui_example(next, lines, spans)
    end
  end

  # IO-181 §section: The text of an I/O record
  defp io_entry("- " <> entry) do
    masked = Regex.replace(@io_key_edge, entry, &String.duplicate("e", String.length(&1)))

    with [masked_keys, _] <- String.split(masked, ": ", parts: 2),
         {keys, ": " <> text} <- String.split_at(entry, String.length(masked_keys)),
         :ok <- io_key_form(keys, masked_keys),
         true <- text != "" do
      keys
      |> io_split_keys(masked_keys)
      |> Enum.map(&%{"kind" => "Section", "key" => io_key(&1), "text" => text})
    else
      {:error, _} = error -> error
      _ -> []
    end
  end

  defp io_entry(_line), do: []

  # IO-181: The text of an I/O record
  # UI-188: The reply recs-db gives when it refuses a file
  # BR-309: A file or object not wholly in its form is refused whole
  defp io_key_form(keys, masked_keys) do
    edges = Regex.scan(@io_key_edge, keys) |> Enum.map(&hd/1)
    split = io_split_keys(keys, masked_keys)
    masked_split = io_split_keys(masked_keys, masked_keys)

    named = Enum.filter(edges, &Regex.match?(@io_name, io_edge_name(&1)))
    both = Enum.filter(named, &Regex.match?(~r/^\[\[[^\]]* §[^\]]*\]\[/u, &1))
    edges_read = named -- both
    {uses, cites} = Enum.split_with(edges_read, &Regex.match?(@io_uses_edge, &1))
    words = Enum.map(uses, &io_edge_words/1)

    misnamed =
      for name <- edges |> Enum.reject(&(&1 in named)) |> Enum.map(&io_edge_name/1) |> Enum.uniq(),
          do:
            {true,
             ~s(this entry's key holds an edge whose name, "#{name}", is no handle and no identifier)}

    (misnamed ++
       [
         {both != [],
          "this entry's key holds an edge with both sections and words, which no edge in a record's text holds"},
         {cites != [], "this entry's key holds a cites edge, where a key holds only a uses edge"},
         {Enum.any?(words, &String.contains?(&1, ",")),
          ~s(this entry's key holds a uses edge whose words hold ",")},
         {Enum.any?(words, &String.contains?(&1, ":")),
          ~s(this entry's key holds a uses edge whose words hold ":")},
         {Enum.any?(words, &Regex.match?(~r/^ | $/u, &1)),
          "this entry's key holds a uses edge whose words open or end with a space"},
         {String.contains?(masked_keys, "["),
          ~s(this entry's key holds a "[" outside a uses edge)},
         {String.contains?(masked_keys, "]"),
          ~s(this entry's key holds a "]" outside a uses edge)},
         {Enum.any?(split, &(&1 == "")), ~s(this entry gives no key before its ", " or ": ")},
         {Enum.any?(split, &String.starts_with?(&1, " ")), "this entry's key opens with a space"},
         {Enum.any?(split, &String.ends_with?(&1, " ")), "this entry's key ends with a space"},
         {Enum.any?(masked_split, &String.contains?(&1, ",")),
          ~s(this entry's key holds a "," with no space after it)},
         {Enum.any?(masked_split, &String.contains?(&1, ":")), ~s(this entry's key holds a ":")},
         {Enum.any?(split, fn key -> Enum.any?(uses, &io_beside_word?(key, &1, uses)) end),
          "this entry's key holds a uses edge with no space between it and the word beside it"}
       ])
    |> Enum.flat_map(fn {held, sentence} -> if held, do: [sentence], else: [] end)
    |> case do
      [] -> :ok
      [sentence] -> {:error, sentence}
      sentences -> {:error, sentences}
    end
  end

  # IO-181: The text of an I/O record
  defp io_beside_word?(key, edge, uses) do
    word = Enum.join(["[^ ,:\\[\\]]" | Enum.map(uses, &Regex.escape/1)], "|")
    edge = Regex.escape(edge)
    Regex.match?(~r/(?:#{word})#{edge}|#{edge}(?:#{word})/u, key)
  end

  # IO-225: An edge in a record's text
  defp io_edge_name(edge) do
    case Regex.run(~r/^\[\[(.*?)(?:\]\[| §|\]\]$)/u, edge) do
      [_, name] -> name
    end
  end

  defp io_edge_words(edge) do
    case Regex.run(~r/\]\[(.*)\]\]$/u, edge) do
      [_, words] -> words
      nil -> ""
    end
  end

  defp io_split_keys(keys, masked_keys) do
    masked_keys
    |> String.split(", ")
    |> Enum.map_reduce(0, fn masked, at ->
      {String.slice(keys, at, String.length(masked)), at + String.length(masked) + 2}
    end)
    |> elem(0)
  end

  # IO-181 §section: The text of an I/O record
  defp io_key(key) do
    @uses_edge
    |> Regex.replace(key, "\\1")
    |> String.downcase()
    |> String.replace(~r/ +/, "-")
  end

  defp misplaced(_lines, [], _b), do: nil

  defp misplaced(lines, [i | rest] = outside, b) do
    if i < b and Regex.match?(@cites_line, Enum.at(lines, i)),
      do: List.first(rest),
      else: List.first(outside)
  end

  defp lean(inner, b) do
    indexed = Enum.with_index(inner, b + 1)
    import_line = Enum.find(indexed, fn {line, _} -> Regex.match?(~r/^import «.+»$/u, line) end)

    invariants =
      for {{doc, _}, {line, i}} <- Enum.zip(indexed, Enum.drop(indexed, 1)),
          [_, text] <- [Regex.run(~r/^  \/-- (.*) -\/$/u, doc)],
          [_, n] <- [Regex.run(~r/^  v(\d+) : /, line)],
          do: {n, text, i}

    imports = for {_, i} <- List.wrap(import_line), do: {:error, i, "a data description's block holds no import line"}
    misnumbered = for {{n, _, i}, k} <- Enum.with_index(invariants, 1), n != Integer.to_string(k), do: {:error, i, "v#{n} is not numbered v#{k}"}

    first_fault(imports ++ misnumbered) ||
      {:ok, %{}, for({n, text, _} <- invariants, do: %{"kind" => "Violation", "key" => "v" <> n, "text" => text})}
  end

  defp body_text(body) do
    body
    |> Enum.map(&elem(&1, 0))
    |> Enum.drop_while(&(String.trim(&1) == ""))
    |> Enum.reverse()
    |> Enum.drop_while(&(String.trim(&1) == ""))
    |> Enum.reverse()
    |> Enum.join("\n")
  end

  defp field_text(body) do
    body
    |> Enum.map(&elem(&1, 0))
    |> Enum.reject(&(String.trim(&1) == ""))
    |> Enum.map_join(" ", &String.trim/1)
    |> String.replace("`", "")
  end

  def h2_sections(lines) do
    spans = spans(lines)

    lines
    |> Enum.with_index()
    |> Enum.reduce_while({:ok, []}, fn {line, i}, {:ok, acc} ->
      block = in_block?(spans, i)

      cond do
        String.starts_with?(line, "** ") and not block ->
          {:cont,
           {:ok,
            [%{name: line |> String.slice(3..-1//1) |> String.trim(), at: i, body: []} | acc]}}

        acc == [] and String.trim(line) != "" ->
          {:halt, {:error, i, "this line is in no section"}}

        acc == [] ->
          {:cont, {:ok, acc}}

        true ->
          [s | rest] = acc
          {:cont, {:ok, [%{s | body: [{line, i, block} | s.body]} | rest]}}
      end
    end)
    |> case do
      {:ok, acc} -> {:ok, acc |> Enum.reverse() |> Enum.map(&%{&1 | body: Enum.reverse(&1.body)})}
      error -> error
    end
  end

  # UI-188: The reply recs-db gives when it refuses a file
  defp first_fault(read), do: for({:error, _, _} = fault <- read, do: fault) |> Enum.min_by(&elem(&1, 1), fn -> nil end)

  # IO-204: The text of an architectural decision
  # BR-309: A file or object not wholly in its form is refused whole
  defp adr_order(sections) do
    names = Enum.map(sections, & &1.name)

    if missing = Enum.find(@adr, &(&1 not in names)) do
      {:error, 0, "this architectural decision has no #{missing}"}
    else
      Enum.find_value(Enum.zip(sections, @adr), fn {s, name} ->
        if s.name != name, do: {:error, s.at, "#{s.name} is out of order: Context, Decision, Consequences"}
      end)
    end
  end

  defp uc_names(headings) do
    case named_once(headings, @uc_sections, "a use case") do
      nil -> :ok
      error -> error
    end
  end

  def named_once(sections, names, what) do
    sections
    |> Enum.with_index()
    |> Enum.find_value(fn {s, i} ->
      cond do
        s.name not in names ->
          {:error, s.at, "#{s.name} is no section of #{what}"}

        Enum.any?(Enum.take(sections, i), &(&1.name == s.name)) ->
          {:error, s.at, "#{s.name} is written twice"}

        true ->
          nil
      end
    end)
  end

  defp uc_required(headings) do
    case Enum.find(["Primary actor", "Scope", "Level", "Main success scenario"], fn n ->
           not Enum.any?(headings, &(&1.name == n))
         end) do
      nil -> :ok
      missing -> {:error, 0, "this use case has no #{missing}"}
    end
  end

  @above_subfunction ["Summary", "User goal"]
  @above_subfunction_alone ["Stakeholders and interests", "Trigger", "Minimal guarantee", "Success guarantee"]

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  defp uc_level(headings) do
    body = uc_body(headings, "Level")

    case field_text(body) do
      "Subfunction" ->
        with %{name: name, at: at} <- Enum.find(headings, &(&1.name in @above_subfunction_alone)),
             do: {:error, at, "a use case whose level is Subfunction holds no #{name}"},
             else: (nil -> :ok)

      level when level in ["" | @above_subfunction] ->
        :ok

      level ->
        {_, at, _} = Enum.find(body, &(String.trim(elem(&1, 0)) != ""))
        {:error, at, "#{level} is no level: Summary, User goal or Subfunction"}
    end
  end

  defp uc_body(headings, name), do: Enum.find_value(headings, [], &(&1.name == name && &1.body))

  # IO-216: The text of a use case
  # BR-309: A file or object not wholly in its form is refused whole
  defp uc_no_interest(headings) do
    held = Enum.filter(headings, &(&1.name == "Stakeholders and interests"))
    written? = Enum.any?(held, fn s -> Enum.any?(s.body, fn {line, _, block} -> not block and String.trim(line) != "" end) end)
    for s <- Enum.take(held, 1), above_subfunction?(headings), not written?, do: {:error, s.at, no_interest(headings)}
  end

  defp uc_interests(headings) do
    if above_subfunction?(headings) and not Enum.any?(headings, &(&1.name == "Stakeholders and interests")),
      do: {:error, 0, no_interest(headings)},
      else: :ok
  end

  defp above_subfunction?(headings), do: field_text(uc_body(headings, "Level")) in @above_subfunction
  defp no_interest(headings), do: "this use case has no interest, and its level is #{field_text(uc_body(headings, "Level"))}"

  defp uc_sections(headings) do
    headings
    |> Enum.filter(&Map.has_key?(@uc_lines, &1.name))
    |> Enum.flat_map(fn s ->
      for {line, i, false} <- s.body, String.trim(line) != "", do: {line, i, @uc_lines[s.name]}
    end)
    |> Enum.reduce_while({:ok, []}, fn {line, i, kinds}, {:ok, acc} ->
      case Enum.find_value(kinds, &uc_line(&1, line)) do
        nil -> {:halt, {:error, i, "this line is none of the lines its section holds"}}
        section -> {:cont, {:ok, acc ++ [section]}}
      end
    end)
  end

  defp uc_line(:step, line) do
    case Regex.run(@step, line) do
      [_, k, t] -> %{"kind" => "Step", "key" => k, "text" => t}
      nil -> nil
    end
  end

  defp uc_line(:extension, line) do
    case Regex.run(@extension, line) do
      [_, k, t] ->
        %{"kind" => "Extension", "key" => k, "text" => String.replace_suffix(t, ":", "")}

      nil ->
        nil
    end
  end

  defp uc_line(:interest, line) do
    case Regex.run(@interest, line) do
      [_, k, s, t] -> %{"kind" => "Interest", "key" => k, "stakeholder" => s, "text" => t}
      nil -> nil
    end
  end

  defp uc_line(:variation, line) do
    case Regex.run(@variation, line) do
      [_, k, t] -> %{"kind" => "Variation", "key" => "var " <> k, "text" => t}
      nil -> nil
    end
  end
end
