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

  # UI-137: The reply the service gives when a start fails
  test "an HTTP port that is no whole number from 0 to 65535 raises RECS_PORT is not a port, with its value" do
    for value <- ["", "65536", "-1", "80x", " 80"] do
      with_env("RECS_PORT", value)

      assert_raise ArgumentError, "RECS_PORT is not a port: " <> value, fn -> Config.http_port() end
    end
  end

  # UI-137: The reply the service gives when a start fails
  test "an HTTP host that is empty raises RECS_HOST is not an IP address" do
    with_env("RECS_HOST", "")

    assert_raise ArgumentError, "RECS_HOST is not an IP address: ", fn -> Config.http_ip() end
  end

  # BR-254 §5: RECS_STORE names another folder for the records store
  # UI-137 §2: The reply the service gives when a start fails
  test "a records store that is no absolute path raises RECS_STORE is not an absolute path, with its value" do
    for value <- ["library/store", "./store", "../store", "~/store", " ", " /srv/library/store", "library/store ", "library/store:"] do
      with_env("RECS_STORE", value)

      assert_raise ArgumentError, "RECS_STORE is not an absolute path: " <> value, fn -> Config.store() end
    end
  end

  @file_name "docs/records-store.name"
  @kept "~/.local/share/the-recs-files/stores/"

  # a checkout, being a folder with .git and docs/ in it
  defp checkout!(name, content) do
    folder = make_folder!(name)
    File.mkdir_p!(Path.join(folder, "docs"))
    File.mkdir_p!(Path.join(folder, ".git"))
    if content, do: File.write!(Path.join(folder, @file_name), content)
    folder
  end

  defp store_in(folder) do
    with_env("RECS_STORE", nil)
    with_env("XDG_DATA_HOME", make_folder!("recs-test-xdg"))
    File.cd!(folder, fn -> Config.store() end)
  end

  defp kept(name), do: Path.expand(@kept <> name)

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
  # IO-184 §readable-name, §drawn: The file that names the records store's folder
  test "the file names the folder the records store is kept in, whatever the checkout" do
    for name <- ~w(lending-library-7k3m9x2q lending-library-h5c1r6vn library-7k3m9x2q library-p04tz8wd 2-00000000) do
      folder = checkout!("recs-test-checkout", name <> "\n")

      assert store_in(folder) == kept(name), "#{name} names its folder"
    end
  end

  # UI-137 §1: The reply the service gives when a start fails
  # IO-184 §readable-name, §drawn: The file that names the records store's folder
  test "a file out of its form is refused with its path and the line it holds" do
    out_of_form =
      ["Lending Library-7k3m9x2q", "Library-7k3m9x2q", "library-7K3M9X2Q", "lending library-7k3m9x2q", " library-7k3m9x2q",
       "library-7k3m9x2q ", "lending_library-7k3m9x2q", "lending--library-7k3m9x2q", "../library-7k3m9x2q", "library-7k3m9x2",
       "library-7k3m9x2q9", "7k3m9x2q"]
      |> Enum.map(&{&1 <> "\n", &1})
      |> Kernel.++([
        {"library-7k3m9x2q", "library-7k3m9x2q"},
        {"library-7k3m9x2q\n\n", "library-7k3m9x2q"},
        {"library-7k3m9x2q\nmuseum-p04tz8wd\n", "library-7k3m9x2q"},
        {"\nmuseum-p04tz8wd\n", ""},
        {"library-7k3m9x2q\r\n", "library-7k3m9x2q\r"},
        {"", ""},
        {"\n", ""},
        {"biblioth\xE8que-7k3m9x2q\n", "biblioth\xE8que-7k3m9x2q"}
      ])

    for {content, line} <- out_of_form do
      folder = checkout!("recs-test-checkout", content)

      assert_raise ArgumentError, Path.join(folder, @file_name) <> " does not name a folder: " <> line, fn -> store_in(folder) end
    end
  end

  # UC-231 §2, §2a: Start the records service
  # UI-135: The reply the service gives when nothing names its records store's folder
  test "from a worktree in a checkout the nearest .git is the worktree's and its file is the one read" do
    outer = checkout!("recs-test-outer", "library-7k3m9x2q\n")
    inner = Path.join(outer, ".worktrees/inner")
    start = Path.join(inner, "service/lib")
    File.mkdir_p!(start)

    assert store_in(start) == kept("library-7k3m9x2q"), "with no .git in inner the outer file names the folder"

    File.write!(Path.join(inner, ".git"), "gitdir: elsewhere\n")

    assert_raise ArgumentError, Path.join(inner, @file_name) <> " is not there, and no other folder is named for the records store", fn ->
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
    refusal = Path.join(folder, @file_name) <> " is not there, and no other folder is named for the records store"

    assert_raise ArgumentError, refusal, fn -> store_in(folder) end

    File.write!(Path.join(folder, "docs"), "")

    assert_raise ArgumentError, refusal, fn -> store_in(folder) end

    File.rm!(Path.join(folder, "docs"))
    File.mkdir_p!(Path.join(folder, "docs"))
    File.write!(Path.join(folder, @file_name), "library-7k3m9x2q\n")

    assert store_in(folder) == kept("library-7k3m9x2q"), "a file in its form names the folder"
  end

  # UI-137: The reply the service gives when a start fails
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

  # UC-231 §4: Start the records service
  test "an HTTP port that reads well is the number it reads as, and 4790 where none is set" do
    for {value, port} <- [{"0", 0}, {"65535", 65535}, {"080", 80}, {"+80", 80}, {nil, 4790}] do
      with_env("RECS_PORT", value)

      assert Config.http_port() == port, "RECS_PORT #{inspect(value)} is port #{port}"
    end
  end

  # UC-231 §4: Start the records service
  test "an HTTP host that reads well is the address it reads as, and 127.0.0.1 where none is set" do
    for {value, ip} <- [{nil, {127, 0, 0, 1}}, {"0.0.0.0", {0, 0, 0, 0}}, {"::1", {0, 0, 0, 0, 0, 0, 0, 1}}] do
      with_env("RECS_HOST", value)

      assert Config.http_ip() == ip, "RECS_HOST #{inspect(value)} is address #{inspect(ip)}"
    end
  end
end
