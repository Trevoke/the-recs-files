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
  # UI-137 §2: The reply the service gives when a start fails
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
        # UI-137: The reply the service gives when a start fails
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
