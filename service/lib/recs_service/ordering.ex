defmodule RecsService.Ordering do
  # DD-63: Identifier
  @prefixes ~w(BC UL UC BR UI SG IO DD ADR PERF F UW MSG)
  @places @prefixes |> Enum.with_index() |> Map.new()
  @whens Enum.map_join(Enum.with_index(@prefixes), " ", fn {prefix, place} -> "WHEN '#{prefix}' THEN #{place}" end)

  # DD-63: Identifier
  def cypher(expr) do
    prefix = "split(#{expr}, '-')[0]"

    "CASE #{prefix} #{@whens} ELSE #{length(@prefixes)} END, #{prefix}, " <>
      "toInteger(split(#{expr}, '-')[1]), coalesce(split(#{expr}, '-')[2], '')"
  end

  # DD-63: Identifier
  def key(id) do
    [prefix, number | rest] = String.split(id, "-", parts: 3)
    {Map.get(@places, prefix, length(@prefixes)), prefix, String.to_integer(number), List.first(rest, "")}
  end
end
