defmodule RecsService.AttachmentsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Attachments, Change, Web}

  @png <<0x89, "PNG", 13, 10, 26, 10, 0, 255>>
  @hash :sha256 |> :crypto.hash(@png) |> Base.encode16(case: :lower)
  @name @hash <> ".png"

  defp screen(handle, text, attachments, overrides \\ %{}),
    do: draft("UI", handle, Map.merge(%{"text" => text, "attachments" => Map.new(attachments, fn {path, bytes} -> {path, Base.encode64(bytes)} end)}, overrides))

  defp renewal(handle \\ "?screen", words \\ "The renewal screen"),
    do: screen(handle, "The screen:\n[[file:images/renewal.png][#{words}]]\n", %{"images/renewal.png" => @png})

  defp kept(store), do: with({:ok, names} <- File.ls(Attachments.folder(store)), do: Enum.sort(names))
  defp text(conn, id), do: hd(rows!(conn, "MATCH (r:Record {id: $id}) RETURN r.text AS text", %{"id" => id}))["text"]
  defp leading(records), do: records ++ use_case_leading_to(records)
  defp refused(record, pointed), do: [%{rule: "every_attachment_a_record_points_to_is_kept", title: "Every attachment a record points to is kept", rows: [%{"record" => record, "attachment" => pointed}]}]

  # IO-218 §hash, §extension: An attachment in a record's text
  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
  test "an attachment is named by the SHA-256 of its bytes, and by what follows the last . of its file's name" do
    for {path, name} <- [{"renewal.png", @name}, {"a.b/shot.tar.GZ", @hash <> ".GZ"}, {"a.b/shot", @hash}, {"shot.", @hash}, {"shot.a-b", @hash}],
        do: assert(Attachments.name(path, @png) == name, "#{path} is kept as #{name}")
  end

  # IO-218 §sent, §kept: An attachment in a record's text
  # IO-107: A block in a record's text
  test "each attachment sent is written as it is kept, in the text, the fields and the sections, and none in a block" do
    sent = "See [[file:my shots/a.png][screen, one]] and [[file:b.png][two]]."
    kept = "See [[attachment:#{@name}][screen, one]] and [[attachment:#{Attachments.name("b.png", "b")}][two]]."
    block = "\n#+begin_example\n[[file:b.png][two]]\n#+end_example"

    record = %{"handle" => "?a", "kind" => "UC", "title" => "A", "text" => "1. " <> sent <> block, "fields" => %{"trigger" => sent},
               "sections" => [%{"kind" => "Step", "key" => "1", "text" => sent}],
               "attachments" => %{"my shots/a.png" => Base.encode64(@png), "b.png" => Base.encode64("b")}}

    assert {:ok, %{records: [r]}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => [record]})
    assert {r["text"], r["fields"], hd(r["sections"])["text"]} == {"1. " <> kept <> block, %{"trigger" => kept}, kept}
    assert r["attachments"] == %{@name => @png, Attachments.name("b.png", "b") => "b"}, "the bytes are held by the name each is kept under"
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-230 §attachments: A proposal as sent to the service
  test "attachments out of their form are malformed, each by its path" do
    at = fn attachments, text ->
      {:malformed, problems} =
        Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => [%{"handle" => "?a", "kind" => "UI", "title" => "A", "text" => text, "attachments" => attachments}]})

      Enum.map(problems, & &1.at)
    end

    text = "[[file:a.png][one]]"
    assert at.(["a.png"], text) == ["change.records[0].attachments"], "attachments that are a list"
    assert at.(%{"a.png" => "no base64!"}, text) == ["change.records[0].attachments.a.png"], "bytes that are not in base64"
    assert at.(%{"a.png" => 7}, text) == ["change.records[0].attachments.a.png"], "bytes that are no string"
    assert at.(%{"b.png" => "aaaa"}, text) == ["change.records[0].attachments.b.png"], "a path the text does not give"
    assert at.(%{"a.png" => "aaaa"}, "#+begin_example\n#{text}\n#+end_example") == ["change.records[0].attachments.a.png"], "a path only a block holds"
  end

  # BR-293 §1: Every attachment a record points to is kept
  # ADR-219 §Decision, §Consequences: Keep each attachment beside the records store, named by its hash
  test "a proposal's image is kept beside the records store, and its record points to it", %{writer: w, conn: c, store: store} do
    assert {:ok, %{ids: %{"?screen" => "UI-1"}}} = propose(w, leading([renewal()]))
    assert text(c, "UI-1") == "The screen:\n[[attachment:#{@name}][The renewal screen]]\n"
    assert Attachments.folder(store) == store <> ".attachments"
    assert kept(store) == [@name], "one file is kept, by its hash and its extension"
    assert File.read!(Path.join(Attachments.folder(store), @name)) == @png, "it is kept as it was sent"
    assert Enum.sort(File.ls!(Path.dirname(store))) == ["store", "store.attachments"], "nothing else is left beside the records store"
  end

  # BR-293 §2: Every attachment a record points to is kept
  test "a later record points to an image by the name it is kept under, and one sent twice is kept once", %{writer: w, conn: c, store: store} do
    {:ok, _} = propose(w, leading([renewal()]))
    pointing = "[[attachment:#{@name}][The same screen]]"
    assert {:ok, %{ids: %{"?loan" => "UI-2"}}} = propose(w, leading([screen("?loan", pointing, %{})]))
    assert text(c, "UI-2") == pointing
    assert {:ok, _} = propose(w, leading([renewal("?again")]))
    assert kept(store) == [@name]
  end

  # BR-293 §3, §4: Every attachment a record points to is kept
  test "an image is kept whatever becomes of the record that points to it", %{writer: w, conn: c, store: store} do
    {:ok, %{ids: %{"?screen" => "UI-1", "?use-case" => use_case}}} = propose(w, leading([renewal()]))
    {:ok, _} = agree(w, "TRF-1")
    before = text(c, "UI-1")

    successor = screen("?new", "[[file:new.png][The new screen]]", %{"new.png" => "new"}, %{"supersedes" => ["UI-1"]})
    {:ok, _} = propose(w, [successor], moves: [leading_move(use_case, "UI-1", "?new")])
    {:ok, _} = agree(w, "TRF-2")
    {:ok, _} = propose(w, leading([screen("?other", "[[file:other.png][Another]]", %{"other.png" => "other"})]))
    {:ok, _} = abandon(w, "TRF-3")

    assert kept(store) == Enum.sort([@name, Attachments.name("new.png", "new"), Attachments.name("other.png", "other")])
    assert text(c, "UI-1") == before, "the superseded record points to its own"
  end

  # BR-293 §6: Every attachment a record points to is kept
  # IO-197 §refused: The service's answer to a record change
  test "a record that points to an image neither sent nor kept is refused, naming the record, and nothing is written", %{writer: w, conn: c, store: store} do
    for pointed <- ["attachment:#{@name}", "file:images/renewal.png", "attachment:renewal.png", "attachment:../store/manifest.json"] do
      assert {:refused, refusals} = propose(w, leading([screen("?loan", "[[#{pointed}][The loan screen]]", %{})]))
      assert refusals == refused("?loan", pointed), "#{pointed} is refused"
    end

    both = screen("?loan", "[[file:a.png][One]] [[attachment:#{@name}][Two]]", %{"a.png" => "a"})
    assert {:refused, refusals} = propose(w, leading([both]))
    assert refusals == refused("?loan", "attachment:#{@name}")
    assert rows!(c, "MATCH (r:Record) RETURN r.id AS id") == []
    assert kept(store) == {:error, :enoent}, "the image a refused proposal brings is not kept"

    in_a_block = "#+begin_example\n[[attachment:#{@name}][Two]]\n#+end_example"
    assert_match {:ok, _} = propose(w, leading([screen("?loan", in_a_block, %{})])), "a line of a block points to none"
  end

  # BR-293 §1, §6: Every attachment a record points to is kept
  # IO-191: A revision as sent to the service
  test "a revision brings an image, and is refused where its record points to none kept", %{writer: w, conn: c, store: store} do
    {:ok, _} = propose(w, leading([screen("?loan", "The screen.", %{})]))
    revised = fn record -> %{"records" => [record |> Map.delete("handle") |> Map.put("id", "UI-1")]} end

    assert {:refused, refusals} = revise(w, "TRF-1", revised.(screen(nil, "[[attachment:#{@name}][The loan screen]]", %{})))
    assert refusals == refused("UI-1", "attachment:#{@name}")
    assert {:ok, _} = revise(w, "TRF-1", revised.(renewal()))
    assert {text(c, "UI-1"), kept(store)} == {"The screen:\n[[attachment:#{@name}][The renewal screen]]\n", [@name]}
  end

  # UC-314 §var 2: Send a proposal
  test "a dry run of a proposal with an image is answered, and keeps none", %{writer: w, store: store} do
    assert {:ok, %{dry_run: true}} = propose(w, leading([renewal()]), dry_run: true)
    assert kept(store) == {:error, :enoent}
  end

  # IO-197 §error: The service's answer to a record change
  # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
  test "a proposal whose image cannot be kept writes nothing, and says why", %{writer: w, conn: c, store: store} do
    File.write!(Attachments.folder(store), "a file in the folder's place")
    assert propose(w, leading([renewal()])) == {:error, Attachments.folder(store) <> ": not a directory"}
    assert rows!(c, "MATCH (r:Record) RETURN r.id AS id") == []
  end

  describe "over HTTP" do
    import Plug.Conn
    import Plug.Test

    defp asked(ctx, conn), do: Web.call(conn, Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store))

    defp sent(ctx, body), do: asked(ctx, conn(:post, "/changes", body) |> put_req_header("content-type", "application/json"))

    # IO-218 §shown: An attachment in a record's text
    test "an image is given at its address, as it was sent, and says what it is", ctx do
      {:ok, _} = propose(ctx.writer, leading([renewal()]))
      given = asked(ctx, conn(:get, "/attachments/" <> @name))
      assert {given.status, given.resp_body, get_resp_header(given, "content-type")} == {200, @png, ["image/png"]}

      for name <- [@hash, String.duplicate("0", 64) <> ".png", "..%2Fstore%2Fmanifest.json"] do
        none = asked(ctx, conn(:get, "/attachments/" <> name))
        assert {none.status, JSON.decode!(none.resp_body)} == {404, %{"error" => "no attachment #{URI.decode(name)}"}}
      end
    end

    # BR-293 §1: Every attachment a record points to is kept
    # IO-197 §error: The service's answer to a record change
    test "a proposal with an image of 20 MB is made, and one larger than the service reads is answered with why", ctx do
      large = :binary.copy(<<7>>, 20_000_000)
      records = leading([screen("?screen", "[[file:large.png][A large image]]", %{"large.png" => large})])
      assert sent(ctx, JSON.encode!(%{"op" => "propose", "title" => "t", "source" => "?screen", "records" => records})).status == 200
      assert kept(ctx.store) == [Attachments.name("large.png", large)]

      refused = sent(ctx, :binary.copy(" ", 100_000_001))
      assert {refused.status, JSON.decode!(refused.resp_body)} == {503, %{"error" => "the change is larger than 100 MB: send its attachments in more than one proposal"}}
    end

    # IO-197 §malformed: The service's answer to a record change
    # docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org: Plug 1.21.0 refuses as too large a JSON body that takes over 32 MB to read, whatever length it is given, unless max_parse_heap_size is infinity
    test "a change is read up to the 100 MB the service reads, of whatever it is made", ctx do
      read = {400, %{"malformed" => [%{"at" => "body", "problem" => "a record change is an object with op"}]}}

      for {what, body} <- [
            {"100 MB, not a byte more", "{" <> :binary.copy(" ", 99_999_998) <> "}"},
            {"6 MB of small parts", ~s({"records":[) <> String.duplicate(~s({"a":1},), 750_000) <> "{}]}"}
          ] do
        answer = sent(ctx, body)
        assert {answer.status, JSON.decode!(answer.resp_body)} == read, "a change of #{what} is read, and answered for what it holds"
      end
    end
  end

  # BR-293 §1, §2: Every attachment a record points to is kept
  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
  test "a true file sent again takes the place of one kept under its name that is not as it was sent" do
    folder = Path.join(make_folder!("recs-test-attachments"), "store.attachments")
    File.mkdir_p!(folder)
    File.write!(Path.join(folder, @name), "changed")

    assert Attachments.keep([%{"attachments" => %{@name => @png}}], folder) == :ok
    # BR-293: Every attachment a record points to is kept
    assert File.read!(Path.join(folder, @name)) == @png, "the file is as it was sent"
    assert File.ls!(folder) == [@name], "nothing else is left"
  end
end
