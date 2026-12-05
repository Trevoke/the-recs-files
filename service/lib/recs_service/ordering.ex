defmodule RecsService.Ordering do
  def cypher(expr), do: "split(#{expr}, '-')[0], toInteger(split(#{expr}, '-')[1])"

  def key(id) do
    [kind, number] = String.split(id, "-", parts: 2)
    {kind, String.to_integer(number)}
  end
end
