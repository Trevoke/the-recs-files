defmodule RecsService.Lean do
  alias RecsService.{Config, RelateProcess}

  @within 40_000

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # docs/knowledge-base/lean-lets-a-name-nothing-defines-pass-in-an-argument-and-a-proof-left-out-by-sorry-unless-it-is-told-not-to-and-reads-an-import-from-the-compiled-file-of-its-name-in-lean-path.org: lean lets a name nothing defines pass in an argument, and a proof left out by sorry, unless it is told not to, and reads an import from the compiled file of its name in LEAN_PATH
  @options ["--json", "-DautoImplicit=false", "-E", "hasSorry"]

  # UI-155: The reply that says why a write rule refused a record change
  @of_the_option ~r/\n\nNote: It is not possible to treat `[^\n]*?` as an implicitly bound variable here because the `autoImplicit` option is set to `false`\./

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # IO-197 §error: The service's answer to a record change
  def compile(files, opts \\ []) do
    bin = Keyword.get_lazy(opts, :bin, &Config.lean_bin/0)
    within = Keyword.get(opts, :within, @within)
    until = now() + within

    if File.regular?(bin) do
      unfinished = fn name -> {:error, "Lean had not compiled #{name} #{within / 1000} seconds after the first data description was begun"} end

      in_folder(fn folder ->
        Enum.reduce_while(files, {:ok, %{}}, fn {name, lean}, {:ok, said} ->
          with {:ok, messages} <- compiled(bin, name, lean, folder, until),
               :ok <- if(messages == [] or Enum.any?(said, &(elem(&1, 1) != [])), do: :ok, else: whole(bin, folder, until)) do
            {:cont, {:ok, Map.put(said, name, messages)}}
          else
            {:unfinished, name} -> {:halt, unfinished.(name)}
            {:error, name, why} -> {:halt, {:error, "Lean could not compile #{name}: #{why}"}}
          end
        end)
      end)
    else
      {:error, "Lean, which compiles data descriptions, is not at #{bin}"}
    end
  end

  defp compiled(bin, name, lean, folder, until) do
    File.write!(Path.join(folder, name <> ".lean"), lean)

    case run(bin, name, folder, until) do
      {:ok, messages} -> {:ok, messages}
      :unfinished -> {:unfinished, name}
      {:error, why} -> {:error, name, why}
    end
  end

  @empty "an empty file"

  # IO-197 §error: The service's answer to a record change
  # docs/knowledge-base/lean-4-37-1-with-a-file-of-its-init-library-missing-says-so-as-an-error-of-whatever-it-compiles-an-empty-file-too.org: lean 4.37.1 with a file of its Init library missing says so as an error of whatever it compiles, an empty file too
  defp whole(bin, folder, until) do
    case compiled(bin, @empty, "", folder, until) do
      {:ok, []} -> :ok
      {:ok, messages} -> {:error, @empty, Enum.join(messages, "; ")}
      other -> other
    end
  end

  # UI-162: The reply that says which data descriptions Lean does not compile
  def version(opts \\ []) do
    bin = Keyword.get_lazy(opts, :bin, &Config.lean_bin/0)

    case System.cmd(bin, ["--version"], stderr_to_stdout: true) do
      {said, 0} -> {:ok, said |> String.replace(~r/\ALean \(version ([^,)]+)[,)].*\z/s, "\\1") |> String.trim()}
      {said, status} -> {:error, "Lean did not say its version: it ended with status #{status}: #{String.trim(said)}"}
    end
  end

  defp in_folder(fun) do
    folder = Path.join(System.tmp_dir!(), "recs-lean-" <> Base.encode16(:crypto.strong_rand_bytes(8), case: :lower))
    File.mkdir!(folder)

    try do
      fun.(folder)
    after
      File.rm_rf(folder)
    end
  end

  defp run(bin, name, folder, until) do
    args = @options ++ ["-o", name <> ".olean", name <> ".lean"]
    env = [{~c"LEAN_PATH", ~c"."}]
    port = Port.open({:spawn_executable, bin}, [:binary, :exit_status, :stderr_to_stdout, args: args, cd: folder, env: env])
    os_pid = with {:os_pid, os_pid} <- Port.info(port, :os_pid), do: os_pid

    case output(port, "", until) do
      {:ok, _, 0} -> {:ok, []}
      {:ok, said, status} -> read(said, status)
      :unfinished -> kill(port, os_pid)
    end
  rescue
    error in ErlangError -> {:error, "#{bin} cannot be run: #{:file.format_error(error.original)}"}
  end

  defp output(port, said, until) do
    receive do
      {^port, {:data, data}} -> output(port, said <> data, until)
      {^port, {:exit_status, status}} -> {:ok, said, status}
    after
      max(until - now(), 0) -> :unfinished
    end
  end

  defp kill(port, os_pid) do
    if os_pid, do: System.cmd("/bin/sh", ["-c", ~s(kill "$@"), "sh" | RelateProcess.kill_args("KILL", os_pid)], stderr_to_stdout: true)
    output(port, "", now() + 1_000)
    :unfinished
  end

  defp read(said, status) do
    messages =
      for line <- String.split(said, "\n"),
          {:ok, %{"severity" => "error", "data" => data, "pos" => pos}} <- [JSON.decode(line)],
          do: "#{pos["line"]}:#{pos["column"]}: #{data |> String.replace(@of_the_option, "") |> without_the_folders()}"

    case {messages, String.trim(said)} do
      {[], ""} -> {:error, "it ended with status #{status}"}
      {[], said} -> {:error, "it ended with status #{status}: #{said}"}
      _ -> {:ok, messages}
    end
  end

  # docs/knowledge-base/lean-lets-a-name-nothing-defines-pass-in-an-argument-and-a-proof-left-out-by-sorry-unless-it-is-told-not-to-and-reads-an-import-from-the-compiled-file-of-its-name-in-lean-path.org: lean lets a name nothing defines pass in an argument, and a proof left out by sorry, unless it is told not to, and reads an import from the compiled file of its name in LEAN_PATH
  defp without_the_folders(data), do: data |> String.split("\n\nNo directory '") |> hd() |> String.trim_trailing()

  defp now, do: System.monotonic_time(:millisecond)
end
