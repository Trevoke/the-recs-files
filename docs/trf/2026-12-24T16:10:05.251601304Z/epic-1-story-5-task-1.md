---
carried-out: 7dae16691656a5509b684a8eef364f6a6f35909c
---
Every command is run in bash, from service/ of the worktree, on the branch trf-2026-12-23-place-epic-2, once user story 4 is carried out, but where a step says otherwise. Never print the environment. P is a new folder of your scratchpad, by its absolute path, in ASCII letters, digits, hyphens and slashes alone, outside any copy of the repository. Nothing may reach port 4790 of the machine, where the system's own service is, so every run of tests and every start is in a network of its own: `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there; see that first. HOME is a scratch one, so no start comes to the system's own records store; the tools are named by their folders, as asdf finds none with another HOME, so git commits are made in a shell of its own. Signal nothing but by the exact process id of what you started. The commands are

       mkdir -p $P/home $P/tmp
       elixir=$(asdf where elixir) erlang=$(asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       start_test() { echo test/recs_service/start_test.exs:$(grep -n "test \"$1" test/recs_service/start_test.exs | cut -d: -f1); }
       config_tests() { own_network mix test test/recs_service/config_test.exs; }
       start_tests() { own_network mix test $(start_test "a start with a file out of its form") $(start_test "a start with a file whose name"); }

1. The tests, for `IO-186 §readable-name, §drawn: The file that names the records store's folder`, `UC-239 §2, §2b, §2b1: Start the records service`, `UI-143 §1, §3, §10: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 93, 94, 103, 142 and 148.
   - In config_test.exs: three tests are new, one of the name with each line end after it, one of more than one line and one of an empty file; the test of a file out of its form keeps the twelve lines out of the form and the one that is not UTF-8, each now with no line end, with LF and with CR LF, takes a line of spaces and a CR with no LF after it, and gives up the files that are in the form or refused in other words, each tried in a test of what it does now, from `BR-238 §1: A test is removed or loosened only where a record it cites was withdrawn`. The line ends and the empty lines tried after a place are tried after a name too, from `BR-239: A test uses the tests' own fixtures and setup before adding its own`; what the tests of docs/records-service.place assert does not change.
   - In start_test.exs: the test of a start refused gives the three replies, and a new one has a start answer on a file with no line end and on one in CR LF, its records store in the folder of the name.
   - Of the 6 citations of withdrawn records, the 4 of the tests go here.

   `git apply` takes the difference from the root of the worktree once the 7 spaces before each line are gone:

       diff --git a/service/test/recs_service/config_test.exs b/service/test/recs_service/config_test.exs
       index 35356cd..9fb3f97 100644
       --- a/service/test/recs_service/config_test.exs
       +++ b/service/test/recs_service/config_test.exs
       @@ -51,6 +51,12 @@ defmodule RecsService.ConfigTest do
            File.cd!(folder, fn -> Config.place() end)
          end
        
       +  defp folder_refused(content, why) do
       +    folder = checkout!("recs-test-checkout", content)
       +
       +    assert_raise ArgumentError, Path.join(folder, @file_name) <> " does not name a folder: " <> why, fn -> store_in(folder) end
       +  end
       +
          # BR-254 §2, §4: RECS_STORE names another folder for the records store
          # BR-250 §1: The records store is kept outside the repository by default
          test "an empty RECS_STORE gives what RECS_STORE not set gives" do
       @@ -63,7 +69,7 @@ defmodule RecsService.ConfigTest do
          end
        
          # BR-251 §2, §3: A committed file names the records store's folder, once
       -  # IO-184 §readable-name, §drawn: The file that names the records store's folder
       +  # IO-186 §readable-name, §drawn: The file that names the records store's folder
          test "the file names the folder the records store is kept in, whatever the checkout" do
            for name <- ~w(lending-library-7k3m9x2q lending-library-h5c1r6vn library-7k3m9x2q library-p04tz8wd 2-00000000) do
              folder = checkout!("recs-test-checkout", name <> "\n")
       @@ -72,32 +78,51 @@ defmodule RecsService.ConfigTest do
            end
          end
        
       -  # UI-137 §1: The reply the service gives when a start fails
       -  # IO-184 §readable-name, §drawn: The file that names the records store's folder
       +  @line_ends ["", "\n", "\r\n", "\n\n\n", "\r\n\r\n", "\n\r\n"]
       +
       +  # IO-186: The file that names the records store's folder
       +  test "after the name the file holds no line end, or any number of LF and CR LF" do
       +    for ends <- @line_ends do
       +      assert store_in(checkout!("recs-test-checkout", "lending-library-7k3m9x2q" <> ends)) == kept("lending-library-7k3m9x2q"),
       +             "a name with #{inspect(ends)} after it names its folder"
       +    end
       +  end
       +
       +  # UI-143 §1: The reply the service gives when a start fails
       +  # IO-186 §readable-name, §drawn: The file that names the records store's folder
          test "a file out of its form is refused with its path and the line it holds" do
       -    out_of_form =
       -      ["Lending Library-7k3m9x2q", "Library-7k3m9x2q", "library-7K3M9X2Q", "lending library-7k3m9x2q", " library-7k3m9x2q",
       -       "library-7k3m9x2q ", "lending_library-7k3m9x2q", "lending--library-7k3m9x2q", "../library-7k3m9x2q", "library-7k3m9x2",
       -       "library-7k3m9x2q9", "7k3m9x2q"]
       -      |> Enum.map(&{&1 <> "\n", &1})
       -      |> Kernel.++([
       -        {"library-7k3m9x2q", "library-7k3m9x2q"},
       -        {"library-7k3m9x2q\n\n", "library-7k3m9x2q"},
       -        {"library-7k3m9x2q\nmuseum-p04tz8wd\n", "library-7k3m9x2q"},
       -        {"\nmuseum-p04tz8wd\n", ""},
       -        {"library-7k3m9x2q\r\n", "library-7k3m9x2q\r"},
       -        {"", ""},
       -        {"\n", ""},
       -        {"biblioth\xE8que-7k3m9x2q\n", "biblioth\xE8que-7k3m9x2q"}
       -      ])
       -
       -    for {content, line} <- out_of_form do
       -      folder = checkout!("recs-test-checkout", content)
       -
       -      assert_raise ArgumentError, Path.join(folder, @file_name) <> " does not name a folder: " <> line, fn -> store_in(folder) end
       +    for line <- ["Lending Library-7k3m9x2q", "Library-7k3m9x2q", "library-7K3M9X2Q", "lending library-7k3m9x2q", " library-7k3m9x2q",
       +                 "library-7k3m9x2q ", "lending_library-7k3m9x2q", "lending--library-7k3m9x2q", "../library-7k3m9x2q", "library-7k3m9x2",
       +                 "library-7k3m9x2q9", "7k3m9x2q", "library-7k3m9x2q\rlibrary-p04tz8wd", "biblioth\xE8que-7k3m9x2q", " "],
       +        ends <- ["", "\n", "\r\n"] do
       +      folder_refused(line <> ends, line)
       +    end
       +
       +    folder_refused("library-7k3m9x2q\r", "library-7k3m9x2q\r")
       +  end
       +
       +  # UI-143 §3: The reply the service gives when a start fails
       +  # IO-186: The file that names the records store's folder
       +  test "a file for the folder with a line after the first that is not empty is refused as holding more than one line" do
       +    for content <- [
       +          "library-7k3m9x2q\nmuseum-p04tz8wd\n",
       +          "library-7k3m9x2q\r\nmuseum-p04tz8wd\r\n",
       +          "library-7k3m9x2q\n\n\nmuseum-p04tz8wd",
       +          "library-7k3m9x2q\n  \n",
       +          "Lending Library-7k3m9x2q\nmuseum-p04tz8wd\n",
       +          "\nmuseum-p04tz8wd\n"
       +        ] do
       +      folder_refused(content, "it holds more than one line")
            end
          end
        
       +  @only_empty_lines ["", "\n", "\r\n", "\n\n", "\r\n\n"]
       +
       +  # UI-143 §10: The reply the service gives when a start fails
       +  test "a file for the folder that is empty, or holds only empty lines, is refused as empty" do
       +    for content <- @only_empty_lines, do: folder_refused(content, "it is empty")
       +  end
       +
          # UC-239 §2, §2a: Start the records service
          # UI-135: The reply the service gives when nothing names its records store's folder
          test "from a worktree in a checkout the nearest .git is the worktree's and its file is the one read" do
       @@ -232,7 +257,7 @@ defmodule RecsService.ConfigTest do
        
          # IO-187: The file that names the service's place
          test "after the place the file holds no line end, or any number of LF and CR LF" do
       -    for ends <- ["", "\n", "\r\n", "\n\n\n", "\r\n\r\n", "\n\r\n"] do
       +    for ends <- @line_ends do
              assert %{place: "http://127.0.0.1:4800", port: 4800} = place_in(checkout!("recs-test-checkout", nil, "http://127.0.0.1:4800" <> ends))
            end
          end
       @@ -295,7 +320,7 @@ defmodule RecsService.ConfigTest do
        
          # UI-143 §11: The reply the service gives when a start fails
          test "a file for the place that is empty, or holds only empty lines, is refused as empty" do
       -    for content <- ["", "\n", "\r\n", "\n\n", "\r\n\n"], do: refused_in_file(content, "it is empty")
       +    for content <- @only_empty_lines, do: refused_in_file(content, "it is empty")
          end
        
          # UI-143: The reply the service gives when a start fails
       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 4a9d0d8..b5a2826 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -507,22 +507,44 @@ defmodule RecsService.StartTest do
          end
        
          # UC-239 §2b, §2b1: Start the records service
       -  # UI-137 §1: The reply the service gives when a start fails
       +  # UI-143 §1, §3, §10: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  test "a start with a file out of its form is refused with its path and the line it holds" do
       +  test "a start with a file out of its form is refused with its path, and the line it holds, that it holds more than one or that it is empty" do
            home = make_folder!("recs-test-home")
        
       -    for {content, line} <- [{"Lending Library-7k3m9x2q\n", "Lending Library-7k3m9x2q"}, {"", ""}, {"library-7k3m9x2q\r\n", "library-7k3m9x2q\r"}] do
       +    for {content, why} <- [
       +          {"Lending Library-7k3m9x2q\n", "Lending Library-7k3m9x2q"},
       +          {"lending-library-7k3m9x2q\nlibrary-p04tz8wd\n", "it holds more than one line"},
       +          {"", "it is empty"}
       +        ] do
              folder = make_folder!("recs-test-checkout")
              service = checkout!(folder, content)
        
              assert assert_refused(run_service(%{"HOME" => home, "RECS_STORE" => nil}, service)) ==
       -               @did_not_start <> Path.join(folder, @file_name) <> " does not name a folder: " <> line
       +               @did_not_start <> Path.join(folder, @file_name) <> " does not name a folder: " <> why
        
              assert File.ls!(home) == [], "HOME holds nothing"
            end
          end
        
       +  # UC-239 §2: Start the records service
       +  # IO-186 §readable-name, §drawn: The file that names the records store's folder
       +  test "a start with a file whose name has no line end after it, or CR LF, answers, its records store in the folder of that name" do
       +    for ends <- ["", "\r\n"] do
       +      home = make_folder!("recs-test-home")
       +      service = checkout!(make_folder!("recs-test-checkout"), "lending-library-7k3m9x2q" <> ends)
       +      started = run_service(%{"HOME" => home, "RECS_STORE" => nil}, service)
       +
       +      assert match?({:answering, _}, started), "with #{inspect(ends)} after the name the service answers, and does not end with #{inspect(started)}"
       +      {:answering, %{http_port: port}} = started
       +      reply = http_get(port, "/projections/ADR")
       +      stop_service(started)
       +
       +      assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
       +      assert File.ls!(Path.join(home, ".local/share/the-recs-files/stores")) == ["lending-library-7k3m9x2q"], "the records store is in the folder of the name"
       +    end
       +  end
       +
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a start with RECS_STORE an absolute path answers whatever the file holds" do
            home = make_folder!("recs-test-home")

2. See them fail, before any code is changed, for `BR-242: Code is written only after a failing test of it`. `config_tests` gives 27 tests, 4 failures, after the path of the file each time:
   - "after the name the file holds no line end, or any number of LF and CR LF": "does not name a folder: lending-library-7k3m9x2q";
   - "a file out of its form is refused with its path and the line it holds": expected "does not name a folder: Lending Library-7k3m9x2q", actual the same with a CR after it;
   - "a file for the folder with a line after the first that is not empty is refused as holding more than one line": expected "it holds more than one line", actual "library-7k3m9x2q";
   - "a file for the folder that is empty, or holds only empty lines, is refused as empty": expected "it is empty", actual nothing after the colon.

   `start_tests` gives 2 tests, 2 failures: the first at the file of two lines, whose reply ends in "lending-library-7k3m9x2q" and not in "it holds more than one line"; the second with "with "" after the name the service answers, and does not end with {:exited, …".
3. The code, in service/lib/recs_service/config.ex: held_line is given "a folder" or "a place", and named_store takes its line from it, so the two files are split into lines, and refused as empty or as holding more than one line, by the same code, for `IO-186 §readable-name, §drawn: The file that names the records store's folder` and `UI-143 §1, §3, §10: The reply the service gives when a start fails`; from inferences 104 and 148. The other 2 of the 6 citations go here. `git apply` as in step 1:

       diff --git a/service/lib/recs_service/config.ex b/service/lib/recs_service/config.ex
       index e912518..4ccf4cb 100644
       --- a/service/lib/recs_service/config.ex
       +++ b/service/lib/recs_service/config.ex
       @@ -29,17 +29,18 @@ defmodule RecsService.Config do
        
          # BR-251: A committed file names the records store's folder, once
          # BR-250 §1: The records store is kept outside the repository by default
       -  # IO-184 §readable-name, §drawn: The file that names the records store's folder
       +  # IO-186 §readable-name, §drawn: The file that names the records store's folder
          defp named_store do
            file = Path.join(worktree(File.cwd!()) || File.cwd!(), "docs/records-store.name")
        
            case File.read(file) do
              {:ok, text} ->
       -        if Regex.match?(~r/\A([a-z0-9]+-)+[a-z0-9]{8}\n\z/, text) do
       -          Path.expand("~/.local/share/the-recs-files/stores/" <> String.trim_trailing(text, "\n"))
       +        line = held_line(file, text, "a folder")
       +
       +        if Regex.match?(~r/\A([a-z0-9]+-)+[a-z0-9]{8}\z/, line) do
       +          Path.expand("~/.local/share/the-recs-files/stores/" <> line)
                else
       -          # UI-137 §1: The reply the service gives when a start fails
       -          [line | _] = String.split(text, "\n", parts: 2)
       +          # UI-143 §1: The reply the service gives when a start fails
                  raise ArgumentError, file <> " does not name a folder: " <> line
                end
        
       @@ -104,7 +105,7 @@ defmodule RecsService.Config do
        
            case file && File.read(file) do
              {:ok, text} ->
       -        line = held_line(file, text)
       +        line = held_line(file, text, "a place")
                # UI-143 §5: The reply the service gives when a start fails
                read_place(line, @place_file) || raise ArgumentError, file <> " does not name a place: " <> line
        
       @@ -117,17 +118,18 @@ defmodule RecsService.Config do
            end
          end
        
       -  # UI-143 §6, §11: The reply the service gives when a start fails
       -  defp held_line(file, text) do
       +  # UI-143 §3, §6, §10, §11: The reply the service gives when a start fails
       +  defp held_line(file, text, named) do
            [first | others] = lines = lines(text)
        
            cond do
       -      Enum.all?(lines, &(&1 == "")) -> raise ArgumentError, file <> " does not name a place: it is empty"
       -      Enum.any?(others, &(&1 != "")) -> raise ArgumentError, file <> " does not name a place: it holds more than one line"
       +      Enum.all?(lines, &(&1 == "")) -> raise ArgumentError, file <> " does not name " <> named <> ": it is empty"
       +      Enum.any?(others, &(&1 != "")) -> raise ArgumentError, file <> " does not name " <> named <> ": it holds more than one line"
              true -> first
            end
          end
        
       +  # IO-186: The file that names the records store's folder
          # IO-187: The file that names the service's place
          defp lines(text), do: String.split(text, ["\r\n", "\n"])
        

   `config_tests` gives 27 tests, 0 failures, and `start_tests` 2 tests, 0 failures, in about 5 seconds, with no warning of the service's own code. From the root of the worktree, `grep -rnE 'UC-225|UC-232|IO-184|UI-122|UI-137' service/lib service/test recs_db/lib recs_db/test` gives nothing.
4. See the tests catch changed copies of the code, kept in no commit, for `BR-242 §3: Code is written only after a failing test of it`. They are made in a clone, never in the worktree. From the root of the worktree:

       git clone -q --no-hardlinks . $P/clone && cp -r service/deps $P/clone/service/
       for file in lib/recs_service/config.ex test/recs_service/config_test.exs test/recs_service/start_test.exs; do cp service/$file $P/clone/service/$file; done

   From $P/clone/service:

       config=lib/recs_service/config.ex
       on() { cp $config $P/config.ex; sed -i "$1" $config; cmp -s $config $P/config.ex && echo unchanged; { config_tests; start_tests; } 2>&1 | grep -E '^[0-9]+ tests?, '; cp $P/config.ex $config; }

   Each of these gives the two counts below it, of `config_tests` and of `start_tests`, and none says "unchanged":

       on 's/\["\\r\\n", "\\n"\]/["\\n"]/'
         27 tests, 7 failures
         2 tests, 1 failure (56 excluded)
       on 's/" <> named <> "/a place/'
         27 tests, 2 failures
         2 tests, 1 failure (56 excluded)
       on 's/all?(lines, &(&1 == ""))/all?(lines, \&(String.trim(\&1) == ""))/'
         27 tests, 2 failures
         2 tests, 0 failures (56 excluded)
       on 's/any?(others, &(&1 != ""))/any?(others, \&(String.trim(\&1) != ""))/'
         27 tests, 2 failures
         2 tests, 0 failures (56 excluded)
       on 's/{8}\\z/{8}/'
         27 tests, 1 failure
         2 tests, 0 failures (56 excluded)
       on 's/held_line(file, text, "a folder")/hd(lines(text))/'
         27 tests, 2 failures
         2 tests, 1 failure (56 excluded)

   They are: LF alone ends a line; the reply says "a place" of the folder; a line of spaces counts as empty; such a line after the first passes; the name may have more after it; the refusals of held_line are passed by.
5. Start the service in the clone by the command of AGENTS.md, on a docs/records-store.name of each kind, each start with a HOME of its own, for `UC-239 §2, §2b, §2b1: Start the records service` and `IO-185 §1: Exit status and stream of a start that fails`. Write $P/starts.sh:

       name=$(cat ../docs/records-store.name)
       holds() { export HOME=$(mktemp -d -p "$TMPDIR"); printf "$1" >../docs/records-store.name; }
       answers() { holds "$1"; mix run --no-halt </dev/null >$TMPDIR/said 2>&1 & pid=$!
         curl -s -o /dev/null -w '%{http_code}' --retry 60 --retry-connrefused --retry-delay 1 http://127.0.0.1:4790/projections/ADR
         echo " $(ls $HOME/.local/share/the-recs-files/stores)"; kill -TERM $pid; wait $pid; }
       refused() { holds "$1"; mix run --no-halt </dev/null 2>&1 >$TMPDIR/out | sed "s|$(dirname $PWD)/||"; echo "${PIPESTATUS[0]}, $(wc -c <$TMPDIR/out) bytes on standard output"; }
       answers "$name\n"; answers "$name"; answers "$name\n\n\n"; answers "$name\r\n"
       refused "$name\nlibrary-p04tz8wd\n"; refused "\n$name\n"; refused ""; refused "\r\n"; refused "Library-7k3m9x2q\r\n"

   From $P/clone/service, `mix compile`, and then `own_network bash $P/starts.sh`, in about a minute, gives

       200 recs-files-5utp0gkb
       200 recs-files-5utp0gkb
       200 recs-files-5utp0gkb
       200 recs-files-5utp0gkb
       the service did not start: docs/records-store.name does not name a folder: it holds more than one line
       1, 0 bytes on standard output
       the service did not start: docs/records-store.name does not name a folder: it holds more than one line
       1, 0 bytes on standard output
       the service did not start: docs/records-store.name does not name a folder: it is empty
       1, 0 bytes on standard output
       the service did not start: docs/records-store.name does not name a folder: it is empty
       1, 0 bytes on standard output
       the service did not start: docs/records-store.name does not name a folder: Library-7k3m9x2q
       1, 0 bytes on standard output

   The first four are this repository's file as it is, with one LF, and then with no line end, with three LF and with CR LF: each answers, on the folder that its name gives.
6. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures, the 835 there were with the 4 of step 1;
   - from recs_db/, `own_network mix test`: 416 tests, 0 failures.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run that suite once more. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
7. `git status --short` names service/lib/recs_service/config.ex, service/test/recs_service/config_test.exs and service/test/recs_service/start_test.exs alone. Commit the 3 files, each staged by its name, `git show --shortstat` giving 3 files changed, 88 insertions(+), 39 deletions(-), with this message above the attribution lines your session gives you:

       service: docs/records-store.name names its folder whatever line ends come after the name

       A name with no line end, or with several, LF or CR LF, names its folder.
       A file with a line after the first that is not empty is refused as
       holding more than one line, and an empty one as empty, by the code that
       reads docs/records-service.place.

       IO-186 §readable-name, §drawn: The file that names the records store's folder
       UC-239 §2b, §2b1: Start the records service
       UI-143 §1, §3, §10: The reply the service gives when a start fails
       IO-185 §1: Exit status and stream of a start that fails
