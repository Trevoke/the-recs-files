defmodule RecsDb.Copy do
  # UC-259 §8, §8a: Agree to a proposal
  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
  def find(folder) do
    worktree = RecsDb.Place.worktree(folder)
    copy = worktree && Path.join(worktree, "records/store")

    case copy && File.stat(Path.join(copy, "manifest.json")) do
      {:error, cause} when cause in [:enoent, :enotdir] -> nil
      _ -> copy
    end
  end
end
