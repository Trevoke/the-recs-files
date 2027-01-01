# The service's libraries, brought up to their releases of December 2026

Each task below opens with its own `carried-out:` line, false until it is carried out.

**Goal:** the service runs on the newest releases of its libraries, and no one who uses it meets a difference. Record keeper's direction, 2026-12-31: (c) of "The list looked at again" in rework.org. Upkeep, and not hardening: nothing is added against an attack.

**Why here, and not under docs/trf/:** `IO-188: The files of a change's plans and inferences` keeps there the plans of a change of the records, in a folder named for its version; no record changes here, so there is no version to name one for. rework-material/plans/ holds the rework's other plans of work of its own.

**From** congruence at 75f5415c, on the branch libraries-2027-01-01.

## What is out of date

`mix hex.outdated --all` and `mix hex.audit` in service/, 2026-12-31; recs_db/ has no library.

| Package | In use | Newest | Advisories | Pick | Why |
|---|---|---|---|---|---|
| plug (direct) | 1.20.4 | 1.21.0 | CVE-2026-130409, CVE-2026-135639, CVE-2026-155471 | take | Three advisories in parts the service does not use, or uses for its own callers alone. Its new limit on the memory a JSON body takes is turned off, as it refuses a change read today. |
| bandit (direct) | 1.15.0 | 1.16.0 | none | take | Nothing changes for us: a longer header is read, and compressed answers, which recs-db does not ask for, are packed less. |
| hpax (through bandit) | 1.1.0 | 1.1.1 | CVE-2026-129527, CVE-2026-139970, CVE-2026-144493 | take | HTTP/2 alone, which recs-db does not speak; a fix release. |
| websock (through bandit) | 0.5.3 | 0.5.4 | none | take | One optional callback; the service has no WebSocket. |
| db_connection (through boltx) | 2.6.0 | 2.10.3 | CVE-2026-133555 | take, by an override, in a task of its own | The advisory cannot reach the service, which makes no stream from what it is sent. What is worth it: a transaction is reset before its connection goes back, a pool ends with its connections, and the audit says nothing. Waiting for boltx is waiting for good: its one newest release, 0.0.6, is of 2024-02-18. The whole suite and 2,140 reads give the same. |
| the 24 others | newest | | none | | |

Only reported, for work of its own:

| Part | In use | Newest | |
|---|---|---|---|
| Erlang/OTP | 28.3 | 28.5.0.11; 29.2.1 | 73 advisories published since December 2025. Four rated critical are of a TLS client taking a server it should not, CVE-2026-55953, CVE-2026-89422, CVE-2026-124286 and CVE-2026-129343, which a first start's downloads use; what they bring is held to the checksum the release carries. The next of these to take, within 28. |
| Elixir | 1.19.5 | 1.19.7; 1.20.5 | Five advisories since December 2025, all medium: a very long number in JSON, in a URI's port and in a version, an error of List.to_string/1, and one of 1.20 alone. 1.19.7 mends the first, second and fourth, and 1.20.1 the third. |
| Relate | 1.2.0 | 1.7.0 | No advisory. The records store's format and its knowledge base entries are of 1.2.0. |
| Lean | 4.37.1 | 4.37.1 | |
| XLA, EXLA, Nx, Bumblebee | newest | | |
| Ubuntu 24.04's image | by its digest | | Not looked at further. |
| actions/checkout, actions/setup-node in package.yml | v7 once, v4 otherwise | | Not looked at further. |

Sources: each package's CHANGELOG.md, as its release carries it, and `https://osv.dev/vulnerability/EEF-CVE-…` for each advisory; `https://github.com/erlang/otp/security/advisories` and the same of elixir-lang/elixir; the releases of erlang/otp, elixir-lang/elixir, relatedb/relate and leanprover/lean4 on GitHub; `https://hex.pm/packages/boltx`.

## What the records say

