---
carried-out: 88990a00b89117497634aba663efa4307bedaf17
---
Every command is run in bash from recs_db/ of the worktree, on the branch trf-2026-12-23-place-epic-2, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is a folder outside any copy of the repository, and in no git worktree. No test of this task starts a service, asks one, or runs recs-db. Every run of tests is made in a network of its own, which reaches no port of the machine's. The commands are

       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       tests_of_place() { own_network mix test test/recs_db/place_test.exs; }

1. The usual place, for `BR-258: Every system's service is at one usual place by default` and `BR-259 §2, §4: A committed file names another place for a system's service`; from inference 115, by which that recs-db goes there is shown by this function and nothing is asked there. The folders are made with the tests' own RecsDb.TestTmp, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`. Write recs_db/test/recs_db/place_test.exs:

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

           assert Place.place(folder) == @usual_place, "a worktree with no such file"

           File.rmdir!(Path.join(folder, "docs"))

           assert Place.place(folder) == @usual_place, "a worktree with no docs"

           File.write!(Path.join(folder, "docs"), "")

           assert Place.place(folder) == @usual_place, "a worktree whose docs is a file"
         end

         # BR-259 §4: A committed file names another place for a system's service
         test "in a folder in no worktree the service's place is the usual one, whatever that folder holds" do
           folder = checkout!("http://127.0.0.1:4800\n")
           File.rmdir!(Path.join(folder, ".git"))

           assert Place.place(folder) == @usual_place, "the file is read at the root of a worktree alone"
         end
       end

   See them fail, for `BR-242: Code is written only after a failing test of it`: `tests_of_place` gives 2 tests, 2 failures, each "function RecsDb.Place.place/1 is undefined (module RecsDb.Place is not available)".
2. Write recs_db/lib/recs_db/place.ex with what the two tests ask, for the records of step 1; what the function is given and what it gives is from inferences 118 and 119:

       defmodule RecsDb.Place do
         # BR-258: Every system's service is at one usual place by default
         @usual_place "http://127.0.0.1:4790"

         def place(_folder), do: {:ok, @usual_place}
       end

   `tests_of_place` gives 2 tests, 0 failures.
3. The file, for `BR-259 §1, §2: A committed file names another place for a system's service`, `IO-187 §host, §port: The file that names the service's place` and `UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails`; from inferences 70, 72, 88, 94, 103, 114, 117, 118 and 119. At the end of place_test.exs, above its last `end` and after an empty line, add

         # BR-259 §1: A committed file names another place for a system's service
         test "the file at the root of the worktree names the service's place, from any folder of the worktree" do
           folder = checkout!("http://127.0.0.1:4800\n")
           under = Path.join(folder, "service/lib")
           File.mkdir_p!(under)

           assert Place.place(folder) == {:ok, "http://127.0.0.1:4800"}, "from the root"
           assert Place.place(under) == {:ok, "http://127.0.0.1:4800"}, "from a folder under it"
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

         # UI-144 §2: The reply recs-db gives when the service cannot be reached or fails
         # IO-187 §host, §port: The file that names the service's place
         test "a file out of the form of a place is refused with its path and the line it holds" do
           for line <- @out_of_form ++ ["http://biblioth\xE8que.example:4800"], ends <- ["\n", "\r\n\r\n"] do
             refused_in_file(line <> ends, line)
           end

           for line <- ["127.0.0.1:4800", "http://127.0.0.1:4800\r"], do: refused_in_file(line, line)
         end

         # UI-144 §3: The reply recs-db gives when the service cannot be reached or fails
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

         # UI-144 §4: The reply recs-db gives when the service cannot be reached or fails
         test "a file for the place that is empty, or holds only empty lines, is refused as empty" do
           for content <- ["", "\n", "\r\n", "\n\n", "\r\n\n"], do: refused_in_file(content, "it is empty")
         end

         # UI-144: The reply recs-db gives when the service cannot be reached or fails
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
         # UI-144 §2: The reply recs-db gives when the service cannot be reached or fails
         test "in a folder whose name is outside ASCII the file is found, and its path said in the bytes the name has on disk" do
           folder = checkout!("http://127.0.0.1:4800\n", "bibliothèque")

           assert Place.place(folder) == {:ok, "http://127.0.0.1:4800"}

           File.write!(Path.join(folder, @place_file), "127.0.0.1:4800\n")

           assert Place.place(folder) == {:error, folder <> "/docs/records-service.place does not name a place: 127.0.0.1:4800"}
         end

   See them fail: 11 tests, 9 failures, the 9 of this step, each given the usual place, {:ok, "http://127.0.0.1:4790"}, where the file names another or is to be refused. The compiler warns, for three of them, that {:ok, binary()} and {:error, binary()} are never equal; the warnings go with step 4.
