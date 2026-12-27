# BR-315: A proposed record's text cites a record with no words of its own
defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_proposed_records_text_cites_a_record_with_no_words_of_its_own"
  @title "A proposed record's text cites a record with no words of its own"
  @edge_rule "a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to"
  @edge_title "A proposed record's text cites only records it has an edge to"

  setup %{conn: c}, do: seed_bounded_context(c)

  test "the one where the rule cited has no words", %{writer: w} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(w)

    # BR-315 §1: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?fine" => "UC-2"}}}, propose(w, fine_successor("UC-1", "BR-1", "[[BR-1]]"))),
           "the proposal of the successor whose step 2 cites BR-1 with no words is made"
  end

  test "the one where the rule cited has words of its own", %{writer: w} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(w)

    # BR-315 §2: A proposed record's text cites a record with no words of its own
    assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]")) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]},
           "the proposal is refused for ?fine alone, whose step 2 cites BR-1 with words of its own"
  end

  test "the one where a UL term is cited with the word its sentence says", %{writer: w} do
    loan = term("?loan", %{"title" => "Loan"})
    %{"?loan" => "UL-1"} = standing!(w, [loan | use_case_leading_to([loan])])
    due = term("?due-date", %{"title" => "Due date", "text" => "The day a [[UL-1][loan]] ends.\n", "cites" => [%{"to" => "UL-1", "rel" => "USES"}]})

    # BR-315 §3: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?due-date" => "UL-2"}}}, propose(w, [due | use_case_leading_to([due])])),
           "the proposal of the UL term citing UL-1, which it uses, with the word loan is made"
  end

  test "the one where the words are inside a block", %{writer: w} do
    %{"?late" => "BR-1"} = late_book_fined!(w)
    screen = draft("UI", "?loan-screen", %{"title" => "The loan screen", "text" => "#+begin_example\nFined, as [[BR-1][the fine rule]] says.\n#+end_example\n"})

    # BR-315 §4: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?loan-screen" => "UI-1"}}}, propose(w, [screen | use_case_leading_to([screen])])),
           "the proposal of the UI record showing BR-1 with words inside a block, with no edge to it, is made"
  end

  test "a citation of a section with words of a business rule is refused", %{writer: w} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} =
      late_book_fined!(w, %{"text" => "Rule: A late book is fined.\n\n1. The one where a book is late\n",
                            "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where a book is late"}]})

    # BR-315: A proposed record's text cites a record with no words of its own
    assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1 §1][the fine rule]]", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"], "from" => "2"}]})) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]},
           "the proposal is refused for ?fine alone, whose step 2 cites a section of BR-1 with words of its own"
  end

  test "a bracket with words outside every section, for a UL term only a section uses, is made", %{writer: w} do
    loan = term("?loan", %{"title" => "Loan"})
    %{"?loan" => "UL-1"} = standing!(w, [loan | use_case_leading_to([loan])])
    example = "The one where a [[UL-1][loan]] ends late"
    late = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "Rule: A [[UL-1][loan]] ended late is fined.\n\n1. #{example}\n",
                                  "sections" => [%{"kind" => "Example", "key" => "1", "text" => example}],
                                  "cites" => [%{"to" => "UL-1", "rel" => "USES", "from" => "1"}]})

    # BR-315: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?late" => "BR-1"}}}, propose(w, [late | use_case_leading_to([late])])),
           "the proposal of the rule whose Rule paragraph cites UL-1 with words, which only its example 1 uses, is made"
  end

  test "a bracket with words outside every section, for a UL term no section uses, is refused naming no section", %{writer: w} do
    loan = term("?loan", %{"title" => "Loan"})
    %{"?loan" => "UL-1"} = standing!(w, [loan | use_case_leading_to([loan])])
    late = draft("BR", "?late", %{"title" => "A late book is fined", "text" => "Rule: A [[UL-1][loan]] ended late is fined.\n\n1. The one where a book is late\n",
                                  "sections" => [%{"kind" => "Example", "key" => "1", "text" => "The one where a book is late"}]})

    # BR-315: A proposed record's text cites a record with no words of its own
    # BR-307 §2: A proposed record's text cites only records it has an edge to
    assert propose(w, [late | use_case_leading_to([late])]) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?late", "section" => nil, "cited" => "UL-1"}]},
                         %{rule: @edge_rule, title: @edge_title, rows: [%{"record" => "?late", "cited" => "UL-1"}]}]},
           "the proposal is refused for ?late alone, as its text cites UL-1 with words of its own, outside every section, and as it has no edge to UL-1"
  end

  test "a step calling a use case in double brackets with the words the step says is made", %{writer: w} do
    %{"?renew" => "UC-1"} = standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan"}))
    step = "The borrower [[UC-1][renews the loan]]."

    # BR-315: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?return" => "UC-2"}}},
                  propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "3. #{step}\n",
                                                      "sections" => [%{"kind" => "Step", "key" => "3", "text" => step}],
                                                      "cites" => [%{"to" => "UC-1", "rel" => "CALLS", "from" => "3"}]}))),
           "the proposal of the use case whose step 3 calls UC-1 with the words the step says is made"
  end

  test "a step calling a use case with sections and words, with its calls edge, is refused", %{writer: w} do
    %{"?renew" => "UC-1"} =
      standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "2. The library renews the loan.\n",
                                           "sections" => [%{"kind" => "Step", "key" => "2", "text" => "The library renews the loan."}]}))
    step = "The borrower [[UC-1 §2][renews the loan]]."

    # BR-315: A proposed record's text cites a record with no words of its own
    # BR-279 §3: A proposed record's text cites the sections its edges mean
    assert propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "3. #{step}\n",
                                               "sections" => [%{"kind" => "Step", "key" => "3", "text" => step}],
                                               "cites" => [%{"to" => "UC-1", "rel" => "CALLS", "from" => "3"}]})) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?return", "section" => "3", "cited" => "UC-1"}]},
                         %{rule: "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean",
                           title: "A proposed record's text cites the sections its edges mean",
                           rows: [%{"record" => "?return", "section" => "3", "cited" => "UC-1", "cited_sections" => ["2"]}]}]},
           "the proposal is refused for ?return alone, whose step 3 cites a section of UC-1 with words of its own, and whose edge means the whole of UC-1"
  end

  test "a revision whose record cites a business rule with words is refused and leaves the proposal as it was", %{writer: w, conn: c} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(w)
    {:ok, %{proposal: "TRF-2", ids: %{"?fine" => "UC-2"}}} = propose(w, fine_successor("UC-1", "BR-1", "[[BR-1]]"))
    proposed = Reads.show(c, "UC-2")

    # BR-315: A proposed record's text cites a record with no words of its own
    assert revise(w, "TRF-2", %{"records" => [fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]", %{"handle" => nil, "id" => "UC-2"})]}) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "UC-2", "section" => "2", "cited" => "BR-1"}]}]},
           "the revision is refused for UC-2 alone, whose step 2 cites BR-1 with words of its own"

    # BR-315: A proposed record's text cites a record with no words of its own
    assert Reads.show(c, "UC-2") == proposed,
           "UC-2 is as it was proposed"
  end

  test "a UL term cited with words by a record holding no uses edge to it is refused for the words and for the missing edge", %{writer: w} do
    loan = term("?loan", %{"title" => "Loan"})
    %{"?loan" => "UL-1"} = standing!(w, [loan | use_case_leading_to([loan])])
    due = term("?due-date", %{"title" => "Due date", "text" => "The day a [[UL-1][loan]] ends.\n"})

    # BR-315: A proposed record's text cites a record with no words of its own
    # BR-307 §2: A proposed record's text cites only records it has an edge to
    assert propose(w, [due | use_case_leading_to([due])]) ==
             {:refused, [%{rule: @rule, title: @title, rows: [%{"record" => "?due-date", "section" => nil, "cited" => "UL-1"}]},
                         %{rule: @edge_rule, title: @edge_title, rows: [%{"record" => "?due-date", "cited" => "UL-1"}]}]},
           "the proposal is refused for ?due-date alone, as its text cites UL-1 with words of its own and as it has no edge to UL-1"
  end

  test "the rows come in the order of their records' identifiers, then of the cited records'", %{conn: c} do
    for id <- ~w(UL-10 BR-12 UL-9 UC-11), do: seed_standing(c, id)

    rows = rule_rows(c, @rule, %{"brackets" => for(r <- ~w(UL-10 BR-12 UL-9 UC-11), t <- ~w(UL-20 BR-14 UL-8 UC-13), do: %{"record" => r, "section" => nil, "cited" => t, "described" => true, "cited_sections" => []})})

    # DD-63: Identifier
    assert Enum.map(rows, &{&1["record"], &1["cited"]}) == for(r <- ~w(UL-9 UL-10 UC-11 BR-12), t <- ~w(UL-8 UL-20 UC-13 BR-14), do: {r, t}),
           "the rows come by the record, UL-9, UL-10, UC-11 and BR-12, then by the cited record, UL-8, UL-20, UC-13 and BR-14"
  end
end
