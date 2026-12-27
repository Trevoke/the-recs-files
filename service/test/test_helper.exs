if RecsService.TestBinary.path() do
  RecsService.TestBinary.make()
  ExUnit.after_suite(fn _ -> RecsService.TestBinary.remove() end)
end

ExUnit.start(exclude: if(RecsService.TestBinary.path(), do: [], else: [:binary]) ++ if(System.get_env("RECS_TEST_MODEL"), do: [], else: [:model]))
