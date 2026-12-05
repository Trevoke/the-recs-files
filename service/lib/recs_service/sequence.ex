defmodule RecsService.Sequence do
  alias RecsService.Relate

  @draw """
  MERGE (s:Sequence {prefix: $prefix}) ON CREATE SET s.last = 0
  SET s.last = s.last + 1
  RETURN s.last AS n
  """

  # ADR-20261204-2p6t §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws
  def draw(tx, prefix) do
    [%{"n" => n}] = Relate.query!(tx, @draw, %{prefix: prefix})
    n
  end
end
