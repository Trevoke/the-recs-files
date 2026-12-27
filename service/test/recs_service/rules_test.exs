defmodule RecsService.RulesTest do
  use ExUnit.Case, async: true

  alias RecsService.Rules

  @compile_rule "a_proposals_data_descriptions_compile_with_those_that_rest_on_them"

  defp cited(source), do: for([_, title] <- Regex.scan(~r/^ *(?:\/\/|#) (?:BR|ADR)-\d+(?: §[^:]*)?: (.+)$/m, source), do: title)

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
