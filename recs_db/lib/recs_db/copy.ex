defmodule RecsDb.Copy do
  # UC-281 §8, §8a, §8c: Agree to a proposal
  # UI-150 §2, §3: The reply that says whether the copy holds a record change the records store lacks
  def find(folder) do
    worktree = RecsDb.Place.worktree(folder)
    copy = worktree && Path.join(worktree, "records/store")
    if copy && holds?(copy, &copy?(copy, &1)), do: copy
  end

  defp copy?(copy, names), do: "manifest.json" in names or Enum.any?(["nodes", "relationships", "wal"], &holds_data?(Path.join(copy, &1)))

  defp holds_data?(folder), do: holds?(folder, &(&1 -- [".cypherlite.lock", ".cypherlite.writer"] != []))

  defp holds?(folder, asked) do
    case File.ls(folder) do
      {:ok, names} -> asked.(names)
      {:error, cause} -> cause not in [:enoent, :enotdir]
    end
  end
end