4. In place.ex, in place of `def place(_folder), do: {:ok, @usual_place}` put the following, for the records of step 3:

         # BR-259 §1, §2, §4: A committed file names another place for a system's service
         def place(folder) do
           worktree = worktree(folder)
           file = worktree && Path.join(worktree, "docs/records-service.place")

           case file && File.read(file) do
             {:ok, text} ->
               # UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
               with {:error, why} <- held_place(text),
                    do: {:error, file <> " does not name a place: " <> why}

             {:error, cause} when cause not in [:enoent, :enotdir] ->
               # UI-144: The reply recs-db gives when the service cannot be reached or fails
               {:error, file <> ": " <> to_string(:file.format_error(cause))}

             _ ->
               {:ok, @usual_place}
           end
         end

         defp worktree(folder) do
           cond do
             File.exists?(Path.join(folder, ".git")) -> folder
             Path.dirname(folder) == folder -> nil
             true -> worktree(Path.dirname(folder))
           end
         end

         # IO-187: The file that names the service's place
         # UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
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

   `tests_of_place` gives 11 tests, 0 failures, with no warning.
5. See that the lines tried are those the service's tests try, in the form and out of it, for `IO-187 §host, §port: The file that names the service's place`, from inference 114. The lists and the tests around them have the same names and the same text in both files, so that what one tries and the other does not is a line of a diff:

       tried() { sed -n '/^  @in_form \[/,/^  test "a file for the place that cannot be read/p' "$1" | grep -vE '^ *#|assert|checkout!|named_by|names its host'; }
       tried ../service/test/recs_service/config_test.exs | wc -l
       diff <(tried ../service/test/recs_service/config_test.exs) <(tried test/recs_db/place_test.exs) && echo the same

   gives 73, then "the same". The expression that reads a place is the same too: `git grep -hoF --untracked '~r/\A(?i:http):\/\/([A-Za-z0-9.-]+):([0-9]{1,5})\z/' -- ../service/lib lib` gives it twice.
6. See that the function finds the file, and says its path and its line, in the bytes they have, where the locale is not UTF-8 too, for `BR-259 §1: A committed file names another place for a system's service` and `UI-144 §2: The reply recs-db gives when the service cannot be reached or fails`; from inferences 117 and 119. The tests that ran under LC_ALL=C cannot delete the folder whose name is outside ASCII, so they have a TMPDIR of their own, deleted after:

       latin1=$(mktemp -d)
       TMPDIR=$latin1 LC_ALL=C tests_of_place
       rm -r "$latin1"

   After Elixir's warning that the VM runs with native name encoding of latin1, 11 tests, 0 failures.
7. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from recs_db/, `own_network mix test`: 406 tests, 0 failures, the 395 there were and the 11 of steps 1 and 3;
   - from service/, `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate own_network mix test`, about 8 minutes: 829 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite of service/ once more. No process and no recs-db-test-* or recs-test-* folder of a test is left.
8. Show that nothing else changed, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: from the root of the worktree, `git status --short` names recs_db/lib/recs_db/place.ex and recs_db/test/recs_db/place_test.exs alone, both new, and `git grep -n --untracked "Place\.place" -- recs_db` names place_test.exs alone, as nothing calls the function yet.
9. Commit the 2 files, each staged by its name, `git status --short` empty after, with this message above the attribution lines your session gives you:

       recs-db: a function finds the service's place

       docs/records-service.place at the root of the worktree names it, else it
       is the usual one; a file out of its form is refused. Nothing calls the
       function yet.

       BR-258: Every system's service is at one usual place by default
       BR-259 §1, §2, §4: A committed file names another place for a system's service
       IO-187 §host, §port: The file that names the service's place
       UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
