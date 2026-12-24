---
carried-out: 7f4b9f576334a77f836bd0211a9f06a1ddcaf899
---
Every command is run in bash from recs_db/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 1 is carried out, but where a step says otherwise. Never print the environment. TMPDIR, where you set it, is a folder outside any copy of the repository, and in no git worktree. No recs-db a test runs may ask at port 4790, where the system's own service is, not in a run made to see a test fail either: every run of tests is made in a network of its own, which reaches no port of the machine's, and first sees that nothing answers at 4790 there; and each call the scratch tests make is one recs-db answers without asking anything, `show` with no identifier or another call made wrongly. The commands are

       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       tests() { own_network sh -c 'curl -s -o /dev/null http://127.0.0.1:4790/; [ $? = 7 ] || { echo "something answers at 4790"; exit 1; }; exec mix test "$@"' sh "$@"; }
       scratch() {
         { head -n -1 test/recs_db/main_test.exs | sed 's/^defmodule RecsDb.MainTest/defmodule RecsDb.SupportScratchTest/'; for f in "$@"; do echo; sed 's/^  test /  @tag :scratch\n  test /' "$S/$f"; done; echo end; } >test/recs_db/support_scratch_test.exs
         tests test/recs_db/support_scratch_test.exs --only scratch
         rm test/recs_db/support_scratch_test.exs
       }

   S is a new folder of your scratchpad, outside the worktree. The tests' support is made of functions private to main_test.exs, so `scratch` runs the scratch tests in a copy of that file with another module's name, and removes it: main_test.exs itself never holds them, and they are kept in no commit, from inference 100.

1. A test of the worktree each run is to have, for `BR-242: Code is written only after a failing test of it`. Write $S/worktree.exs, its lines indented by two spaces as here:

         test "each run is in a worktree of its own, whose file names an address where nothing answers, or holds the text the test gives" do
           nowhere = "http://127.0.0.1:1"

           for {service, text} <- [{1, nowhere}, {nowhere, nowhere}, {{:recs_service, nowhere}, nowhere}, {{:place, "127.0.0.1:4800\n"}, "127.0.0.1:4800\n"}] do
             dir = RecsDb.TestTmp.dir()
             seen = RecsDb.TestTmp.path("seen")
             {_, status} = run(~s[(pwd; ls -d .git; cat docs/records-service.place) >"#{seen}"; (ELIXIR)], ["show"], service, dir)

             assert {File.read!(seen), status} == {dir <> "\n.git\n" <> text, "2\n"}
           end
         end

   `scratch worktree.exs` gives 1 test, 1 failure (30 excluded): `ls` and `cat` find no .git and no docs/records-service.place, as recs-db is run in recs_db/, and the test fails on the folder, recs_db/ and not the one the run was given.
2. The worktree, for `BR-239: A test uses the tests' own fixtures and setup before adding its own` and `BR-258: Every system's service is at one usual place by default`; from inference 115. The folder is the one run already makes for a call's standard error and exit status. In recs_db/test/recs_db/main_test.exs, run becomes the following, with @nowhere above it. {:place, text}, in the place of the port, gives the file that text, as it is; no test of main_test.exs gives it yet, and those of task 3 do:

         @nowhere "http://127.0.0.1:1"

         defp run(shell, args \\ ["show", "UL-20261015-jvrn"], port \\ nil, dir \\ RecsDb.TestTmp.dir(), locale \\ []) do
           {argv, recs_service, place} =
             case port || serve(JSON.encode!(@record)) do
               {:recs_service, service} -> {args, service, @nowhere}
               {:place, place} -> {args, @nowhere, place}
               port when is_integer(port) -> {["--service", "http://127.0.0.1:#{port}" | args], @nowhere, @nowhere}
               service -> {["--service", service | args], @nowhere, @nowhere}
             end

           for folder <- [".git", "docs"], do: File.mkdir_p!(Path.join(dir, folder))
           File.write!(Path.join(dir, "docs/records-service.place"), place)

           errors = Path.join(dir, "stderr")
           status = Path.join(dir, "status")
           ebin = Mix.Project.compile_path()
           main = "RecsDb.Main.main([#{Enum.map_join(argv, ", ", &~s("#{&1}"))}])"
           elixir = ~s[RECS_SERVICE='#{recs_service}' elixir -pa "#{ebin}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e '#{main}' 2>"#{errors}"; echo $? >"#{status}"]

           System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)], cd: dir, env: locale)

           {File.read!(errors), File.read!(status)}
         end

   `scratch worktree.exs` gives 1 test, 0 failures (30 excluded). `elixir` is found from any folder: mix runs the tests with the install's own folders first in PATH, so no .tool-versions of the folder is asked for.