- No record gives the size of a change the service reads, the time a request waits for a connection, or the version of a library but one: `ADR-170 §Consequences: Write the records service in Elixir` takes "boltx, a library at version 0.0.6" as a risk, and boltx stays at 0.0.6.
- `BR-293 §1: Every attachment a record points to is kept` and `IO-197 §error: The service's answer to a record change` are what the limit touches: an attachment is sent in the change, and a change too large is answered with why.
- `UI-158: The reply the service gives when a start fails` and `UI-145: The reply a running service gives when it cannot come back` are what db_connection's words touch.
- `ADR-208: Build each binary with mix release, started by a program of our own` and `IO-198 §platform: The files of a release of the recs files` have the binary carry its libraries; the licenses are gathered from the same packages, whose license files are as they were.

## What stays, and what would have changed

- **The size of a change.** The service reads 100 MB, since attachments came: it gives its own length, so neither the 8 MB nor the 1 MB of Plug's default is in force. But Plug 1.21.0 also refuses a body that takes over 32 MB of memory to read: a change of 12 MB in small parts, read today, was answered "the change is larger than 100 MB". `max_parse_heap_size: :infinity` keeps it read.
- **The queue.** db_connection doubles its own interval, to 2,000 ms; the service gives 1,000 ms for both numbers of it, so nothing changes.
- **A start that fails.** db_connection now writes a name in brackets before "connection not available…", so a start on a Relate that does not answer said those words in place of "relate serve did not answer", and two tests of it failed. The name is taken off where the service takes its errors from db_connection, in relate.ex, so start.ex's match holds, and who waits too long for a connection is told so in the words of today.

## Inferences

- Inference 1: What a user meets stays, the answers to a failure among them: the record keeper's direction; so the brackets go in every answer, not in a start's alone.
- Inference 2: A limit of memory is not kept as a help: a change read today would be refused, and with a reason that is not so. It is off, as today.
- Inference 3: The bounds in mix.exs stay as they are but for db_connection's: mix.lock says which version is built, and boltx's bound is the one that has to be overridden.
- Inference 4: The lock's lines are given here, and not asked of Hex again, so that a release of the days between does not come in untried.
- Inference 5: A user meets no `plug-…` folder the service did not make before: plug 1.21.0 makes one as its application starts, so the service takes it away as its own application starts and where `Start` halts a start before that, with an empty `tmp/` made for it; File.rmdir alone, so only an empty folder goes. What ends a start before any of the service's code runs, a kill, or a SIGTERM to `mix run`, still leaves it. The knowledge base entry on the folder says what plug does.

## Every task

Every command is run in bash, never zsh, from the root of the worktree with the branch libraries-2027-01-01 in it, .worktrees/libraries-2027-01-01, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported; it is removed after `chmod -R u+w $P`. `block N` prints what step N holds, so that nothing is copied by hand. The service at 127.0.0.1:4790 and its records store are left alone, and so are port 4791, GPU 1 and the ~/.local/share/ of this machine; signal no process you did not start. Nothing is published, pushed or installed. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=rework-material/plans/2027-01-01-service-libraries.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

Tasks 1 and 2 are on one branch and one lock file, so they go one after the other, task 2's commit apart, so that it can be left out alone. Each is carried out by an agent of its own, and task 3 by another. Each agent makes a P of its own, runs the two lines above and then step 1's `block 1 >$P/env.sh`, and removes its P at the end of its task.

## Task 1: plug, bandit, hpax and websock

carried-out: 70266d3b

1. The tools, in a home and a network of the tests' own: `block 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(command ls --color=never -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() { said=$P/out/$1; part=$2; shift 2; (cd $part && own_network nice mix test "$@" >$said 2>&1); grep -E '^ +[0-9]+\) test|tests, |^ *error:' $said; }

