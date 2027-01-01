# BR-275: A proposal's data descriptions compile, with those that rest on them
defmodule RecsService.Rules.AProposalsDataDescriptionsCompileWithThoseThatRestOnThemTest do
  use RecsService.RelateCase, async: false

  import Plug.Test
  import Plug.Conn

  alias RecsService.{Config, Reads, Web, Writer}

  @rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"
  @title "A proposal's data descriptions compile, with those that rest on them"

  @loan_id "structure LoanId where\n  number : Nat\n"
  @loan_number "structure LoanNumber where\n  number : Nat\n"
  @lasting "structure Lasting where\n  loan : LoanId\n  days : Nat\n"

  test "the one where a proposed data description does not compile", %{writer: w} do
    %{"?loan-id" => "DD-1"} = standing!(w, led([described("?loan-id", @loan_id)]))

    # BR-275 §1: A proposal's data descriptions compile, with those that rest on them
    # IO-226: The text of a data description
    # IO-197 §refused: The service's answer to a record change
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "?renewal", "says" => "4:9: Unknown identifier `LoanIdentifier`" <> _}]}]} =
             propose(w, led([described("?renewal", "structure Renewal where\n  loan : LoanIdentifier\n", ["DD-1"])], "?renew")),
           "the proposal is refused for ?renewal alone, with what Lean says of LoanIdentifier at line 4 of its Lean file"
  end

  test "the one where a standing data description rests on the one changed", %{writer: w} do
    lasting!(w)

    # BR-275 §2: A proposal's data descriptions compile, with those that rest on them
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "DD-2", "says" => "4:9: Unknown identifier `LoanId`" <> _}]}]} =
             propose(w, described("?number", @loan_number, [], ["DD-1"]), moves: [leading_move("UC-1", "DD-1", "?number"), importing_move("DD-2", "DD-1", "?number")]),
           "the proposal is refused for DD-2 alone, with what Lean says of LoanId"
  end

  test "the one where the proposal also changes the one that rests on it", %{writer: w} do
    lasting!(w)
    lasting = described("?lasting", String.replace(@lasting, "LoanId", "LoanNumber"), ["?number"], ["DD-2"])

    # BR-275 §3: A proposal's data descriptions compile, with those that rest on them
    assert match?({:ok, %{ids: %{"?number" => "DD-3", "?lasting" => "DD-4"}}},
                  propose(w, [described("?number", @loan_number, [], ["DD-1"]), lasting],
                    moves: [leading_move("UC-1", "DD-1", "?number"), leading_move("UC-1", "DD-2", "?lasting", "2")])),
           "the proposal of both successors is made"
  end

  test "the one where a proof is left out", %{writer: w} do
    standing!(w, led([described("?loan-id", @loan_id)]))
    renewal = "structure Renewal where\n  loan : LoanId\n\ntheorem kept (r : Renewal) : r.loan.number = r.loan.number + 0 := by\n  sorry\n"

    # BR-275 §4: A proposal's data descriptions compile, with those that rest on them
    assert propose(w, led([described("?renewal", renewal, ["DD-1"])], "?renew")) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?renewal", "says" => "6:8: declaration uses `sorry`"}]}]},
           "the proposal is refused for ?renewal alone, with what Lean says of sorry"
  end

  test "the one where one that rests on it through another is accepted before Ola agrees", %{writer: w, conn: c} do
    lasting!(w)
    {:ok, %{proposal: "TRF-2"}} =
      propose(w, described("?bare", "structure LoanId where\n  name : String\n", [], ["DD-1"]),
        moves: [leading_move("UC-1", "DD-1", "?bare"), importing_move("DD-2", "DD-1", "?bare")])
    %{"?first" => "DD-4"} = standing!(w, led([described("?first", "structure First where\n  lasting : Lasting\n  v1 : lasting.loan.number = 1\n", ["DD-2"])], "?mara"))

    # BR-275 §5: A proposal's data descriptions compile, with those that rest on them
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "DD-4", "says" => "5:20: Invalid field `number`" <> _}]}]} = agree(w, "TRF-2"),
           "agreeing to the proposal is refused for DD-4 alone, with what Lean says of the field number"

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "DD-4"}]}]} = revise(w, "TRF-2", %{"title" => "Name each loan"}),
           "a revision of the proposal that leaves it so is refused for DD-4 alone"

    # UC-311 §i1: Agree to a proposal
    assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "DD-1")), "DD-1, which the proposal supersedes, still stands"
  end

  test "a revision whose data description does not compile is refused, and one that brings it right is made and agreed to", %{writer: w} do
    {:ok, %{proposal: "TRF-1"}} = propose(w, led([described("?loan-id", @loan_id)]))
    revised = fn lean -> described("?x", lean) |> Map.delete("handle") |> Map.put("id", "DD-1") end

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "DD-1"}]}]} = revise(w, "TRF-1", %{"records" => [revised.("structure LoanId where\n  number : Number\n")]}),
           "the revision is refused for DD-1 alone"

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert match?({:ok, _}, revise(w, "TRF-1", %{"records" => [revised.("structure LoanId where\n  number : Int\n")]})), "the revision that compiles is made"
    assert match?({:ok, _}, agree(w, "TRF-1")), "the proposal so revised is agreed to"
  end

  test "each data description that would not compile is named, one that imports another of them too, by their handles", %{writer: w} do
    records = [described("?a", "structure A where\n  a : Missing\n"), described("?b", "structure B where\n  a : A\n", ["?a"])]

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "?a", "says" => "2:6: Unknown identifier `Missing`" <> _}, %{"record" => "?b", "says" => "1:0: unknown module prefix '?a'"}]}]} =
             propose(w, led(records)),
           "the refusal names ?a and ?b, and gives neither the identifier drawn for ?a nor a folder of the service's machine"
  end

  test "a variable no declaration uses is let through, and a type nothing defines is refused where it is an argument's", %{writer: w} do
    unused = "structure A where\n  a : Nat\n\n/-- One. -/\ndef one (a : A) : Nat := 1\n"

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert match?({:ok, _}, propose(w, led([described("?a", unused)]), dry_run: true)), "a warning of Lean's other than that of sorry refuses nothing"

    # BR-275 §1: A proposal's data descriptions compile, with those that rest on them
    assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "?a", "says" => "5:13: Unknown identifier `Loan`" <> _}]}]} =
             propose(w, led([described("?a", String.replace(unused, "a : A)", "a : Loan)"))]), dry_run: true),
           "the dry run is refused for the type Loan, which nothing defines"
  end

  test "the Lean of a block is compiled without the commas org has before its lines", %{writer: w} do
    # IO-107: A block in a record's text
    assert match?({:ok, _}, propose(w, led([described("?a", "structure A where\n  a : Nat\n\n/-- Six. -/\ndef six : Nat := 2\n,* 3\n")]))),
           "a line of the block that org has a comma before compiles"
  end

  test "a block whose lines are written in capitals is compiled, and refused where it does not compile", %{writer: w} do
    for {begins, ends} <- [{"#+BEGIN_SRC lean", "#+end_src"}, {"#+Begin_Src Lean", "#+End_Src"}, {"#+begin_src lean", "#+END_SRC"}] do
      text = "#{begins}\nstructure A where\n  a : Missing\n#{ends}\n"

      # BR-316: A file or object is read in any case or order only where this rule says
      # BR-275: A proposal's data descriptions compile, with those that rest on them
      assert_match {:refused, [%{rule: @rule, rows: [%{"record" => "?a", "says" => "2:6: Unknown identifier `Missing`" <> _}]}]} =
               propose(w, led([draft("DD", "?a", %{"text" => text})]), dry_run: true),
             "the block between #{begins} and #{ends} is compiled"
    end
  end

  test "a sound data description in capitals, and one importing it, are let through", %{writer: w} do
    a = draft("DD", "?a", %{"text" => "#+BEGIN_SRC LEAN\n#{@loan_id}#+END_SRC\n"})

    # BR-316: A file or object is read in any case or order only where this rule says
    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert match?({:ok, _}, propose(w, led([a, described("?b", @lasting, ["?a"])]))), "both are proposed"
  end

  test "a data description whose text holds no Lean block is refused", %{writer: w} do
    for text <- ["A loan's identifier.\n", "#+begin_src lean\nstructure A where\n", "#+begin_src elixir\n1\n#+end_src\n"] do
      # IO-226: The text of a data description
      # BR-275: A proposal's data descriptions compile, with those that rest on them
      assert propose(w, led([draft("DD", "?a", %{"text" => text})]), dry_run: true) ==
               {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?a", "says" => "its text holds no Lean block"}]}]},
             "#{inspect(text)} does not pass as compiled"
    end
  end

  test "sound data descriptions are let through where the folder for temporary files holds a colon", %{writer: w} do
    before = System.get_env("TMPDIR")
    folder = Path.join(make_folder!("recs-lean-test"), "a:b")
    File.mkdir!(folder)
    on_exit(fn -> if before, do: System.put_env("TMPDIR", before), else: System.delete_env("TMPDIR") end)
    System.put_env("TMPDIR", folder)

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert match?({:ok, _}, propose(w, led([described("?loan-id", @loan_id), described("?lasting", @lasting, ["?loan-id"])]))),
           "the one that imports the other is proposed with it"
  end

  test "what Lean says of an unknown type is given without its note of an option the service sets", %{writer: w} do
    two = "structure A where\n  a : Missing\n  b : Gone\n"

    # BR-275: A proposal's data descriptions compile, with those that rest on them
    # UI-155: The reply that says why a write rule refused a record change
    assert propose(w, led([described("?a", two)]), dry_run: true) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?a", "says" => "2:6: Unknown identifier `Missing`"}, %{"record" => "?a", "says" => "3:6: Unknown identifier `Gone`"}]}]},
           "each row is what Lean says of the type, and no more"
  end

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # IO-197 §error: The service's answer to a record change
  describe "where Lean" do
    setup %{conn: c} do
      dir = make_folder!("recs-lean-test")
      %{writer_with: fn lean -> start_supervised!({Writer, conn: c, name: nil, lean: lean}, id: make_ref()) end, dir: dir}
    end

    test "is not there, a proposal of a data description is not applied, with why, and one of none is made", %{writer_with: writer_with, dir: dir, conn: c} do
      bin = Path.join(dir, "lean")
      w = writer_with.(bin: bin)

      # IO-197 §error: The service's answer to a record change
      assert propose(w, led([described("?a", @loan_id)])) == {:error, "Lean, which compiles data descriptions, is not at #{bin}"},
             "the proposal of a data description is answered with why it could not be applied"

      # IO-197 §error: The service's answer to a record change
      body = JSON.encode!(%{"op" => "propose", "title" => "Lend a book", "source" => "?a", "records" => led([described("?a", @loan_id)])})
      answer = conn(:post, "/changes", body) |> put_req_header("content-type", "application/json") |> Web.call(Web.init(writer: w, relate: c))
      assert {answer.status, JSON.decode!(answer.resp_body)} == {503, %{"error" => "Lean, which compiles data descriptions, is not at #{bin}"}},
             "the service answers 503, with why"
      assert Reads.proposals(c) == [], "nothing was written"

      # BR-275: A proposal's data descriptions compile, with those that rest on them
      assert match?({:ok, %{proposal: "TRF-1"}}, propose(w, draft("UC", "?lend"))), "the proposal of a use case, which needs no Lean, is made"
    end

    test "is not there, a proposal another write rule refuses is refused by it", %{writer_with: writer_with, dir: dir} do
      w = writer_with.(bin: Path.join(dir, "lean"))

      # IO-197 §refused: The service's answer to a record change
      assert_match {:refused, [%{rule: "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off"}]} = propose(w, described("?a", @loan_id)),
             "the refusal names the rule that needs no Lean"
    end

    test "ends with no message, what it wrote is given as why", %{writer_with: writer_with, dir: dir} do
      bin = Path.join(dir, "lean")
      File.write!(bin, "#!/bin/sh\necho 'Stack overflow detected. Aborting.' >&2\nexit 134\n")
      File.chmod!(bin, 0o755)

      # IO-197 §error: The service's answer to a record change
      assert propose(writer_with.(bin: bin), led([described("?a", @loan_id)])) ==
               {:error, "Lean could not compile ?a: it ended with status 134: Stack overflow detected. Aborting."},
             "the answer names the data description by its handle, and gives what Lean wrote"
    end

    test "compiles nothing, not an empty file, a proposal is not refused but not applied, with why", %{writer_with: writer_with, dir: dir, conn: c} do
      bin = Path.join(dir, "lean")
      File.write!(bin, "#!/bin/sh\necho '{\"severity\":\"error\",\"pos\":{\"line\":1,\"column\":0},\"data\":\"no Init\"}'\nexit 1\n")
      File.chmod!(bin, 0o755)

      # IO-197 §error: The service's answer to a record change
      assert propose(writer_with.(bin: bin), led([described("?a", @loan_id)])) == {:error, "Lean could not compile an empty file: 1:0: no Init"},
             "the answer says that Lean fails, and names no data description"
      assert Reads.proposals(c) == [], "nothing was written"
    end

    test "cannot be run, that is given as why", %{writer_with: writer_with, dir: dir} do
      bin = Path.join(dir, "lean")
      File.write!(bin, "")

      # IO-197 §error: The service's answer to a record change
      assert propose(writer_with.(bin: bin), led([described("?a", @loan_id)])) == {:error, "Lean could not compile ?a: #{bin} cannot be run: permission denied"},
             "the answer says that the file cannot be run"
    end

    test "does not end in time, it is ended, the change is not applied, with why, and the next one is", %{writer_with: writer_with, dir: dir} do
      {bin, lean, folders} = {Path.join(dir, "lean"), Path.join(dir, "lean-of-this-test"), Path.join(dir, "folders")}
      File.ln_s!(Config.lean_bin(), lean)
      File.write!(bin, "#!/bin/sh\npwd >>'#{folders}'\nexec '#{lean}' \"$@\"\n")
      File.chmod!(bin, 0o755)
      w = writer_with.(bin: bin, within: 2_000)
      endless = "structure A where\n  a : Nat\n\npartial def on (n : Nat) : Nat := on (n + 1)\n#eval on 0\n"

      # IO-197 §error: The service's answer to a record change
      assert propose(w, led([described("?a", endless)])) == {:error, "Lean had not compiled ?a 2.0 seconds after the first data description was begun"},
             "the answer names the data description by its handle, and says how long Lean was given"
      {running, 0} = System.cmd("ps", ["-eo", "args"])
      refute running =~ "#{lean} --json", "no Lean is left running"
      ran_in = folders |> File.read!() |> String.split("\n", trim: true)
      assert ran_in != [] and not Enum.any?(ran_in, &File.exists?/1), "Lean ran, and no folder of its is left"
      assert match?({:ok, _}, propose(w, draft("UC", "?lend"))), "the next record change is applied"
    end
  end

  defp lasting!(writer), do: standing!(writer, led([described("?loan-id", @loan_id), described("?lasting", @lasting, ["?loan-id"])]))

  defp led(records, use_case \\ "?use-case"), do: records ++ use_case_leading_to(records, use_case)

  # IO-226: The text of a data description
  defp described(handle, lean, imports \\ [], supersedes \\ []) do
    cited = if imports == [], do: "", else: Enum.map_join(imports, ", ", &"[[#{&1}]]") <> "\n"

    draft("DD", handle, %{"text" => "#{cited}#+begin_src lean\n#{lean}#+end_src\n", "supersedes" => supersedes,
                          "cites" => Enum.map(imports, &%{"to" => &1, "rel" => "IMPORTS"})})
  end

  defp importing_move(record, to, successor),
    do: %{"record" => record, "edge" => %{"to" => to, "rel" => "IMPORTS"}, "successor" => successor, "sections" => []}
end
