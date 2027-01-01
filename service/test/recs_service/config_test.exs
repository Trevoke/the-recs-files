defmodule RecsService.ConfigTest do
  use ExUnit.Case, async: false

  import RecsService.RelateCase, only: [make_folder!: 1]

  alias RecsService.Config

  defp with_env(name, value) do
    before = System.get_env(name)

    on_exit(fn ->
      if before, do: System.put_env(name, before), else: System.delete_env(name)
    end)

    if value, do: System.put_env(name, value), else: System.delete_env(name)
  end

  # BR-254 §5: RECS_STORE names another folder for the records store
  # UI-158 §2: The reply the service gives when a start fails
  test "a records store that is no absolute path raises RECS_STORE is not an absolute path, with its value" do
    for value <- ["library/store", "./store", "../store", "~/store", " ", " /srv/library/store", "library/store ", "library/store:"] do
      with_env("RECS_STORE", value)

      assert_raise ArgumentError, "RECS_STORE is not an absolute path: " <> value, fn -> Config.store() end
    end
  end

  # BR-275: A proposal's data descriptions compile, with those that rest on them
  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
  test "Lean is in a folder of the service's own named for its version, or where RECS_LEAN_BIN names it" do
    for unset <- [nil, ""] do
      with_env("RECS_LEAN_BIN", unset)
      assert Config.lean_bin() == Path.expand("~/.local/share/the-recs-files/lean-4.37.1/bin/lean"), "Lean is in a folder named for its version"
    end

    with_env("RECS_LEAN_BIN", "/opt/lean/bin/lean")
    assert Config.lean_bin() == "/opt/lean/bin/lean", "Lean is where RECS_LEAN_BIN names it"
  end

  # ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B
  # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
  # ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start
  test "the model is F2LLM-v2-1.7B, at one revision, each of its files with its checksum, in a folder named for it, and one amount of memory is asked for it" do
    set = Application.fetch_env!(:recs_service, :model)
    on_exit(fn -> Application.put_env(:recs_service, :model, set) end)
    Application.delete_env(:recs_service, :model)
    model = Config.model()

    assert model.name == "F2LLM-v2-1.7B" and model.memory == 7_000_000_000
    assert [_, revision] = Regex.run(~r/\AF2LLM-v2-1\.7B-([0-9a-f]{40})\z/, model.folder)
    assert model.address == "https://huggingface.co/codefuse-ai/F2LLM-v2-1.7B/resolve/#{revision}/"
    assert ["config.json", "tokenizer.json", "model.safetensors"] == for({name, <<_::binary-size(64)>>} <- model.files, do: name)
  end

  # BR-283: The service starts only where the memory its model takes is free
  test "the memory that is free is what the machine's system gives as available, in bytes, and none is known where it gives none" do
    on_exit(fn -> Application.delete_env(:recs_service, :meminfo) end)
    file = Path.join(make_folder!("recs-test-meminfo"), "meminfo")
    for {text, free} <- [{"MemFree: 1 kB\nMemAvailable:    2048 kB\n", 2_097_152}, {"MemFree: 1 kB\n", nil}] do
      File.write!(file, text)
      Application.put_env(:recs_service, :meminfo, file)
      assert Config.free_memory() == free
    end
  end

  @file_name "docs/records-store.name"
  @place_file "docs/records-service.place"
  @kept "~/.local/share/the-recs-files/stores/"

  defp checkout!(name, content, place \\ nil) do
    folder = make_folder!(name)
    File.mkdir_p!(Path.join(folder, "docs"))
    File.mkdir_p!(Path.join(folder, ".git"))
    if content, do: File.write!(Path.join(folder, @file_name), content)
    if place, do: File.write!(Path.join(folder, @place_file), place)
    folder
  end

  defp store_in(folder) do
    with_env("RECS_STORE", nil)
    with_env("XDG_DATA_HOME", make_folder!("recs-test-xdg"))
    File.cd!(folder, fn -> Config.store() end)
  end

  defp kept(name), do: Path.expand(@kept <> name)

  defp place_in(folder, named \\ nil) do
    with_env("RECS_PLACE", named)
    File.cd!(folder, fn -> Config.place() end)
  end

  defp folder_refused(content, why) do
    folder = checkout!("recs-test-checkout", content)

    assert_raise ArgumentError, Path.join(folder, @file_name) <> " does not name a folder: " <> why, fn -> store_in(folder) end
  end

  # BR-254 §2, §4: RECS_STORE names another folder for the records store
  # BR-250 §1: The records store is kept outside the repository by default
  test "an empty RECS_STORE gives what RECS_STORE not set gives" do
    folder = checkout!("recs-test-checkout", "lending-library-7k3m9x2q\n")
    unset = store_in(folder)
    with_env("RECS_STORE", "")

    assert File.cd!(folder, fn -> Config.store() end) == unset, "an empty RECS_STORE is as one not set"
    assert unset == kept("lending-library-7k3m9x2q"), "the folder is the one the file names"
  end

  # BR-251 §2, §3: A committed file names the records store's folder, once
  # IO-186 §readable-name, §drawn: The file that names the records store's folder
  test "the file names the folder the records store is kept in, whatever the checkout" do
    for name <- ~w(lending-library-7k3m9x2q lending-library-h5c1r6vn library-7k3m9x2q library-p04tz8wd 2-00000000) do
      folder = checkout!("recs-test-checkout", name <> "\n")

      assert store_in(folder) == kept(name), "#{name} names its folder"
    end
  end

  @line_ends ["", "\n", "\r\n", "\n\n\n", "\r\n\r\n", "\n\r\n"]

  # BR-250 §1: The records store is kept outside the repository by default
  # BR-251: A committed file names the records store's folder, once
  # IO-186: The file that names the records store's folder
  test "after the name the file holds no line end, or any number of LF and CR LF" do
    for ends <- @line_ends do
      assert store_in(checkout!("recs-test-checkout", "lending-library-7k3m9x2q" <> ends)) == kept("lending-library-7k3m9x2q"),
             "a name with #{inspect(ends)} after it names its folder"
    end
  end

  # UI-158 §1: The reply the service gives when a start fails
  # IO-186 §readable-name, §drawn: The file that names the records store's folder
  test "a file out of its form is refused with its path and the line it holds" do
    for line <- ["Lending Library-7k3m9x2q", "Library-7k3m9x2q", "library-7K3M9X2Q", "lending library-7k3m9x2q", " library-7k3m9x2q",
                 "library-7k3m9x2q ", "lending_library-7k3m9x2q", "lending--library-7k3m9x2q", "../library-7k3m9x2q", "library-7k3m9x2",
                 "library-7k3m9x2q9", "7k3m9x2q", "library-7k3m9x2q\rlibrary-p04tz8wd", "biblioth\xE8que-7k3m9x2q", " "],
        ends <- ["", "\n", "\r\n"] do
      folder_refused(line <> ends, line)
    end

    folder_refused("library-7k3m9x2q\r", "library-7k3m9x2q\r")
  end

  # UI-158 §3: The reply the service gives when a start fails
  # IO-186: The file that names the records store's folder
  test "a file for the folder with a line after the first that is not empty is refused as holding more than one line" do
    for content <- [
          "library-7k3m9x2q\nmuseum-p04tz8wd\n",
          "library-7k3m9x2q\r\nmuseum-p04tz8wd\r\n",
          "library-7k3m9x2q\n\n\nmuseum-p04tz8wd",
          "library-7k3m9x2q\n  \n",
          "Lending Library-7k3m9x2q\nmuseum-p04tz8wd\n",
          "\nmuseum-p04tz8wd\n"
        ] do
      folder_refused(content, "it holds more than one line")
    end
  end

  @only_empty_lines ["", "\n", "\r\n", "\n\n", "\r\n\n"]

  # UI-158 §10: The reply the service gives when a start fails
  test "a file for the folder that is empty, or holds only empty lines, is refused as empty" do
    for content <- @only_empty_lines, do: folder_refused(content, "it is empty")
  end

  # UC-308 §2, §2a: Start the records service
  # UI-135: The reply the service gives when nothing names its records store's folder
  test "from a worktree in a checkout the nearest .git is the worktree's and its file is the one read" do
    outer = checkout!("recs-test-outer", "library-7k3m9x2q\n")
    inner = Path.join(outer, ".worktrees/inner")
    start = Path.join(inner, "service/lib")
    File.mkdir_p!(start)

    assert store_in(start) == kept("library-7k3m9x2q"), "with no .git in inner the outer file names the folder"

    File.write!(Path.join(inner, ".git"), "gitdir: elsewhere\n")

    assert_raise ArgumentError, Path.join(inner, @file_name) <> " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart", fn ->
      store_in(start)
    end

    File.mkdir_p!(Path.join(inner, "docs"))
    File.write!(Path.join(inner, @file_name), "library-p04tz8wd\n")

    assert store_in(start) == kept("library-p04tz8wd"), "the file of its own names the folder"
  end

  # UI-135: The reply the service gives when nothing names its records store's folder
  # BR-252 §2: The records service starts only where its records store's folder is named
  test "in a folder under no .git the file is read under the folder the service is started in" do
    folder = make_folder!("recs-test-archive")
    refusal = Path.join(folder, @file_name) <> " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"

    assert_raise ArgumentError, refusal, fn -> store_in(folder) end

    File.write!(Path.join(folder, "docs"), "")

    assert_raise ArgumentError, refusal, fn -> store_in(folder) end

    File.rm!(Path.join(folder, "docs"))
    File.mkdir_p!(Path.join(folder, "docs"))
    File.write!(Path.join(folder, @file_name), "library-7k3m9x2q\n")

    assert store_in(folder) == kept("library-7k3m9x2q"), "a file in its form names the folder"
  end

  # UI-158: The reply the service gives when a start fails
  test "a file that cannot be read is refused with its path and the system's words for the cause" do
    folder = checkout!("recs-test-checkout", "library-7k3m9x2q\n")
    file = Path.join(folder, @file_name)
    File.chmod!(file, 0)

    assert_raise ArgumentError, file <> ": permission denied", fn -> store_in(folder) end

    File.rm!(file)
    File.mkdir_p!(file)

    assert_raise ArgumentError, file <> ": illegal operation on a directory", fn -> store_in(folder) end
  end

  # BR-254 §1: RECS_STORE names another folder for the records store
  test "a records store that is an absolute path is given as it was given" do
    for value <- ["/srv/library/store", "/srv/library/../store", "/srv/library/store ", "/srv/library/store:"] do
      with_env("RECS_STORE", value)

      assert Config.store() == value, "RECS_STORE #{inspect(value)} is given as it is"
    end
  end

  @usual_place %{place: "http://127.0.0.1:4790", host: "127.0.0.1", port: 4790, named_by: nil}

  # BR-258: Every system's service is at one usual place by default
  # BR-259 §2: A committed file names another place for a system's service
  test "with no other place named the service's place is the usual one" do
    folder = checkout!("recs-test-checkout", nil)

    assert place_in(folder) == @usual_place, "the place is the usual one in a worktree with no docs/records-service.place"

    File.rmdir!(Path.join(folder, "docs"))

    assert place_in(folder) == @usual_place, "the place is the usual one in a worktree with no docs"

    File.write!(Path.join(folder, "docs"), "")

    assert place_in(folder) == @usual_place, "the place is the usual one in a worktree whose docs is a file"
  end

  # BR-259: A committed file names another place for a system's service
  test "in a folder in no worktree the service's place is the usual one, whatever that folder holds" do
    folder = checkout!("recs-test-archive", nil, "http://127.0.0.1:4800\n")
    File.rmdir!(Path.join(folder, ".git"))

    assert place_in(folder) == @usual_place, "the file is read at the root of a worktree alone"
  end

  # BR-259 §1: A committed file names another place for a system's service
  test "the file at the root of the worktree names the service's place, from any folder of the worktree" do
    folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")
    start = Path.join(folder, "service/lib")
    File.mkdir_p!(start)
    named = %{place: "http://127.0.0.1:4800", host: "127.0.0.1", port: 4800, named_by: @place_file}

    assert place_in(folder) == named, "from the root of the worktree the place is the one its file holds"
    assert place_in(start) == named, "from a folder under the root the place is the one the worktree's file holds"
  end

  # BR-259 §1, §2: A committed file names another place for a system's service
  test "from a worktree in a checkout the file of the worktree is the one that names the place" do
    outer = checkout!("recs-test-outer", nil, "http://127.0.0.1:4800\n")
    inner = Path.join(outer, ".worktrees/inner")
    File.mkdir_p!(Path.join(inner, "docs"))
    File.write!(Path.join(inner, ".git"), "gitdir: elsewhere\n")

    assert place_in(inner) == @usual_place, "the file of the checkout around it names no place for it"

    File.write!(Path.join(inner, @place_file), "http://127.0.0.1:4900\n")

    assert %{place: "http://127.0.0.1:4900"} = place_in(inner)
  end

  @in_form [
    {"http://records.example:4790", "records.example", 4790},
    {"http://localhost:1", "localhost", 1},
    {"http://192.168.0.7:65535", "192.168.0.7", 65535},
    {"HTTP://Records-2.Example:04800", "Records-2.Example", 4800},
    {"hTtP://127.0.0.1:00080", "127.0.0.1", 80}
  ]

  # IO-187 §host, §port: The file that names the service's place
  test "a place in the file is given as it is written, with its host and its port" do
    for {place, host, port} <- @in_form do
      assert place_in(checkout!("recs-test-checkout", nil, place <> "\n")) ==
               %{place: place, host: host, port: port, named_by: @place_file},
             "#{place} names its host and its port"
    end
  end

  # IO-187: The file that names the service's place
  test "after the place the file holds no line end, or any number of LF and CR LF" do
    for ends <- @line_ends do
      assert %{place: "http://127.0.0.1:4800", port: 4800} = place_in(checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800" <> ends))
    end
  end

  @out_of_form [
    "127.0.0.1:4800",
    "https://127.0.0.1:4800",
    "http:/127.0.0.1:4800",
    "http://127.0.0.1",
    "http://127.0.0.1:",
    "http://:4800",
    "http://127.0.0.1:0",
    "http://127.0.0.1:00000",
    "http://127.0.0.1:65536",
    "http://127.0.0.1:004800",
    "http://127.0.0.1:+4800",
    "http://127.0.0.1:48x0",
    "http://127.0.0.1:4800/",
    "http://ola@127.0.0.1:4800",
    "http://[::1]:4800",
    "http://lending_library:4800",
    "http://bibliothèque.example:4800",
    " http://127.0.0.1:4800",
    "http://127.0.0.1:4800 ",
    "http://127.0.0.1 :4800",
    "http://127.0.0.1:4800 http://127.0.0.1:4900",
    " "
  ]

  defp refused_in_file(content, why) do
    folder = checkout!("recs-test-checkout", nil, content)

    assert_raise ArgumentError, Path.join(folder, @place_file) <> " does not name a place: " <> why, fn -> place_in(folder) end
  end

  # UI-158 §5: The reply the service gives when a start fails
  # IO-187 §host, §port: The file that names the service's place
  test "a file out of the form of a place is refused with its path and the line it holds" do
    for line <- @out_of_form ++ ["http://biblioth\xE8que.example:4800"], ends <- ["\n", "\r\n\r\n"] do
      refused_in_file(line <> ends, line)
    end

    for line <- ["127.0.0.1:4800", "http://127.0.0.1:4800\r"], do: refused_in_file(line, line)
  end

  # UI-158 §6: The reply the service gives when a start fails
  # IO-187: The file that names the service's place
  test "a file with a line after the first that is not empty is refused as holding more than one line" do
    for content <- [
          "http://127.0.0.1:4800\nhttp://127.0.0.1:4900\n",
          "http://127.0.0.1:4800\r\nhttp://127.0.0.1:4900\r\n",
          "http://127.0.0.1:4800\n\n\nhttp://127.0.0.1:4900",
          "http://127.0.0.1:4800\n  \n",
          "127.0.0.1:4800\nhttp://127.0.0.1:4900\n",
          "\nhttp://127.0.0.1:4800\n"
        ] do
      refused_in_file(content, "it holds more than one line")
    end
  end

  # UI-158 §11: The reply the service gives when a start fails
  test "a file for the place that is empty, or holds only empty lines, is refused as empty" do
    for content <- @only_empty_lines, do: refused_in_file(content, "it is empty")
  end

  # UI-158: The reply the service gives when a start fails
  test "a file for the place that cannot be read is refused with its path and the system's words for the cause" do
    folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")
    file = Path.join(folder, @place_file)
    File.chmod!(file, 0)

    assert_raise ArgumentError, file <> ": permission denied", fn -> place_in(folder) end

    File.rm!(file)
    File.mkdir_p!(file)

    assert_raise ArgumentError, file <> ": illegal operation on a directory", fn -> place_in(folder) end
  end

  # BR-261 §1: RECS_PLACE names the service's place for one start of it
  test "RECS_PLACE names the place, and the file is not read and left as it was" do
    named = %{place: "http://127.0.0.1:4900", host: "127.0.0.1", port: 4900, named_by: "RECS_PLACE"}

    for content <- [nil, "http://127.0.0.1:4800\n", "127.0.0.1:4800\n", ""] do
      folder = checkout!("recs-test-checkout", nil, content)
      file = Path.join(folder, @place_file)
      before = File.read(file)

      assert place_in(folder, "http://127.0.0.1:4900") == named, "the place is the one RECS_PLACE names, #{if content, do: "the file holding #{inspect(content)}", else: "with no file"}"
      assert File.read(file) == before, "the file is left as it was"
    end
  end

  # BR-261 §2, §3: RECS_PLACE names the service's place for one start of it
  test "an empty RECS_PLACE names no place, as one not set" do
    folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")

    assert %{place: "http://127.0.0.1:4900"} = place_in(folder, "http://127.0.0.1:4900")

    for named <- ["", nil] do
      assert %{place: "http://127.0.0.1:4800", named_by: @place_file} = place_in(folder, named)
    end

    assert place_in(checkout!("recs-test-checkout", nil), "") == @usual_place, "with no file the place is the usual one"
  end

  # IO-187 §host, §port: The file that names the service's place
  # BR-261: RECS_PLACE names the service's place for one start of it
  test "a place in RECS_PLACE is given as it is written, with its host and its port" do
    folder = checkout!("recs-test-checkout", nil)

    for {place, host, port} <- @in_form do
      assert place_in(folder, place) == %{place: place, host: host, port: port, named_by: "RECS_PLACE"},
             "#{place} names its host and its port"
    end
  end

  # BR-261 §4: RECS_PLACE names the service's place for one start of it
  # UI-158 §7: The reply the service gives when a start fails
  test "a RECS_PLACE out of the form of a place is refused with its value, whatever the file holds" do
    for content <- ["http://127.0.0.1:4800\n", "127.0.0.1:4800\n", ""],
        folder = checkout!("recs-test-checkout", nil, content),
        value <- @out_of_form ++ ["http://127.0.0.1:4900\r"] do
      assert_raise ArgumentError, "RECS_PLACE does not name a place: " <> value, fn -> place_in(folder, value) end
    end
  end

  # UI-158 §7: The reply the service gives when a start fails
  # IO-187: The file that names the service's place
  test "a RECS_PLACE that holds a line end is refused with its first line that is not blank" do
    folder = checkout!("recs-test-checkout", nil)

    for {value, line} <- [
          {"http://127.0.0.1:4900\n", "http://127.0.0.1:4900"},
          {"http://127.0.0.1:4900\r\n", "http://127.0.0.1:4900"},
          {"\n \nhttp://127.0.0.1:4900\nhttp://127.0.0.1:4800", "http://127.0.0.1:4900"},
          {"\n", ""}
        ] do
      assert_raise ArgumentError, "RECS_PLACE does not name a place: " <> line, fn -> place_in(folder, value) end
    end
  end

  # BR-258: Every system's service is at one usual place by default
  # BR-259: A committed file names another place for a system's service
  # BR-261: RECS_PLACE names the service's place for one start of it
  test "RECS_HOST and RECS_PORT change nothing of the place found" do
    with_env("RECS_HOST", "0.0.0.0")
    with_env("RECS_PORT", "4700")
    folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")

    assert %{host: "127.0.0.1", port: 4900, named_by: "RECS_PLACE"} = place_in(folder, "http://127.0.0.1:4900")
    assert %{host: "127.0.0.1", port: 4800, named_by: @place_file} = place_in(folder)
    assert place_in(checkout!("recs-test-checkout", nil)) == @usual_place, "the usual place is found as it is"
  end
end
