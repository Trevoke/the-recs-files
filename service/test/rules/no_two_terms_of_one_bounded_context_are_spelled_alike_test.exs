# BR-82: No two terms of one bounded context are spelled alike
defmodule RecsService.Rules.NoTwoTermsOfOneBoundedContextAreSpelledAlikeTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @rule "no_two_terms_of_one_bounded_context_are_spelled_alike"

  setup %{writer: w} do
    %{"?sales" => "BC-1", "?shipping" => "BC-2"} =
      standing!(w, [draft("BC", "?sales", %{"title" => "Sales"}), draft("BC", "?shipping", %{"title" => "Shipping"})])

    :ok
  end

  defp term_in(handle, title, bc, overrides \\ %{}),
    do: draft("UL", handle, Map.merge(%{"title" => title, "cites" => [%{"to" => bc, "rel" => "BELONGS_TO"}]}, overrides))

  defp revised_term(id, title, bc, overrides \\ %{}),
    do:
      Map.merge(
        %{"id" => id, "kind" => "UL", "title" => title, "text" => "Text of #{id}",
          "cites" => [%{"to" => bc, "rel" => "BELONGS_TO"}]},
        overrides
      )

  defp row(record, title, alike, bc \\ "BC-1"),
    do: %{"record" => record, "title" => title, "bounded_context" => bc, "spelled_alike" => alike}

  # BR-82 §4: No two terms of one bounded context are spelled alike
  test "the one where Ola proposes a new term spelled like a term of its bounded context", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} = propose(w, term_in("?new", "Offer", "BC-1"))
    assert rows == [row("?new", "Offer", ["UL-1"])]
  end

  # BR-82 §7: No two terms of one bounded context are spelled alike
  test "the one where the spelling differs only in case", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} = propose(w, term_in("?new", "offer", "BC-1"))
    assert rows == [row("?new", "offer", ["UL-1"])]
  end

  # BR-82: No two terms of one bounded context are spelled alike
  test "refuses two terms of one proposal spelled alike in one bounded context", %{writer: w} do
    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, [term_in("?a", "Offer", "BC-1"), term_in("?b", "OFFER", "BC-1")])

    assert rows == [row("?a", "Offer", ["?b"]), row("?b", "OFFER", ["?a"])]
  end

  # BR-82 §3: No two terms of one bounded context are spelled alike
  test "the one where another bounded context has the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")])

    assert {:ok, _} = propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))
  end

  # BR-82: No two terms of one bounded context are spelled alike
  test "a clash already in the store that the proposal has no term in refuses nothing", %{writer: w, conn: c} do
    for id <- ["UL-90", "UL-91"] do
      rows!(
        c,
        """
        MATCH (bc:Record {id: 'BC-1'})
        CREATE (:Record:UL {id: $id, kind: 'UL', title: 'Offer', text: 't', recorded_at: datetime($at)})-[:BELONGS_TO]->(bc)
        """,
        %{"id" => id, "at" => stamp(1)}
      )

      seed_status(c, id, "Accepted", 1)
    end

    assert {:ok, _} = propose(w, term_in("?bid", "Bid", "BC-1"))
  end

  # BR-82 §1: No two terms of one bounded context are spelled alike
  test "the one where Ola renames a term to a spelling its bounded context does not have", %{writer: w} do
    %{"?quote" => "UL-1"} = standing!(w, term_in("?quote", "Quote", "BC-1"))

    assert {:ok, _} = propose(w, term_in("?offer", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))
  end

  # BR-82 §2: No two terms of one bounded context are spelled alike
  test "the one where Ola renames a term to a spelling its bounded context already has", %{writer: w, conn: c} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             propose(w, term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert rows == [row("?new", "Offer", ["UL-2"])]
    assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-1")
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where the same proposal supersedes the term that has the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    assert {:ok, _} =
             propose(w, [
               term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}),
               term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})
             ])
  end

  # BR-82: No two terms of one bounded context are spelled alike
  test "a proposal that retires the term with the spelling may take it", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))

    assert {:ok, _} =
             propose(w, term_in("?new", "Offer", "BC-1"), retires: [%{"id" => "UL-1", "reason" => "Offer is redefined."}])
  end

  # BR-82 §1: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a rename to a spelling its bounded context does not have", %{writer: w} do
    %{"?quote" => "UL-1"} = standing!(w, term_in("?quote", "Quote", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})
  end

  # BR-82 §2: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a rename to a spelling its bounded context already has", %{writer: w, conn: c} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-3", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})

    assert rows == [row("UL-3", "Offer", ["UL-2"])]
    assert {:ok, %{record: %{"title" => "Bid"}, status: "Proposed"}} = Reads.show(c, "UL-3")
  end

  # BR-82 §3: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a rename to a spelling another bounded context has", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-2")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-1"]}))

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-3", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})
  end

  # BR-82 §4: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a new term to a spelling of its bounded context", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "Offer", "BC-1")]})

    assert rows == [row("UL-2", "Offer", ["UL-1"])]
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where a revision adds the rename after the successor of the term with the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}))

    assert {:ok, _} =
             revise(w, "TRF-3", %{"records" => [term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})]})
  end

  # BR-82 §5: No two terms of one bounded context are spelled alike
  test "the one where a revision removes the successor of the term with the spelling", %{writer: w} do
    %{"?quote" => "UL-1", "?offer" => "UL-2"} =
      standing!(w, [term_in("?quote", "Quote", "BC-1"), term_in("?offer", "Offer", "BC-1")])

    {:ok, %{proposal: "TRF-3", ids: %{"?bid" => "UL-3", "?new" => "UL-4"}}} =
      propose(w, [
        term_in("?bid", "Bid", "BC-1", %{"supersedes" => ["UL-2"]}),
        term_in("?new", "Offer", "BC-1", %{"supersedes" => ["UL-1"]})
      ])

    assert {:refused, [%{rule: @rule, rows: rows}]} = revise(w, "TRF-3", %{"remove" => ["UL-3"]})
    assert rows == [row("UL-4", "Offer", ["UL-2"])]
  end

  # BR-82 §7: No two terms of one bounded context are spelled alike
  test "the one where Ola revises a term to a spelling that differs only in case", %{writer: w} do
    %{"?offer" => "UL-1"} = standing!(w, term_in("?offer", "Offer", "BC-1"))
    {:ok, %{proposal: "TRF-3"}} = propose(w, term_in("?bid", "Bid", "BC-1"))

    assert {:refused, [%{rule: @rule, rows: rows}]} =
             revise(w, "TRF-3", %{"records" => [revised_term("UL-2", "OFFER", "BC-1")]})

    assert rows == [row("UL-2", "OFFER", ["UL-1"])]
  end
end
