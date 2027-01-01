defmodule RecsService.IoSectionsTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Reads

  @slip_sections [
    %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default."},
    %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default."}
  ]

  defp slip do
    draft("IO", "?slip", %{
      "title" => "A loan slip",
      "text" => """
      Each loan slip is one line: the book's barcode, a space, and the day the book is due back.

      Format: ABNF (RFC 5234), for the slip printed when a book is lent. date-fullyear, date-month and date-mday are as RFC 3339 gives them.

          slip     = barcode SP due LF
          barcode  = 8DIGIT
          due      = date-fullyear "-" date-month "-" date-mday

      Each rule:
      - barcode: the book's barcode. It has no default.
      - due: the day the book is due back. It has no default.

      The writer writes one slip for each book lent.

      Example:

          31000417 2026-12-23

      The book 31000417 is due back on 23 December 2026.

      Example, refused:

          3100041 2026-12-23

      The barcode has seven digits; the slip is out of the form at barcode.
      """,
      "sections" => @slip_sections
    })
  end

  defp lend(step, cite) do
    draft("UC", "?lend", %{
      "title" => "Lend a book",
      "text" => "** Level\nUser goal\n\n** Main success scenario\n1. #{step}\n",
      "fields" => %{"level" => "User goal"},
      "sections" => [%{"kind" => "Step", "key" => "1", "text" => step}],
      "cites" => [Map.merge(%{"to" => "?slip", "from" => "1"}, cite)]
    })
  end

  test "the service stores a proposed I/O record's sections and gives them with the record", %{writer: w, conn: c} do
    {:ok, %{ids: %{"?slip" => slip_id}}} =
      propose(w, [slip() | use_case_leading_to([slip()])])

    {:ok, shown} = Reads.show(c, slip_id)

    # IO-181 §section: The text of an I/O record
    # IO-230: A proposal as sent to the service
    # UI-185: The reply that shows a record
    assert Enum.map(shown.sections, &Map.take(&1, ["kind", "key", "text"])) == @slip_sections,
           "the I/O record is shown with its sections, kind, key and text, in the record's order"
  end

  test "a use case's step cites an I/O record's section by its key", %{writer: w, conn: c} do
    {:ok, %{ids: %{"?lend" => lend_id, "?slip" => slip_id}}} =
      propose(w, [lend("The library prints the day due, [[?slip §due]].", %{"sections" => ["due"]}), slip()],
        source: "?lend"
      )

    {:ok, shown} = Reads.show(c, lend_id)

    # BR-223 §1: No citation joins a missing record or section
    # IO-181 §section: The text of an I/O record
    assert_match [%{"to" => ^slip_id, "from" => "1", "sections" => ["due"]}] = shown.cites,
           "the use case's step 1 is shown citing the section due of the I/O record drawn for ?slip"
  end
end
