---
carried-out: a80257ee682e0b8da97962d73118adf2525136d7
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-images, on the branch trf-2026-12-27-images, once trf-2026-12-27-search-model is merged into congruence and congruence into this branch, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. service/deps is in place, or is made with `(cd service && mix deps.get)`, and RECS_RELATE_BIN, exported, names the relate of the main checkout, by its absolute path. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T20:00:17.571217205Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the tests, for `BR-293 §1, §2, §3, §4, §5, §6: Every attachment a record points to is kept`, `IO-218 §sent, §kept, §shown, §hash, §extension: An attachment in a record's text`, `IO-230 §attachments: A proposal as sent to the service`, `IO-197 §refused, §error: The service's answer to a record change`, `ADR-219 §Decision, §Consequences: Keep each attachment beside the records store, named by its hash` and `ADR-220 §Decision: Copy the records store with relate clone while the service runs`: `block 1 >$P/tests.diff; git apply --3way $P/tests.diff; (cd service && mix test test/recs_service/attachments_test.exs)` fails every test, as there is no RecsService.Attachments. One test of before linked a heading of the knowledge base as `[[file:...]]`, which is now an attachment: it links a page.

       diff --git a/service/test/recs_service/attachments_test.exs b/service/test/recs_service/attachments_test.exs
       new file mode 100644
       index 00000000..82caf1d8
       --- /dev/null
       +++ b/service/test/recs_service/attachments_test.exs
       @@ -0,0 +1,175 @@
       +defmodule RecsService.AttachmentsTest do
       +  use RecsService.RelateCase, async: false
       +
       +  alias RecsService.{Attachments, Change, Web}
       +
       +  @png <<0x89, "PNG", 13, 10, 26, 10, 0, 255>>
       +  @hash :sha256 |> :crypto.hash(@png) |> Base.encode16(case: :lower)
       +  @name @hash <> ".png"
       +
       +  defp screen(handle, text, attachments, overrides \\ %{}),
       +    do: draft("UI", handle, Map.merge(%{"text" => text, "attachments" => Map.new(attachments, fn {path, bytes} -> {path, Base.encode64(bytes)} end)}, overrides))
       +
       +  defp renewal(handle \\ "?screen", words \\ "The renewal screen"),
       +    do: screen(handle, "The screen:\n[[file:images/renewal.png][#{words}]]\n", %{"images/renewal.png" => @png})
       +
       +  defp kept(store), do: with({:ok, names} <- File.ls(Attachments.folder(store)), do: Enum.sort(names))
       +  defp text(conn, id), do: hd(rows!(conn, "MATCH (r:Record {id: $id}) RETURN r.text AS text", %{"id" => id}))["text"]
       +  defp leading(records), do: records ++ use_case_leading_to(records)
       +  defp refused(record, pointed), do: [%{rule: "every_attachment_a_record_points_to_is_kept", title: "Every attachment a record points to is kept", rows: [%{"record" => record, "attachment" => pointed}]}]
       +
       +  # IO-218 §hash, §extension: An attachment in a record's text
       +  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
       +  test "an attachment is named by the SHA-256 of its bytes, and by what follows the last . of its file's name" do
       +    for {path, name} <- [{"renewal.png", @name}, {"a.b/shot.tar.GZ", @hash <> ".GZ"}, {"a.b/shot", @hash}, {"shot.", @hash}, {"shot.a-b", @hash}],
       +        do: assert(Attachments.name(path, @png) == name, "#{path} is kept as #{name}")
       +  end
       +
       +  # IO-218 §sent, §kept: An attachment in a record's text
       +  # IO-107: A block in a record's text
       +  test "each attachment sent is written as it is kept, in the text, the fields and the sections, and none in a block" do
       +    sent = "See [[file:my shots/a.png][screen, one]] and [[file:b.png][two]]."
       +    kept = "See [[attachment:#{@name}][screen, one]] and [[attachment:#{Attachments.name("b.png", "b")}][two]]."
       +    block = "\n#+begin_example\n[[file:b.png][two]]\n#+end_example"
       +
       +    record = %{"handle" => "?a", "kind" => "UC", "title" => "A", "text" => "1. " <> sent <> block, "fields" => %{"trigger" => sent},
       +               "sections" => [%{"kind" => "Step", "key" => "1", "text" => sent}],
       +               "attachments" => %{"my shots/a.png" => Base.encode64(@png), "b.png" => Base.encode64("b")}}
       +
       +    assert {:ok, %{records: [r]}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => [record]})
       +    assert {r["text"], r["fields"], hd(r["sections"])["text"]} == {"1. " <> kept <> block, %{"trigger" => kept}, kept}
       +    assert r["attachments"] == %{@name => @png, Attachments.name("b.png", "b") => "b"}, "the bytes are held by the name each is kept under"
       +  end
       +
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-230 §attachments: A proposal as sent to the service
       +  test "attachments out of their form are malformed, each by its path" do
       +    at = fn attachments, text ->
       +      {:malformed, problems} =
       +        Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?a", "records" => [%{"handle" => "?a", "kind" => "UI", "title" => "A", "text" => text, "attachments" => attachments}]})
       +
       +      Enum.map(problems, & &1.at)
       +    end
       +
       +    text = "[[file:a.png][one]]"
       +    assert at.(["a.png"], text) == ["change.records[0].attachments"], "attachments that are a list"
       +    assert at.(%{"a.png" => "no base64!"}, text) == ["change.records[0].attachments.a.png"], "bytes that are not in base64"
       +    assert at.(%{"a.png" => 7}, text) == ["change.records[0].attachments.a.png"], "bytes that are no string"
       +    assert at.(%{"b.png" => "aaaa"}, text) == ["change.records[0].attachments.b.png"], "a path the text does not give"
       +    assert at.(%{"a.png" => "aaaa"}, "#+begin_example\n#{text}\n#+end_example") == ["change.records[0].attachments.a.png"], "a path only a block holds"
       +  end
       +
       +  # BR-293 §1: Every attachment a record points to is kept
       +  # ADR-219 §Decision, §Consequences: Keep each attachment beside the records store, named by its hash
       +  test "a proposal's image is kept beside the records store, and its record points to it", %{writer: w, conn: c, store: store} do
       +    assert {:ok, %{ids: %{"?screen" => "UI-1"}}} = propose(w, leading([renewal()]))
       +    assert text(c, "UI-1") == "The screen:\n[[attachment:#{@name}][The renewal screen]]\n"
       +    assert Attachments.folder(store) == store <> ".attachments"
       +    assert kept(store) == [@name], "one file is kept, by its hash and its extension"
       +    assert File.read!(Path.join(Attachments.folder(store), @name)) == @png, "it is kept as it was sent"
       +    assert Enum.sort(File.ls!(Path.dirname(store))) == ["store", "store.attachments"], "nothing else is left beside the records store"
       +  end
       +
       +  # BR-293 §2: Every attachment a record points to is kept
       +  test "a later record points to an image by the name it is kept under, and one sent twice is kept once", %{writer: w, conn: c, store: store} do
       +    {:ok, _} = propose(w, leading([renewal()]))
       +    pointing = "[[attachment:#{@name}][The same screen]]"
       +    assert {:ok, %{ids: %{"?loan" => "UI-2"}}} = propose(w, leading([screen("?loan", pointing, %{})]))
       +    assert text(c, "UI-2") == pointing
       +    assert {:ok, _} = propose(w, leading([renewal("?again")]))
       +    assert kept(store) == [@name]
       +  end
       +
       +  # BR-293 §3, §4: Every attachment a record points to is kept
       +  test "an image is kept whatever becomes of the record that points to it", %{writer: w, conn: c, store: store} do
       +    {:ok, %{ids: %{"?screen" => "UI-1", "?use-case" => use_case}}} = propose(w, leading([renewal()]))
       +    {:ok, _} = agree(w, "TRF-1")
       +    before = text(c, "UI-1")
       +
       +    successor = screen("?new", "[[file:new.png][The new screen]]", %{"new.png" => "new"}, %{"supersedes" => ["UI-1"]})
       +    {:ok, _} = propose(w, [successor], moves: [leading_move(use_case, "UI-1", "?new")])
       +    {:ok, _} = agree(w, "TRF-2")
       +    {:ok, _} = propose(w, leading([screen("?other", "[[file:other.png][Another]]", %{"other.png" => "other"})]))
       +    {:ok, _} = abandon(w, "TRF-3")
       +
       +    assert kept(store) == Enum.sort([@name, Attachments.name("new.png", "new"), Attachments.name("other.png", "other")])
       +    assert text(c, "UI-1") == before, "the superseded record points to its own"
       +  end
       +
       +  # BR-293 §6: Every attachment a record points to is kept
       +  # IO-197 §refused: The service's answer to a record change
       +  test "a record that points to an image neither sent nor kept is refused, naming the record, and nothing is written", %{writer: w, conn: c, store: store} do
       +    for pointed <- ["attachment:#{@name}", "file:images/renewal.png", "attachment:renewal.png", "attachment:../store/manifest.json"] do
       +      assert {:refused, refusals} = propose(w, leading([screen("?loan", "[[#{pointed}][The loan screen]]", %{})]))
       +      assert refusals == refused("?loan", pointed), "#{pointed} is refused"
       +    end
       +
       +    both = screen("?loan", "[[file:a.png][One]] [[attachment:#{@name}][Two]]", %{"a.png" => "a"})
       +    assert {:refused, refusals} = propose(w, leading([both]))
       +    assert refusals == refused("?loan", "attachment:#{@name}")
       +    assert rows!(c, "MATCH (r:Record) RETURN r.id AS id") == []
       +    assert kept(store) == {:error, :enoent}, "the image a refused proposal brings is not kept"
       +
       +    in_a_block = "#+begin_example\n[[attachment:#{@name}][Two]]\n#+end_example"
       +    assert {:ok, _} = propose(w, leading([screen("?loan", in_a_block, %{})])), "a line of a block points to none"
       +  end
       +
       +  # BR-293 §1, §6: Every attachment a record points to is kept
       +  # IO-191: A revision as sent to the service
       +  test "a revision brings an image, and is refused where its record points to none kept", %{writer: w, conn: c, store: store} do
       +    {:ok, _} = propose(w, leading([screen("?loan", "The screen.", %{})]))
       +    revised = fn record -> %{"records" => [record |> Map.delete("handle") |> Map.put("id", "UI-1")]} end
       +
       +    assert {:refused, refusals} = revise(w, "TRF-1", revised.(screen(nil, "[[attachment:#{@name}][The loan screen]]", %{})))
       +    assert refusals == refused("UI-1", "attachment:#{@name}")
       +    assert {:ok, _} = revise(w, "TRF-1", revised.(renewal()))
       +    assert {text(c, "UI-1"), kept(store)} == {"The screen:\n[[attachment:#{@name}][The renewal screen]]\n", [@name]}
       +  end
       +
       +  # UC-304 §var 2: Send a proposal
       +  test "a dry run of a proposal with an image is answered, and keeps none", %{writer: w, store: store} do
       +    assert {:ok, %{dry_run: true}} = propose(w, leading([renewal()]), dry_run: true)
       +    assert kept(store) == {:error, :enoent}
       +  end
       +
       +  # IO-197 §error: The service's answer to a record change
       +  # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
       +  test "a proposal whose image cannot be kept writes nothing, and says why", %{writer: w, conn: c, store: store} do
       +    File.write!(Attachments.folder(store), "a file in the folder's place")
       +    assert propose(w, leading([renewal()])) == {:error, Attachments.folder(store) <> ": not a directory"}
       +    assert rows!(c, "MATCH (r:Record) RETURN r.id AS id") == []
       +  end
       +
       +  describe "over HTTP" do
       +    import Plug.Conn
       +    import Plug.Test
       +
       +    defp asked(ctx, conn), do: Web.call(conn, Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store))
       +
       +    defp sent(ctx, body), do: asked(ctx, conn(:post, "/changes", body) |> put_req_header("content-type", "application/json"))
       +
       +    # IO-218 §shown: An attachment in a record's text
       +    test "an image is given at its address, as it was sent, and says what it is", ctx do
       +      {:ok, _} = propose(ctx.writer, leading([renewal()]))
       +      given = asked(ctx, conn(:get, "/attachments/" <> @name))
       +      assert {given.status, given.resp_body, get_resp_header(given, "content-type")} == {200, @png, ["image/png"]}
       +
       +      for name <- [@hash, String.duplicate("0", 64) <> ".png", "..%2Fstore%2Fmanifest.json"] do
       +        none = asked(ctx, conn(:get, "/attachments/" <> name))
       +        assert {none.status, JSON.decode!(none.resp_body)} == {404, %{"error" => "no attachment #{URI.decode(name)}"}}
       +      end
       +    end
       +
       +    # BR-293 §1: Every attachment a record points to is kept
       +    # IO-197 §error: The service's answer to a record change
       +    test "a proposal with an image of 20 MB is made, and one larger than the service reads is answered with why", ctx do
       +      large = :binary.copy(<<7>>, 20_000_000)
       +      records = leading([screen("?screen", "[[file:large.png][A large image]]", %{"large.png" => large})])
       +      assert sent(ctx, JSON.encode!(%{"op" => "propose", "title" => "t", "source" => "?screen", "records" => records})).status == 200
       +      assert kept(ctx.store) == [Attachments.name("large.png", large)]
       +
       +      refused = sent(ctx, :binary.copy(" ", 100_000_001))
       +      assert {refused.status, JSON.decode!(refused.resp_body)} == {503, %{"error" => "the change is larger than 100 MB: send its attachments in more than one proposal"}}
       +    end
       +  end
       +end
       diff --git a/service/test/recs_service/start_copy_test.exs b/service/test/recs_service/start_copy_test.exs
       index 12ad837f..a1e191eb 100644
       --- a/service/test/recs_service/start_copy_test.exs
       +++ b/service/test/recs_service/start_copy_test.exs
       @@ -166,6 +166,36 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       +  # BR-293 §5: Every attachment a record points to is kept
       +  # ADR-220 §Decision: Copy the records store with relate clone while the service runs
       +  test "a start that takes the copy first takes the attachments beside it, and leaves them there" do
       +    base = store_with!([Enum.at(@titles, 0)])
       +    name = String.duplicate("a", 64) <> ".png"
       +
       +    for attachments <- [%{name => "an image"}, %{name => "an image", "notes.txt" => "no attachment"}] do
       +      {folder, copy} = worktree!(base)
       +      store = Path.join(beside!(), "store")
       +      File.mkdir_p!(copy <> ".attachments")
       +      for {file, bytes} <- attachments, do: File.write!(Path.join(copy <> ".attachments", file), bytes)
       +
       +      assert {:answering, %{http_port: port}} = started = run_service(%{"RECS_STORE" => store}, folder)
       +      assert http_get(port, "/attachments/" <> name) =~ ~r/\r\n\r\nan image\z/, "the service gives the image"
       +      assert answer(started) =~ rule_id(base), "the copy's rule is given"
       +      assert File.ls!(store <> ".attachments") == [name], "the image is beside the records store"
       +      assert Map.new(File.ls!(copy <> ".attachments"), &{&1, File.read!(Path.join(copy <> ".attachments", &1))}) == attachments, "what is beside the copy is as it was"
       +    end
       +  end
       +
       +  # BR-293 §5: Every attachment a record points to is kept
       +  # UI-158: The reply the service gives when a start fails
       +  test "a start that cannot take the attachments beside the copy is refused, and makes no records store" do
       +    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
       +    store = Path.join(beside!(), "store")
       +    File.write!(copy <> ".attachments", "a file in the folder's place")
       +    assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) == @did_not_start <> copy <> ".attachments: not a directory"
       +    refute File.exists?(store), "no records store is made"
       +  end
       +
          # BR-270 §2, §3, §4: A start reads the copy only where the records store is missing
          # UC-285 §3, §4: Start the records service
          test "a records store that is there is started on as it is, and the copy is left as it was, whatever each holds" do
       diff --git a/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs b/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs
       index 493ffc2e..e92d231e 100644
       --- a/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs
       +++ b/service/test/rules/a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to_test.exs
       @@ -88,8 +88,8 @@ defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsOnlyRecords
        
          # BR-224: A proposed record's text cites only records it has an edge to
          # UL-129: Citation
       -  test "the one where the text links a knowledge base heading and holds no edge for it", %{writer: w} do
       -    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "Read [[file:docs/knowledge-base/evans-ubiquitous-language.org::*Citation][the heading]].\n"})
       +  test "the one where the text links a page and holds no edge for it", %{writer: w} do
       +    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "Read [[https://www.rfc-editor.org/rfc/rfc3339][how a date is written]].\n"})
        
            assert {:ok, _} = propose(w, [expiry | use_case_leading_to([expiry])])
          end
       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index 8c5ed776..0c75c758 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -22,7 +22,7 @@ defmodule RecsService.RelateCase do
        
            conn = start.({RecsService.Relate, relate: relate, name: nil})
            :ok = RecsService.Schema.ensure(conn)
       -    writer = start.({RecsService.Writer, conn: conn, name: nil})
       +    writer = start.({RecsService.Writer, conn: conn, name: nil, attachments: RecsService.Attachments.folder(store)})
        
            %{conn: conn, writer: writer, relate: relate, store: store}
          end

