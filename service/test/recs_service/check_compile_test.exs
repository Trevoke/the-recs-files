# BR-286: A newer Lean never stops the service from starting
defmodule RecsService.CheckCompileTest do
  use RecsService.RelateCase, async: false

  import Plug.Test

  alias RecsService.{Config, Reads, Web}

  @loan_id "structure LoanId where\n  number : Nat\n"
  @lasting "structure Lasting where\n  loan : LoanId\n"

  defp described(handle, title, lean, imports \\ []) do
    cited = Enum.map_join(imports, "", &"[[#{&1}]]\n")
    draft("DD", handle, %{"title" => title, "text" => cited <> block(lean), "cites" => Enum.map(imports, &%{"to" => &1, "rel" => "IMPORTS"})})
  end

  defp block(lean), do: "#+begin_src lean\n#{lean}#+end_src\n"
  defp led(records, use_case \\ "?use-case"), do: records ++ use_case_leading_to(records, use_case)

  defp loans!(writer) do
    standing!(writer, led([described("?lasting", "Lasting", @lasting, ["?loan-id"]), described("?loan-id", "Loan id", @loan_id), described("?fine", "Fine", "structure Fine where\n  cents : Nat\n")]))
  end

  defp no_longer_compiles!(conn, id, lean), do: rows!(conn, "MATCH (r:Record {id: $id}) SET r.text = $text", %{"id" => id, "text" => block(lean)})

  defp get(ctx, path, lean \\ []) do
    conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store, lean: lean))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  defp stand_in(says) do
    bin = Path.join(make_folder!("recs-lean-test"), "lean")
    File.write!(bin, "#!/bin/sh\n" <> says)
    File.chmod!(bin, 0o755)
    bin
  end

  test "each standing data description that compiles is counted, with the version of the Lean that ran", ctx do
    # UI-162 §2: The reply that says which data descriptions Lean does not compile
    assert get(ctx, "/checks/compile", bin: "/no/lean") == {200, %{"standing" => 0, "lean" => nil, "not_compiled" => []}}, "where none stands Lean is not asked"

    loans!(ctx.writer)
    {:ok, _} = propose(ctx.writer, led([described("?new", "New", "structure New where\n  n : Nat\n")], "?other"))
    # UI-162 §1: The reply that says which data descriptions Lean does not compile
    assert {200, %{"standing" => 3, "lean" => version, "not_compiled" => []}} = get(ctx, "/checks/compile")
    assert {said, 0} = System.cmd(Config.lean_bin(), ["--version"])
    assert version =~ ~r/\A\d+\.\d+\.\d+\S*\z/ and said =~ "version #{version},", "the version is the one Lean gives"
  end

  test "each that does not compile is named with its title and all Lean says, one another imports before it, the others by identifier", ctx do
    ids = loans!(ctx.writer)
    no_longer_compiles!(ctx.conn, ids["?loan-id"], "structure LoanId where\n  number : Natural\n  other : Whole\n")
    no_longer_compiles!(ctx.conn, ids["?fine"], "structure Fine where\n  cents : Sum\n")

    # UI-162: The reply that says which data descriptions Lean does not compile
    assert {200, %{"standing" => 3, "not_compiled" => [loan_id, lasting, fine]}} = get(ctx, "/checks/compile")
    assert %{"id" => "DD-2", "title" => "Loan id", "says" => ["2:11: Unknown identifier `Natural`" <> _, "3:10: Unknown identifier `Whole`" <> _]} = loan_id
    assert %{"id" => "DD-1", "title" => "Lasting", "says" => [_ | _]} = lasting
    assert %{"id" => "DD-3", "title" => "Fine", "says" => [_ | _]} = fine

    # BR-286: A newer Lean never stops the service from starting
    assert_match {:ok, %{status: "Accepted"}} = Reads.show(ctx.conn, "DD-2"), "it stands as it did"
  end

  # UI-162: The reply that says which data descriptions Lean does not compile
  test "one whose text holds no Lean block is named", ctx do
    ids = loans!(ctx.writer)
    rows!(ctx.conn, "MATCH (r:Record {id: $id}) SET r.text = 'A fine.'", %{"id" => ids["?fine"]})
    assert {200, %{"not_compiled" => [%{"id" => "DD-3", "says" => ["its text holds no Lean block"]}]}} = get(ctx, "/checks/compile")
  end

  test "where Lean is not there, or does not end in time, that is said, and the check ends", ctx do
    loans!(ctx.writer)
    # UC-301 §4b: Take the recs-db and the service of a newer release
    assert get(ctx, "/checks/compile", bin: "/no/lean") == {503, %{"error" => "Lean, which compiles data descriptions, is not at /no/lean"}}
    assert {503, %{"error" => "Lean had not compiled DD-2 0.3 seconds after the first data description was begun"}} = get(ctx, "/checks/compile", bin: stand_in("sleep 30\n"), within: 300)
  end

  # UC-301 §4b: Take the recs-db and the service of a newer release
  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  # docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org: lean 4.37.1 with a file of its Init library missing says so as an error of whatever it compiles, an empty file too
  test "a Lean that compiles nothing, not an empty file, is said to fail, and no data description is named", ctx do
    loans!(ctx.writer)
    {asked, says} = {Path.join(make_folder!("recs-lean-asked"), "asked"), ~s({"severity":"error","pos":{"line":1,"column":0},"data":"object file Init.olean of module Init does not exist"})}
    damaged = stand_in("for file; do :; done\necho \"$file\" >>#{asked}\necho '#{says}'\nexit 1\n")

    assert get(ctx, "/checks/compile", bin: damaged) == {503, %{"error" => "Lean could not compile an empty file: 1:0: object file Init.olean of module Init does not exist"}}
    assert File.read!(asked) == "DD-2.lean\nan empty file.lean\n", "it is asked no more once it compiles neither"
  end

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # UI-162: The reply that says which data descriptions Lean does not compile
  test "an empty file is compiled once, and only where a data description does not compile", ctx do
    ids = loans!(ctx.writer)
    asked = Path.join(make_folder!("recs-lean-asked"), "asked")
    noting = stand_in("for file; do :; done\necho \"$file\" >>#{asked}\nexec '#{Config.lean_bin()}' \"$@\"\n")

    assert {200, %{"not_compiled" => []}} = get(ctx, "/checks/compile", bin: noting)
    assert File.read!(asked) == "DD-2.lean\nDD-1.lean\nDD-3.lean\n--version\n", "where each compiles, Lean is asked nothing more"

    for id <- ["?loan-id", "?fine"], do: no_longer_compiles!(ctx.conn, ids[id], "structure No where\n  a : Missing\n")
    File.rm!(asked)
    assert {200, %{"not_compiled" => [_, _, _]}} = get(ctx, "/checks/compile", bin: noting)
    assert File.read!(asked) == "DD-2.lean\nan empty file.lean\nDD-1.lean\nDD-3.lean\n--version\n", "where three do not, it is compiled once"
  end

  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
  test "while it runs a read and a record change are answered", ctx do
    loans!(ctx.writer)
    folder = make_folder!("recs-lean-held")
    lean = stand_in("[ \"$1\" = --version ] && { echo 'Lean (version 9.9.9, none)'; exit; }\n: >#{folder}/begun\nuntil [ -e #{folder}/goes-on ]; do sleep 0.05; done\n")
    checking = Task.async(fn -> get(ctx, "/checks/compile", bin: lean) end)
    assert wait_until(fn -> File.exists?(Path.join(folder, "begun")) end)

    assert {200, %{"record" => %{"title" => "Loan id"}}} = get(ctx, "/records/DD-2")
    assert match?({:ok, _}, propose(ctx.writer, draft("UC", "?lend"))), "the proposal of a use case is made"
    File.write!(Path.join(folder, "goes-on"), "")
    assert Task.await(checking) == {200, %{"standing" => 3, "lean" => "9.9.9", "not_compiled" => []}}
  end

  describe "with a Lean that does not compile a standing data description" do
    setup %{writer: w, conn: c} do
      %{"?loan-id" => "DD-2"} = loans!(w)
      no_longer_compiles!(c, "DD-2", "structure LoanId where\n  number : Natural\n")
      :ok
    end

    test "the one where a newer release's Lean compiles one no more", ctx do
      store = Path.join(make_folder!("recs-test-clone"), "store")
      {_, 0} = System.cmd(Config.relate_bin(), ["clone", ctx.store, store], stderr_to_stdout: true)

      # BR-286 §1: A newer Lean never stops the service from starting
      assert {:answering, %{http_port: port}} = service = run_service(%{"RECS_STORE" => store})
      assert http_get(port, "/records/DD-2") =~ ~s("status":"Accepted"), "it stands"
      assert http_get(port, "/checks/compile") =~ ~s("id":"DD-2"), "the service names it to whoever asks"
      stop_service(service)
    end

    test "the one where a proposal does not touch it", %{writer: w} do
      # BR-286 §2: A newer Lean never stops the service from starting
      assert match?({:ok, _}, propose(w, led([draft("BR", "?twice")], "?renew"))), "a proposal of a rule and a use case is made"
      assert match?({:ok, _}, propose(w, led([described("?other", "Other", "structure Other where\n  n : Nat\n")], "?another"))), "and one of a data description that does not rest on it"
    end

    test "the one where a proposed data description rests on it", %{writer: w} do
      # BR-286 §3: A newer Lean never stops the service from starting
      assert {:refused, [%{rows: [%{"record" => "?renewal"} | _] = rows}]} = propose(w, led([described("?renewal", "Renewal", "structure Renewal where\n  loan : LoanId\n", ["DD-2"])], "?renew"))
      assert Enum.all?(rows, &(&1["record"] == "?renewal")), "the proposal is refused for ?renewal alone"
    end
  end
end
