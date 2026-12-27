# BR-224: A proposed record's text cites only records it has an edge to
defmodule RecsService.Rules.AProposedRecordsTextCitesInDoubleBracketsOnlyRecordsItHasAnEdgeToTest do
  use RecsService.RelateCase, async: false

  @rule "a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to"

  setup %{conn: c}, do: seed_bounded_context(c)

  defp revised(id, extra) do
    Map.merge(
      %{"id" => id, "kind" => hd(String.split(id, "-")), "title" => "Title of #{id}", "text" => "Text of #{id}"},
      extra
    )
  end

  defp quote!(w) do
    quote = term("?quote", %{"title" => "Quote"})
    standing!(w, [quote | use_case_leading_to([quote])])["?quote"]
  end

  # BR-224 §1: A proposed record's text cites only records it has an edge to
  test "the one where the term cited is one of the record's edges", %{writer: w} do
    q = quote!(w)

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}][quote]] can be accepted.\n",
                               "cites" => [%{"to" => q, "rel" => "USES"}]})

    assert {:ok, _} = propose(w, [expiry | use_case_leading_to([expiry])])
  end

  test "the one where the record holds no edge to the term its text cites", %{writer: w} do
    q = quote!(w)

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[#{q}][quote]] can be accepted.\n"})

    # BR-224 §2: A proposed record's text cites only records it has an edge to
    # BR-244: A proposed record's text cites a record with no words of its own
    assert propose(w, [expiry | use_case_leading_to([expiry])]) ==
             {:refused, [%{rule: "a_proposed_records_text_cites_a_record_with_no_words_of_its_own", title: "A proposed record's text cites a record with no words of its own",
                           rows: [%{"record" => "?expiry", "section" => nil, "cited" => q}]},
                         %{rule: @rule, title: "A proposed record's text cites only records it has an edge to", rows: [%{"record" => "?expiry", "cited" => q}]}]},
           "the proposal is refused for ?expiry alone, as it has no edge to the term its text cites and as it cites that term with words of its own"
  end

  # BR-224 §3: A proposed record's text cites only records it has an edge to
  test "the one where the cited record is of the same proposal", %{writer: w} do
    terms = [term("?quote", %{"title" => "Quote"}),
             term("?expiry", %{"title" => "Expiry date", "text" => "The last day on which a [[?quote]] can be accepted.\n"})]

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?expiry", "cited" => "?quote"}]}]} =
             propose(w, terms ++ use_case_leading_to(terms))
  end

  # BR-224 §4: A proposed record's text cites only records it has an edge to
  test "the one where a revision adds the citation", %{writer: w} do
    q = quote!(w)
    period = term("?period", %{"title" => "Loan period"})
    period = standing!(w, [period | use_case_leading_to([period])])["?period"]
    uses = [%{"to" => "BC-99", "rel" => "BELONGS_TO"}, %{"to" => q, "rel" => "USES"}]

    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "A [[#{q}][quote]].\n", "cites" => [%{"to" => q, "rel" => "USES"}]})
    {:ok, %{proposal: ola, ids: %{"?expiry" => expiry}}} = propose(w, [expiry | use_case_leading_to([expiry])])

    assert {:refused, [%{rule: @rule, rows: [%{"record" => ^expiry, "cited" => ^period}]}]} =
             revise(w, ola, %{"records" => [revised(expiry, %{"title" => "Expiry date", "text" => "A [[#{q}][quote]], within the [[#{period}]].\n", "cites" => uses})]})
  end

  # BR-224 §5: A proposed record's text cites only records it has an edge to
  test "the one where the citation is inside a block", %{writer: w} do
    q = quote!(w)

    screen = draft("UI", "?screen", %{"title" => "The quote screen", "text" => "#+begin_example\nA [[#{q}][quote]].\n#+end_example\n"})

    assert {:ok, _} = propose(w, [screen | use_case_leading_to([screen])])
  end

  test "the one where a standing record's text cites a record it has no edge to", %{writer: w, conn: c} do
    %{"?renew" => renew, "?return" => return} = library!(w)
    rows!(c, "MATCH (r:Record {id: $id})-[:HAS_SECTION]->(:Section)-[e:CITES]->(:Record {id: $renew}) DELETE e", %{"id" => return, "renew" => renew})

    # BR-224 §6: A proposed record's text cites only records it has an edge to
    assert match?({:ok, %{ids: %{"?fine" => "UC-3"}}},
                  propose(w, draft("UC", "?fine", %{"title" => "Pay a fine", "text" => "3. Ola pays, as [[#{return}]] says.\n",
                                                    "sections" => [%{"kind" => "Step", "key" => "3", "text" => "Ola pays, as [[#{return}]] says."}],
                                                    "cites" => [%{"to" => return, "from" => "3"}]}))),
           "the proposal of the use case citing UC-2, whose text cites UC-1 with no edge to it, is made"
  end

  # BR-224: A proposed record's text cites only records it has an edge to
  # UL-129: Citation
  test "the one where the text links a knowledge base heading and holds no edge for it", %{writer: w} do
    expiry = term("?expiry", %{"title" => "Expiry date", "text" => "Read [[file:docs/knowledge-base/evans-ubiquitous-language.org::*Citation][the heading]].\n"})

    assert {:ok, _} = propose(w, [expiry | use_case_leading_to([expiry])])
  end

  # BR-224: A proposed record's text cites only records it has an edge to
  test "the one where a record cites the same record in its text and its section is named once", %{writer: w} do
    q = quote!(w)

    assert {:refused, [%{rule: @rule, rows: [%{"record" => "?screen", "cited" => ^q}]}]} =
             propose(w, draft("UC", "?screen", %{"title" => "Quote", "text" => "1. A [[#{q}]].\n",
                                                 "sections" => [%{"kind" => "Step", "key" => "1", "text" => "A [[#{q}]]."}]}))
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)

    rows = rule_rows(c, @rule, %{"brackets" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"record" => r, "section" => nil, "cited" => t, "described" => true, "gives_sections" => false})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end
end
