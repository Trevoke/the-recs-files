if RecsService.TestBinary.path() do
  RecsService.TestBinary.make()
  ExUnit.after_suite(fn _ -> RecsService.TestBinary.remove() end)
end

ExUnit.start(exclude: if(RecsService.TestBinary.path(), do: [], else: [:binary]))
