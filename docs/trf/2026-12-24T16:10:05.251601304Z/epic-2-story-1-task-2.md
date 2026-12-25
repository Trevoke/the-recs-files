---
carried-out: false
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-1-task-2.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }

1. Change the 99 comments of epic-2-story-1.md's task 2, in the 5 test files of recs_db/, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`; from inferences 149, 150, 154 and 157 to 160. No test is new and none changes, as no behaviour does, so `BR-238: A test is removed or loosened only where a record it cites was withdrawn` holds.
   - 94 cite the section that carries the claim in place of the whole record: 82 in cli_test.exs, 8 in main_test.exs, 2 in proposal_file_test.exs, 1 in record_in_file_test.exs and 1 in record_text_test.exs.
   - 2 in main_test.exs cite the business rule that carries the claim in place of a reply: `BR-260 §1: --service names the service's place for one call of recs-db`, where the service answers, and `BR-229: A file or object not wholly in its form is refused whole`, whose Rule paragraph has no key.
   - 3 in cli_test.exs go, `UC-236 §var 2: Send a proposal` above a proposal the service answers as malformed, which that variation does not speak of; BR-229 stands under each.

   `git apply` takes the difference once the 7 spaces before each line are gone:

       sed -n '/^       diff --git/,/^2\. /p' $plan | sed -n 's/^       //p' | git apply

   The difference:

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 5cf92bd..a11efb9 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -227,16 +227,16 @@ defmodule RecsDb.CLITest do
            assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z", nil}
          end
        
       -  # UI-130: The reply that names each record standing at one version and not the other
       +  # UI-130 §1: The reply that names each record standing at one version and not the other
          test "since where no record stands at one version and not the other says so under the later version" do
            answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}
        
       -    # UI-130: The reply that names each record standing at one version and not the other
       +    # UI-130 §1: The reply that names each record standing at one version and not the other
            assert {0, out} =
                     CLI.run(["since", "2026-12-01T09:14:02.118400310Z", "--as-of", "2026-12-11T22:30:10.735039770Z"], fake([]) |> always(200, answer)),
                   "since ends with status 0"
        
       -    # UI-130: The reply that names each record standing at one version and not the other
       +    # UI-130 §1: The reply that names each record standing at one version and not the other
            assert out == "2026-12-11T22:30:10.735039770Z\nNo record stands at one version and not the other.\n",
                   "since gives the later version, then that no record stands at one version and not the other"
        
       @@ -244,25 +244,25 @@ defmodule RecsDb.CLITest do
            assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z&as_of=2026-12-11T22%3A30%3A10.735039770Z", nil}
          end
        
       -  # UI-130: The reply that names each record standing at one version and not the other
       +  # UI-130 §2: The reply that names each record standing at one version and not the other
          # IO-182 §1: Exit statuses and streams of recs-db
          test "since where the later version is earlier than the other says only that, with status 1" do
            answer = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}
        
       -    # UI-130: The reply that names each record standing at one version and not the other
       +    # UI-130 §2: The reply that names each record standing at one version and not the other
            # IO-182 §1: Exit statuses and streams of recs-db
            assert {1, out} =
                     CLI.run(["since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, answer)),
                   "since ends with status 1 where the later version is earlier than the other"
        
       -    # UI-130: The reply that names each record standing at one version and not the other
       +    # UI-130 §2: The reply that names each record standing at one version and not the other
            # IO-182 §1: Exit statuses and streams of recs-db
            assert out == "2026-12-01T09:14:02.118400310Z is earlier than 2026-12-11T22:30:10.735039770Z.\n",
                   "since says only that the later version is earlier than the other"
          end
        
          # IO-179: recs-db's answer under --json
       -  # IO-182: Exit statuses and streams of recs-db
       +  # IO-182 §0, §1: Exit statuses and streams of recs-db
          test "since with --json gives the service's answer, with the same status" do
            answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}
            # IO-182 §0: Exit statuses and streams of recs-db
       @@ -300,10 +300,10 @@ defmodule RecsDb.CLITest do
        
          test "an empty projection says so" do
            {0, out} = CLI.run(["projection", "PERF"], fake([]) |> always(200, []))
       -    # UI-112: The reply that lists a projection's records
       +    # UI-112 §1: The reply that lists a projection's records
            assert out == "No performance record stands.\n", "an empty projection of PERF says no performance record stands"
            {0, out} = CLI.run(["projection", "UC", "--proposed"], fake([]) |> always(200, []))
       -    # UI-112: The reply that lists a projection's records
       +    # UI-112 §2: The reply that lists a projection's records
            assert out == "No use case is proposed.\n", "an empty projection of UC under --proposed says no use case is proposed"
          end
        
       @@ -314,7 +314,7 @@ defmodule RecsDb.CLITest do
          end
        
          test "a prefix that is no category's ends 2 with the one line saying so" do
       -    # UI-126: The reply recs-db gives when it is called wrongly
       +    # UI-126 §5: The reply recs-db gives when it is called wrongly
            # IO-182 §2: Exit statuses and streams of recs-db
            assert CLI.run(["projection", "XYZ"], fake([]) |> always(404, %{"error" => "no projection of kind XYZ"})) == {2, "XYZ is a prefix that is no category's.\n"},
                   "projection XYZ ends 2 with the one line 'XYZ is a prefix that is no category's.'"
       @@ -954,7 +954,7 @@ defmodule RecsDb.CLITest do
              err =
                ExUnit.CaptureIO.capture_io(:stderr, fn ->
                  {status, out} = CLI.run(args, fake([]))
       -          # UI-125: The reply recs-db gives when it refuses a file
       +          # UI-125 §1: The reply recs-db gives when it refuses a file
                  # IO-179: recs-db's answer under --json
                  # IO-181: The text of an I/O record
                  # UC-236 §1a1: Send a proposal
       @@ -1031,7 +1031,7 @@ defmodule RecsDb.CLITest do
            {json_status, json_out} = CLI.run(["--json", "propose", path], fake([]))
            # IO-179: recs-db's answer under --json
            assert json_out == refusal, "under --json the refusal is in the words recs-db gives without --json"
       -    # IO-182: Exit statuses and streams of recs-db
       +    # IO-182 §1: Exit statuses and streams of recs-db
            assert json_status == status, "under --json the refusal ends with the exit status it ends with without --json"
        
            {check_status, check_out} = CLI.run(["check", "form", path], fake([]))
       @@ -1175,13 +1175,13 @@ defmodule RecsDb.CLITest do
            path = copy("define-a-quote")
        
            # UC-236 §2: Send a proposal
       -    # UI-123: The reply recs-db gives when a proposal is made
       +    # UI-123 §1: The reply recs-db gives when a proposal is made
            # IO-182 §0: Exit statuses and streams of recs-db
            assert CLI.run(["propose", path], unwritable_after_post(path, @made)) ==
                     {0, "TRF-7: Define a quote proposed at V\nTRF-7: Define a quote was proposed, and #{path} was left as it was\n"},
                   "propose ends 0, says that TRF-7 was proposed at V, then that it was proposed and the file was left as it was"
        
       -    # UI-123: The reply recs-db gives when a proposal is made
       +    # UI-123 §1: The reply recs-db gives when a proposal is made
            assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
          end
        
       @@ -1189,14 +1189,14 @@ defmodule RecsDb.CLITest do
            path = copy("move-proposal")
        
            # UC-236 §2: Send a proposal
       -    # UI-123: The reply recs-db gives when a proposal is made
       +    # UI-123 §1: The reply recs-db gives when a proposal is made
            # IO-182 §0: Exit statuses and streams of recs-db
            assert CLI.run(["supersede", path], unwritable_after_post(path, @renew, [@ex5])) ==
                     {0,
                      "TRF-8: Renew loans for a fixed period proposed at V\nTRF-8: Renew loans for a fixed period was proposed, and #{path} was left as it was\n"},
                   "supersede ends 0, says that TRF-8 was proposed at V, then that it was proposed and the file was left as it was"
        
       -    # UI-123: The reply recs-db gives when a proposal is made
       +    # UI-123 §1: The reply recs-db gives when a proposal is made
            assert File.read!(path) == File.read!("test/fixtures/move-proposal"), "the proposal file is as it was"
          end
        
       @@ -1205,7 +1205,7 @@ defmodule RecsDb.CLITest do
        
            err =
              ExUnit.CaptureIO.capture_io(:stderr, fn ->
       -        # UI-123: The reply recs-db gives when a proposal is made
       +        # UI-123 §1: The reply recs-db gives when a proposal is made
                # IO-179: recs-db's answer under --json
                # IO-182 §0: Exit statuses and streams of recs-db
                assert CLI.run(["--json", "propose", path], unwritable_after_post(path, @made)) ==
       @@ -1216,7 +1216,7 @@ defmodule RecsDb.CLITest do
            # IO-182 §0: Exit statuses and streams of recs-db
            assert err == "", "nothing is written to standard error"
        
       -    # UI-123: The reply recs-db gives when a proposal is made
       +    # UI-123 §1: The reply recs-db gives when a proposal is made
            assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
          end
        
       @@ -1224,7 +1224,7 @@ defmodule RecsDb.CLITest do
            path = copy("revision-add")
            revised = %{@revised | "ids" => %{"?expiry" => "UL-37"}}
        
       -    # UI-92: The reply recs-db gives when a proposal is revised
       +    # UI-92 §2: The reply recs-db gives when a proposal is revised
            # IO-182 §0: Exit statuses and streams of recs-db
            assert CLI.run(["revise", path], unwritable_after_post(path, revised)) ==
                     {0, "TRF-7: Define a quote revised at V\nTRF-7: Define a quote was revised, and #{path} was left as it was\n"},
       @@ -1297,7 +1297,7 @@ defmodule RecsDb.CLITest do
              for {id, title} <- [{"UL-36", "Quote"}, {"UL-38", "Offer"}],
                  do: {{:get, "/records/#{id}"}, {200, %{"record" => %{"id" => id, "title" => title}}}}
        
       -    # UI-92: The reply recs-db gives when a proposal is revised
       +    # UI-92 §1, §2: The reply recs-db gives when a proposal is revised
            # IO-182 §0: Exit statuses and streams of recs-db
            assert CLI.run(["revise", path], unwritable_after_post(path, revised, proposed)) ==
                     {0,
       @@ -1399,7 +1399,7 @@ defmodule RecsDb.CLITest do
          end
        
          test "reject is not a command" do
       -    # UI-126: The reply recs-db gives when it is called wrongly
       +    # UI-126 §1: The reply recs-db gives when it is called wrongly
            # IO-182 §2: Exit statuses and streams of recs-db
            assert CLI.run(["reject", "UL-20261015-jvrn"], fake([])) == {2, "reject is no command recs-db reads.\n" <> CLI.usage()},
                   "reject ends 2 with 'reject is no command recs-db reads.', then the list"
       @@ -1418,7 +1418,7 @@ defmodule RecsDb.CLITest do
          end
        
          test "retire under no title is refused before sending" do
       -    # UI-126: The reply recs-db gives when it is called wrongly
       +    # UI-126 §3: The reply recs-db gives when it is called wrongly
            # IO-182 §2: Exit statuses and streams of recs-db
            # BR-211 §2: A proposal has a title
            assert CLI.run(["retire", "ADR-4", "--reason", "No longer holds."], fake([])) == {2, "retire was given the wrong arguments.\n" <> CLI.usage()},
       @@ -1456,7 +1456,7 @@ defmodule RecsDb.CLITest do
        
          test "a service that does not answer is named with its address" do
            down = fn _, _, _ -> {:error, {"http://127.0.0.1:1", :econnrefused}} end
       -    # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +    # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
            # IO-182 §3: Exit statuses and streams of recs-db
            assert CLI.run(["show", "X"], down) == {3, "cannot reach the service at http://127.0.0.1:1: connection refused\n"},
                   "show ends 3 with the one line 'cannot reach the service at http://127.0.0.1:1: connection refused'"
       @@ -1473,7 +1473,7 @@ defmodule RecsDb.CLITest do
                  {:no_posix_error, "protocol error"}
                ],
                flags <- [[], ["--json"]] do
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ ["proposals"], fn _, _, _ -> {:error, {"http://library.example", reason}} end) ==
                       {3, "cannot reach the service at http://library.example: #{why}\n"},
       @@ -1483,7 +1483,7 @@ defmodule RecsDb.CLITest do
        
          test "an address that names no host is answered as no address of an HTTP service" do
            for service <- ["http://", "http:", "http:///x"], flags <- [[], ["--json"]] do
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
                       {3, "cannot reach the service at #{service}: invalid argument\n"},
       @@ -1493,7 +1493,7 @@ defmodule RecsDb.CLITest do
        
          test "an address whose port is over 65535 is answered as no address of an HTTP service" do
            for service <- ["http://127.0.0.1:65536", "http://127.0.0.1:99999", "https://127.0.0.1:99999/"], flags <- [[], ["--json"]] do
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
                       {3, "cannot reach the service at #{service}: invalid argument\n"},
       @@ -1503,7 +1503,7 @@ defmodule RecsDb.CLITest do
        
          test "an address holding a byte that is not UTF-8 is answered as no address of an HTTP service" do
            for service <- ["http://127.0.0.1:1/" <> <<0xE9>>, "http://x" <> <<0xE9>> <> ":1"], flags <- [[], ["--json"]] do
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
                       {3, "cannot reach the service at " <> service <> ": invalid argument\n"},
       @@ -1525,7 +1525,7 @@ defmodule RecsDb.CLITest do
                flags <- [[], ["--json"]] do
              said = inspect(flags ++ argv)
        
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §3: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ argv, fake([])) == {2, "#{cmd} was given the wrong arguments.\n" <> CLI.usage()},
                     "#{said} ends 2 with '#{cmd} was given the wrong arguments.', then the list"
       @@ -1562,7 +1562,7 @@ defmodule RecsDb.CLITest do
                {service, flags, CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3))}
              end
        
       -    # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +    # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
            # IO-182 §3: Exit statuses and streams of recs-db
            assert answers == for({service, flags, _} <- answers, do: {service, flags, {3, "cannot reach the service at #{service}: invalid argument\n"}}),
                   "proposals on each address, with and without --json, ends 3 with the one line 'cannot reach the service at [the address]: invalid argument'"
       @@ -1570,7 +1570,7 @@ defmodule RecsDb.CLITest do
        
          test "a named host that cannot be resolved, its % followed by two hexadecimal digits, is answered as a name that does not resolve" do
            for service <- ["http://library.example", "http://x%2d.example"] do
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(["proposals"], fn _, _, _ -> {:error, {service, :nxdomain}} end) ==
                       {3, "cannot reach the service at #{service}: non-existing domain\n"},
       @@ -1580,7 +1580,7 @@ defmodule RecsDb.CLITest do
        
          test "a service at a named host, or at one whose % is followed by two hexadecimal digits, where nothing answers, is answered as one that refuses the connection" do
            for service <- ["http://localhost:1", "http://127%2e0.0.1:1", "http://loc%61lhost:1"], flags <- [[], ["--json"]] do
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==
                       {3, "cannot reach the service at #{service}: connection refused\n"},
       @@ -1589,7 +1589,7 @@ defmodule RecsDb.CLITest do
          end
        
          test "an unknown command ends 2 with the sentence naming it, then the list" do
       -    # UI-126: The reply recs-db gives when it is called wrongly
       +    # UI-126 §1: The reply recs-db gives when it is called wrongly
            # IO-182 §2: Exit statuses and streams of recs-db
            assert CLI.run(["frobnicate"], fake([])) == {2, "frobnicate is no command recs-db reads.\n" <> CLI.usage()},
                   "frobnicate ends 2 with 'frobnicate is no command recs-db reads.', then the list"
       @@ -1605,7 +1605,7 @@ defmodule RecsDb.CLITest do
                   "the last line of the list names --service, the file and the usual place, in that order, and nothing else"
          end
        
       -  # UI-119: The reply that shows a record
       +  # UI-119 §5: The reply that shows a record
          # ADR-193 §Consequences: Migrate the records once, in place
          test "show of an old identifier says the record was renumbered" do
            shown = Map.put(put_in(@term, ["record", "id"], "UL-30"), "renumbered_from", "UL-20261015-jvrn")
       @@ -1635,7 +1635,7 @@ defmodule RecsDb.CLITest do
            # UI-119: The reply that shows a record
            # SG-34: A proposal named in a reply
            assert out =~ "Proposed by TRF-13: Keep a loan\n", "show names the accepted proposal TRF-13 that proposed the record as 'Proposed by TRF-13: Keep a loan'"
       -    # UI-119: The reply that shows a record
       +    # UI-119 §3: The reply that shows a record
            # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
            refute out =~ "TRF-15", "show names no abandoned proposal TRF-15 that would have retired the record"
          end
       @@ -1663,7 +1663,7 @@ defmodule RecsDb.CLITest do
                       "TRF-9: Stop sending job notifications over pub/sub, for EX-4: Use pub/sub for job notifications (proposes 0, retires 1)\n"
          end
        
       -  # UI-93: The reply that lists the open proposals
       +  # UI-93 §1: The reply that lists the open proposals
          test "no open proposal is said so" do
            {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, []}}]))
            assert out == "No open proposals.\n"
       @@ -1757,7 +1757,7 @@ defmodule RecsDb.CLITest do
              path = RecsDb.TestTmp.path("no-such-file")
        
              for cmd <- [["check", "form"], ["propose"], ["supersede"], ["revise"]] do
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §6: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(cmd ++ [path], fake([])) == {2, "cannot read #{path}: no such file or directory\n"},
                       "#{Enum.join(cmd, " ")} of a file that does not exist ends 2 with the one line 'cannot read #{path}: no such file or directory'"
       @@ -1771,7 +1771,7 @@ defmodule RecsDb.CLITest do
                                    {{:get, "/projections/XX?proposed=true"}, {404, %{"error" => "no projection of kind XX"}}}])
        
              for flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §5: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ ["projection", "XX"], no_projection) == {2, "XX is a prefix that is no category's.\n"},
                       "projection XX #{Enum.join(flags, " ")} ends 2 with the one line 'XX is a prefix that is no category's.'"
       @@ -1785,7 +1785,7 @@ defmodule RecsDb.CLITest do
                said = Enum.join(flags ++ ["projection", prefix], " ")
        
                # DD-54: Category
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §5: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ ["projection", prefix], served) == {2, "#{prefix} is a prefix that is no category's.\n"},
                       "#{said} ends 2 with the one line '#{prefix} is a prefix that is no category's.'"
       @@ -1847,9 +1847,9 @@ defmodule RecsDb.CLITest do
                said = Enum.join([read, "EX-99" | flags], " ")
        
                # IO-182 §1: Exit statuses and streams of recs-db
       -        # UI-131: The reply that lists a record's edges
       -        # UI-132: The reply that lists the records with an edge to a record
       -        # UI-117: The reply that lists the records a record supersedes and its successors
       +        # UI-131 §4: The reply that lists a record's edges
       +        # UI-132 §6: The reply that lists the records with an edge to a record
       +        # UI-117 §3: The reply that lists the records a record supersedes and its successors
                assert CLI.run([read, "EX-99" | flags], not_held()) == {1, "no record EX-99\n"},
                       "#{said} ends 1, saying no record EX-99"
              end
       @@ -1902,7 +1902,7 @@ defmodule RecsDb.CLITest do
        
              err =
                ExUnit.CaptureIO.capture_io(:stderr, fn ->
       -          # UI-92: The reply recs-db gives when a proposal is revised
       +          # UI-92 §2: The reply recs-db gives when a proposal is revised
                  # IO-179: recs-db's answer under --json
                  # IO-182 §0: Exit statuses and streams of recs-db
                  assert CLI.run(["--json", "revise", path], unwritable_after_post(path, revised)) == {0, JSON.encode!(revised) <> "\n" <> words},
       @@ -1926,7 +1926,7 @@ defmodule RecsDb.CLITest do
        
                err =
                  ExUnit.CaptureIO.capture_io(:stderr, fn ->
       -            # UI-123: The reply recs-db gives when a proposal is made
       +            # UI-123 §1: The reply recs-db gives when a proposal is made
                    # IO-179: recs-db's answer under --json
                    # IO-182 §0: Exit statuses and streams of recs-db
                    assert CLI.run(["--json", cmd, path], unwritable_after_post(path, answer, routes)) == {0, JSON.encode!(answer) <> "\n" <> words},
       @@ -1936,7 +1936,7 @@ defmodule RecsDb.CLITest do
                # IO-182 §0: Exit statuses and streams of recs-db
                assert err == "", "--json #{cmd} of a file not written back writes nothing to standard error"
        
       -        # UI-123: The reply recs-db gives when a proposal is made
       +        # UI-123 §1: The reply recs-db gives when a proposal is made
                assert File.read!(path) == File.read!("test/fixtures/#{fixture}"), "the file sent with #{cmd} is as it was"
              end
            end
       @@ -1958,13 +1958,13 @@ defmodule RecsDb.CLITest do
                  ] do
                empty = fake([{{:get, "/projections/#{prefix}"}, {200, []}}, {{:get, "/projections/#{prefix}?proposed=true"}, {200, []}}])
        
       -        # UI-112: The reply that lists a projection's records
       +        # UI-112 §1: The reply that lists a projection's records
                # DD-54: Category
                # IO-182 §0: Exit statuses and streams of recs-db
                assert CLI.run(["projection", prefix], empty) == {0, "No #{words} stands.\n"},
                       "projection #{prefix} finding no record ends 0, saying 'No #{words} stands.'"
        
       -        # UI-112: The reply that lists a projection's records
       +        # UI-112 §2: The reply that lists a projection's records
                # DD-54: Category
                # IO-182 §0: Exit statuses and streams of recs-db
                assert CLI.run(["projection", prefix, "--proposed"], empty) == {0, "No #{words} is proposed.\n"},
       @@ -1988,40 +1988,40 @@ defmodule RecsDb.CLITest do
            end
        
            test "cites ends with status 0 and says the record has no edges, by its name" do
       -      # UI-131: The reply that lists a record's edges
       +      # UI-131 §3: The reply that lists a record's edges
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["cites", "EX-36"], held_with_none()) == {0, "EX-36: Loan has no edges.\n"},
                     "cites EX-36 finding no edge ends 0, saying 'EX-36: Loan has no edges.'"
            end
        
            test "cited-by ends with status 0 and says no standing record has an edge to the record, by its name" do
       -      # UI-132: The reply that lists the records with an edge to a record
       +      # UI-132 §3: The reply that lists the records with an edge to a record
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["cited-by", "EX-36"], held_with_none()) == {0, "No standing record has an edge to EX-36: Loan.\n"},
                     "cited-by EX-36 finding no edge ends 0, saying 'No standing record has an edge to EX-36: Loan.'"
            end
        
            test "uses ends with status 0 and says no standing record uses the record, by its name" do
       -      # UI-132: The reply that lists the records with an edge to a record
       +      # UI-132 §4: The reply that lists the records with an edge to a record
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["uses", "EX-36"], held_with_none()) == {0, "No standing record uses EX-36: Loan.\n"},
                     "uses EX-36 finding no edge ends 0, saying 'No standing record uses EX-36: Loan.'"
            end
        
            test "cited-by and uses with --all end with status 0 and say 'No record' in place of 'No standing record'" do
       -      # UI-132: The reply that lists the records with an edge to a record
       +      # UI-132 §3, §5: The reply that lists the records with an edge to a record
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["cited-by", "EX-36", "--all"], held_with_none()) == {0, "No record has an edge to EX-36: Loan.\n"},
                     "cited-by EX-36 --all finding no edge ends 0, saying 'No record has an edge to EX-36: Loan.'"
        
       -      # UI-132: The reply that lists the records with an edge to a record
       +      # UI-132 §4, §5: The reply that lists the records with an edge to a record
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["uses", "EX-36", "--all"], held_with_none()) == {0, "No record uses EX-36: Loan.\n"},
                     "uses EX-36 --all finding no edge ends 0, saying 'No record uses EX-36: Loan.'"
            end
        
            test "lineage of a record that supersedes nothing and that nothing supersedes ends with status 0 and says so" do
       -      # UI-117: The reply that lists the records a record supersedes and its successors
       +      # UI-117 §2: The reply that lists the records a record supersedes and its successors
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["lineage", "EX-36"], held_with_none()) == {0, "Nothing supersedes it, and it supersedes nothing.\n"},
                     "lineage EX-36 finding no record ends 0, saying 'Nothing supersedes it, and it supersedes nothing.'"
       @@ -2052,7 +2052,7 @@ defmodule RecsDb.CLITest do
                ]
              }
        
       -      # UI-117: The reply that lists the records a record supersedes and its successors
       +      # UI-117 §1: The reply that lists the records a record supersedes and its successors
              assert CLI.run(["lineage", "EX-36"], fake([{{:get, "/records/EX-36"}, {200, @loan}}, {{:get, "/records/EX-36/lineage"}, {200, answer}}])) ==
                       {0, "Superseded by:\n  EX-46: Loan (Superseded)\n  EX-47: Loan (Accepted)\n"},
                     "lineage EX-36 lists 'Superseded by:', then EX-46 then EX-47, and no 'Supersedes:' line"
       @@ -2065,28 +2065,28 @@ defmodule RecsDb.CLITest do
            end
        
            test "ends with status 0 and says no standing record holds any of the words, joined by 'or'" do
       -      # UI-118: The reply that lists the records a search finds
       +      # UI-118 §2: The reply that lists the records a search finds
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["search", "renewl", "overdew"], found_none()) == {0, "No standing record holds renewl or overdew.\n"},
                     "search renewl overdew finding no record ends 0, saying 'No standing record holds renewl or overdew.'"
            end
        
            test "with --all ends with status 0 and says no record holds any of the words" do
       -      # UI-118: The reply that lists the records a search finds
       +      # UI-118 §3: The reply that lists the records a search finds
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["search", "renewl", "overdew", "--all"], found_none()) == {0, "No record holds renewl or overdew.\n"},
                     "search renewl overdew --all finding no record ends 0, saying 'No record holds renewl or overdew.'"
            end
        
            test "for one word ends with status 0 and names the word alone" do
       -      # UI-118: The reply that lists the records a search finds
       +      # UI-118 §2: The reply that lists the records a search finds
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["search", "renewl"], found_none()) == {0, "No standing record holds renewl.\n"},
                     "search renewl finding no record ends 0, saying 'No standing record holds renewl.'"
            end
        
            test "with one argument holding two words names each word, joined by 'or'" do
       -      # UI-118: The reply that lists the records a search finds
       +      # UI-118 §2: The reply that lists the records a search finds
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["search", "renewl overdew"], found_none()) == {0, "No standing record holds renewl or overdew.\n"},
                     "search 'renewl overdew' finding no record ends 0, saying 'No standing record holds renewl or overdew.'"
       @@ -2094,7 +2094,7 @@ defmodule RecsDb.CLITest do
        
            test "names its words alone, no piece that holds no letter or digit" do
              for {all, who} <- [{[], "No standing record"}, {["--all"], "No record"}] do
       -        # UI-118: The reply that lists the records a search finds
       +        # UI-118 §2, §3: The reply that lists the records a search finds
                # BR-248 §4: A search finds each record holding any one of its words, whole
                # IO-182 §0: Exit statuses and streams of recs-db
                assert CLI.run(["search", "renewl", "—", "overdew" | all], fake([], {200, []})) == {0, "#{who} holds renewl or overdew.\n"},
       @@ -2105,7 +2105,7 @@ defmodule RecsDb.CLITest do
            test "for a word holding a byte that is not UTF-8 sends it and names it as given" do
              word = "x" <> <<0xE9>>
        
       -      # UI-118: The reply that lists the records a search finds
       +      # UI-118 §2: The reply that lists the records a search finds
              # BR-248: A search finds each record holding any one of its words, whole
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["search", word], fake([{{:get, "/search?q=x%E9"}, {200, []}}])) == {0, "No standing record holds " <> word <> ".\n"},
       @@ -2140,7 +2140,7 @@ defmodule RecsDb.CLITest do
              for words <- [[""], ["  "], ["", " "], ["  ", ""], ["—", "!!"], ["— !!", "--all"]], flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ ["search" | Enum.map(words, &inspect/1)], " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §4: The reply recs-db gives when it is called wrongly
                # BR-248: A search finds each record holding any one of its words, whole
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ ["search" | words], fake([], {200, []})) == {2, "search needs a word.\n" <> CLI.usage()},
       @@ -2152,7 +2152,7 @@ defmodule RecsDb.CLITest do
            end
        
            test "a byte that is not UTF-8 alone, ends with status 2, saying search needs a word, then the list, without asking the service" do
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §4: The reply recs-db gives when it is called wrongly
              # BR-248: A search finds each record holding any one of its words, whole
              # IO-182 §2: Exit statuses and streams of recs-db
              assert CLI.run(["search", <<0xE9>>], fake([], {200, []})) == {2, "search needs a word.\n" <> CLI.usage()},
       @@ -2166,7 +2166,7 @@ defmodule RecsDb.CLITest do
              for flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ ["search", "--all"], " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ ["search", "--all"], fake([], {200, []})) == {2, "search was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with 'search was given the wrong arguments.', then the list"
       @@ -2387,7 +2387,7 @@ defmodule RecsDb.CLITest do
            end
        
            test "show of a retired record says the reason it was retired on its status line" do
       -      # UI-119: The reply that shows a record
       +      # UI-119 §2: The reply that shows a record
              assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])) ==
                       {0,
                        """
       @@ -2407,7 +2407,7 @@ defmodule RecsDb.CLITest do
                        """},
                     "show EX-9 says 'Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised.', then its text and its three sections"
        
       -      # UI-119: The reply that shows a record
       +      # UI-119 §3: The reply that shows a record
              # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
              refute elem(CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])), 1) =~ "Would be retired by",
                     "show EX-9 gives no 'Would be retired by' line for the accepted EXP-8 that retired it"
       @@ -2433,7 +2433,7 @@ defmodule RecsDb.CLITest do
            end
        
            test "show of a record an open proposal would retire names the proposal, then (Open)" do
       -      # UI-119: The reply that shows a record
       +      # UI-119 §3: The reply that shows a record
              # SG-34: A proposal named in a reply
              assert CLI.run(["show", "EX-4"], fake([{{:get, "/records/EX-4"}, {200, @pub_sub_to_retire}}])) ==
                       {0,
       @@ -2518,7 +2518,7 @@ defmodule RecsDb.CLITest do
            test "show of the identifier a record held before it was renumbered opens with the line that says so, then the same reply" do
              shown = Map.put(@renews_twice_renumbered, "renumbered_from", "EX-20261201-k3v9")
        
       -      # UI-119: The reply that shows a record
       +      # UI-119 §5: The reply that shows a record
              # ADR-193 §Decision: Migrate the records once, in place
              # IO-182 §0: Exit statuses and streams of recs-db
              assert CLI.run(["show", "EX-20261201-k3v9"], fake([{{:get, "/records/EX-20261201-k3v9"}, {200, shown}}])) ==
       @@ -2538,7 +2538,7 @@ defmodule RecsDb.CLITest do
        
            test "cites marks with its status what an edge names that does not stand, and leaves what stands unmarked" do
              for {status, mark} <- [{"Superseded", " (Superseded)"}, {"Retired", " (Retired)"}, {"Proposed", " (Proposed)"}, {"Abandoned", " (Abandoned)"}, {"Accepted", ""}] do
       -        # UI-131: The reply that lists a record's edges
       +        # UI-131 §2: The reply that lists a record's edges
                assert CLI.run(["cites", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}, {{:get, "/records/EX-13/cites"}, {200, due_date_at(status)}}])) ==
                         {0, "1 calls EX-52: Find a loan\n2 cites EX-12 §1: A loan renews twice\n2 uses EX-20: Due date#{mark}\n2 uses EX-36: Loan\n2a uses EX-36: Loan\nuses EX-36: Loan\n"},
                       "cites EX-13, its edge to EX-20 naming a record that is #{status}, lists '2 uses EX-20: Due date#{mark}', and each other line unmarked"
       @@ -2560,7 +2560,7 @@ defmodule RecsDb.CLITest do
                    do: %{"from" => id, "title" => title, "section" => section, "sections" => sections, "rel" => "USES", "status" => status}
        
              for read <- ["cited-by", "uses"] do
       -        # UI-132: The reply that lists the records with an edge to a record
       +        # UI-132 §2: The reply that lists the records with an edge to a record
                assert CLI.run([read, "EX-36", "--all"], fake([{{:get, "/records/EX-36"}, {200, @loan}}, {{:get, "/records/EX-36/#{read}?all=true"}, {200, rows}}])) ==
                         {0, "EX-1: A loan lasts 14 days and renews twice, at 1 (Superseded)\nEX-3: Renew a loan, at 2, cites §1\nEX-9: Back up the loans every night (Retired)\n" <>
                               "EX-13: Renew a loan, at 2, cites §1 (Proposed)\nEX-46: Loan (Abandoned)\nEX-53: The loan screen\n"},
       @@ -2581,7 +2581,7 @@ defmodule RecsDb.CLITest do
              for {args, option} <- calls, flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ args, " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §2: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([], {200, []})) == {2, "#{option} is no option recs-db reads.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{option} is no option recs-db reads.', then the list"
       @@ -2611,7 +2611,7 @@ defmodule RecsDb.CLITest do
              for {args, sentence} <- calls, flags <- [[], ["--json"]] do
                said = Enum.join(["recs-db" | flags ++ Enum.map(args, &inspect/1)], " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §1, §3, §7: The reply recs-db gives when it is called wrongly
                # UC-236 §1b1: Send a proposal
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([], {200, []})) == {2, sentence <> CLI.usage()},
       @@ -2738,7 +2738,7 @@ defmodule RecsDb.CLITest do
              for {args, option} <- calls, flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ args, " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §2: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2, "#{option} is no option recs-db reads.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{option} is no option recs-db reads.', then the list"
       @@ -2767,7 +2767,7 @@ defmodule RecsDb.CLITest do
              for {args, command} <- calls, flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ args, " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2, "#{command} was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{command} was given the wrong arguments.', then the list"
       @@ -2794,8 +2794,8 @@ defmodule RecsDb.CLITest do
              for {option, args, reply, {method, asked}} <- calls, times <- 1..3, options = List.duplicate(option, times), argv <- [args ++ options, options ++ args] do
                said = Enum.join(argv, " ")
        
       -        # UI-112: The reply that lists a projection's records
       -        # UI-118: The reply that lists the records a search finds
       +        # UI-112 §2: The reply that lists a projection's records
       +        # UI-118 §3: The reply that lists the records a search finds
                # UI-124: The reply recs-db gives to a dry run nothing refuses
                # UI-126: The reply recs-db gives when it is called wrongly
                # IO-179: recs-db's answer under --json
       @@ -2823,7 +2823,7 @@ defmodule RecsDb.CLITest do
              ]
        
              for {args, sentence} <- calls do
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §1, §2, §3, §7: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(args, fake([], {200, []})) == {2, sentence <> CLI.usage()},
                       "#{Enum.join(args, " ")} ends 2 with #{inspect(sentence)}, then the list"
       @@ -2882,7 +2882,7 @@ defmodule RecsDb.CLITest do
            defp each_argument_and_option(arguments_and_options), do: ~r/\[[^\]]*\]|--[a-z-]+ [A-Z-]+|[^ ]+/ |> Regex.scan(arguments_and_options) |> List.flatten()
        
            test "are each listed with the command" do
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §7: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
              assert {2, list} = CLI.run([], fake([])), "recs-db with no arguments ends 2"
        
       @@ -2931,7 +2931,7 @@ defmodule RecsDb.CLITest do
                said = Enum.join(args, " ")
        
                # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(args, fake([], {200, []})) == {2, "projection was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with 'projection was given the wrong arguments.', then the list"
       @@ -2948,7 +2948,7 @@ defmodule RecsDb.CLITest do
                said = Enum.join(args, " ")
        
                # UI-131: The reply that lists a record's edges
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(args, held_with_none()) == {2, "cites was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with 'cites was given the wrong arguments.', then the list"
       @@ -2964,7 +2964,7 @@ defmodule RecsDb.CLITest do
              for {args, taken} <- calls(), [name | _] = option <- options, name not in taken, flags <- [[], ["--json"]] do
                said = Enum.join(flags ++ args ++ option, " ")
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args ++ option, fake([@ex4], {200, Map.merge(@term, @dry)})) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{hd(args)} was given the wrong arguments.', then the list"
       @@ -2979,7 +2979,7 @@ defmodule RecsDb.CLITest do
                said = Enum.join(flags ++ ["search", "loan" | limit], " ")
        
                # UI-118: The reply that lists the records a search finds
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ ["search", "loan" | limit], fake([], {200, []})) == {2, "search was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with 'search was given the wrong arguments.', then the list"
       @@ -3005,7 +3005,7 @@ defmodule RecsDb.CLITest do
              for args <- calls, flags <- [[], ["--json"]] do
                said = Enum.map_join(flags ++ args, " ", &inspect/1)
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([])) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{hd(args)} was given the wrong arguments.', then the list"
       @@ -3037,7 +3037,7 @@ defmodule RecsDb.CLITest do
                  flags <- [[], ["--json"]] do
                said = Enum.map_join(flags ++ args, " ", &inspect/1)
        
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([], {500, ""})) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
                       "#{said} ends 2 with '#{hd(args)} was given the wrong arguments.', then the list"
       @@ -3178,12 +3178,10 @@ defmodule RecsDb.CLITest do
                malformed = fake(routes ++ [{{:post, "/changes"}, {400, @malformed}}])
                path = copy(fixture)
        
       -        # UC-236 §var 2: Send a proposal
                # BR-229: A file or object not wholly in its form is refused whole
                # IO-182 §1: Exit statuses and streams of recs-db
                assert {1, reply} = CLI.run(sent.(path), malformed), "#{said} sent without --dry-run and answered 400 ends 1"
        
       -        # UC-236 §var 2: Send a proposal
                # BR-229: A file or object not wholly in its form is refused whole
                # IO-182 §1: Exit statuses and streams of recs-db
                assert CLI.run(dry.(path), malformed) == {1, reply},
       @@ -3222,7 +3220,6 @@ defmodule RecsDb.CLITest do
        
                path = copy(fixture)
        
       -        # UC-236 §var 2: Send a proposal
                # BR-229: A file or object not wholly in its form is refused whole
                # IO-179: recs-db's answer under --json
                # IO-182 §1: Exit statuses and streams of recs-db
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 27a5eac..1aa7e48 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -168,7 +168,7 @@ defmodule RecsDb.MainTest do
              out = RecsDb.TestTmp.path("stdout")
              {errors, status} = run(~s[(ELIXIR) >"#{out}"], ["show"], 1)
        
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §3: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
              assert {status, File.read!(out), errors} == {"2\n", "", "show was given the wrong arguments.\n" <> RecsDb.CLI.usage()},
                     "show with no identifier ends 2, 'show was given the wrong arguments.' then the list on standard error and nothing on standard output"
       @@ -253,7 +253,7 @@ defmodule RecsDb.MainTest do
                    {["é"], "é is no command recs-db reads.\n" <> RecsDb.CLI.usage()},
                    {["propose", "é.org"], "cannot read é.org: no such file or directory\n"}
                  ] do
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §1, §6: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert ended(args, 1) == {"2\n", "", said},
                       "#{Enum.join(args, " ")} ends 2, #{inspect(said)} on standard error and nothing on standard output"
       @@ -268,7 +268,7 @@ defmodule RecsDb.MainTest do
              named = "TRF-7: Print a loan slip when a book is lent"
              made = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{"?lend" => "UC-40", "?slip" => "UI-41"}}
        
       -      # UI-123: The reply recs-db gives when a proposal is made
       +      # UI-123 §1: The reply recs-db gives when a proposal is made
              # IO-182 §0: Exit statuses and streams of recs-db
              assert ended(["propose", path], serve(JSON.encode!(made))) == {"0\n", "#{named} proposed at V\n#{named} was proposed, and #{path} was left as it was\n", ""},
                     "propose of a file recs-db cannot write into ends 0, the line naming TRF-7 and its version then the line naming the file left as it was on standard output and nothing on standard error"
       @@ -278,7 +278,7 @@ defmodule RecsDb.MainTest do
              path = given("lend-a-book")
        
              for service <- ["http://127.0.0.1:1", "http://127.0.0.1:1/"], cmd <- [["proposals"], ["propose", path]], flags <- [[], ["--json"]] do
       -        # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # UC-236 §2c1: Send a proposal
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ cmd, service) == {"3\n", "", "cannot reach the service at #{service}: connection refused\n"},
       @@ -305,7 +305,7 @@ defmodule RecsDb.MainTest do
                  flags <- [[], ["--json"]] do
                service = service.()
        
       -        # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: #{why}\n"},
                       "#{Enum.join(flags ++ ["proposals"], " ")} on #{serving} ends 3, the one line 'cannot reach the service at #{service}: #{why}' on standard error and nothing on standard output"
       @@ -317,7 +317,7 @@ defmodule RecsDb.MainTest do
              dir = RecsDb.TestTmp.dir()
              run = Task.async(fn -> ended(["proposals"], service, dir) end)
        
       -      # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +      # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
              # IO-182 §3: Exit statuses and streams of recs-db
              assert (Task.yield(run, 30_000) || Task.shutdown(run, :brutal_kill)) == {:ok, {"3\n", "", "cannot reach the service at #{service}: invalid argument\n"}},
                     "proposals on #{service} ends 3 before the two minutes a request is given run out, the one line 'cannot reach the service at #{service}: invalid argument' on standard error and nothing on standard output"
       @@ -328,7 +328,7 @@ defmodule RecsDb.MainTest do
                unsecured = serve_bytes("HTTP/1.1 400 Bad Request\r\n\r\n")
                service = "http://127.0.0.1:#{serve_bytes("HTTP/1.1 302 Found\r\nlocation: https://127.0.0.1:#{unsecured}/proposals\r\ncontent-length: 0\r\nconnection: close\r\n\r\n")}"
        
       -        # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +        # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
                # IO-182 §3: Exit statuses and streams of recs-db
                assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{service}: protocol error\n"},
                       "#{Enum.join(flags ++ ["proposals"], " ")} on a server redirecting to an https address ends 3, the one line 'cannot reach the service at #{service}: protocol error' on standard error and nothing on standard output"
       @@ -368,7 +368,7 @@ defmodule RecsDb.MainTest do
                # IO-179: recs-db's answer under --json
                # IO-182 §0: Exit statuses and streams of recs-db
                assert ended == expected, "#{said} ends 0, the answer of the service at port #{named} on standard output and nothing on standard error"
       -        # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +        # BR-260 §1: --service names the service's place for one call of recs-db
                assert_received {:request, ^named}, "#{said} reaches the service at port #{named}"
        
                for other <- others do
       @@ -553,7 +553,7 @@ defmodule RecsDb.MainTest do
                       "show with no identifier ends 2 with its own sentence, the file holding #{inspect(place)}"
        
                # UC-236 §1a1: Send a proposal
       -        # UI-125: The reply recs-db gives when it refuses a file
       +        # BR-229: A file or object not wholly in its form is refused whole
                assert ended(["propose", path], {:place, place}) == {"1\n", "#{path}:6: a record of KIND F is no longer drafted\n", ""},
                       "propose of a file out of its form ends 1 with the line it refuses, the file for the place holding #{inspect(place)}"
              end
       @@ -644,7 +644,7 @@ defmodule RecsDb.MainTest do
              ]
        
              for {{args, said}, ended} <- Enum.zip(calls, each_ended(for({args, _} <- calls, do: {args, 1}), @lc_all_c)) do
       -        # UI-126: The reply recs-db gives when it is called wrongly
       +        # UI-126 §1, §2, §5, §6: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert ended == {"2\n", "", warned <> said},
                       "#{Enum.join(args, " ")} under LC_ALL=C ends 2, #{inspect(said)} on standard error after Elixir's own warning, and nothing on standard output"
       diff --git a/recs_db/test/recs_db/proposal_file_test.exs b/recs_db/test/recs_db/proposal_file_test.exs
       index 5b3abd6..8271814 100644
       --- a/recs_db/test/recs_db/proposal_file_test.exs
       +++ b/recs_db/test/recs_db/proposal_file_test.exs
       @@ -70,7 +70,7 @@ defmodule RecsDb.ProposalFileTest do
        
            p = file("#+TITLE: Print a loan slip\n#+SOURCE_RECORD: ?slip\n\n" <> record)
        
       -    # UI-125: The reply recs-db gives when it refuses a file
       +    # UI-125 §1: The reply recs-db gives when it refuses a file
            # IO-181: The text of an I/O record
            # BR-229: A file or object not wholly in its form is refused whole
            assert ProposalFile.read(p) ==
       @@ -81,7 +81,7 @@ defmodule RecsDb.ProposalFileTest do
        
            r = file("#+REVISES: TRF-7\n\n" <> record)
        
       -    # UI-125: The reply recs-db gives when it refuses a file
       +    # UI-125 §1: The reply recs-db gives when it refuses a file
            # IO-181: The text of an I/O record
            # BR-229: A file or object not wholly in its form is refused whole
            assert ProposalFile.read_revision(r) ==
       diff --git a/recs_db/test/recs_db/record_in_file_test.exs b/recs_db/test/recs_db/record_in_file_test.exs
       index 26c6902..ba0bcae 100644
       --- a/recs_db/test/recs_db/record_in_file_test.exs
       +++ b/recs_db/test/recs_db/record_in_file_test.exs
       @@ -324,7 +324,7 @@ defmodule RecsDb.RecordInFileTest do
              "* ?slip Loan slip\n:PROPERTIES:\n:KIND: IO\n:END:\nD.\n\nFormat: F.\n\nEach rule:\n" <>
                "- due [[EX-3 §2]] [[EX-37][ ]]: the day.\n- due]: the day.\n\nExample:\n\n    z\n\nz.\n"
        
       -    # UI-125: The reply recs-db gives when it refuses a file
       +    # UI-125 §1: The reply recs-db gives when it refuses a file
            # IO-181: The text of an I/O record
            # BR-229: A file or object not wholly in its form is refused whole
            assert refused(text) ==
       diff --git a/recs_db/test/recs_db/record_text_test.exs b/recs_db/test/recs_db/record_text_test.exs
       index 57649c6..8381d18 100644
       --- a/recs_db/test/recs_db/record_text_test.exs
       +++ b/recs_db/test/recs_db/record_text_test.exs
       @@ -575,7 +575,7 @@ defmodule RecsDb.RecordTextTest do
                {entries, at} <- [{[entry], 5}, {["- x: y.", entry], 6}] do
              refused = if match?([_], sentences), do: hd(sentences), else: sentences
              # IO-181: The text of an I/O record
       -      # UI-125: The reply recs-db gives when it refuses a file
       +      # UI-125 §1: The reply recs-db gives when it refuses a file
              # BR-229: A file or object not wholly in its form is refused whole
              assert form("IO", io_list("rule", entries)) == {:error, at, refused},
                     "#{inspect(entry)} is refused at line #{at}, saying #{inspect(sentences)}, each once"
