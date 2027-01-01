defmodule RecsService.Ordering do
  # DD-63: Identifier
  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
  @prefixes ~w(BC UL UC BR UI SG IO DD ADR PERF)
  @places @prefixes |> Enum.with_index() |> Map.new()
  @whens Enum.map_join(Enum.with_index(@prefixes), " ", fn {prefix, place} -> "WHEN '#{prefix}' THEN #{place}" end)

  # DD-63: Identifier
  # docs/knowledge-base/relates-tointeger-raises-on-a-number-past-64-bits-and-the-length-of-its-digits-then-the-digits-as-text-order-numbers-of-any-length.org: Relate's toInteger raises on a number past 64 bits, and the length of its digits, then the digits as text, order numbers of any length
  def cypher(expr) do
    prefix = "split(#{expr}, '-')[0]"
    digits = "ltrim(split(#{expr}, '-')[1], '0')"

    "CASE #{prefix} #{@whens} ELSE #{length(@prefixes)} END, #{prefix}, size(#{digits}), #{digits}"
  end

  # DD-63: Identifier
  def key(id) do
    [prefix, number] = String.split(id, "-")
    {Map.get(@places, prefix, length(@prefixes)), prefix, String.to_integer(number)}
  end
end
