defmodule RecsDb.Place do
  # BR-258: Every system's service is at one usual place by default
  @usual_place "http://127.0.0.1:4790"

  # BR-259 §1, §2, §4: A committed file names another place for a system's service
  def place(folder) do
    worktree = worktree(folder)
    file = worktree && Path.join(worktree, "docs/records-service.place")

    case file && File.read(file) do
      {:ok, text} ->
        # UI-146 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
        with {:error, why} <- held_place(text),
             do: {:error, file <> " does not name a place: " <> why}

      {:error, cause} when cause not in [:enoent, :enotdir] ->
        # UI-146 §5: The reply recs-db gives when the service cannot be reached or fails
        {:error, file <> ": " <> to_string(:file.format_error(cause))}

      _ ->
        {:ok, @usual_place}
    end
  end

  # BR-266 §3: --service names the service's place for one call of recs-db
  # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
  def named(""), do: {:error, "--service does not name a place: it is empty"}
  def named(place), do: if(place?(place), do: {:ok, place}, else: {:error, "--service does not name a place: " <> place})

  defp worktree(folder) do
    cond do
      File.exists?(Path.join(folder, ".git")) -> folder
      Path.dirname(folder) == folder -> nil
      true -> worktree(Path.dirname(folder))
    end
  end

  # IO-187: The file that names the service's place
  # UI-146 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
  defp held_place(text) do
    [first | others] = lines = String.split(text, ["\r\n", "\n"])

    cond do
      Enum.all?(lines, &(&1 == "")) -> {:error, "it is empty"}
      Enum.any?(others, &(&1 != "")) -> {:error, "it holds more than one line"}
      place?(first) -> {:ok, first}
      true -> {:error, first}
    end
  end

  # IO-187 §host, §port: The file that names the service's place
  defp place?(line) do
    case Regex.run(~r/\A(?i:http):\/\/([A-Za-z0-9.-]+):([0-9]{1,5})\z/, line) do
      [_, _host, digits] -> String.to_integer(digits) in 1..65535
      nil -> false
    end
  end
end