2. Show that comments alone changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Elixir's own reader says which lines of each file, at HEAD and as it is now, hold a comment and nothing else; with those lines put aside, the rest is compared as text. As 3 comments go, the lines after them move, so the lines' numbers are not compared:

       elixir -e '
         {files, 0} = System.cmd("git", ~w(diff --name-only HEAD))

         read = fn text ->
           {_, comments} = Code.string_to_quoted_with_comments!(text)
           said = Map.new(comments, &{&1.line, &1.text})
           numbered = text |> String.split("\n") |> Enum.with_index(1)
           {for({line, n} <- numbered, String.trim(line) != said[n], do: line), length(comments)}
         end

         for f <- String.split(files, "\n", trim: true) do
           {before, 0} = System.cmd("git", ["show", "HEAD:" <> f])
           {{rest, n}, {rest_now, n_now}} = {read.(before), read.(File.read!(f))}
           IO.puts("#{Path.basename(f)}: #{if rest == rest_now, do: "the same but for its comments", else: "MORE CHANGED"}, #{n} comments before, #{n_now} after")
         end'

   It gives "the same but for its comments" of each of 5 files, with these comments before and after: cli_test.exs 625 and 622, main_test.exs 96 and 96, proposal_file_test.exs 26 and 26, record_in_file_test.exs 32 and 32, record_text_test.exs 131 and 131. `git diff --shortstat` gives 5 files changed, 96 insertions(+), 99 deletions(-), and `git diff --check` gives nothing.
