---
carried-out: 45e3284e24142fa150a75b4a24668b7c32fe75d3
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is outside any copy of the repository. No test here starts a service. "The tests of config.ex" are run from service/, in under a second once compiled, by

       RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test test/recs_service/config_test.exs

1. In service/test/recs_service/config_test.exs, extend the tests' own checkout! with the file that names the service's place, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`. Right below `@file_name "docs/records-store.name"` goes

         @place_file "docs/records-service.place"

   checkout! becomes

         defp checkout!(name, content, place \\ nil) do
           folder = make_folder!(name)
           File.mkdir_p!(Path.join(folder, "docs"))
           File.mkdir_p!(Path.join(folder, ".git"))
           if content, do: File.write!(Path.join(folder, @file_name), content)
           if place, do: File.write!(Path.join(folder, @place_file), place)
           folder
         end

   and right below `defp kept(name)` goes

         defp place_in(folder, named \\ nil) do
           with_env("RECS_PLACE", named)
           File.cd!(folder, fn -> Config.place() end)
         end

2. The usual place, for `BR-258: Every system's service is at one usual place by default` and `BR-259 §2: A committed file names another place for a system's service`. At the end of config_test.exs, above its last `end` and after an empty line, add

         @usual_place %{place: "http://127.0.0.1:4790", host: "127.0.0.1", port: 4790, named_by: nil}

         # BR-258: Every system's service is at one usual place by default
         # BR-259 §2: A committed file names another place for a system's service
         test "with no other place named the service's place is the usual one" do
           folder = checkout!("recs-test-checkout", nil)

           assert place_in(folder) == @usual_place, "a worktree with no such file"

           File.rmdir!(Path.join(folder, "docs"))

           assert place_in(folder) == @usual_place, "a worktree with no docs"

           File.write!(Path.join(folder, "docs"), "")

           assert place_in(folder) == @usual_place, "a worktree whose docs is a file"
         end

         # BR-259: A committed file names another place for a system's service
         test "in a folder in no worktree the service's place is the usual one, whatever that folder holds" do
           folder = checkout!("recs-test-archive", nil, "http://127.0.0.1:4800\n")
           File.rmdir!(Path.join(folder, ".git"))

           assert place_in(folder) == @usual_place, "the file is read at the root of a worktree alone"
         end

   See them fail, for `BR-242: Code is written only after a failing test of it`: the tests of config.ex give 14 tests, 2 failures, each "function RecsService.Config.place/0 is undefined or private".
3. In service/lib/recs_service/config.ex, right above `def http_ip do`, add what the two tests ask, for the records of step 2; what the function gives is from inference 101:

         # BR-258: Every system's service is at one usual place by default
         @usual_place %{place: "http://127.0.0.1:4790", host: "127.0.0.1", port: 4790, named_by: nil}

         def place, do: @usual_place

   The tests of config.ex give 14 tests, 0 failures.
4. The file, for `BR-259 §1, §2: A committed file names another place for a system's service`, `IO-187 §host, §port: The file that names the service's place` and `UI-143 §5, §6, §11: The reply the service gives when a start fails`; from inferences 70, 72, 88, 97 and 103. At the end of config_test.exs, as in step 2, add

         # BR-259 §1: A committed file names another place for a system's service
         test "the file at the root of the worktree names the service's place, from any folder of the worktree" do
           folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")
           start = Path.join(folder, "service/lib")
           File.mkdir_p!(start)
           named = %{place: "http://127.0.0.1:4800", host: "127.0.0.1", port: 4800, named_by: @place_file}

           assert place_in(folder) == named, "from the root"
           assert place_in(start) == named, "from a folder under it"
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
           for ends <- ["", "\n", "\r\n", "\n\n\n", "\r\n\r\n", "\n\r\n"] do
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

         # UI-143 §5: The reply the service gives when a start fails
         # IO-187 §host, §port: The file that names the service's place
         test "a file out of the form of a place is refused with its path and the line it holds" do
           for line <- @out_of_form ++ ["http://biblioth\xE8que.example:4800"], ends <- ["\n", "\r\n\r\n"] do
             refused_in_file(line <> ends, line)
           end

           for line <- ["127.0.0.1:4800", "http://127.0.0.1:4800\r"], do: refused_in_file(line, line)
         end

         # UI-143 §6: The reply the service gives when a start fails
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

         # UI-143 §11: The reply the service gives when a start fails
         test "a file for the place that is empty, or holds only empty lines, is refused as empty" do
           for content <- ["", "\n", "\r\n", "\n\n", "\r\n\n"], do: refused_in_file(content, "it is empty")
         end

         # UI-143: The reply the service gives when a start fails
         test "a file for the place that cannot be read is refused with its path and the system's words for the cause" do
           folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")
           file = Path.join(folder, @place_file)
           File.chmod!(file, 0)

           assert_raise ArgumentError, file <> ": permission denied", fn -> place_in(folder) end

           File.rm!(file)
           File.mkdir_p!(file)

           assert_raise ArgumentError, file <> ": illegal operation on a directory", fn -> place_in(folder) end
         end

   See them fail: 22 tests, 8 failures, the 8 of this step. The four of a refusal give "Expected exception ArgumentError but nothing was raised"; the other four are given the usual place, http://127.0.0.1:4790 with named_by nil, where the file names another.
5. In config.ex, right below the line of @usual_place and an empty line, add

         @place_file "docs/records-service.place"

   and in place of `def place, do: @usual_place` put the following, for the records of step 4. named_store, which reads docs/records-store.name, is not touched, from inference 104:

         def place, do: named_place()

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

   The tests of config.ex give 22 tests, 0 failures.
6. RECS_PLACE, for `BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it`, `IO-187 §host, §port: The file that names the service's place` and `UI-143 §7: The reply the service gives when a start fails`; from inferences 69, 88, 97 and 102. At the end of config_test.exs, as in step 2, add

         # BR-261 §1: RECS_PLACE names the service's place for one start of it
         test "RECS_PLACE names the place, and the file is not read and left as it was" do
           named = %{place: "http://127.0.0.1:4900", host: "127.0.0.1", port: 4900, named_by: "RECS_PLACE"}

           for content <- [nil, "http://127.0.0.1:4800\n", "127.0.0.1:4800\n", ""] do
             folder = checkout!("recs-test-checkout", nil, content)
             file = Path.join(folder, @place_file)
             before = File.read(file)

             assert place_in(folder, "http://127.0.0.1:4900") == named, "whatever the file holds, #{inspect(content)}"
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
         # UI-143 §7: The reply the service gives when a start fails
         test "a RECS_PLACE out of the form of a place is refused with its value, whatever the file holds" do
           folder = checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800\n")

           for value <- @out_of_form ++ ["http://127.0.0.1:4900\r"] do
             assert_raise ArgumentError, "RECS_PLACE does not name a place: " <> value, fn -> place_in(folder, value) end
           end
         end

         # UI-143 §7: The reply the service gives when a start fails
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

   See them fail: 28 tests, 6 failures, the 6 of this step. The two of a refusal give "Expected exception ArgumentError but nothing was raised"; the other four are given the place the file names, or the usual one, where RECS_PLACE names another.
