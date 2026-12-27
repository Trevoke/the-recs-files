---
carried-out: 452d2909ccbc656a504d4e032b070d9855382ea8
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-images, on the branch trf-2026-12-27-images, once trf-2026-12-27-search-model is merged into congruence and congruence into this branch, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T20:00:17.571217205Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the tests, for `IO-218 §sent, §shown, §path: An attachment in a record's text`, `IO-230 §attachments: A proposal as sent to the service`, `UI-181: The reply that shows a record` and `IO-220: A review file`: `block 1 >$P/tests.diff; git apply --3way $P/tests.diff; (cd recs_db && mix test test/recs_db/attachments_test.exs)` fails all five.

       diff --git a/recs_db/test/recs_db/attachments_test.exs b/recs_db/test/recs_db/attachments_test.exs
       new file mode 100644
       index 00000000..8f4be589
       --- /dev/null
       +++ b/recs_db/test/recs_db/attachments_test.exs
       @@ -0,0 +1,114 @@
       +defmodule RecsDb.AttachmentsTest do
       +  use ExUnit.Case, async: true
       +
       +  alias RecsDb.CLI
       +
       +  @png <<0x89, "PNG", 13, 10, 26, 10, 0, 255>>
       +  @name String.duplicate("8d", 32) <> ".png"
       +  @place "http://records.example:4790"
       +  @kept "[[attachment:#{@name}][The renewal screen, renewed]]"
       +  @shown "[[#{@place}/attachments/#{@name}][The renewal screen, renewed]]"
       +
       +  defp file(name, head, text) do
       +    path = RecsDb.TestTmp.path(name)
       +    File.mkdir_p!(Path.join(Path.dirname(path), "my images"))
       +    File.write!(Path.join(Path.dirname(path), "my images/renewal.png"), @png)
       +    File.write!(path, head <> text)
       +    path
       +  end
       +
       +  # line 9 is the first line of the text
       +  defp proposal(text),
       +    do: file("screen.org", "#+TITLE: Show the renewal\n#+SOURCE_RECORD: ?screen\n\n* ?screen The renewal screen\n:PROPERTIES:\n:KIND: UI\n:USES: EX-36\n:END:\n", text)
       +
       +  defp screen(image), do: "The screen shows the [[EX-36][loan]].\n\n#{image}\n\nExample:\n\n    Renewed.\n"
       +
       +  defp service do
       +    me = self()
       +
       +    fn method, path, body ->
       +      send(me, {:asked, method, path, body})
       +      made = %{"version" => "V", "proposal" => "TRF-7", "title" => "Show the renewal", "ids" => %{}, "abandoned" => []}
       +      {:ok, 200, JSON.encode!(if body["dry_run"], do: %{"version" => "V", "dry_run" => true}, else: made)}
       +    end
       +  end
       +
       +  defp refused(path, line, why) do
       +    for cmd <- [["propose", path], ["check", "form", path]] do
       +      assert CLI.run(cmd, service()) == {1, "#{path}:#{line}: #{why}\n"}, "#{hd(cmd)} refuses the file, pointing at line #{line}"
       +      refute_received {:asked, :post, _, _}, "nothing is sent"
       +    end
       +  end
       +
       +  # BR-293 §1: Every attachment a record points to is kept
       +  # IO-230 §attachments: A proposal as sent to the service
       +  test "propose and check form send the bytes of each attachment the text gives by its path, from the folder of the file" do
       +    path = proposal(screen("[[file:my images/renewal.png][The renewal screen]] and #{@kept}"))
       +
       +    for {cmd, dry_run} <- [{["check", "form", path], true}, {["propose", path], false}] do
       +      assert {0, _} = CLI.run(cmd, service())
       +      assert_received {:asked, :post, "/changes", %{"dry_run" => ^dry_run, "records" => [record]}}
       +      assert record["attachments"] == %{"my images/renewal.png" => Base.encode64(@png)}, "only what is not kept yet is sent"
       +      assert record["text"] =~ "[[file:my images/renewal.png][The renewal screen]]"
       +    end
       +  end
       +
       +  # IO-203: A revision file
       +  # IO-191: A revision as sent to the service
       +  test "revise sends them too, and a record with none sends no attachments" do
       +    text = screen("[[file:my images/renewal.png][The renewal screen]]")
       +    record = fn text -> "#+REVISES: TRF-7\n\n* UI-3 The renewal screen\n:PROPERTIES:\n:KIND: UI\n:USES: EX-36\n:END:\n" <> text end
       +
       +    assert {0, _} = CLI.run(["revise", file("revision.org", "", record.(text))], service())
       +    assert_received {:asked, :post, "/changes", %{"records" => [%{"attachments" => %{"my images/renewal.png" => _}}]}}
       +    in_a_block = screen("#+begin_example\n[[file:my images/none.png][The renewal screen]]\n#+end_example")
       +    assert {0, _} = CLI.run(["revise", file("revision.org", "", record.(in_a_block))], service())
       +    assert_received {:asked, :post, "/changes", %{"records" => [record]}}
       +    refute is_map_key(record, "attachments")
       +  end
       +
       +  # IO-218 §sent, §shown: An attachment in a record's text
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # UI-125: The reply recs-db gives when it refuses a file
       +  test "a file whose attachment is not there, or is out of its form, is refused at its line, and nothing is sent" do
       +    refused(proposal(screen("[[file:renewal.png][The renewal screen]]")), 11, "renewal.png is no file recs-db can read: no such file or directory")
       +    refused(proposal(screen("[[file:my images][The renewal screen]]")), 11, "my images is no file recs-db can read: illegal operation on a directory")
       +    refused(proposal(screen(@shown)), 11, "#{@shown} is an attachment as recs-db shows it; a file gives it as #{@kept}")
       +
       +    no_words = "[[file:my images/renewal.png]]"
       +    refused(proposal(screen(no_words)), 11, "#{no_words} is no attachment recs-db reads, which is [[file:its path][words that say what it shows]]")
       +
       +    no_hash = "[[attachment:renewal.png][The renewal screen]]"
       +    refused(proposal(screen(no_hash)), 11, "#{no_hash} is no attachment recs-db reads, which is [[attachment:the name it is kept under][words that say what it shows]]")
       +  end
       +
       +  # UI-181: The reply that shows a record
       +  # IO-218 §shown: An attachment in a record's text
       +  test "show and context give each attachment as its address at the service, in the text and in a section, and one in a block as it is" do
       +    block = "#+begin_example\n#{@kept}\n#+end_example"
       +    record = %{"id" => "UI-3", "kind" => "UI", "title" => "The renewal screen", "text" => "#{@kept}\n#{block}\n"}
       +    sections = [%{"kind" => "Section", "key" => "1", "text" => "Where it is late, #{@kept}", "stakeholder" => nil}]
       +    base = %{"record" => record, "status" => "Accepted", "sections" => sections}
       +    place = fn -> {:ok, @place} end
       +
       +    shown = Map.merge(base, %{"history" => [%{"status" => "Accepted", "at" => "V"}], "supersedes" => [], "cites" => [], "proposals" => []})
       +    assert {0, out} = CLI.run(["show", "UI-3"], fn _, _, _ -> {:ok, 200, JSON.encode!(shown)} end, &File.cwd!/0, place)
       +    assert out =~ "\n\n#{@shown}\n#{block}\n"
       +    assert out =~ "Section 1: Where it is late, #{@shown}\n"
       +
       +    cited = %{"id" => "UI-4", "title" => "The loan screen", "status" => "Accepted", "text" => @kept, "cites" => [], "cited_from" => [], "sections" => [], "uses" => []}
       +    assert {0, out} = CLI.run(["context", "UI-3"], fn _, _, _ -> {:ok, 200, JSON.encode!(Map.put(base, "cited", [cited]))} end, &File.cwd!/0, place)
       +    assert length(String.split(out, @shown)) == 4, "the text, the section and the record it cites give it so"
       +  end
       +
       +  # IO-220: A review file
       +  # IO-218 §shown: An attachment in a record's text
       +  test "a review file gives each attachment as its address at the service" do
       +    path = RecsDb.TestTmp.path("review")
       +    records = [%{"id" => "UI-3", "title" => "The renewal screen", "kind" => "UI", "status" => "Proposed", "text" => @kept <> "\n", "sections" => [], "cites" => []}]
       +    p = %{"id" => "TRF-7", "title" => "Show the renewal", "status" => nil, "history" => [], "records" => records, "retires" => [], "moves" => []}
       +
       +    assert {0, _} = CLI.run(["proposal", "TRF-7", "--file", path], fn _, _, _ -> {:ok, 200, JSON.encode!(p)} end, &File.cwd!/0, fn -> {:ok, @place} end)
       +    assert File.read!(path) == "#+TITLE: TRF-7: Show the renewal\n#+STATUS: open\n\n* UI-3 The renewal screen\n#{@shown}\n"
       +  end
       +end
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index a577aac9..9b69bff5 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -534,6 +534,19 @@ defmodule RecsDb.MainTest do
              end
            end
        
       +    # IO-218 §shown: An attachment in a record's text
       +    # BR-266 §1: --service names the service's place for one call of recs-db
       +    test "show gives an attachment at the place the record was asked for at: the one --service names, or the one the file names" do
       +      name = String.duplicate("8d", 32) <> ".png"
       +      record = put_in(@record, ["record", "text"], "[[attachment:#{name}][The renewal screen]]\n")
       +
       +      for named <- [:option, :file] do
       +        port = serve(JSON.encode!(record))
       +        {status, out, _} = ended(["show", "UL-20261015-jvrn"], if(named == :option, do: port, else: {:place, at(port) <> "\n"}))
       +        assert status == "0\n" and out =~ "[[#{at(port)}/attachments/#{name}][The renewal screen]]", "where the #{named} names the service"
       +      end
       +    end
       +
            test "a call asks at one place until it ends, where the file names another between its first request and its second" do
              dir = RecsDb.TestTmp.dir()
              path = given("define-a-quote")

