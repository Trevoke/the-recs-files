defmodule RecsService.Config do
  # UC-239 §3, §4: Start the records service
  def relate_bin do
    case relate_bin_as_given() do
      "" -> ""
      given -> Path.absname(given)
    end
  end

  def relate_bin_as_given do
    System.get_env("RECS_RELATE_BIN") ||
      Path.expand("../../../.relate/bin/relate", __DIR__)
  end

  # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
  # UI-143 §2: The reply the service gives when a start fails
  def store do
    case System.get_env("RECS_STORE", "") do
      "" ->
        named_store()

      "/" <> _ = path ->
        path

      value ->
        raise ArgumentError, "RECS_STORE is not an absolute path: " <> value
    end
  end

  # BR-251: A committed file names the records store's folder, once
  # BR-250 §1: The records store is kept outside the repository by default
  # IO-184 §readable-name, §drawn: The file that names the records store's folder
  defp named_store do
    file = Path.join(worktree(File.cwd!()) || File.cwd!(), "docs/records-store.name")

    case File.read(file) do
      {:ok, text} ->
        if Regex.match?(~r/\A([a-z0-9]+-)+[a-z0-9]{8}\n\z/, text) do
          Path.expand("~/.local/share/the-recs-files/stores/" <> String.trim_trailing(text, "\n"))
        else
          # UI-137 §1: The reply the service gives when a start fails
          [line | _] = String.split(text, "\n", parts: 2)
          raise ArgumentError, file <> " does not name a folder: " <> line
        end

      {:error, cause} when cause in [:enoent, :enotdir] ->
        # UI-135: The reply the service gives when nothing names its records store's folder
        raise ArgumentError, file <> " is not there, and no other folder is named for the records store"

      {:error, cause} ->
        # UI-143: The reply the service gives when a start fails
        raise ArgumentError, file <> ": " <> to_string(:file.format_error(cause))
    end
  end

  defp worktree(folder) do
    cond do
      File.exists?(Path.join(folder, ".git")) -> folder
      Path.dirname(folder) == folder -> nil
      true -> worktree(Path.dirname(folder))
    end
  end

  # UC-239 §1, §3a: Start the records service
  def copy do
    case worktree(File.cwd!()) do
      nil ->
        nil

      worktree ->
        copy = Path.join(worktree, "records/store")

        case File.stat(Path.join(copy, "manifest.json")) do
          {:error, cause} when cause in [:enoent, :enotdir] -> nil
          _ -> copy
        end
    end
  end

  # BR-258: Every system's service is at one usual place by default
  @usual_place %{place: "http://127.0.0.1:4790", host: "127.0.0.1", port: 4790, named_by: nil}

  @place_file "docs/records-service.place"

  # BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it
  # UI-143 §7: The reply the service gives when a start fails
  def place do
    case System.get_env("RECS_PLACE", "") do
      "" -> named_place()
      value -> read_place(value, "RECS_PLACE") || raise ArgumentError, "RECS_PLACE does not name a place: " <> first_line(value)
    end
  end

  # UI-143: The reply the service gives when a start fails
  defp first_line(value) do
    [first | _] = lines = lines(value)
    Enum.find(lines, first, &(String.trim(&1) != ""))
  end

  # BR-259 §1, §2: A committed file names another place for a system's service
  defp named_place do
    worktree = worktree(File.cwd!())
    file = worktree && Path.join(worktree, @place_file)

    case file && File.read(file) do
      {:ok, text} ->
        line = held_line(file, text)
        # UI-143 §5: The reply the service gives when a start fails
        read_place(line, @place_file) || raise ArgumentError, file <> " does not name a place: " <> line

      {:error, cause} when cause not in [:enoent, :enotdir] ->
        # UI-143: The reply the service gives when a start fails
        raise ArgumentError, file <> ": " <> to_string(:file.format_error(cause))

      _ ->
        @usual_place
    end
  end

  # UI-143 §6, §11: The reply the service gives when a start fails
  defp held_line(file, text) do
    [first | others] = lines = lines(text)

    cond do
      Enum.all?(lines, &(&1 == "")) -> raise ArgumentError, file <> " does not name a place: it is empty"
      Enum.any?(others, &(&1 != "")) -> raise ArgumentError, file <> " does not name a place: it holds more than one line"
      true -> first
    end
  end

  # IO-187: The file that names the service's place
  defp lines(text), do: String.split(text, ["\r\n", "\n"])

  # IO-187 §host, §port: The file that names the service's place
  defp read_place(place, named_by) do
    with [_, host, digits] <- Regex.run(~r/\A(?i:http):\/\/([A-Za-z0-9.-]+):([0-9]{1,5})\z/, place),
         port when port in 1..65535 <- String.to_integer(digits) do
      %{place: place, host: host, port: port, named_by: named_by}
    else
      _ -> nil
    end
  end

  def http_ip do
    value = System.get_env("RECS_HOST", "127.0.0.1")

    case value |> String.to_charlist() |> :inet.parse_address() do
      {:ok, ip} -> ip
      {:error, _} -> raise ArgumentError, "RECS_HOST is not an IP address: " <> value
    end
  end

  def http_port do
    value = System.get_env("RECS_PORT", "4790")

    case Integer.parse(value) do
      {port, ""} when port in 0..65535 -> port
      _ -> raise ArgumentError, "RECS_PORT is not a port: " <> value
    end
  end
end
