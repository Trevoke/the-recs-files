defmodule RecsService.IoSectionsTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)

  alias RecsService.Reads

  @slip_sections [
    %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default."},
    %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default."}
  ]

  defp slip do
    draft("IO", "?slip", %{
      "title" => "A loan slip",
      "text" =>
        "Each loan slip is one line: the book's barcode, a space, and the day the book is due back.\n\n" <>
          "Each rule:\n- barcode: the book's barcode. It has no default.\n- due: the day the book is due back. It has no default.\n",
      "sections" => @slip_sections
    })
  end

  defp lend(step, cite) do
    draft("UC", "?lend", %{
      "title" => "Lend a book",
      "text" => "** Level\nUser goal\n\n1. #{step}\n",
      "fields" => %{"level" => "User goal"},
      "sections" => [%{"kind" => "Step", "key" => "1", "text" => step}],
      "cites" => [Map.merge(%{"to" => "?slip", "from" => "1"}, cite)]
    })
  end

  test "the service stores a proposed I/O record's sections and gives them with the record", %{writer: w, conn: c} do
    {:ok, %{ids: %{"?slip" => slip_id}}} =
      propose(w, [lend("The library prints a [[?slip][loan slip]].", %{}), slip()], source: "?lend")

    {:ok, shown} = Reads.show(c, slip_id)

    # IO-177: The text of an I/O record
    # IO-167: A proposal as sent to the service
    # UI-114: The reply that shows a record
    assert Enum.map(shown.sections, &Map.take(&1, ["kind", "key", "text"])) == @slip_sections,
           "the I/O record is shown with its sections, kind, key and text, in the record's order"
  end

  test "a use case's step cites an I/O record's section by its key", %{writer: w, conn: c} do
    {:ok, %{ids: %{"?lend" => lend_id}}} =
      propose(w, [lend("The library prints the day due, [[?slip §due]].", %{"sections" => ["due"]}), slip()],
        source: "?lend"
      )

    {:ok, shown} = Reads.show(c, lend_id)

    # IO-177: The text of an I/O record
    assert [%{"from" => "1", "sections" => ["due"]}] = shown.cites,
           "the use case's step 1 is shown citing the I/O record's section due"
  end
end