2. The service keeps, gives, refuses and takes attachments, for the same records: `block 2 >$P/code.diff; git apply --3way $P/code.diff; (cd service && mix test test/recs_service/attachments_test.exs test/recs_service/start_copy_test.exs test/recs_service/handles_test.exs test/recs_service/change_test.exs test/recs_service/web_test.exs test/rules)` fails none; then `(cd service && mix test)`, which takes some ten minutes, fails none: a test that ends at its 60 seconds on a loaded machine is run again alone.

       diff --git a/service/lib/recs_service/attachments.ex b/service/lib/recs_service/attachments.ex
       new file mode 100644
       index 00000000..c20088fe
       --- /dev/null
       +++ b/service/lib/recs_service/attachments.ex
       @@ -0,0 +1,104 @@
       +defmodule RecsService.Attachments do
       +  alias RecsService.{Handles, RelateProcess, Rules}
       +
       +  @rule "every_attachment_a_record_points_to_is_kept"
       +
       +  # IO-218: An attachment in a record's text
       +  @words "\\]\\[[^\\[\\]\\r\\n]+\\]\\]"
       +  @sent Regex.compile!("\\[\\[file:([^\\[\\]\\r\\n]+)(#{@words})", "u")
       +  @pointed Regex.compile!("\\[\\[(file:[^\\[\\]\\r\\n]+|attachment:[^\\[\\]\\r\\n]+)#{@words}", "u")
       +  # IO-218 §hash, §extension: An attachment in a record's text
       +  @kept_name ~r/\A[0-9a-f]{64}(\.[A-Za-z0-9]+)?\z/
       +
       +  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
       +  def folder(store), do: RecsService.Copy.folder_of(store) <> ".attachments"
       +
       +  # ADR-219 §Decision: Keep each attachment beside the records store, named by its hash
       +  # IO-218 §hash, §extension: An attachment in a record's text
       +  def name(path, bytes) do
       +    hash = :sha256 |> :crypto.hash(bytes) |> Base.encode16(case: :lower)
       +
       +    case Regex.run(~r/\.([A-Za-z0-9]+)\z/, path) do
       +      [_, extension] -> hash <> "." <> extension
       +      nil -> hash
       +    end
       +  end
       +
       +  # IO-218 §sent: An attachment in a record's text
       +  def sent(text), do: for(line <- Handles.outside_blocks(text), [_, path, _] <- Regex.scan(@sent, line), do: path)
       +
       +  # IO-218 §kept: An attachment in a record's text
       +  def write_kept(list, names) when is_list(list), do: Enum.map(list, &write_kept(&1, names))
       +
       +  def write_kept(text, names) do
       +    Handles.map_outside_blocks(text, fn line ->
       +      Regex.replace(@sent, line, fn whole, path, words ->
       +        case names do
       +          %{^path => name} -> "[[attachment:" <> name <> words
       +          _ -> whole
       +        end
       +      end)
       +    end)
       +  end
       +
       +  # BR-293 §6: Every attachment a record points to is kept
       +  # UI-155: The reply that says why a write rule refused a record change
       +  # IO-197 §refused: The service's answer to a record change
       +  def check(records, folder) do
       +    brought = for r <- records, {name, _} <- r["attachments"], into: MapSet.new(), do: name
       +
       +    rows =
       +      for r <- records,
       +          line <- Handles.outside_blocks(r["text"]),
       +          [_, pointed] <- Regex.scan(@pointed, line),
       +          not kept?(pointed, brought, folder),
       +          uniq: true,
       +          do: %{"record" => r["handle"] || r["id"], "attachment" => pointed}
       +
       +    Rules.refusals(@rule, rows)
       +  end
       +
       +  defp kept?("attachment:" <> name, brought, folder), do: name in brought or path(folder, name) != nil
       +  defp kept?("file:" <> _, _brought, _folder), do: false
       +
       +  def path(folder, name) do
       +    path = folder && name =~ @kept_name && Path.join(folder, name)
       +    if path && File.regular?(path), do: path
       +  end
       +
       +  # BR-293 §1: Every attachment a record points to is kept
       +  # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
       +  def keep(records, folder) do
       +    for r <- records, {name, bytes} <- r["attachments"], path(folder, name) == nil, do: put!(folder, name, &File.write(&1, bytes, [:sync]))
       +    :ok
       +  rescue
       +    error in ArgumentError -> {:error, error.message}
       +  end
       +
       +  # ADR-220 §Decision: Copy the records store with relate clone while the service runs
       +  # BR-293 §5: Every attachment a record points to is kept
       +  def take!(from, folder) do
       +    case File.ls(from) do
       +      {:ok, names} -> for name <- names, name =~ @kept_name, path(folder, name) == nil, do: put!(folder, name, &File.cp(Path.join(from, name), &1))
       +      {:error, :enoent} -> []
       +      {:error, cause} -> RelateProcess.refuse!(from, cause)
       +    end
       +
       +    :ok
       +  end
       +
       +  # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
       +  defp put!(folder, name, write) do
       +    new = folder <> ".new-" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
       +    kept = Path.join(folder, name)
       +
       +    with {:folder, :ok} <- {:folder, File.mkdir_p(folder)}, :ok <- write.(new), :ok <- File.rename(new, kept) do
       +      :ok
       +    else
       +      {:folder, {:error, cause}} -> RelateProcess.refuse!(folder, cause)
       +      {:error, cause} ->
       +        File.rm(new)
       +        RelateProcess.refuse!(kept, cause)
       +    end
       +  end
       +end
       diff --git a/service/lib/recs_service/change.ex b/service/lib/recs_service/change.ex
       index 308c1696..e1f0f725 100644
       --- a/service/lib/recs_service/change.ex
       +++ b/service/lib/recs_service/change.ex
       @@ -1,4 +1,6 @@
        defmodule RecsService.Change do
       +  alias RecsService.Attachments
       +
          # DD-54: Category
          @kinds ~w(UC BR DD IO UI PERF SG UL ADR BC)
          # IO-167: A proposal as sent to the service
       @@ -89,7 +91,7 @@ defmodule RecsService.Change do
        
          @members %{
            change: ~w(op title source records retires moves dry_run),
       -    record: ~w(handle kind title text fields sections cites supersedes),
       +    record: ~w(handle kind title text fields sections cites supersedes attachments),
            section: ~w(kind key text stakeholder),
            cite: ~w(to rel sections from),
            retirement: ~w(id reason),
       @@ -390,17 +392,23 @@ defmodule RecsService.Change do
            |> check_sections(record, at)
            |> check_cites(record, at)
            |> check_supersedes(record, at)
       +    |> check_attachments(record, at)
            |> Enum.reverse()
          end
        
          defp normalize(record) do
       +    sent = for {path, base64} <- Map.get(record, "attachments", %{}), do: {path, Base.decode64!(base64)}
       +    names = Map.new(sent, fn {path, bytes} -> {path, Attachments.name(path, bytes)} end)
       +    kept = &Attachments.write_kept(&1, names)
       +
            %{
              "id" => record["id"],
              "kind" => record["kind"],
              "title" => record["title"],
       -      "text" => record["text"],
       -      "fields" => Map.get(record, "fields", %{}),
       -      "sections" => Enum.with_index(Map.get(record, "sections", []), &normalize_section/2),
       +      "text" => kept.(record["text"]),
       +      "attachments" => Map.new(sent, fn {path, bytes} -> {names[path], bytes} end),
       +      "fields" => Map.new(Map.get(record, "fields", %{}), fn {name, value} -> {name, kept.(value)} end),
       +      "sections" => record |> Map.get("sections", []) |> Enum.with_index(&normalize_section/2) |> Enum.map(&Map.update!(&1, "text", kept)),
              "cites" => Enum.map(Map.get(record, "cites", []), &normalize_cite(&1, record["id"])),
              "supersedes" => Map.get(record, "supersedes", [])
            }
       @@ -580,4 +588,30 @@ defmodule RecsService.Change do
                [%{at: "#{at}.supersedes", problem: "supersedes is a list of identifiers"} | errors]
            end
          end
       +
       +  # BR-309: A file or object not wholly in its form is refused whole
       +  # IO-230 §attachments: A proposal as sent to the service
       +  defp check_attachments(errors, record, at) do
       +    case Map.get(record, "attachments", %{}) do
       +      attachments when is_map(attachments) ->
       +        given = if is_binary(record["text"]), do: Attachments.sent(record["text"]), else: []
       +
       +        for {path, bytes} <- attachments, reduce: errors do
       +          errors ->
       +            cond do
       +              not (is_binary(bytes) and match?({:ok, _}, Base.decode64(bytes))) ->
       +                [%{at: "#{at}.attachments.#{path}", problem: "the bytes of an attachment are in base64"} | errors]
       +
       +              path not in given ->
       +                [%{at: "#{at}.attachments.#{path}", problem: "the record's text gives no attachment by this path"} | errors]
       +
       +              true ->
       +                errors
       +            end
       +        end
       +
       +      _ ->
       +        [%{at: "#{at}.attachments", problem: "attachments are an object of each one's bytes by its path"} | errors]
       +    end
       +  end
        end
       diff --git a/service/lib/recs_service/copy.ex b/service/lib/recs_service/copy.ex
       index 3374e668..973d47e7 100644
       --- a/service/lib/recs_service/copy.ex
       +++ b/service/lib/recs_service/copy.ex
       @@ -1,5 +1,5 @@
        defmodule RecsService.Copy do
       -  alias RecsService.{Config, Relate, RelateProcess, Stamp, Start, StoreCheck}
       +  alias RecsService.{Attachments, Config, Relate, RelateProcess, Stamp, Start, StoreCheck}
        
          @holds """
          RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
       @@ -33,7 +33,7 @@ defmodule RecsService.Copy do
                refuse_other_files!(store)
        
              _ when copy != nil ->
       -        with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store))
       +        with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store, copy))
        
              :cut_short ->
                clear!(store)
       @@ -314,7 +314,8 @@ defmodule RecsService.Copy do
          # UC-285 §3a1, §3d, §3d1: Start the records service
          # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
          # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
       -  defp take(clone, store) do
       +  # ADR-220 §Decision: Copy the records store with relate clone while the service runs
       +  defp take(clone, store, copy) do
            refuse_unreadable_link!(store)
        
            case holds(store) do
       @@ -326,15 +327,16 @@ defmodule RecsService.Copy do
        
              :cut_short ->
                clear!(store)
       -        take(clone, store)
       +        take(clone, store, copy)
        
              :nothing ->
       -        put(clone, store)
       +        :ok = Attachments.take!(Attachments.folder(copy), Attachments.folder(store))
       +        put(clone, store, copy)
            end
          end
        
          # BR-273 §4: A start takes only a folder not there or empty
       -  defp put(clone, store) do
       +  defp put(clone, store, copy) do
            place = place(store)
        
            with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
       @@ -343,7 +345,7 @@ defmodule RecsService.Copy do
        
            case File.rename(clone, place) do
              :ok -> :ok
       -      {:error, cause} when cause in [:eexist, :enotempty] -> take(clone, store)
       +      {:error, cause} when cause in [:eexist, :enotempty] -> take(clone, store, copy)
              {:error, cause} -> raise ArgumentError, refusal(store, place, cause)
            end
          end
       diff --git a/service/lib/recs_service/handles.ex b/service/lib/recs_service/handles.ex
       index 48b40dee..31f24820 100644
       --- a/service/lib/recs_service/handles.ex
       +++ b/service/lib/recs_service/handles.ex
       @@ -8,24 +8,31 @@ defmodule RecsService.Handles do
          # IO-126: A record in a file
          # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          # IO-107: A block in a record's text
       -  def replace_edges(text, ids) when is_binary(text) do
       +  def replace_edges(text, ids) when is_binary(text), do: map_outside_blocks(text, &edges_in(&1, ids))
       +  def replace_edges(list, ids) when is_list(list), do: Enum.map(list, &replace_edges(&1, ids))
       +  def replace_edges(other, _ids), do: other
       +
       +  # IO-107: A block in a record's text
       +  def map_outside_blocks(text, fun),
       +    do: Enum.map_join(lines(text), "\n", fn {line, outside?} -> if outside?, do: fun.(line), else: line end)
       +
       +  # IO-107: A block in a record's text
       +  def outside_blocks(text), do: for({line, true} <- lines(text), do: line)
       +
       +  defp lines(text) do
            text
            |> String.split("\n")
            |> Enum.map_reduce(nil, fn line, open ->
              cond do
       -        open && String.downcase(String.trim_trailing(line)) == "#+end_" <> open -> {line, nil}
       -        open -> {line, open}
       -        match = Regex.run(@begin, line) -> {line, String.downcase(Enum.at(match, 1))}
       -        true -> {edges_in(line, ids), nil}
       +        open && String.downcase(String.trim_trailing(line)) == "#+end_" <> open -> {{line, false}, nil}
       +        open -> {{line, false}, open}
       +        match = Regex.run(@begin, line) -> {{line, false}, String.downcase(Enum.at(match, 1))}
       +        true -> {{line, true}, nil}
              end
            end)
            |> elem(0)
       -    |> Enum.join("\n")
          end
        
       -  def replace_edges(list, ids) when is_list(list), do: Enum.map(list, &replace_edges(&1, ids))
       -  def replace_edges(other, _ids), do: other
       -
          defp edges_in(line, ids) do
            Regex.replace(@edge, line, fn
              whole, "", "", name, description ->
       diff --git a/service/lib/recs_service/rules.ex b/service/lib/recs_service/rules.ex
       index bd2dc35e..30a60db9 100644
       --- a/service/lib/recs_service/rules.ex
       +++ b/service/lib/recs_service/rules.ex
       @@ -55,6 +55,7 @@ defmodule RecsService.Rules do
            "belongs_to_runs_from_term_to_bounded_context" => "A file or object not wholly in its form is refused whole",
            "cited_section_exists" => @no_missing_record,
            "citing_section_exists" => @no_missing_record,
       +    "every_attachment_a_record_points_to_is_kept" => "Every attachment a record points to is kept",
            "identifier_form" => "Number each category of record, and proposals, in its own sequence",
            "identifier_unique" => @kept_abandoned,
            "no_chain_of_edges_leads_back_to_the_record_it_starts_from" => "No chain of up to eleven edges leads back to its start",
       diff --git a/service/lib/recs_service/service.ex b/service/lib/recs_service/service.ex
       index b827187a..e7c9abb1 100644
       --- a/service/lib/recs_service/service.ex
       +++ b/service/lib/recs_service/service.ex
       @@ -1,5 +1,5 @@
        defmodule RecsService.Service do
       -  alias RecsService.{Config, Fetch, Model, Relate, VectorsSupervisor}
       +  alias RecsService.{Attachments, Config, Fetch, Model, Relate, VectorsSupervisor}
        
          # UC-285 §2, §2f, §2f1, §2g, §2h, §3: Start the records service
          def children do
       @@ -17,7 +17,7 @@ defmodule RecsService.Service do
              {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
              {RecsService.Relate, relate: RecsService.RelateProcess},
              RecsService.StoreCheck,
       -      {RecsService.Writer, conn: RecsService.Relate},
       +      {RecsService.Writer, conn: RecsService.Relate, attachments: Attachments.folder(store)},
              %{
                id: Bandit,
                start: {__MODULE__, :start_bandit, [place, ip, held, [store: store, model: model]]},
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 59a76047..2fc7571c 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -1,9 +1,10 @@
        defmodule RecsService.Web do
          import Plug.Conn
        
       -  alias RecsService.{CheckCopy, DataDescriptions, Reads, Vectors, Writer}
       +  alias RecsService.{Attachments, CheckCopy, DataDescriptions, Reads, Vectors, Writer}
        
       -  @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"])
       +  @largest 100_000_000
       +  @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"], length: @largest)
        
          def init(opts) do
            %{
       @@ -19,6 +20,8 @@ defmodule RecsService.Web do
            conn = conn |> Plug.Parsers.call(@parsers) |> fetch_query_params() |> versions_in_utc(opts)
            route(conn, conn.method, Enum.map(conn.path_info, &decoded/1), opts)
          rescue
       +    # IO-197 §error: The service's answer to a record change
       +    Plug.Parsers.RequestTooLargeError -> reply(conn, 503, %{"error" => "the change is larger than #{div(@largest, 1_000_000)} MB: send its attachments in more than one proposal"})
            error in Plug.Parsers.ParseError -> reply(conn, 400, %{"error" => Exception.message(error)})
            error -> failed(conn, :error, error, Plug.Exception.status(error), Exception.message(error), __STACKTRACE__)
          catch
       @@ -119,6 +122,14 @@ defmodule RecsService.Web do
            end
          end
        
       +  # IO-218 §shown: An attachment in a record's text
       +  defp route(conn, "GET", ["attachments", name], o) do
       +    case Attachments.path(o.store && Attachments.folder(o.store), name) do
       +      nil -> reply(conn, 404, %{"error" => "no attachment #{name}"})
       +      path -> conn |> put_resp_content_type(MIME.from_path(name), nil) |> send_file(200, path)
       +    end
       +  end
       +
          @now_only %{"error" => "proposals are read only as they are now"}
        
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       diff --git a/service/lib/recs_service/writer.ex b/service/lib/recs_service/writer.ex
       index ab5884dd..08ea7823 100644
       --- a/service/lib/recs_service/writer.ex
       +++ b/service/lib/recs_service/writer.ex
       @@ -1,7 +1,7 @@
        defmodule RecsService.Writer do
          use GenServer
        
       -  alias RecsService.{Change, DataDescriptions, Relate, Rules, Vectors}
       +  alias RecsService.{Attachments, Change, DataDescriptions, Relate, Rules, Vectors}
        
          # ADR-205 §Decision: Take each record change's version from Relate's clock
          @stamp """
       @@ -33,7 +33,7 @@ defmodule RecsService.Writer do
        
          @impl true
          def init(opts) do
       -    {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load(), lean: Keyword.get(opts, :lean, []), vectors: Keyword.get(opts, :vectors, Vectors)}}
       +    {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load(), lean: Keyword.get(opts, :lean, []), vectors: Keyword.get(opts, :vectors, Vectors), attachments: Keyword.get(opts, :attachments)}}
          end
        
          @impl true
       @@ -55,7 +55,8 @@ defmodule RecsService.Writer do
                # IO-197 §proposal, §refused: The service's answer to a record change
                handles = if change.op == :propose, do: Map.put(handles, done.answer.proposal, nil), else: handles
        
       -        refusals = Rules.check(tx, state.rules, params, handles)
       +        records = Map.get(change, :records, [])
       +        refusals = Enum.sort_by(Rules.check(tx, state.rules, params, handles) ++ Attachments.check(records, state.attachments), & &1.rule)
        
                # BR-275: A proposal's data descriptions compile, with those that rest on them
                {refusals, uncompiled} =
       @@ -74,7 +75,11 @@ defmodule RecsService.Writer do
                  # IO-197 §error: The service's answer to a record change
                  uncompiled -> Relate.rollback(tx, uncompiled)
                  dry_run -> Relate.rollback(tx, {:dry_run, version})
       -          true -> Map.put(done.answer, :version, version)
       +          # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
       +          # IO-197 §error: The service's answer to a record change
       +          true ->
       +            with {:error, why} <- Attachments.keep(records, state.attachments), do: Relate.rollback(tx, why)
       +            Map.put(done.answer, :version, version)
                end
              end)
        

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add service
       git commit -q -m "service: keep each attachment a record points to beside the records store, and give it at its address (BR-293, IO-218, ADR-219, ADR-220)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: images, epic 2, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