3. Show that each new citation is the record's own name and holds sections the record has, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. It only reads, from the service at 127.0.0.1:4790, so it is not run in a network of its own:

       cited() (
         root=$PWD
         cd /home/stag/src/workbench/recs-files-relatedb/recs_db || exit
         git -C "$root" diff -U0 HEAD | sed -nE 's/^\+ *# //p' | sort | uniq -c | while read -r n c; do
           said=right
           id=${c%%[ :]*}
           shown=$(./recs-db show "$id")
           sed -n 1p <<<"$shown" | grep -qxF "$id: ${c#*: }" || said=WRONG
           sed -n 2p <<<"$shown" | grep -q '^Accepted since ' || said=WRONG
           for k in $(sed -E 's/^[^ :]+([^:]*):.*/\1/; s/[§,]//g' <<<"$c"); do grep -qE "^($k\.|Section $k:) " <<<"$shown" || said=WRONG; done
           echo "$n $said: $c"
         done
       )
       cited

   It gives 43 lines, each "right", whose numbers add up to 96: 12 of `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`, 11 of `UI-126 §3: The reply recs-db gives when it is called wrongly` and 9 of `UI-123 §1: The reply recs-db gives when a proposal is made` among them. `git diff -U0 HEAD | grep -c '^- .*# UC-236 §var 2: '` gives 3, the comments that go.
4. Run the suite of recs_db after the last change, for `BR-241: Work is reported done only on checks run after its last change`. First see that `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Then, from recs_db/, `own_network mix test`, about half a minute: 416 tests, 0 failures. The service is not touched, so its suite is not run. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
5. `git status --short` names the 5 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 5 files changed, 96 insertions(+), 99 deletions(-), with this message above the attribution lines your session gives you:

       recs_db: each comment of the tests leads to what carries its claim

       94 comments cite the section that carries the claim, where they cited
       the whole record, 2 cite the business rule it rests on in place of a
       reply, and 3 go, the business rule under each carrying the claim alone.
       No line but a comment changes.

       ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else
