defmodule RecsService.Rules.CitingSectionExistsTest do
  use RecsService.RelateCase, async: false

  @rule "citing_section_exists"

  setup %{conn: c}, do: seed_bounded_context(c)

  # BR-223 §4: No citation joins a missing record or section
  test "an edge from a section the record does not have is refused, naming the section", %{writer: w} do
    renew = standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "1. The library renews the loan.\n",
                                                 "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The library renews the loan."}]}))["?renew"]

    assert {:refused, refusals} =
             propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "1. The borrower returns the book.\n",
                                                 "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The borrower returns the book."}],
                                                 "cites" => [%{"to" => renew, "from" => "9"}]}))

    assert [%{"record" => "?return", "section" => "9", "referenced" => ^renew}] =
             for(%{rule: @rule, rows: rows} <- refusals, row <- rows, do: row)
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)

    rows = rule_rows(c, @rule, %{"cites" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"from" => r, "section" => "9", "to" => t})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["referenced"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end
end
