# BR-244: A proposed record's text cites a record with no words of its own
defmodule RecsService.Rules.AProposedRecordsTextCitesARecordWithNoWordsOfItsOwnTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "a_proposed_records_text_cites_a_record_with_no_words_of_its_own"
  @edge_rule "a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to"

  setup %{conn: c}, do: seed_bounded_context(c)

  test "the one where the rule cited has no words", %{writer: w} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(w)

    # BR-244 §1: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?fine" => "UC-2"}}}, propose(w, fine_successor("UC-1", "BR-1", "[[BR-1]]"))),
           "the proposal of the successor whose step 2 cites BR-1 with no words is made"
  end

  test "the one where the rule cited has words of its own", %{writer: w} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(w)

    # BR-244 §2: A proposed record's text cites a record with no words of its own
    # UC-221 §2b1: Send a proposal
    # UI-106 §1: The reply that says why a write rule refused a record change
    assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]")) ==
             {:refused, [%{rule: @rule, rows: [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]},
           "the proposal is refused by BR-244's rule alone, naming ?fine, its step 2 and BR-1"
  end

  test "the one where a term is cited with the word its sentence says", %{writer: w} do
    loan = term("?loan", %{"title" => "Loan"})
    %{"?loan" => "UL-1"} = standing!(w, [loan | use_case_leading_to([loan])])
    due = term("?due-date", %{"title" => "Due date", "text" => "The day a [[UL-1][loan]] ends.\n", "cites" => [%{"to" => "UL-1", "rel" => "USES"}]})

    # BR-244 §3: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?due-date" => "UL-2"}}}, propose(w, [due | use_case_leading_to([due])])),
           "the proposal of the term citing UL-1, which it uses, with the word loan is made"
  end

  test "the one where the words are inside a block", %{writer: w} do
    %{"?late" => "BR-1"} = late_book_fined!(w)
    screen = draft("UI", "?loan-screen", %{"title" => "The loan screen", "text" => "#+begin_example\nFined, as [[BR-1][the fine rule]] says.\n#+end_example\n"})

    # BR-244 §4: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?loan-screen" => "UI-1"}}}, propose(w, [screen | use_case_leading_to([screen])])),
           "the proposal of the UI record showing BR-1 with words inside a block, with no edge to it, is made"
  end

  test "a step calling a use case in double brackets with the words the step says is made", %{writer: w} do
    %{"?renew" => "UC-1"} = standing!(w, draft("UC", "?renew", %{"title" => "Renew a loan"}))
    step = "The borrower [[UC-1][renews the loan]]."

    # BR-244: A proposed record's text cites a record with no words of its own
    assert match?({:ok, %{ids: %{"?return" => "UC-2"}}},
                  propose(w, draft("UC", "?return", %{"title" => "Return a book", "text" => "3. #{step}\n",
                                                      "sections" => [%{"kind" => "Step", "key" => "3", "text" => step}],
                                                      "cites" => [%{"to" => "UC-1", "rel" => "CALLS", "from" => "3"}]}))),
           "the proposal of the use case whose step 3 calls UC-1 with the words the step says is made"
  end

  test "a revision whose record cites a business rule with words is refused and leaves the proposal as it was", %{writer: w, conn: c} do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(w)
    {:ok, %{proposal: "TRF-2", ids: %{"?fine" => "UC-2"}}} = propose(w, fine_successor("UC-1", "BR-1", "[[BR-1]]"))
    proposed = Reads.show(c, "UC-2")

    # BR-244: A proposed record's text cites a record with no words of its own
    # UC-221 §2b1: Send a proposal
    assert revise(w, "TRF-2", %{"records" => [fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]", %{"handle" => nil, "id" => "UC-2"})]}) ==
             {:refused, [%{rule: @rule, rows: [%{"record" => "UC-2", "section" => "2", "cited" => "BR-1"}]}]},
           "the revision is refused by BR-244's rule alone, naming UC-2, its step 2 and BR-1"

    # UI-96 §2: The end of a reply that refuses a record change
    assert Reads.show(c, "UC-2") == proposed,
           "UC-2 is as it was proposed"
  end

  test "a term cited with words by a record holding no uses edge to it is refused by BR-224's rule and BR-244's", %{writer: w} do
    loan = term("?loan", %{"title" => "Loan"})
    %{"?loan" => "UL-1"} = standing!(w, [loan | use_case_leading_to([loan])])
    due = term("?due-date", %{"title" => "Due date", "text" => "The day a [[UL-1][loan]] ends.\n"})

    # BR-244: A proposed record's text cites a record with no words of its own
    # BR-224 §2: A proposed record's text cites only records it has an edge to
    # UC-221 §2b1: Send a proposal
    assert propose(w, [due | use_case_leading_to([due])]) ==
             {:refused, [%{rule: @rule, rows: [%{"record" => "?due-date", "section" => nil, "cited" => "UL-1"}]},
                         %{rule: @edge_rule, rows: [%{"record" => "?due-date", "cited" => "UL-1"}]}]},
           "the proposal is refused by BR-244's rule and BR-224's, each naming ?due-date and UL-1"
  end
end