2. The test first, for `IO-197 §malformed, §error: The service's answer to a record change`: `block 2 >$P/t1.patch; git apply $P/t1.patch`. A change just within the 100 MB, and one of 6 MB in small parts, are read; the test before it holds that one byte over is refused, with why. On the libraries of today `(. $P/env.sh; tests before service test/recs_service/attachments_test.exs)` says `14 tests, 0 failures`.

       diff --git a/service/test/recs_service/attachments_test.exs b/service/test/recs_service/attachments_test.exs
       index 1876d0f6..6d2b22e9 100644
       --- a/service/test/recs_service/attachments_test.exs
       +++ b/service/test/recs_service/attachments_test.exs
       @@ -171,6 +171,20 @@ defmodule RecsService.AttachmentsTest do
              refused = sent(ctx, :binary.copy(" ", 100_000_001))
              assert {refused.status, JSON.decode!(refused.resp_body)} == {503, %{"error" => "the change is larger than 100 MB: send its attachments in more than one proposal"}}
            end
       +
       +    # IO-197 §malformed: The service's answer to a record change
       +    # docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org: Plug 1.21.0 refuses as too large a JSON body that takes over 32 MB to read, whatever length it is given, unless max_parse_heap_size is infinity
       +    test "a change is read up to the 100 MB the service reads, of whatever it is made", ctx do
       +      read = {400, %{"malformed" => [%{"at" => "body", "problem" => "a record change is an object with op"}]}}
       +
       +      for {what, body} <- [
       +            {"100 MB, not a byte more", "{" <> :binary.copy(" ", 99_999_998) <> "}"},
       +            {"6 MB of small parts", ~s({"records":[) <> String.duplicate(~s({"a":1},), 750_000) <> "{}]}"}
       +          ] do
       +        answer = sent(ctx, body)
       +        assert {answer.status, JSON.decode!(answer.resp_body)} == read, "a change of #{what} is read, and answered for what it holds"
       +      end
       +    end
          end
        
          # BR-293 §1, §2: Every attachment a record points to is kept

3. The four libraries: `block 3 >$P/lines; block 4 | sed "s|LINES|$P/lines|" >$P/lock.py; python3 $P/lock.py && (cd service && mix deps.get) >$P/get.log 2>&1; tail -3 $P/get.log; git diff --stat -- service/mix.lock` says `4 insertions(+), 4 deletions(-)`. Then `(. $P/env.sh; tests red service test/recs_service/attachments_test.exs)` fails 1 of 14, the change read up to 100 MB.

         "bandit": {:hex, :bandit, "1.16.0", "09cd0284e624c38ab8c8c4ef27dc129ef08aa1c99dfdd2784edff70fde3df0d0", [:mix], [{:hpax, "~> 1.1", [hex: :hpax, repo: "hexpm", optional: false]}, {:plug, "~> 1.18", [hex: :plug, repo: "hexpm", optional: false]}, {:telemetry, "~> 0.4 or ~> 1.0", [hex: :telemetry, repo: "hexpm", optional: false]}, {:thousand_island, "~> 1.6", [hex: :thousand_island, repo: "hexpm", optional: false]}, {:websock, "~> 0.5", [hex: :websock, repo: "hexpm", optional: false]}], "hexpm", "e8257446de1a7e7d66751f8830a30edc2a360fba9ccffd4f59fe11a0ed45992d"},
         "hpax": {:hex, :hpax, "1.1.1", "0bc15ce09488186761fc6c54d080f80e6b6c11238757c6c668f245581fa0c86e", [:mix], [], "hexpm", "0eef23a72942a8959cd77f61ba681cf1f0a5c55082414d501a89cda411a86c78"},
         "plug": {:hex, :plug, "1.21.0", "23c12020ee609dd19b54da828f274380bab3accfbee6495729f4f7ce7d434a20", [:mix], [{:mime, "~> 1.0 or ~> 2.0", [hex: :mime, repo: "hexpm", optional: false]}, {:plug_crypto, "~> 1.1.1 or ~> 1.2 or ~> 2.0", [hex: :plug_crypto, repo: "hexpm", optional: false]}, {:telemetry, "~> 0.4.3 or ~> 1.0", [hex: :telemetry, repo: "hexpm", optional: false]}], "hexpm", "eca731ea114a05e34e78fe6f8ecf08fb1b7327cb9a93d009262ce13f5a3412e5"},
         "websock": {:hex, :websock, "0.5.4", "52be7947723053313907f3405fa3dabf27ec1205893f6a1f2cfa94f11a62ad61", [:mix], [], "hexpm", "b448d8ccababb421a9757ac6b4e59a0acdd0952462cb7c0c1185f835b4d49bbe"},

4. What step 3 changes the lock with, run there and in step 7.

       import re
       with open("service/mix.lock", encoding="utf-8") as f: lock = f.read()
       with open("LINES") as f: lines = [line for line in f.read().splitlines() if line]
       for line in lines:
           name = line.split('"')[1]
           lock, n = re.subn(r'(?m)^  "' + name + r'": .*$', lambda _: line, lock)
           assert n == 1, name
       with open("service/mix.lock", "w", encoding="utf-8") as f: f.write(lock)

5. The code, and the fact in the knowledge base: `block 5 >$P/c1.patch; git apply $P/c1.patch`. `(. $P/env.sh; tests green service test/recs_service/attachments_test.exs test/recs_service/web_test.exs test/recs_service/long_search_test.exs)` has no failure. Commit by name service/mix.lock, web.ex, attachments_test.exs and the new knowledge base entry, as "The service's libraries: plug 1.21.0, bandit 1.16.0, hpax 1.1.1 and websock 0.5.4; a change is read up to 100 MB, whatever it is made of".

       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 639f608b..1a0ba7fb 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -4,7 +4,8 @@ defmodule RecsService.Web do
          alias RecsService.{Attachments, CheckCopy, CypherReads, DataDescriptions, Reads, Vectors, Writer}
        
          @largest 100_000_000
       -  @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"], length: @largest)
       +  # docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org: Plug 1.21.0 refuses as too large a JSON body that takes over 32 MB to read, whatever length it is given, unless max_parse_heap_size is infinity
       +  @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"], length: @largest, max_parse_heap_size: :infinity)
        
          def init(opts) do
            %{
       diff --git a/docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org b/docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org
       new file mode 100644
       index 00000000..2145f348
       --- /dev/null
       +++ b/docs/knowledge-base/plug-1-21-0-refuses-as-too-large-a-json-body-that-takes-over-32-mb-to-read-whatever-length-it-is-given-unless-max-parse-heap-size-is-infinity.org
       @@ -0,0 +1,22 @@
       +#+TITLE: Plug 1.21.0 refuses as too large a JSON body that takes over 32 MB to read, whatever length it is given, unless max_parse_heap_size is infinity
       +
       +*What it establishes.* =Plug.Parsers= takes a JSON body up to its =:length=, and,
       +since 1.20.5, reads one of more than 250 kB in a process of its own that may hold
       +4,000,000 words, 32 MB. A body that takes more is refused with the same
       +=Plug.Parsers.RequestTooLargeError= as one over the length. What it takes goes by
       +its parts and not its size: a long string, such as an attachment's, takes
       +next to nothing, and 6 MB of ={"a":1}= too much. =max_parse_heap_size: :infinity=
       +reads each body where the request is answered, as Plug 1.20.4 does. The default
       +=:length=, 1 MB since 1.21.0 and 8 MB before, says nothing where one is given.
       +
       +*On the sources.* The documentation and =decode_body/3= of
       +=lib/plug/parsers/json.ex= in plug 1.21.0; its CHANGELOG.md, 1.20.5 and 1.21.0.
       +Runs of 2026-12-31 on Linux: the service asked =POST /changes= over HTTP, with
       +=length: 100_000_000=.
       +
       +| Body                                        | Plug 1.20.4 | 1.21.0 | 1.21.0, =:infinity= |
       +|---------------------------------------------+-------------+--------+---------------------|
       +| 100,000,000 bytes, nearly all spaces        | read        | read   | read                |
       +| 100,000,001 bytes                           | refused     | refused | refused            |
       +| 12 MB, 1,500,000 times ={"a":1}=            | read        | refused | read               |
       +| a proposal with an image of 20 MB           | read        | read   | read                |

## Task 2: db_connection

carried-out: 8d3b11d8

6. The test first, for `IO-197 §error: The service's answer to a record change`: `block 6 >$P/t2.patch; git apply $P/t2.patch`. Who waits too long for a connection is told so, in the words alone, by a read and by a change; the test before it holds that twice as many who ask as there are connections each get one. `(. $P/env.sh; tests before2 service test/recs_service/relate_test.exs)` has no failure.

       diff --git a/service/test/recs_service/relate_test.exs b/service/test/recs_service/relate_test.exs
       index 307d88dc..10867669 100644
       --- a/service/test/recs_service/relate_test.exs
       +++ b/service/test/recs_service/relate_test.exs
       @@ -27,6 +27,20 @@ defmodule RecsService.RelateTest do
            assert asking |> Task.await_many(30_000) |> List.flatten() |> Enum.all?(&(&1 == :ok))
          end
        
       +  # IO-197 §error: The service's answer to a record change
       +  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
       +  test "who waits too long for a connection is told so, in the words alone", %{relate: relate} do
       +    {:ok, c} = Relate.start_link(relate: relate, name: nil, pool_size: 1, queue_target: 50, queue_interval: 50)
       +    assert {:ok, [%{"n" => 1}]} = Relate.query(c, "RETURN 1 AS n")
       +    test = self()
       +    holding = Task.async(fn -> DBConnection.run(c, fn _ -> send(test, :held) && Process.sleep(2_000) end) end)
       +    assert_receive :held, 5_000
       +
       +    assert {:error, "connection not available and request was dropped from queue after " <> _} = Relate.query(c, "RETURN 1 AS n")
       +    assert {:error, {:relate, "connection not available and request was dropped from queue after " <> _}} = Relate.transaction(c, fn _ -> :ok end)
       +    Task.await(holding)
       +  end
       +
          # docs/knowledge-base/bolt-gives-a-message-longer-than-65535-bytes-in-more-than-one-chunk-and-boltx-0-0-6-reads-one.org: Bolt gives a message longer than 65,535 bytes in more than one chunk, and Boltx 0.0.6 reads one
          test "a string longer than one chunk holds comes back whole, alone and among others", %{conn: c} do
            for size <- [65_520, 65_535, 65_536, 131_100, 1_048_576] do

7. The library, in mix.exs by an override, and in the lock: first `block 8 >$P/c2.patch; git apply --include=service/mix.exs $P/c2.patch`, then `block 7 >$P/lines; block 4 | sed "s|LINES|$P/lines|" >$P/lock.py; python3 $P/lock.py && (cd service && mix deps.get) >$P/get.log 2>&1; git diff --stat -- service/mix.lock` says `1 insertion(+), 1 deletion(-)`. Then `(. $P/env.sh; tests red2 service test/recs_service/relate_test.exs test/recs_service/start_test.exs)` fails 3: the new one, and the two of a Relate that answers no connection, as the service starts and as it comes back.

         "db_connection": {:hex, :db_connection, "2.10.3", "9d641d9cb56ed7cd03d0f5520b64f023f8c9a2531944991c952aa38e8afd5405", [:mix], [{:telemetry, "~> 0.4 or ~> 1.0", [hex: :telemetry, repo: "hexpm", optional: false]}], "hexpm", "ff441940bfd9ef5cced632e0e36d4ac823abeb9cae2767203fb9b4ccd1bd83cb"},

8. The code, and the fact in the knowledge base: `git apply --exclude=service/mix.exs $P/c2.patch`. `(. $P/env.sh; tests green2 service test/recs_service/relate_test.exs test/recs_service/start_test.exs test/recs_service/cypher_read_test.exs)` has no failure. `(cd service && mix hex.audit)` ends with "No retired or security advisory packages found". Commit by name service/mix.exs, service/mix.lock, relate.ex, relate_test.exs and the knowledge base entry, as "The service's pool: db_connection 2.10.3, over boltx's bound; its errors are said as before".

       diff --git a/service/lib/recs_service/relate.ex b/service/lib/recs_service/relate.ex
       index 69e4649d..e405a944 100644
       --- a/service/lib/recs_service/relate.ex
       +++ b/service/lib/recs_service/relate.ex
       @@ -70,7 +70,7 @@ defmodule RecsService.Relate do
          def transaction(conn, fun, within \\ 60_000) do
            Boltx.transaction(conn, fn tx -> fun.(tx) end, timeout: within)
          rescue
       -    error -> {:error, {:relate, Exception.message(error)}}
       +    error -> {:error, {:relate, unnamed(Exception.message(error))}}
          catch
            :exit, reason -> {:error, {:relate, inspect(reason)}}
          end
       @@ -85,6 +85,9 @@ defmodule RecsService.Relate do
          end
        
          def describe(%Boltx.Error{bolt: %{message: message}}), do: message
       -  def describe(%{message: message}) when is_binary(message), do: message
       +  def describe(%{message: message}) when is_binary(message), do: unnamed(message)
          def describe(other), do: inspect(other)
       +
       +  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
       +  defp unnamed(message), do: Regex.replace(~r/\A\[[^\]\n]*\] (?=connection not available and request was dropped from queue)/, message, "")
        end
       diff --git a/service/mix.exs b/service/mix.exs
       index 5b483637..48c241b6 100644
       --- a/service/mix.exs
       +++ b/service/mix.exs
       @@ -29,6 +29,7 @@ defmodule RecsService.MixProject do
          defp deps do
            [
              {:boltx, "~> 0.0.6"},
       +      {:db_connection, "~> 2.10", override: true},
              {:bandit, "~> 1.6"},
              {:plug, "~> 1.16"},
              {:bumblebee, "0.8.0"},
       diff --git a/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org b/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org
       index 5d76ee37..94e94cf4 100644
       --- a/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org
       +++ b/docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org
       @@ -10,8 +10,13 @@ is given up by the same function, with the same words, so neither the reason nor
        the message tells the two apart; what tells them apart is that, as the service
        starts, nothing else uses the pool.
        
       +db_connection 2.10.3 does as 2.6.0 does, and writes before the message, in
       +brackets, the name of the first named process the pool was started under, or
       +nothing: =[RecsService.Supervisor] connection not available and …=.
       +
        *On the sources.* =drop/2= of =lib/db_connection/connection_pool.ex= in
       -db_connection 2.6.0, the version =service/mix.lock= names, makes the message;
       +db_connection 2.6.0 makes the message, and =ancestor/0= beside it in 2.10.3 the
       +name (seen in the service's own line on 2026-12-31);
        =lib/db_connection/ownership/proxy.ex= makes one that begins the same, for a
        pool of =DBConnection.Ownership=, which the service does not use. A run on 2026-12-26, with boltx 0.0.6, Elixir 1.19.5
        on Erlang/OTP 28.3, from =service/= by =mix run --no-start silent.exs=:

## Task 3: the whole, and the binary

carried-out: 0f5ce5ca

9. A test of the binary that fails at 75f5415c already, whatever the libraries: it has a service that is stopped say nothing, and since TRF-290 a start says what it waits on and where it answers, as `UI-186 §3: The reply the service gives as it starts` has it. `block 9 >$P/t3.patch; git apply $P/t3.patch`, and commit service/test/recs_service/binary_test.exs by name, as "The test of a stopped binary expects what its start says (UI-186)". Step 12 runs it.

       diff --git a/service/test/recs_service/binary_test.exs b/service/test/recs_service/binary_test.exs
       index 93b49b86..af50ea32 100644
       --- a/service/test/recs_service/binary_test.exs
       +++ b/service/test/recs_service/binary_test.exs
       @@ -142,11 +142,13 @@ defmodule RecsService.BinaryTest do
        
            for {name, status} <- [{"TERM", 0}, {"INT", 130}] do
              begun = begin_service(env)
       -      assert {:answering, _} = await_started(begun), "the service answers before the SIG#{name}"
       +      assert {:answering, %{place: place}} = await_started(begun), "the service answers before the SIG#{name}"
              assert [_] = relate_serves(env["RECS_STORE"]), "one relate serve runs on its records store"
              signal(name, begun.os_pid)
        
       -      assert {^status, _, ""} = ended!(begun)
       +      assert {^status, _, said} = ended!(begun)
       +      # UI-186 §3: The reply the service gives as it starts
       +      assert said == "the service is loading F2LLM-v2-1.7B before it starts\nthe service answers at #{place}\n", "SIG#{name} has it say nothing but what its start says"
              assert wait_until(fn -> processes_of(home) == [] end), "SIG#{name} leaves no process, and not #{inspect(processes_of(home))}"
            end
          end

10. The two suites, one after the other, in the background: `(. $P/env.sh; tests whole service)` says `941 tests, 0 failures (7 excluded)`, in some 14 minutes, and `(. $P/env.sh; tests whole-db recs_db)` says `465 tests, 0 failures (11 excluded)`.
11. The same reads, and time taken no worse: `block 11 >$P/same.sh; git worktree add --detach $P/old 75f5415c; cp -a ../../service/deps ../../service/_build $P/old/service/`, then `(. $P/env.sh; export P; for d in $P/old $PWD; do (cd $d/service && MIX_ENV=dev mix compile >/dev/null 2>&1); done; own_network bash $P/same.sh $P/old $PWD)`. The service of before and of after each run without the model on a clone of their own of records/store, at two ports of a network of their own. It says `0 differ`, "same" five times, 0 failed of 64 callers at once, and two times within a tenth of one another, in some three minutes. Then `git worktree remove --force $P/old`. This needs the main checkout's service/deps to be those of before: run it before they are updated there.

       # same.sh OLD NEW: each a checkout whose service/ has its deps; run inside own_network
       set -eu
       old=$1 new=$2 main=/home/stag/src/workbench/recs-files-relatedb
       start() { # name checkout port
         rm -rf "$P/$1" && mkdir -p "$P/$1/home"
         $RECS_RELATE_BIN clone "$main/records/store" "$P/$1/store" >/dev/null
         (cd "$2/service" && HOME=$P/$1/home MIX_ENV=dev RECS_STORE=$P/$1/store RECS_PLACE=http://127.0.0.1:$3 exec mix run --no-start -e \
           'Application.put_env(:recs_service, :model, nil); {:ok, _} = Application.ensure_all_started(:recs_service); Process.sleep(:infinity)') >"$P/$1/said" 2>&1 &
         eval "$1=$!"
         until grep -q 'the service answers at' "$P/$1/said"; do kill -0 $! || { cat "$P/$1/said"; exit 1; }; sleep 1; done
       }
       start was "$old" 4961
       start is "$new" 4962
       trap 'kill $was $is; wait' EXIT
       python3 - <<'PY'
       import json, time, urllib.parse, urllib.request, concurrent.futures as f
       q = urllib.parse.quote
       def get(port, path, body=None):
           r = urllib.request.Request(f"http://127.0.0.1:{port}{path}", data=body, headers={"content-type": "application/json"} if body else {})
           try:
               with urllib.request.urlopen(r, timeout=120) as a: return a.status, a.read()
           except urllib.error.HTTPError as e: return e.code, e.read()
       kinds = "UC BR UI SG IO DD PERF UL BC ADR".split()
       ids = [r["id"] for k in kinds for r in json.loads(get(4961, f"/projections/{k}")[1])]
       V = "2026-12-27T00:00:00.000000000Z"
       paths = [f"/projections/{k}{s}" for k in kinds for s in ("", "?proposed=true", "?as_of=" + V)] + ["/proposals", "/projections/BC?terms=true", "/checks/citations", "/since?since=" + V, "/records/UC-99999", "/projections/XX", "/search", "/nothing"]
       for i in ids:
           paths += [f"/records/{i}?led_to_by=true", f"/records/{i}?as_of={V}", f"/records/{i}/cites", f"/records/{i}/cited-by?all=true", f"/records/{i}/uses", f"/records/{i}/lineage"]
       paths += [f"/records/{i}/context" for i in ids if i.startswith("UC-")] + ["/search?q=" + q(w) for w in ("a record", "store copy", "loan OR renew", "é", "proposal " * 400)] + [f"/proposals/TRF-{n}?text=true" for n in range(1, 291)]
       differ = 0
       took = {4961: 0.0, 4962: 0.0}
       for n, p in enumerate(paths):
           got = {}
           for port in ((4961, 4962) if n % 2 else (4962, 4961)):
               t = time.time(); got[port] = get(port, p); took[port] += time.time() - t
           if got[4961] != got[4962]: differ += 1; print("differs:", p[:150])
       print(f"{len(paths)} reads, {differ} differ; one after another: {took[4961]:.1f} s before, {took[4962]:.1f} s after")
       many = paths[:2000]
       for port, name in ((4961, "before"), (4962, "after"), (4961, "before"), (4962, "after")):
           t = time.time()
           with f.ThreadPoolExecutor(64) as pool: s = [a[0] for a in pool.map(lambda p: get(port, p), many)]
           print(f"64 callers at once, {name}: {len(many)} reads in {time.time() - t:.1f} s, {sum(x >= 500 for x in s)} failed")
       cypher = json.dumps({"cypher": "MATCH (r:Record) RETURN count(r) AS n"}).encode()
       bodies = {"a read with Cypher": ("/read", cypher),
                 "a change of 100,000,000 bytes": ("/changes", b"{" + b" " * 99_999_998 + b"}"),
                 "a change of 100,000,001 bytes": ("/changes", b"{" + b" " * 99_999_999 + b"}"),
                 "a change of 12 MB in small parts": ("/changes", b'{"records":[' + b",".join([b'{"a":1}'] * 1_500_000) + b"]}"),
                 "a change out of JSON": ("/changes", b'{"op":')}
       for what, (path, body) in bodies.items():
           a, b = get(4961, path, body), get(4962, path, body)
           print("same" if a == b else "DIFFERS", what, a[0], a[1][:110], "" if a == b else (b[0], b[1][:160]))
       PY

12. The binaries, built and tried: `block 12 >$P/binary.sh; bash $P/binary.sh` lists ten lines that open with "yes:", none with "NO:", then `6 tests, 0 failures`. It needs podman, the network and 7,000 MB of memory free, and takes some four minutes.

       main=/home/stag/src/workbench/recs-files-relatedb
       cp -a $main/.worktrees/trf-2026-12-26-binaries-epic-2/.erlang $P/erlang
       RECS_RELATE_BIN=$main/.relate/bin/relate sh packaging/build-binary.sh $P/binaries $P/erlang >$P/build.log 2>&1 || tail -20 $P/build.log
       sh packaging/test-binary.sh $P/binaries >$P/binary.log 2>&1
       grep -E '^(yes|NO)' $P/binary.log
       (. $P/env.sh; export RECS_SERVICE_BINARY=$P/binaries/recs-service-linux-amd64; tests binary service test/recs_service/binary_test.exs)

13. Replace each false above with the SHA its task was carried out at, and commit this file alone. Once merged, `mix deps.get` is run in the main checkout's service/ before the service there is started again, which is the coordinator's to do.
