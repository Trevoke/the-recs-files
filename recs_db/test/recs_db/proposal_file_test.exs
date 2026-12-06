defmodule RecsDb.ProposalFileTest do
  use ExUnit.Case, async: true

  alias RecsDb.ProposalFile

  defp file(text) do
    path = Path.join(System.tmp_dir!(), "proposal-#{System.unique_integer([:positive])}")
    File.write!(path, text)
    path
  end

  test "a proposal file is read as the propose payload: its title, each record and each retirement, in order" do
    assert {:ok, %{payload: payload}} = ProposalFile.read("test/fixtures/define-a-quote")

    assert payload == %{
             "op" => "propose",
             "title" => "Define a quote",
             "records" => [
               %{
                 "handle" => "?quote",
                 "kind" => "UL",
                 "title" => "Quote",
                 "text" =>
                   "The price offered for a set of line items, valid until its expiry date.\n",
                 "fields" => %{},
                 "parts" => [],
                 "cites" => [%{"to" => "EX-2", "rel" => "BELONGS_TO"}],
                 "supersedes" => []
               }
             ],
             "retires" => [
               %{
                 "id" => "EX-4",
                 "reason" => "Job notifications are sent by email,\nand no broker carries them.\n"
               }
             ],
             "moves" => []
           }
  end

  test "each retired record's title is given for checking, and each heading's line" do
    assert {:ok, %{titles: titles, headings: headings}} =
             ProposalFile.read("test/fixtures/define-a-quote")

    assert titles == [%{id: "EX-4", title: "Use pub/sub for job notifications", line: 10}]
    assert headings == %{"?quote" => 3, "EX-4" => 10}
  end

  test "a file with no title is refused at its first line" do
    p = file("* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: this file has no #+TITLE"} == ProposalFile.read(p)
  end

  test "a keyword the file does not read is refused at its line" do
    p = file("#+AUTHOR: Ola\n#+TITLE: T\n\n* ?q Q\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")
    assert {:error, "#{p}:1: AUTHOR is no keyword this file reads"} == ProposalFile.read(p)
  end

  test "a file that carries a proposal keyword was sent already, and is refused at that line" do
    assert {:error,
            "test/fixtures/sent-twice:2: this file was sent already, as TRF-9; a change to TRF-9 goes in a revision file"} ==
             ProposalFile.read("test/fixtures/sent-twice")
  end

  test "a record headed by an identifier is refused at its heading" do
    p = file("#+TITLE: T\n\n* EX-36 Quote\n:PROPERTIES:\n:KIND: UL\n:END:\nx\n")

    assert {:error, "#{p}:3: a record of a proposal file is headed by a handle"} ==
             ProposalFile.read(p)
  end

  test "a retirement with no reason is refused at its heading" do
    p = file("#+TITLE: T\n\n* Retire EX-4 Use pub/sub for job notifications\n\n")
    assert {:error, "#{p}:3: the retirement of EX-4 gives no reason"} == ProposalFile.read(p)
  end

  test "a handle that heads no record of the file is refused" do
    p =
      file(
        "#+TITLE: T\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:USES: ?quote\n:END:\nx\n"
      )

    assert {:error, "#{p}:6: ?quote heads no record of this file"} == ProposalFile.read(p)
  end

  test "the fault on the lowest line of the file is the one given, whichever check finds it" do
    p =
      file(
        "#+TITLE: T\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:USES: ?nowhere\n:END:\nx\n\n* ?b B\n:PROPERTIES:\n:KIND: ZZ\n:END:\nx\n"
      )

    assert {:error, "#{p}:6: ?nowhere heads no record of this file"} == ProposalFile.read(p)
  end

  test "a handle headed by a record that cannot be read is not reported as heading nothing" do
    p =
      file(
        "#+TITLE: T\n\n* ?a A\n:PROPERTIES:\n:KIND: UL\n:USES: ?b\n:END:\nx\n\n* ?b B\n:PROPERTIES:\n:KIND: ZZ\n:END:\nx\n"
      )

    assert {:error, "#{p}:12: ZZ is no category's prefix"} == ProposalFile.read(p)
  end

  test "a proposal keyword on line 2 is refused ahead of a bad keyword on line 3" do
    p = file("#+TITLE: T\n#+PROPOSAL: TRF-1\n#+AUTHOR: Ola\n")

    assert {:error,
            "#{p}:2: this file was sent already, as TRF-1; a change to TRF-1 goes in a revision file"} ==
             ProposalFile.read(p)
  end

  test "a missing title is refused at line 1 ahead of a bad keyword on line 3" do
    p = file("\n\n#+AUTHOR: Ola\n")
    assert {:error, "#{p}:1: this file has no #+TITLE"} == ProposalFile.read(p)
  end

  test "an unheaded handle in the edges of a record that cannot be read is refused ahead of its bad KIND" do
    p = file("#+TITLE: T\n\n* ?a A\n:PROPERTIES:\n:USES: ?nowhere\n:KIND: ZZ\n:END:\nx\n")
    assert {:error, "#{p}:5: ?nowhere heads no record of this file"} == ProposalFile.read(p)
  end
end