3. A test of the guard. Write $S/guard.exs, its lines indented by two spaces as here:

         @usual "http://127.0.0.1:4790"
         @c [{"LC_ALL", "C"}]

         defp ended_or_refused({args, place, shell, locale}) do
           service = if is_binary(place), do: {:place, place}, else: place
           {_, status} = run(shell, args, service, RecsDb.TestTmp.path("bibliothèque"), locale)
           status
         rescue
           error in ExUnit.AssertionError -> if error.message =~ "4790", do: :refused, else: error.message
         end

         @tag timeout: 180_000
         test "a run that would ask at port 4790 is refused, however the port is named, and any other is let through" do
           spelled = [@usual, "#{@usual}/", "http://localhost:04790", "HTTP://0.0.0.0:4790", "http://ola:1@127.0.0.1:4790/x", "https://127.0.0.1:4790", "http://[::1]:4790"]
           under = "mkdir under; cd under; "

           refused =
             for(url <- spelled, args <- [["--service", url, "show"], ["show", "--service", url], ["--service=#{url}", "show"], ["show", "--service=#{url}"]], do: {args, @nowhere, "(ELIXIR)", []}) ++
               [{["--service", @nowhere, "show", "--service=#{@usual}"], @nowhere, "(ELIXIR)", []}, {["show", "--service"], @usual, "(ELIXIR)", []}, {["show", "--service", @nowhere], @usual, "(ELIXIR)", []}] ++
               for(
                 {place, shell} <- [
                   {@usual, "(ELIXIR)"},
                   {"http://localhost:04790\r\n", "(ELIXIR)"},
                   {"HTTP://0.0.0.0:4790\n", under <> "(ELIXIR)"},
                   {@nowhere, "rm docs/records-service.place; (ELIXIR)"},
                   {@nowhere, "rm docs/records-service.place; #{under}(ELIXIR)"},
                   {@nowhere, "rmdir .git; (ELIXIR)"}
                 ],
                 locale <- [[], @c],
                 do: {["show"], place, shell, locale}
               )

           let_through =
             for(url <- [@nowhere, "http://127.0.0.1:14790", "http://127.0.0.1:47900", "http://127.0.0.1:65536", "127.0.0.1:4790", "foo", "é", "", "http://%zz"], do: {["show", "--service=#{url}"], @nowhere, "(ELIXIR)", []}) ++
               for(
                 {args, place, shell} <- [
                   {["show"], @nowhere, "(ELIXIR)"},
                   {["show"], @nowhere, under <> "(ELIXIR)"},
                   {["show"], "127.0.0.1:4790\n", "(ELIXIR)"},
                   {["show"], "#{@usual}\n#{@usual}\n", "(ELIXIR)"},
                   {["show"], "http://biblioth\xE8que:4790\n", "(ELIXIR)"},
                   {["show"], "", "(ELIXIR)"},
                   {["show"], @usual, "chmod 0 docs/records-service.place; (ELIXIR)"},
                   {["show", "--service"], @nowhere, "(ELIXIR)"},
                   {["é"], @nowhere, "(ELIXIR)"},
                   {[], @nowhere, "(ELIXIR)"}
                 ],
                 locale <- [[], @c],
                 do: {args, place, shell, locale}
               )

           named_by_recs_service = {["show"], {:recs_service, @usual}, "(ELIXIR)", []}
           refused = [named_by_recs_service | refused]
           given = Enum.map(refused, &{&1, :refused}) ++ Enum.map(let_through, &{&1, "2\n"})
           wrong = for {call, expected} <- given, got = ended_or_refused(call), got != expected, do: {call, got}
           assert wrong == [], "#{length(wrong)} of #{length(given)} calls, the first: #{inspect(List.first(wrong))}"
         end

         test "a refused run fails the test that made it, saying why, where the test makes it in a task too" do
           dir = RecsDb.TestTmp.dir()
           {_, ref} = spawn_monitor(fn -> Task.await(Task.async(fn -> ended(["show"], {:place, @usual}, dir) end), 30_000) end)

           assert_receive {:DOWN, ^ref, _, _, {%ExUnit.AssertionError{message: said}, _}}, 30_000
           assert said =~ "recs-db was not run"
         end

   See it fail: `scratch worktree.exs guard.exs` gives 3 tests, 2 failures (30 excluded): "a run that would ask at port 4790 is refused…" on "44 of 73 calls", the 44 that are to be refused, each let through and ended "2\n" with nothing asked; and "a refused run fails the test that made it…" on no matching message, after 30 seconds.
