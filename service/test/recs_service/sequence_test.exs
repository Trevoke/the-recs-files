defmodule RecsService.SequenceTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Relate, Sequence}

  defp draw(conn, prefix) do
    {:ok, n} = Relate.transaction(conn, fn tx -> Sequence.draw(tx, prefix) end)
    n
  end

  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  test "each prefix draws 1, 2, 3 from a sequence of its own", %{conn: c} do
    assert [1, 2, 3] == for(_ <- 1..3, do: draw(c, "UL"))
    assert 1 == draw(c, "TRF")
    assert 4 == draw(c, "UL")
  end

  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
  # ADR-175 §Decision: Manage concurrent access to the records through a service we ship
  test "a number drawn in a rolled-back transaction is drawn again", %{conn: c} do
    assert 1 == draw(c, "BR")

    {:error, :undone} =
      Relate.transaction(c, fn tx ->
        2 = Sequence.draw(tx, "BR")
        Relate.rollback(tx, :undone)
      end)

    assert 2 == draw(c, "BR")
  end

  # ADR-186 §Decision, §Consequences: Number each category of record, and proposals, in its own sequence
  test "the last number drawn is kept on one node per prefix", %{conn: c} do
    draw(c, "ADR")
    draw(c, "ADR")

    assert [%{"prefix" => "ADR", "last" => 2}] ==
             rows!(c, "MATCH (s:Sequence) RETURN s.prefix AS prefix, s.last AS last")
  end
end
