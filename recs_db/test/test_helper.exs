defmodule RecsDb.TestTmp do
  def dir do
    dir = Path.join(System.tmp_dir!(), "recs-db-test-" <> Base.url_encode64(:crypto.strong_rand_bytes(9)))
    File.mkdir_p!(dir)
    ExUnit.Callbacks.on_exit(fn -> File.rm_rf(dir) end)
    dir
  end

  def path(name), do: Path.join(dir(), name)
end

defmodule RecsDb.TestMatch do
  # docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org: ExUnit's assert of a match with a message fails with the value and no message
  defmacro assert_match({:=, _, [pattern, expression]}, message) do
    wanted = Macro.to_string(pattern)
    binding_nothing = Macro.prewalk(pattern, &Macro.update_meta(&1, fn meta -> Keyword.put(meta, :generated, true) end))

    quote do
      value = unquote(expression)

      if not match?(unquote(binding_nothing), value) do
        ExUnit.Assertions.flunk(unquote(message) <> "\n\nwanted: " <> unquote(wanted) <> "\n\ngiven: " <> inspect(value, pretty: true))
      end

      unquote(pattern) = value
    end
  end
end

defmodule RecsDb.TestBinary do
  def path, do: System.get_env("RECS_DB_BINARY")

  def home, do: Path.join(folder(), "home")

  # ADR-170 §Context: Write the records service in Elixir
  def tools, do: Path.join(folder(), "tools")

  def make do
    for folder <- [home(), tools()], do: File.mkdir_p!(folder)
    for tool <- ~w(sh mkdir mktemp mv rm tail tar gzip), do: File.ln_s!(System.find_executable(tool), Path.join(tools(), tool))
  end

  def remove, do: File.rm_rf!(folder())

  defp folder, do: Path.join(System.tmp_dir!(), "recs-db-binary-test-" <> System.pid())
end

if RecsDb.TestBinary.path() do
  RecsDb.TestBinary.make()
  ExUnit.after_suite(fn _ -> RecsDb.TestBinary.remove() end)
end

ExUnit.start(exclude: if(RecsDb.TestBinary.path(), do: [:erl_flags], else: [:binary]))