2. recs-db sends each attachment with its proposal, refuses a file whose attachment is not there or is written as shown, and shows each as its address, for the same records and `BR-309: A file or object not wholly in its form is refused whole`: `block 2 >$P/code.diff; git apply --3way $P/code.diff; (cd recs_db && mix test)` fails none.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index dbe206ab..caf0e303 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -94,7 +94,8 @@ defmodule RecsDb.CLI do
        
          def usage, do: @usage
        
       -  def run(argv, http, folder \\ &File.cwd!/0) do
       +  def run(argv, http, folder \\ &File.cwd!/0, place \\ nil) do
       +    place = place || fn -> RecsDb.Place.place(folder.()) end
            {flags, args, invalid} = OptionParser.parse(argv, strict: @option_types)
            unread = Enum.find(invalid, fn {option, _} -> option not in @option_names end)
        
       @@ -104,7 +105,7 @@ defmodule RecsDb.CLI do
              unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}
              invalid != [] or not takes?(args, Keyword.keys(flags)) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
              not of_their_kind?(args, flags) -> called_wrongly(args)
       -      true -> command(args, flags |> Map.new(&given/1) |> Map.put(:folder, folder), answering(http))
       +      true -> command(args, flags |> Map.new(&given/1) |> Map.merge(%{folder: folder, place: place}), answering(http))
            end
          end
        
       @@ -185,7 +186,7 @@ defmodule RecsDb.CLI do
          defp options([]), do: []
        
          # UI-160 §6: The reply that shows a record
       -  defp command(["show", id], f, http), do: get(http, "/records/#{seg(id)}", f, read_q(f) ++ [{"led_to_by", true}], &show/1)
       +  defp command(["show", id], f, http), do: get(http, "/records/#{seg(id)}", f, read_q(f) ++ [{"led_to_by", true}], &show(&1, place(f)))
        
          defp command(["search" | given], f, http) when given != [] do
            if words(given) == [] do
       @@ -227,7 +228,7 @@ defmodule RecsDb.CLI do
        
          defp command(["lineage", id], f, http),
            do: held(http, id, f, fn _held -> get(http, "/records/#{seg(id)}/lineage", f, read_q(f), &lineage/1) end)
       -  defp command(["context", id], f, http), do: get(http, "/records/#{seg(id)}/context", f, read_q(f), &context/1)
       +  defp command(["context", id], f, http), do: get(http, "/records/#{seg(id)}/context", f, read_q(f), &context(&1, place(f)))
        
          # DD-54: Category
          # UI-126 §5: The reply recs-db gives when it is called wrongly
       @@ -319,7 +320,7 @@ defmodule RecsDb.CLI do
          defp command(["proposal", trf], %{file: path} = f, http) do
            case http.(:get, "/proposals/#{seg(trf)}?text=true", nil) do
              {:ok, 200, p} ->
       -        case ProposalFile.write_review(path, p) do
       +        case ProposalFile.write_review(path, p, place(f)) do
                  :ok -> {0, path <> "\n"}
                  {:error, message} -> {1, message <> "\n"}
                end
       @@ -605,6 +606,12 @@ defmodule RecsDb.CLI do
        
          defp why(_reason), do: why(:eproto)
        
       +  # IO-218 §shown: An attachment in a record's text
       +  defp place(f) do
       +    {:ok, place} = f.place.()
       +    place
       +  end
       +
          defp read_q(f) do
            Enum.flat_map([as_of: "as_of", all: "all"], fn {k, name} ->
              case f[k] do
       @@ -696,9 +703,9 @@ defmodule RecsDb.CLI do
          # UI-119 §5: The reply that shows a record
          # ADR-193 §Consequences: Migrate the records once, in place
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       -  defp show(s) do
       +  defp show(s, place) do
            r = s["record"]
       -    text = &RecordText.fill(&1, s["cites"])
       +    text = &RecordText.fill(&1, s["cites"], place)
            last = List.last(s["history"]) || %{}
            reason = if last["reason"], do: ": " <> unended(last["reason"]), else: ""
        
       @@ -776,10 +783,10 @@ defmodule RecsDb.CLI do
            if out == [], do: "Nothing supersedes it, and it supersedes nothing.\n", else: Enum.join(out, "\n") <> "\n"
          end
        
       -  defp context(c) do
       +  defp context(c, place) do
            r = c["record"]
            own = for t <- c["cited"], do: %{"to" => t["id"], "title" => t["title"]}
       -    text = &RecordText.fill(&1, own)
       +    text = &RecordText.fill(&1, own, place)
        
            cited =
              for t <- c["cited"] do
       @@ -787,8 +794,8 @@ defmodule RecsDb.CLI do
                  "",
                  name(t["id"], t["title"]) <> status_note(t["status"]),
                  "  cited from " <> Enum.map_join(t["cited_from"], "; ", &((&1["from"] || "the record") <> sections(&1["sections"]))),
       -          for(s <- t["sections"], do: "  " <> section(s, &RecordText.fill(&1, t["cites"]))),
       -          if(t["sections"] == [], do: ["  " <> RecordText.fill(t["text"], t["cites"])], else: []),
       +          for(s <- t["sections"], do: "  " <> section(s, &RecordText.fill(&1, t["cites"], place))),
       +          if(t["sections"] == [], do: ["  " <> RecordText.fill(t["text"], t["cites"], place)], else: []),
                  for(u <- t["uses"], do: "  uses " <> name(u["id"], u["title"]))
                ]
              end
       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       index d312be44..29a297de 100644
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -14,7 +14,7 @@ defmodule RecsDb.Main do
          # IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db
          def main(argv) do
            {service, argv} = argv |> Enum.map(&as_given/1) |> service()
       -    {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3), &folder/0)
       +    {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3), &folder/0, fn -> place(service) end)
            write(if(code in [0, 1], do: :stdio, else: :stderr), out)
            System.halt(code)
          end
       diff --git a/recs_db/lib/recs_db/proposal_file.ex b/recs_db/lib/recs_db/proposal_file.ex
       index 6e445d77..c400ff49 100644
       --- a/recs_db/lib/recs_db/proposal_file.ex
       +++ b/recs_db/lib/recs_db/proposal_file.ex
       @@ -11,8 +11,11 @@ defmodule RecsDb.ProposalFile do
        
              outlines = outlines(chunks)
        
       +      {items, unread} = with_attachments(items, path)
       +
              faults =
       -        file_faults(kept) ++
       +        unread ++
       +          file_faults(kept) ++
                  errors([source_record(elem(kept, 0), chunks, outlines)]) ++
                  item_faults ++
                  added_with_identifier(items) ++
       @@ -41,8 +44,11 @@ defmodule RecsDb.ProposalFile do
              {items, item_faults} = items(chunks, :revise)
              outlines = outlines(chunks)
        
       +      {items, unread} = with_attachments(items, path)
       +
              faults =
       -        keyword_faults ++
       +        unread ++
       +          keyword_faults ++
                  errors([revises(kept)]) ++
                  item_faults ++
                  named_twice(items) ++
       @@ -69,6 +75,22 @@ defmodule RecsDb.ProposalFile do
            end
          end
        
       +  # IO-218 §sent, §path: An attachment in a record's text
       +  # IO-230 §attachments: A proposal as sent to the service
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp with_attachments(items, path) do
       +    Enum.map_reduce(items, [], fn
       +      {:record, r}, faults ->
       +        read = for {given, line} <- RecordInFile.sent(r), do: {given, line, File.read(Path.expand(given, Path.dirname(path)))}
       +        attachments = for {given, _, {:ok, bytes}} <- read, into: %{}, do: {given, Base.encode64(bytes)}
       +        unread = for {given, line, {:error, why}} <- read, do: {line, "#{given} is no file recs-db can read: #{:file.format_error(why)}"}
       +        {{:record, if(attachments == %{}, do: r, else: Map.put(r, "attachments", attachments))}, faults ++ unread}
       +
       +      item, faults ->
       +        {item, faults}
       +    end)
       +  end
       +
          defp outlines(chunks),
            do: for(c <- chunks, not retirement?(c), not move?(c), not removal?(c), do: RecordInFile.outline(c))
        
       @@ -332,13 +354,13 @@ defmodule RecsDb.ProposalFile do
        
          # IO-183: A review file
          # BR-218: recs-db writes a review file whole, at the path asked for
       -  def write_review(path, p) do
       +  def write_review(path, p, place \\ nil) do
            head = "#+TITLE: #{p["id"]}: #{p["title"]}\n#+STATUS: #{p["status"] || "open"}\n"
        
            entries =
              for r <- p["records"],
                  not removed?(r, p),
       -          do: "* #{r["id"]} #{r["title"]}\n" <> ends(RecsDb.RecordText.fill(r["text"], r["cites"] || []))
       +          do: "* #{r["id"]} #{r["title"]}\n" <> ends(RecsDb.RecordText.fill(r["text"], r["cites"] || [], place))
        
            retired = for r <- p["retires"], do: "* Retire #{r["id"]} #{r["title"]}\n" <> ends(r["reason"])
        
       diff --git a/recs_db/lib/recs_db/record_in_file.ex b/recs_db/lib/recs_db/record_in_file.ex
       index 6a04224e..e0d2c62c 100644
       --- a/recs_db/lib/recs_db/record_in_file.ex
       +++ b/recs_db/lib/recs_db/record_in_file.ex
       @@ -90,6 +90,11 @@ defmodule RecsDb.RecordInFile do
            Map.merge(handle, %{line: at + 1, edges: edges, text_lines: text_lines})
          end
        
       +  # IO-218 §sent: An attachment in a record's text
       +  def sent(record) do
       +    for {path, i} <- record.text_lines |> Enum.map(&elem(&1, 0)) |> RecordText.sent(), do: {path, elem(Enum.at(record.text_lines, i), 1) + 1}
       +  end
       +
          # IO-167: A proposal as sent to the service
          def payload(record), do: Map.reject(record, fn {k, _} -> is_atom(k) end)
        
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index b4e8f152..12b59e42 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -82,9 +82,25 @@ defmodule RecsDb.RecordText do
        
          # IO-164: An edge in a record's text
          def described_edges(line) do
       -    for [pair, "", "", name, _] <- Regex.scan(@edge, line), do: {pair, name}
       +    for [pair, "", "", name, _] <- Regex.scan(@edge, line), not attachment?(pair), do: {pair, name}
          end
        
       +  # IO-218 §sent, §kept, §shown, §path, §hash, §extension, §words: An attachment in a record's text
       +  @kept_name "[0-9a-f]{64}(?:\\.[A-Za-z0-9]+)?"
       +  @words "\\]\\[#{@description}\\]\\]"
       +  @sent Regex.compile!("\\[\\[file:(#{@description})#{@words}", "u")
       +  @kept Regex.compile!("\\[\\[attachment:(#{@kept_name}#{@words})", "u")
       +  @shown Regex.compile!("^\\[\\[http://[^/\\[\\]]+/attachments/(#{@kept_name}#{@words})$", "u")
       +
       +  # IO-218 §sent: An attachment in a record's text
       +  def sent(lines) do
       +    spans = spans(lines)
       +
       +    for {line, i} <- Enum.with_index(lines), not in_block?(spans, i), [_, path] <- Regex.scan(@sent, line), do: {path, i}
       +  end
       +
       +  defp attachment?(pair), do: String.starts_with?(pair, ["[[file:", "[[attachment:"])
       +
          def in_block?(spans, i), do: Enum.any?(spans, fn {a, b} -> i >= a and i <= b end)
        
          @double_brackets ~r/\[\[(?:.*?\]\]|.*$)/u
       @@ -107,6 +123,8 @@ defmodule RecsDb.RecordText do
              |> Enum.find_value(fn [pair] ->
                cond do
                  not String.ends_with?(pair, "]]") -> {:error, i, "#{pair} opens an edge that does not close on its line"}
       +          attachment?(pair) -> attachment_fault(pair, i)
       +          shown = Regex.run(@shown, pair) -> {:error, i, "#{pair} is an attachment as recs-db shows it; a file gives it as [[attachment:#{Enum.at(shown, 1)}"}
                  not edge_in_form?(pair) -> {:error, i, "#{pair} is no edge recs-db reads"}
                  true -> nil
                end
       @@ -114,6 +132,16 @@ defmodule RecsDb.RecordText do
            end)
          end
        
       +  # IO-218 §sent, §kept: An attachment in a record's text
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  defp attachment_fault(pair, i) do
       +    cond do
       +      Regex.match?(@sent, pair) or Regex.match?(@kept, pair) -> nil
       +      String.starts_with?(pair, "[[file:") -> {:error, i, "#{pair} is no attachment recs-db reads, which is [[file:its path][words that say what it shows]]"}
       +      true -> {:error, i, "#{pair} is no attachment recs-db reads, which is [[attachment:the name it is kept under][words that say what it shows]]"}
       +    end
       +  end
       +
          defp edge_in_form?(pair) do
            case Regex.run(@cited, pair) || Regex.run(@described, pair) do
              [_, name] -> name?(name)
       @@ -125,9 +153,11 @@ defmodule RecsDb.RecordText do
        
          # IO-164: An edge in a record's text
          # ADR-152 §Decision: Write each edge in a record's text with no record name
       -  def fill(text, _edges) when text in [nil, ""], do: text || ""
       +  # IO-218 §shown: An attachment in a record's text
       +  def fill(text, edges, place \\ nil)
       +  def fill(text, _edges, _place) when text in [nil, ""], do: text || ""
        
       -  def fill(text, edges) do
       +  def fill(text, edges, place) do
            titles = Map.new(edges, &{&1["to"], &1["title"]})
            lines = String.split(text, "\n")
        
       @@ -140,10 +170,14 @@ defmodule RecsDb.RecordText do
            lines
            |> Enum.with_index()
            |> Enum.map_join("\n", fn {line, i} ->
       -      if in_block?(spans, i), do: line, else: fill_line(line, titles)
       +      if in_block?(spans, i), do: line, else: line |> fill_line(titles) |> show_attachments(place)
            end)
          end
        
       +  # IO-218 §shown: An attachment in a record's text
       +  defp show_attachments(line, nil), do: line
       +  defp show_attachments(line, place), do: Regex.replace(@kept, line, fn _, kept -> "[[#{place}/attachments/#{kept}" end)
       +
          defp fill_line(line, titles) do
            Regex.replace(@edge, line, fn
              whole, "", "", _name, _description ->

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add recs_db
       git commit -q -m "recs-db: send each attachment with its proposal, and show it as its address at the service (IO-218, IO-230, UI-181, IO-220)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: images, epic 2, user story 1, task 2 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
