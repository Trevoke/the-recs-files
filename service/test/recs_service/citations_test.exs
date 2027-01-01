defmodule RecsService.CitationsTest do
  use ExUnit.Case, async: true

  @citation ~r/\A# (?:[A-Z]{1,4}-\d+(?: §[^:]+)?|docs\/knowledge-base\/[^ :]+\.org): \S/

  # ADR-182 §Decision: A comment in code or a test is a citation and nothing else
  test "each test cites the record it rests on, or a heading of the knowledge base" do
    uncited = for file <- Path.wildcard("test/**/*_test.exs"), {line, name} <- uncited(File.read!(file)), do: "\n  #{file}:#{line} #{name}"

    assert uncited == [], "each test has a citation in it or right above it, but for:" <> Enum.join(uncited)
  end

  @sample """
  # BR-1: A loan renews twice
  defmodule LoanTest do
    # BR-1: A loan renews twice
    test "above it" do
    end

    # docs/knowledge-base/a-loan-is-a-row.org: A loan is a row
    @tag :slow
    test "above its tag", %{desk: desk} do
    end

    test "in it", ctx do
      # BR-1 §1, §2: A loan renews twice
      assert ctx
    end

    # BR-1: A loan renews twice
    describe "a loan" do
      test "its describe alone" do
      end
    end

    # BR-1: A loan renews twice
    for day <- 1..2 do
      test "its loop alone, on day \#{day}", %{desk: desk} do
        assert desk
      end
    end

    # a loan renews twice
    test "a comment that cites nothing" do
      assert "# BR-1: A loan renews twice"
    end

    # BR-1: A loan renews twice

    test "a line between" do
      test = self()
      send(test, :renewed)
    end

    test "no body"
  end
  """

  # ADR-182 §Decision: A comment in code or a test is a citation and nothing else
  test "a test with no citation in it or right above it is named, one above its describe, its loop or its module being none of its own" do
    assert uncited(@sample) == [
             {19, "its describe alone"},
             {25, ~S(its loop alone, on day #{day})},
             {31, "a comment that cites nothing"},
             {37, "a line between"},
             {42, "no body"}
           ]
  end

  defp uncited(source) do
    {tree, comments} = Code.string_to_quoted_with_comments!(source, token_metadata: true)
    lines = source |> String.split("\n") |> Enum.with_index(1) |> Map.new(fn {line, at} -> {at, String.trim(line)} end)
    cited = for %{line: line, text: text} <- comments, text =~ @citation, into: MapSet.new(), do: line

    {_, tests} =
      Macro.prewalk(tree, [], fn
        {:test, meta, [name | _]} = test, found -> {test, [{meta[:line], get_in(meta, [:end, :line]) || meta[:line], name} | found]}
        other, found -> {other, found}
      end)

    for {first, last, name} <- Enum.reverse(tests), not Enum.any?(above(lines, first - 1) ++ Enum.to_list(first..last), &(&1 in cited)) do
      {first, if(is_binary(name), do: name, else: name |> Macro.to_string() |> String.trim("\""))}
    end
  end

  defp above(lines, at) do
    case lines[at] do
      "#" <> _ -> [at | above(lines, at - 1)]
      "@" <> _ -> above(lines, at - 1)
      _ -> []
    end
  end
end
