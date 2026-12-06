defmodule RecsService.Ordering do
  def cypher(expr),
    do: "split(#{expr}, '-')[0], toInteger(split(#{expr}, '-')[1]), coalesce(split(#{expr}, '-')[2], '')"

  def key(id) do
    [kind, number | rest] = String.split(id, "-", parts: 3)
    {kind, String.to_integer(number), List.first(rest, "")}
  end
end
