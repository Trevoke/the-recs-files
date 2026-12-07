defmodule RecsService.Rules.CitingSectionExistsTest do
  use RecsService.RelateCase, async: false

  @rule "citing_section_exists"

  setup %{conn: c}, do: seed_bounded_context(c)

  # BR-72: No citation joins a missing record or section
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
end