4. The guard, for `BR-258: Every system's service is at one usual place by default`; from inferences 98, 106, 115, 118, 119, 120, 121 and 122. In main_test.exs, right below `@nowhere "http://127.0.0.1:1"` goes

         @refused 99

         # BR-258: Every system's service is at one usual place by default
         # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
         @guard """
         folder = :unicode.characters_to_binary(File.cwd!(), :utf8, :file.native_name_encoding())

         named =
           Enum.flat_map(Enum.zip(argv, Enum.drop(argv, 1) ++ [""]), fn
             {"--service", url} -> [url]
             {"--service=" <> url, _} -> [url]
             _ -> []
           end)

         found = with {:ok, place} <- RecsDb.Place.place(folder), do: [place], else: (_ -> [])
         if Enum.any?([System.get_env("RECS_SERVICE", "") | found ++ named], &(URI.parse(&1).port == 4790)), do: System.halt(#{@refused})
         """

   and in run, what follows the line `ebin = Mix.Project.compile_path()` becomes

           given = "[#{Enum.map_join(argv, ", ", &~s("#{&1}"))}]"
           elixir = ~s[RECS_SERVICE='#{recs_service}' elixir -pa "#{ebin}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e 'argv = #{given}; #{@guard}' -e 'RecsDb.Main.main(#{given})' 2>"#{errors}"; echo $? >"#{status}"]

           System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)], cd: dir, env: locale)

           ended = File.read!(status)

           if ended == "#{@refused}\n",
             do: flunk("recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: #{inspect(argv)}, RECS_SERVICE #{inspect(recs_service)}, its file given #{inspect(place)}")

           {File.read!(errors), ended}
         end

   It runs in the VM recs-db then runs in, before RecsDb.Main.main, so in the same folder and the same locale. `scratch worktree.exs guard.exs` gives 3 tests, 0 failures (30 excluded), in about 15 seconds; the last logs the task that ends, whose message is what a refused run gives the test that made it:

       recs-db was not run, as a place it is given, or finds from its folder, has port 4790, where the system's own service is: ["show"], RECS_SERVICE "http://127.0.0.1:1", its file given "http://127.0.0.1:4790"

5. See that the guard finds the folder under LC_ALL=C because it turns its name back, from inference 119:

       cp test/recs_db/main_test.exs "$S/main_test.exs.kept"
       sed -i 's/^  folder = :unicode.*/  folder = File.cwd!()/' test/recs_db/main_test.exs
       scratch guard.exs
       mv "$S/main_test.exs.kept" test/recs_db/main_test.exs

   gives 2 tests, 1 failure (30 excluded), on "10 of 73 calls": those under LC_ALL=C that are to be let through, each refused, as the guard finds no file by the folder's name in other letters, and so the usual place.
6. Show that no test asserts less, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: `git diff -U0 -- test/recs_db/main_test.exs | grep '^-.*\(test "\|assert\|refute\)'` finds nothing, and `git diff --shortstat` gives 1 file changed, 36 insertions(+), 8 deletions(-), all in run and right above it. No test relies on recs-db being run in recs_db/: the fixtures are read by the tests' own VM, which stays there, each proposal file and each file a shell writes is given by its whole path, and é.org, the one path given relative to the folder, is in neither folder.
7. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from recs_db/, `tests`: 406 tests, 0 failures, as before this task, in about 20 seconds. The worktree and the guard add about a second to the 17 to 21 that main_test.exs takes, less than one run of it differs from another;
   - from service/, `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate own_network mix test`, about 8 minutes: 829 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite of service/ once more. No process and no recs-db-test-* or recs-test-* folder of these two runs is left; the run of step 3 that fails may leave one recs-db-test-* folder, to be deleted by its name.
8. From the root of the worktree, `git status --short` names recs_db/test/recs_db/main_test.exs alone. Commit it, staged by its name, `git status --short` empty after, with this message above the attribution lines your session gives you, and then delete $S by its name:

       tests: each run of recs-db is in a worktree of its own, and none may ask at port 4790

       The file of the worktree names an address where nothing answers, unless
       the test gives it another text. A run that --service, the file,
       RECS_SERVICE or the usual place would send to port 4790, where the
       system's own service is, fails the test before recs-db is called.

       BR-239: A test uses the tests' own fixtures and setup before adding its own
       BR-258: Every system's service is at one usual place by default
