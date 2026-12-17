defmodule RecsService.Sequence do
  alias RecsService.Relate

  @draw """
  MERGE (s:Sequence {prefix: $prefix}) ON CREATE SET s.last = 0
  SET s.last = s.last + 1
  RETURN s.last AS n
  """

  # BR-213 §2: An abandoned record keeps its text and its identifier
  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
  def draw(tx, prefix) do
    [%{"n" => n}] = Relate.query!(tx, @draw, %{prefix: prefix})
    n
  end
end
