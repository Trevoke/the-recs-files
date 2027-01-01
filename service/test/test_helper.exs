if RecsService.TestBinary.path() do
  RecsService.TestBinary.make()
  ExUnit.after_suite(fn _ -> RecsService.TestBinary.remove() end)
end

if list = System.get_env("RECS_TEST_FAILURES"), do: Application.put_env(:ex_unit, :failures_manifest_path, list)

ExUnit.start(exclude: if(RecsService.TestBinary.path(), do: [], else: [:binary]) ++ if(System.get_env("RECS_TEST_MODEL"), do: [], else: [:model]))