7. In config.ex, in place of `def place, do: named_place()` put, for the records of step 6:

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

   The tests of config.ex give 28 tests, 0 failures, with no warning.
8. See that the test of RECS_HOST and RECS_PORT, whose last assertion held before step 7, fails where they are read, for `BR-242: Code is written only after a failing test of it`. From service/:

       cp lib/recs_service/config.ex "${TMPDIR:-/tmp}/config.ex.kept"
       sed -i 's/^        @usual_place$/        %{@usual_place | port: String.to_integer(System.get_env("RECS_PORT", "4790"))}/' lib/recs_service/config.ex
       RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test test/recs_service/config_test.exs
       mv "${TMPDIR:-/tmp}/config.ex.kept" lib/recs_service/config.ex

   28 tests, 1 failure, "RECS_HOST and RECS_PORT change nothing of the place found", on "the usual place is found as it is".
9. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 7 and a half minutes: 819 tests, 0 failures, the 803 there were and the 16 of steps 2, 4 and 6;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more. No process and no recs-test-* folder of a test is left.
10. Show that nothing else changed, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: `git status --short` names config.ex and config_test.exs alone; `git diff --shortstat` gives 2 files changed, 298 insertions(+), 1 deletion(-), the line removed being the opening of checkout!; and `git grep -n "Config.place" -- service recs_db` finds the one line of place_in, as nothing calls the function yet.
11. Commit the 2 files, each staged by its name, `git status --short` empty after, with this message above the attribution lines your session gives you:

       service: a function finds the service's place

       RECS_PLACE names it, else docs/records-service.place at the root of the
       worktree, else it is the usual one. Nothing calls the function yet.

       BR-258: Every system's service is at one usual place by default
       BR-259 §1, §2: A committed file names another place for a system's service
       BR-261 §1, §2, §3, §4: RECS_PLACE names the service's place for one start of it
       IO-187 §host, §port: The file that names the service's place
       UI-143 §5, §6, §7, §11: The reply the service gives when a start fails
