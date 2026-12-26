defmodule RecsDb.PlaceTest do
  use ExUnit.Case, async: true

  alias RecsDb.Place

  @place_file "docs/records-service.place"

  defp checkout!(place, name \\ "lending-library") do
    folder = RecsDb.TestTmp.path(name)
    File.mkdir_p!(Path.join(folder, "docs"))
    File.mkdir_p!(Path.join(folder, ".git"))
    if place, do: File.write!(Path.join(folder, @place_file), place)
    folder
  end

  @usual_place {:ok, "http://127.0.0.1:4790"}

  # BR-258: Every system's service is at one usual place by default
  # BR-259 §2: A committed file names another place for a system's service
  test "with no other place named the service's place is the usual one" do
    folder = checkout!(nil)

    assert Place.place(folder) == @usual_place, "the place is the usual one in a worktree with no docs/records-service.place"

    File.rmdir!(Path.join(folder, "docs"))

    assert Place.place(folder) == @usual_place, "the place is the usual one in a worktree with no docs"

    File.write!(Path.join(folder, "docs"), "")

    assert Place.place(folder) == @usual_place, "the place is the usual one in a worktree whose docs is a file"
  end

  # BR-259 §4: A committed file names another place for a system's service
  test "in a folder in no worktree the service's place is the usual one, whatever that folder holds" do
    folder = checkout!("http://127.0.0.1:4800\n")
    File.rmdir!(Path.join(folder, ".git"))

    assert Place.place(folder) == @usual_place, "the file is read at the root of a worktree alone"
  end

  # BR-259 §1: A committed file names another place for a system's service
  test "the file at the root of the worktree names the service's place, from any folder of the worktree" do
    folder = checkout!("http://127.0.0.1:4800\n")
    under = Path.join(folder, "service/lib")
    File.mkdir_p!(under)

    assert Place.place(folder) == {:ok, "http://127.0.0.1:4800"}, "from the root of the worktree the place is the one its file holds"
    assert Place.place(under) == {:ok, "http://127.0.0.1:4800"}, "from a folder under the root the place is the one the worktree's file holds"
  end

  # BR-259 §1, §2: A committed file names another place for a system's service
  test "from a worktree in a checkout the file of the worktree is the one that names the place" do
    outer = checkout!("http://127.0.0.1:4800\n")
    inner = Path.join(outer, ".worktrees/inner")
    File.mkdir_p!(Path.join(inner, "docs"))
    File.write!(Path.join(inner, ".git"), "gitdir: elsewhere\n")

    assert Place.place(inner) == @usual_place, "the file of the checkout around it names no place for it"

    File.write!(Path.join(inner, @place_file), "http://127.0.0.1:4900\n")

    assert Place.place(inner) == {:ok, "http://127.0.0.1:4900"}, "its own file names its place"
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
      assert {:ok, given} = Place.place(checkout!(place <> "\n"))
      assert {given, URI.parse(given).host, URI.parse(given).port} == {place, host, port}, "#{place} names its host and its port"
    end
  end

  # IO-187: The file that names the service's place
  test "after the place the file holds no line end, or any number of LF and CR LF" do
    for ends <- ["", "\n", "\r\n", "\n\n\n", "\r\n\r\n", "\n\r\n"] do
      assert Place.place(checkout!("http://127.0.0.1:4800" <> ends)) == {:ok, "http://127.0.0.1:4800"}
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
    folder = checkout!(content)

    assert Place.place(folder) == {:error, Path.join(folder, @place_file) <> " does not name a place: " <> why}
  end

  # UI-146 §2: The reply recs-db gives when the service cannot be reached or fails
  # IO-187 §host, §port: The file that names the service's place
  test "a file out of the form of a place is refused with its path and the line it holds" do
    for line <- @out_of_form ++ ["http://biblioth\xE8que.example:4800"], ends <- ["\n", "\r\n\r\n"] do
      refused_in_file(line <> ends, line)
    end

    for line <- ["127.0.0.1:4800", "http://127.0.0.1:4800\r"], do: refused_in_file(line, line)
  end

  # UI-146 §3: The reply recs-db gives when the service cannot be reached or fails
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

  # UI-146 §4: The reply recs-db gives when the service cannot be reached or fails
  test "a file for the place that is empty, or holds only empty lines, is refused as empty" do
    for content <- ["", "\n", "\r\n", "\n\n", "\r\n\n"], do: refused_in_file(content, "it is empty")
  end

  test "a place --service names is given as it is written" do
    for {place, _host, _port} <- @in_form do
      # BR-266 §1: --service names the service's place for one call of recs-db
      # IO-187 §host, §port: The file that names the service's place
      assert Place.named(place) == {:ok, place}, "#{place} is given as it is written"
    end
  end

  test "a value of --service out of the form of a place is refused with the value, and an empty one as empty" do
    for value <- @out_of_form ++ ["http://biblioth\xE8que.example:4800", "http://127.0.0.1:4800\n", "http://127.0.0.1:4800\r"] do
      # BR-266 §3: --service names the service's place for one call of recs-db
      # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
      # IO-187 §host, §port: The file that names the service's place
      assert Place.named(value) == {:error, "--service does not name a place: " <> value}, "#{inspect(value)} is refused, the value as given"
    end

    # UI-146 §6: The reply recs-db gives when the service cannot be reached or fails
    assert Place.named("") == {:error, "--service does not name a place: it is empty"}, "an empty value is refused as empty"
  end

  # UI-146 §5: The reply recs-db gives when the service cannot be reached or fails
  # BR-259: A committed file names another place for a system's service
  test "a file for the place that cannot be read is refused with its path and the system's words for the cause" do
    folder = checkout!("http://127.0.0.1:4800\n")
    file = Path.join(folder, @place_file)
    File.chmod!(file, 0)

    assert Place.place(folder) == {:error, file <> ": permission denied"}

    File.rm!(file)
    File.mkdir_p!(file)

    assert Place.place(folder) == {:error, file <> ": illegal operation on a directory"}
  end

  # BR-259 §1: A committed file names another place for a system's service
  # UI-146 §2: The reply recs-db gives when the service cannot be reached or fails
  test "in a folder whose name is outside ASCII the file is found, and its path said in the bytes the name has on disk" do
    folder = checkout!("http://127.0.0.1:4800\n", "bibliothèque")

    assert Place.place(folder) == {:ok, "http://127.0.0.1:4800"}

    File.write!(Path.join(folder, @place_file), "127.0.0.1:4800\n")

    assert Place.place(folder) == {:error, folder <> "/docs/records-service.place does not name a place: 127.0.0.1:4800"}
  end
end
