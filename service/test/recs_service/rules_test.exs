defmodule RecsService.RulesTest do
  use ExUnit.Case, async: true

  alias RecsService.Rules

  @compile_rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"

  defp cited(source), do: for([_, title] <- Regex.scan(~r/^ *(?:\/\/|#) (?:BR|ADR)-\d+(?: §[^:]*)?: (.+)$/m, source), do: title)

  test "a write rule whose file cites more than one record gives the title of the one it holds" do
    # IO-197 §refused: The service's answer to a record change
    # BR-213: An abandoned record keeps its text and its identifier
    assert Rules.title("identifier_unique", %{}) == "An abandoned record keeps its text and its identifier"
    # BR-309 §8: A file or object not wholly in its form is refused whole
    assert Rules.title("retirement_gives_reason", %{}) == "A file or object not wholly in its form is refused whole"
    # BR-299: A UL term belongs to one bounded context
    assert Rules.title("a_term_belongs_to_one_bounded_context", %{}) == "A UL term belongs to one bounded context"
    # BR-304: No two UL terms of one bounded context are spelled alike
    assert Rules.title("no_two_terms_of_one_bounded_context_are_spelled_alike", %{}) == "No two UL terms of one bounded context are spelled alike"
    # BR-275: A proposal's data descriptions compile, with those that rest on them
    assert Rules.title(@compile_rule, %{}) == "A proposal's data descriptions compile, with those that rest on them"
  end

  test "each title a write rule can give is that of a business rule or an architectural decision its file cites" do
    files = for {rule, _} <- Rules.load(), do: {rule, Path.join(Rules.dir(), rule <> ".cypher")}

    for {rule, file} <- [{@compile_rule, "lib/recs_service/data_descriptions.ex"} | files],
        rel <- [nil, "CITES", "USES", "SUPERSEDES", "RETIRES", "MOVES"],
        status <- [nil, "Accepted", "Superseded", "Retired", "Abandoned"] do
      title = Rules.title(rule, %{"rel" => rel, "status" => status})

      # IO-197 §refused: The service's answer to a record change
      assert title in cited(File.read!(file)), "#{rule} gives the title #{title}, of a record #{file} cites"
    end
  end
end
