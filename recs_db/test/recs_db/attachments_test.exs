defmodule RecsDb.AttachmentsTest do
  use ExUnit.Case, async: true

  alias RecsDb.CLI

  @png <<0x89, "PNG", 13, 10, 26, 10, 0, 255>>
  @name String.duplicate("8d", 32) <> ".png"
  @place "http://records.example:4790"
  @kept "[[attachment:#{@name}][The renewal screen, renewed]]"
  @shown "[[#{@place}/attachments/#{@name}][The renewal screen, renewed]]"

  defp file(name, head, text) do
    path = RecsDb.TestTmp.path(name)
    File.mkdir_p!(Path.join(Path.dirname(path), "my images"))
    File.write!(Path.join(Path.dirname(path), "my images/renewal.png"), @png)
    File.write!(path, head <> text)
    path
  end

  # line 9 is the first line of the text
  defp proposal(text),
    do: file("screen.org", "#+TITLE: Show the renewal\n#+SOURCE_RECORD: ?screen\n\n* ?screen The renewal screen\n:PROPERTIES:\n:KIND: UI\n:USES: EX-36\n:END:\n", text)

  defp screen(image), do: "The screen shows the [[EX-36][loan]].\n\n#{image}\n\nExample:\n\n    Renewed.\n"

  defp service do
    me = self()

    fn method, path, body ->
      send(me, {:asked, method, path, body})
      made = %{"version" => "V", "proposal" => "TRF-7", "title" => "Show the renewal", "ids" => %{}, "abandoned" => []}
      {:ok, 200, JSON.encode!(if body["dry_run"], do: %{"version" => "V", "dry_run" => true}, else: made)}
    end
  end

  defp refused(path, line, why) do
    for cmd <- [["propose", path], ["check", "form", path]] do
      assert CLI.run(cmd, service()) == {1, "#{path}:#{line}: #{why}\n"}, "#{hd(cmd)} refuses the file, pointing at line #{line}"
      refute_received {:asked, :post, _, _}, "nothing is sent"
    end
  end

  # BR-293 §1: Every attachment a record points to is kept
  # IO-230 §attachments: A proposal as sent to the service
  test "propose and check form send the bytes of each attachment the text gives by its path, from the folder of the file" do
    path = proposal(screen("[[file:my images/renewal.png][The renewal screen]] and #{@kept}"))

    for {cmd, dry_run} <- [{["check", "form", path], true}, {["propose", path], false}] do
      assert {0, _} = CLI.run(cmd, service())
      assert_received {:asked, :post, "/changes", %{"dry_run" => ^dry_run, "records" => [record]}}
      assert record["attachments"] == %{"my images/renewal.png" => Base.encode64(@png)}, "only what is not kept yet is sent"
      assert record["text"] =~ "[[file:my images/renewal.png][The renewal screen]]"
    end
  end

  # IO-203: A revision file
  # IO-191: A revision as sent to the service
  test "revise sends them too, and a record with none sends no attachments" do
    text = screen("[[file:my images/renewal.png][The renewal screen]]")
    record = fn text -> "#+REVISES: TRF-7\n\n* UI-3 The renewal screen\n:PROPERTIES:\n:KIND: UI\n:USES: EX-36\n:END:\n" <> text end

    assert {0, _} = CLI.run(["revise", file("revision.org", "", record.(text))], service())
    assert_received {:asked, :post, "/changes", %{"records" => [%{"attachments" => %{"my images/renewal.png" => _}}]}}
    in_a_block = screen("#+begin_example\n[[file:my images/none.png][The renewal screen]]\n#+end_example")
    assert {0, _} = CLI.run(["revise", file("revision.org", "", record.(in_a_block))], service())
    assert_received {:asked, :post, "/changes", %{"records" => [record]}}
    refute is_map_key(record, "attachments")
  end

  # IO-218 §sent, §shown: An attachment in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  # UI-125: The reply recs-db gives when it refuses a file
  test "a file whose attachment is not there, or is out of its form, is refused at its line, and nothing is sent" do
    refused(proposal(screen("[[file:renewal.png][The renewal screen]]")), 11, "renewal.png is no file recs-db can read: no such file or directory")
    refused(proposal(screen("[[file:my images][The renewal screen]]")), 11, "my images is no file recs-db can read: illegal operation on a directory")
    refused(proposal(screen(@shown)), 11, "#{@shown} is an attachment as recs-db shows it; a file gives it as #{@kept}")

    no_words = "[[file:my images/renewal.png]]"
    refused(proposal(screen(no_words)), 11, "#{no_words} is no attachment recs-db reads, which is [[file:its path][words that say what it shows]]")

    no_hash = "[[attachment:renewal.png][The renewal screen]]"
    refused(proposal(screen(no_hash)), 11, "#{no_hash} is no attachment recs-db reads, which is [[attachment:the name it is kept under][words that say what it shows]]")
  end

  # UI-181: The reply that shows a record
  # IO-218 §shown: An attachment in a record's text
  test "show and context give each attachment as its address at the service, in the text and in a section, and one in a block as it is" do
    block = "#+begin_example\n#{@kept}\n#+end_example"
    record = %{"id" => "UI-3", "kind" => "UI", "title" => "The renewal screen", "text" => "#{@kept}\n#{block}\n"}
    sections = [%{"kind" => "Section", "key" => "1", "text" => "Where it is late, #{@kept}", "stakeholder" => nil}]
    base = %{"record" => record, "status" => "Accepted", "sections" => sections}
    place = fn -> {:ok, @place} end

    shown = Map.merge(base, %{"history" => [%{"status" => "Accepted", "at" => "V"}], "supersedes" => [], "cites" => [], "proposals" => []})
    assert {0, out} = CLI.run(["show", "UI-3"], fn _, _, _ -> {:ok, 200, JSON.encode!(shown)} end, &File.cwd!/0, place)
    assert out =~ "\n\n#{@shown}\n#{block}\n"
    assert out =~ "Section 1: Where it is late, #{@shown}\n"

    cited = %{"id" => "UI-4", "title" => "The loan screen", "status" => "Accepted", "text" => @kept, "cites" => [], "cited_from" => [], "sections" => [], "uses" => []}
    assert {0, out} = CLI.run(["context", "UI-3"], fn _, _, _ -> {:ok, 200, JSON.encode!(Map.put(base, "cited", [cited]))} end, &File.cwd!/0, place)
    assert length(String.split(out, @shown)) == 4, "the text, the section and the record it cites give it so"
  end

  # UI-181: The reply that shows a record
  # IO-218 §shown: An attachment in a record's text
  test "show gives an attachment in a field of a use case as its address at the service too" do
    record = %{"id" => "UC-3", "kind" => "UC", "title" => "Show the renewal", "text" => "x\n", "scope" => "The desk, #{@kept}"}
    shown = %{"record" => record, "status" => "Accepted", "sections" => [], "history" => [%{"status" => "Accepted", "at" => "V"}], "supersedes" => [], "cites" => [], "proposals" => []}

    assert {0, out} = CLI.run(["show", "UC-3"], fn _, _, _ -> {:ok, 200, JSON.encode!(shown)} end, &File.cwd!/0, fn -> {:ok, @place} end)
    assert out =~ "scope: The desk, #{@shown}\n", "the field's line gives the address"
  end

  # IO-220: A review file
  # IO-218 §shown: An attachment in a record's text
  test "a review file gives each attachment as its address at the service" do
    path = RecsDb.TestTmp.path("review")
    records = [%{"id" => "UI-3", "title" => "The renewal screen", "kind" => "UI", "status" => "Proposed", "text" => @kept <> "\n", "sections" => [], "cites" => []}]
    p = %{"id" => "TRF-7", "title" => "Show the renewal", "status" => nil, "history" => [], "records" => records, "retires" => [], "moves" => []}

    assert {0, _} = CLI.run(["proposal", "TRF-7", "--file", path], fn _, _, _ -> {:ok, 200, JSON.encode!(p)} end, &File.cwd!/0, fn -> {:ok, @place} end)
    assert File.read!(path) == "#+TITLE: TRF-7: Show the renewal\n#+STATUS: open\n\n* UI-3 The renewal screen\n#{@shown}\n"
  end
end
