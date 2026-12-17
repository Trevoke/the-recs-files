# BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsEachTermItUsesAndEachUseCaseItCallsTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls"

  setup %{conn: c}, do: seed_bounded_context(c)

  defp standing_term!(w, handle, title) do
    term = term(handle, %{"title" => title})
    standing!(w, [term | use_case_leading_to([term])])[handle]
  end

  defp renew!(w),
    do: standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "1. The library renews the loan.\n",
                                             "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The library renews the loan."}]}))["?renew"]

  defp return_book(steps, cites, extra \\ %{}) do
    draft("UC", "?return", Map.merge(%{"title" => "Return a book",
                                       "text" => Enum.map_join(steps, "", fn {k, s} -> "#{k}. #{s}\n" end),
                                       "sections" => Enum.map(steps, fn {k, s} -> %{"kind" => "Step", "key" => k, "text" => s} end),
                                       "cites" => cites}, extra))
  end

  defp revised(id, extra),
    do: Map.merge(%{"id" => id, "kind" => hd(String.split(id, "-")), "title" => "Title of #{id}", "text" => "Text of #{id}"}, extra)

  defp rows({:refused, refusals}), do: for(%{rule: @rule, rows: rows} <- refusals, row <- rows, do: row)
  defp rows(_), do: []

  defp refused_with(result, record, section, rel, cited),
    do: assert(rows(result) == [%{"record" => record, "section" => section, "rel" => rel, "cited" => cited}])

  defp pay_fine!(w),
    do: standing!(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "1. The borrower pays.\n",
                                            "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The borrower pays."}]}))["?fine"]

  # BR-60 §1: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where the term used is cited", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}][quote]] can be accepted.\n",
                               "cites" => [%{"to" => q, "rel" => "USES"}]})

    assert {:ok, _} = propose(w, [expiry | use_case_leading_to([expiry])])
  end

  # BR-60 §2: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where the term used is not cited", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a quote can be accepted.\n",
                               "cites" => [%{"to" => q, "rel" => "USES"}]})

    refused_with(
             propose(w, [expiry | use_case_leading_to([expiry])]),
             "?expiry", nil, "USES", q)
  end

  # BR-60 §3: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where the step that calls a use case does not cite it", %{writer: w} do
    renew = renew!(w)

    refused_with(
             propose(w, return_book([{"3", "The borrower renews the loan."}], [%{"to" => renew, "rel" => "CALLS", "from" => "3"}])),
             "?return", "3", "CALLS", renew)
  end

  # BR-60 §4: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where another section cites the term", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")

    refused_with(
             propose(w, return_book([{"1", "The borrower brings the [[#{l}][loan]] back."}, {"2", "The library closes the loan."}],
                                         [%{"to" => l, "rel" => "USES", "from" => "2"}])),
             "?return", "2", "USES", l)
  end

  # BR-60 §5: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where the citation is inside a block", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    screen = draft("UI", "?screen", %{"title" => "The quote screen", "text" => "#+begin_example\nA [[#{q}][quote]].\n#+end_example\n",
                                      "cites" => [%{"to" => q, "rel" => "USES"}]})

    refused_with(
             propose(w, [screen | use_case_leading_to([screen])]),
             "?screen", nil, "USES", q)
  end

  # BR-60 §6: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where a revision adds the edge", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")
    period = standing_term!(w, "?period", "Loan period")

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "A [[#{q}][quote]].\n", "cites" => [%{"to" => q, "rel" => "USES"}]})
    {:ok, %{proposal: ola, ids: %{"?expiry" => expiry}}} = propose(w, [expiry | use_case_leading_to([expiry])])

    uses = [%{"to" => "BC-99", "rel" => "BELONGS_TO"}, %{"to" => q, "rel" => "USES"}, %{"to" => period, "rel" => "USES"}]

    refused_with(
             revise(w, ola, %{"records" => [revised(expiry, %{"title" => "Expiry date", "text" => "A [[#{q}][quote]], within the loan period.\n", "cites" => uses})]}),
             expiry, nil, "USES", period)
  end

  # BR-60 §7: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where a standing record uses a term it does not cite", %{writer: w, conn: c} do
    l = standing_term!(w, "?loan", "Loan")
    return = standing!(w, return_book([{"1", "The borrower brings the book back."}], []))["?return"]
    rows!(c, "MATCH (r:Record {id: $r}), (l:Record {id: $l}) CREATE (r)-[:USES {sections: []}]->(l)", %{"r" => return, "l" => l})

    assert {:ok, _} =
             propose(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "3. Ola [[#{return}][returns the book]].\n",
                                               "sections" => [%{"kind" => "Step", "key" => "3", "text" => "Ola [[#{return}][returns the book]]."}],
                                               "cites" => [%{"to" => return, "rel" => "CALLS", "from" => "3"}]}))
  end

  # BR-60 §8: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where the term is said inside a call's double brackets", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")
    renew = renew!(w)

    assert {:ok, _} =
             propose(w, return_book([{"3", "The borrower [[#{renew}][renews the loan]]."}],
                                    [%{"to" => l, "rel" => "USES", "from" => "3"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}]))
  end

  # BR-60 §9: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "the one where a use case's field says the term", %{writer: w} do
    b = standing_term!(w, "?borrower", "Borrower")

    assert {:ok, _} =
             propose(w, return_book([{"1", "The borrower brings the book back."}], [%{"to" => b, "rel" => "USES"}], %{"fields" => %{"actor" => "Borrower"}}))
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "a field does not cite a term used from a section", %{writer: w} do
    b = standing_term!(w, "?borrower", "Borrower")

    refused_with(
             propose(w, return_book([{"1", "The borrower brings the book back."}], [%{"to" => b, "rel" => "USES", "from" => "1"}],
                                         %{"fields" => %{"actor" => "Borrower"}})),
             "?return", "1", "USES", b)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "a call's double brackets do not cite a term the whole use case uses", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")
    renew = renew!(w)

    return = return_book([{"3", "The borrower [[#{renew}][renews the loan]]."}],
                         [%{"to" => l, "rel" => "USES"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}], %{"fields" => %{"level" => ""}})

    refused_with(propose(w, [return | use_case_leading_to([return])]), "?return", nil, "USES", l)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "another call's double brackets in the same step do not cite a called use case", %{writer: w} do
    renew = renew!(w)
    fine = pay_fine!(w)

    refused_with(
             propose(w, return_book([{"3", "The borrower [[#{renew}][renews the loan and pays its fine]]."}],
                                         [%{"to" => renew, "rel" => "CALLS", "from" => "3"}, %{"to" => fine, "rel" => "CALLS", "from" => "3"}])),
             "?return", "3", "CALLS", fine)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "a use case's field does not cite a use case it calls", %{writer: w} do
    renew = renew!(w)

    refused_with(
             propose(w, return_book([{"1", "The borrower brings the book back."}], [%{"to" => renew, "rel" => "CALLS"}],
                                         %{"fields" => %{"actor" => "Borrower", "trigger" => "The borrower renews the loan"}})),
             "?return", nil, "CALLS", renew)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "a call's double brackets in another section do not cite a called use case", %{writer: w} do
    renew = renew!(w)
    fine = pay_fine!(w)

    refused_with(
             propose(w, return_book([{"2", "The borrower pays the fine."}, {"3", "The borrower [[#{renew}][renews the loan]]."}],
                                         [%{"to" => fine, "rel" => "CALLS", "from" => "2"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}])),
             "?return", "2", "CALLS", fine)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "a call's double brackets in another section do not cite the term", %{writer: w} do
    l = standing_term!(w, "?loan", "Loan")
    renew = renew!(w)

    refused_with(
             propose(w, return_book([{"2", "The library closes the loan."}, {"3", "The borrower [[#{renew}][renews the loan]]."}],
                                         [%{"to" => l, "rel" => "USES", "from" => "2"}, %{"to" => renew, "rel" => "CALLS", "from" => "3"}])),
             "?return", "2", "USES", l)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "double brackets without words do not cite a term", %{writer: w} do
    q = standing_term!(w, "?quote", "Quote")

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}]] can be accepted.\n",
                               "cites" => [%{"to" => q, "rel" => "USES"}]})

    refused_with(
             propose(w, [expiry | use_case_leading_to([expiry])]),
             "?expiry", nil, "USES", q)
  end

  # BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls
  test "double brackets without words do not cite a called use case", %{writer: w} do
    renew = renew!(w)

    refused_with(
             propose(w, return_book([{"3", "The borrower renews, as [[#{renew}]] says."}], [%{"to" => renew, "rel" => "CALLS", "from" => "3"}])),
             "?return", "3", "CALLS", renew)
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)
    for id <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_standing(c, id)
    for r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: seed_edge(c, r, nil, "USES", t)

    rows = rule_rows(c, @rule, %{"ids" => ~w(UL-10 BR-12 UL-9 UC-11), "revised" => [], "brackets" => [], "fields" => []})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end
end
