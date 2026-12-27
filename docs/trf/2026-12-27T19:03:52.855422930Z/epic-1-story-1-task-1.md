---
carried-out: f566c156a9c6da2f891abeea1f9d2dd428abf28c
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. Bring the branch up to congruence: `git merge --no-edit origin/congruence`. `block 1 >$P/ready.sh; bash $P/ready.sh` says "so"; where it does not, stop. Then the tools, with the Lean 4.37.1 that is on this machine already: `first 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives, in a network, a home and stores of its own.

       if [ -n "$(git grep -l 'UI-162' -- service)" ]; then echo "so: check compile is here"; else echo "not so: trf-2026-12-27-newer-lean is not merged"; fi

2. The tests, for `IO-213: A time given to recs-db`, `UI-169 §3: The reply recs-db gives when it is called wrongly` and `UI-173 §3: The reply recs-db gives when asked for a proposal`: `block 2 >$P/tests.patch; git apply -C1 $P/tests.patch`.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 5bceac86..929526ff 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1845,7 +1845,12 @@ defmodule RecsDb.CLITest do
                                "edge_sections" => ["4"], "successor" => "EX-13", "successor_title" => "Renew a loan", "sections" => ["5"], "ordered" => true}]}
        
            {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
       -    assert out == "TRF-14: Renew a loan\nOpen\nMoves:\n  EX-5: Return a book cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n"
       +    assert out == "TRF-14: Renew a loan\nOpen\nMoves:\n  EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n"
       +
       +    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, put_in(p, ["moves", Access.at(0), "from"], nil)}}]))
       +    # UI-173 §3: The reply recs-db gives when asked for a proposal
       +    assert out == "TRF-14: Renew a loan\nOpen\nMoves:\n  EX-5: Return a book cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n",
       +           "an edge the whole record holds is given with no section"
          end
        
          test "proposal --file writes the review file and prints its path" do
       @@ -3170,14 +3175,14 @@ defmodule RecsDb.CLITest do
                    {"context", ["USE-CASE", "[--as-of STAMP]"]},
                    {"since", ["VERSION", "[--as-of VERSION]"]},
                    {"proposals", []},
       -            {"proposal", ["TRF-N", "--file PATH"]},
       +            {"proposal", ["TRF-N", "[--file PATH]"]},
                    {"read", ["CYPHER"]},
                    {"propose", ["FILE", "[--dry-run]"]},
                    {"supersede", ["FILE", "[--dry-run]"]},
                    {"revise", ["FILE", "[--dry-run]"]},
                    {"accept", ["TRF-N"]},
                    {"abandon", ["TRF-N"]},
       -            {"retire", ["ID", "--reason SENTENCE", "--title TITLE"]},
       +            {"retire", ["ID", "[--reason SENTENCE]", "[--title TITLE]"]},
                    {"check form", ["FILE"]},
                    {"check citations", ["[--as-of STAMP]"]}
                  ] do
       @@ -3306,6 +3311,8 @@ defmodule RecsDb.CLITest do
                "", "garbage", " 2026-12-03T09:58:01Z", "2026-12-03T24:00:00Z", "2026-12-03T09:60:00Z", "2026-12-03T09:58:61Z",
                "2026-13-03T09:58:01Z", "2026-02-29T09:58:01Z", "2026-02-29", "20260229", "2026-12-03T09:58:01.Z", "2026-12-03T09:58:01,2Z",
                "2026-1", "2026-25", "20261", "202613", "2026-400", "2026-W60", "2026-12-03T10:00+25:00",
       +        "2026-12", "2026", "2026-12-3", "20261203", "2026-W49", "2026-W49-4", "2026-337", "2026-12-03T09", "2026-12-03T9:58", "2026-12-03T09:58+01",
       +        "2026-12-03T09:58+0100", "2026-12-03+01:00", "2026-12-03Z", "20261203T0958", "2026-12-03T09:58:01.2041173509Z", "2026-12-03T09:58:60Z", "2026-12-03  09:58", "2026-12-03\n",
                "2026-366", "2026366", "2026-000", "2026-366T10:00Z", "2025-W53", "2025-W53-1", "2025W531", "2026-W00-1", "2026-W0"
              ]
        
       @@ -3314,6 +3321,7 @@ defmodule RecsDb.CLITest do
                  flags <- [[], ["--json"]] do
                said = Enum.map_join(flags ++ args, " ", &inspect/1)
        
       +        # IO-213 §day, §clock, §offset: A time given to recs-db
                # UI-126 §3: The reply recs-db gives when it is called wrongly
                # IO-182 §2: Exit statuses and streams of recs-db
                assert CLI.run(flags ++ args, fake([], {500, ""})) == {2, "#{hd(args)} was given the wrong arguments.\n" <> CLI.usage()},
       @@ -3324,48 +3332,29 @@ defmodule RecsDb.CLITest do
              end
            end
        
       -    test "given a version that is a time, in each form the service reads, send it to the service as it was given" do
       +    test "given a version that is a time, in each form a time given has, send it to the service, T and Z in capitals" do
              times = [
                {@version, @asked_version},
                {"2026-12-03T09:58:01.2Z", "2026-12-03T09%3A58%3A01.2Z"},
                {"2026-12-03T09:58:01Z", "2026-12-03T09%3A58%3A01Z"},
       -        {"2026-12-03T09:58:01.2041173509Z", "2026-12-03T09%3A58%3A01.2041173509Z"},
                {"2026-12-03T09:58:01+01:00", "2026-12-03T09%3A58%3A01%2B01%3A00"},
                {"2026-12-03T09:58:01.204117350-05:30", "2026-12-03T09%3A58%3A01.204117350-05%3A30"},
                {"2026-12-03T09:58:01-00:00", "2026-12-03T09%3A58%3A01-00%3A00"},
                {"2024-02-29T00:00:00Z", "2024-02-29T00%3A00%3A00Z"},
                {"2026-12-03", "2026-12-03"},
                {"2024-02-29", "2024-02-29"},
       -        {"2026-12-3", "2026-12-3"},
       -        {"20261203", "20261203"},
       -        {"2026", "2026"},
       -        {"2026-W49", "2026-W49"},
       -        {"2026-W49-4", "2026-W49-4"},
       -        {"2026-337", "2026-337"},
       -        {"2026-365", "2026-365"},
       -        {"2024-366", "2024-366"},
       -        {"2024366", "2024366"},
       -        {"2026-W53-7", "2026-W53-7"},
       -        {"2026W531", "2026W531"},
       -        {"2026-W5", "2026-W5"},
                {"2026-12-03T09:58:01", "2026-12-03T09%3A58%3A01"},
                {"2026-12-03T09:58:01.2", "2026-12-03T09%3A58%3A01.2"},
                {"2026-12-03T09:58Z", "2026-12-03T09%3A58Z"},
                {"2026-12-03T09:58", "2026-12-03T09%3A58"},
       -        {"2026-12-03T9:58", "2026-12-03T9%3A58"},
       -        {"2026-12-03T09", "2026-12-03T09"},
                {"2026-12-03 09:58:01Z", "2026-12-03+09%3A58%3A01Z"},
                {"2026-12-03 09:58", "2026-12-03+09%3A58"},
       -        {"2026-12-03T09:58:01+0100", "2026-12-03T09%3A58%3A01%2B0100"},
       -        {"2026-12-03T09:58:01+01", "2026-12-03T09%3A58%3A01%2B01"},
       -        {"2026-12-03T09:58:01+1:00", "2026-12-03T09%3A58%3A01%2B1%3A00"},
       -        {"2026-12-03+01:00", "2026-12-03%2B01%3A00"},
       -        {"20261203T095801Z", "20261203T095801Z"},
       -        {"20261203T0958", "20261203T0958"}
       +        {"2026-12-03T09:58+01:00", "2026-12-03T09%3A58%2B01%3A00"},
       +        {"2026-12-03t09:58z", "2026-12-03T09%3A58Z"}
              ]
        
              for {time, asked} <- times,
       -          {args, query} <- [{["since", time], "since=#{asked}"} | Enum.map(taking_as_of(), &{&1 ++ ["--as-of", time], "as_of=#{asked}"})] do
       +          {args, query} <- [{["since", time], "since=#{asked}"} | for([command | _] = args when command != "read" <- taking_as_of(), do: {args ++ ["--as-of", time], "as_of=#{asked}"})] do
                said = Enum.join(["--json" | args], " ")
        
                # UI-126: The reply recs-db gives when it is called wrongly
       @@ -3374,7 +3363,7 @@ defmodule RecsDb.CLITest do
                # UI-126: The reply recs-db gives when it is called wrongly
                assert [_ | _] = asked_for = paths_asked(), "#{said} asks the service"
                # UI-126: The reply recs-db gives when it is called wrongly
       -        assert Enum.all?(asked_for, &(query in String.split(&1, ["?", "&"]))), "#{said} sends #{query}, the time as it was given, where it asked for #{inspect(asked_for)}"
       +        assert Enum.all?(asked_for, &(query in String.split(&1, ["?", "&"]))), "#{said} sends #{query}, the time given, where it asked for #{inspect(asked_for)}"
              end
            end
        

3. See them fail, for `BR-242: Code is written only after a failing test of it`: `block 3 >$P/run.sh; bash $P/run.sh` gives "4 failures" of 443, those that the tests changed.

       (. $P/env.sh; cd recs_db && MIX_ENV=test own_network mix test >$P/out/run 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run)

4. The code, for `IO-213 §day, §clock, §offset: A time given to recs-db`, `UI-169: The reply recs-db gives when it is called wrongly`, which has each option of the list in square brackets, and `UI-173 §3: The reply recs-db gives when asked for a proposal`; the replies of UI-166 and UI-170 are as recs-db gives them already, and gain their citation: `block 4 >$P/code.patch; git apply -C1 $P/code.patch`. Then `bash $P/run.sh` gives "443 tests, 0 failures"; the number of tests is higher where a merge brought more.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index dbe206ab..ad08cb51 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -17,9 +17,9 @@ defmodule RecsDb.CLI do
            since VERSION [--as-of VERSION]
                                each record standing at one version and not the other
            proposals           the open proposals
       -    proposal TRF-N      a proposal, its records and retirements by name
       -    proposal TRF-N --file PATH
       -                        writes the proposal, each record's text, to PATH
       +    proposal TRF-N [--file PATH]
       +                        a proposal, its records and retirements by name; with
       +                        --file, each record's text too, written to PATH
            read CYPHER
          write (one record change each):
            propose FILE [--dry-run]
       @@ -29,7 +29,8 @@ defmodule RecsDb.CLI do
            revise FILE [--dry-run]
                                a revision file
            accept TRF-N | abandon TRF-N
       -    retire ID --reason SENTENCE --title TITLE
       +    retire ID [--reason SENTENCE] [--title TITLE]
       +                        proposes to retire a record; it needs both
          check:
            check form FILE     the proposal file propose would send, as a dry run
            check citations [--as-of STAMP]
       @@ -110,6 +111,7 @@ defmodule RecsDb.CLI do
        
          # UI-126: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
       +  defp given({:as_of, version}), do: {:as_of, String.upcase(version)}
          defp given({option, value}), do: {option, @option_types[option] == :count or value}
        
          defp answering(http) do
       @@ -164,22 +166,16 @@ defmodule RecsDb.CLI do
          defp versions(["since", version]), do: [version]
          defp versions(_args), do: []
        
       +  # IO-213 §day, §clock, §offset: A time given to recs-db
          # UI-126 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
       -  # docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org: Relate's datetime reads a date alone and a time without seconds or offset, and refuses a day that does not exist
          defp version?(given) do
       -    given =~ ~r/\A(?!\d{4}-\d\z)\d{4}(-?(0[1-9]|1[0-2]|[0-2]\d\d|3[0-5]\d|36[0-6]|W(([0-4]\d|5[0-3])(-?\d)?|\d(-\d)?))|-\d\d?-\d\d?|\d{4})?([T ]([01]?\d|2[0-3])(:?[0-5]\d(:?[0-5]\d(\.\d+)?)?)?)?(Z|[+-](0\d|1[0-8])(:?\d\d)?|[+-]\d(:\d\d)?)?\z/ and
       -      case Regex.run(~r/\A(\d{4})(?|-(\d\d?)-(\d\d?)|(\d\d)(\d\d)|-?(\d{3})(?!\d)|-?(W)(\d\d?))/, given, capture: :all_but_first) do
       -        nil -> true
       -        [year, "W", week] -> String.to_integer(week) in 1..weeks(String.to_integer(year))
       -        [year, day] -> String.to_integer(day) in 1..if(Calendar.ISO.leap_year?(String.to_integer(year)), do: 366, else: 365)
       -        day -> apply(Calendar.ISO, :valid_date?, Enum.map(day, &String.to_integer/1))
       -      end
       +    case Regex.run(~r/\A(\d{4})-(\d\d)-(\d\d)(?:[Tt ](?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d(?:\.\d{1,9})?)?(?:[Zz]|[+-](?:[01]\d|2[0-3]):[0-5]\d)?)?\z/, given, capture: :all_but_first) do
       +      nil -> false
       +      day -> apply(Calendar.ISO, :valid_date?, Enum.map(day, &String.to_integer/1))
       +    end
          end
        
       -  # docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org: It refuses a day of the year, or a week, that the year does not have
       -  defp weeks(year), do: {year, 12, 28} |> :calendar.iso_week_number() |> elem(1)
       -
          defp options(["check", check | _]), do: Map.get(@options, "check #{check}", [])
          defp options([cmd | _]), do: Map.get(@options, cmd, [])
          defp options([]), do: []
       @@ -288,6 +284,7 @@ defmodule RecsDb.CLI do
        
          # UC-289 §5, §6: Agree to a proposal
          # UC-277 §2: Abandon a proposal
       +  # UI-166: The reply recs-db gives when a proposal is accepted or abandoned
          # IO-192: An agreement or an abandonment as sent to the service
          # ADR-185 §Consequences: Send each record change as its smallest unique representation
          defp command([move, trf], f, http) when move in ~w(accept abandon) do
       @@ -383,7 +380,7 @@ defmodule RecsDb.CLI do
        
          # UC-219 §3: Bring the reification up to the standing records
          defp command(["since", version], f, http) do
       -    q = [{"since", version}] ++ if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])
       +    q = [{"since", String.upcase(version)}] ++ if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])
        
            case http.(:get, path("/since", q), nil) do
              {:ok, status, answer} when status in [200, 422] and is_map_key(f, :json) ->
       @@ -667,14 +664,17 @@ defmodule RecsDb.CLI do
          defp status_note(nil), do: ""
          defp status_note(status), do: " (#{status})"
        
       +  # UI-173 §3: The reply recs-db gives when asked for a proposal
          # SG-31: A record name in a reply recs-db gives
          defp moved(m) do
       +    at = if m["from"], do: ", at #{m["from"]},", else: ""
            rel = m["rel"] |> String.downcase() |> String.replace("_", " ")
        
       -    name(m["record"], m["title"]) <> " " <> rel <> " " <> m["to"] <> sections(m["edge_sections"]) <> ": " <> m["to_title"] <>
       +    name(m["record"], m["title"]) <> at <> " " <> rel <> " " <> m["to"] <> sections(m["edge_sections"]) <> ": " <> m["to_title"] <>
              ", which moves to " <> m["successor"] <> sections(m["sections"]) <> ": " <> m["successor_title"]
          end
        
       +  # UI-173: The reply recs-db gives when asked for a proposal
          # SG-31: A record name in a reply recs-db gives
          # SG-34: A proposal named in a reply
          defp proposal(p) do
       @@ -776,6 +776,7 @@ defmodule RecsDb.CLI do
            if out == [], do: "Nothing supersedes it, and it supersedes nothing.\n", else: Enum.join(out, "\n") <> "\n"
          end
        
       +  # UI-179: The reply that shows a use case and the records it has edges to
          defp context(c) do
            r = c["record"]
            own = for t <- c["cited"], do: %{"to" => t["id"], "title" => t["title"]}
       @@ -851,6 +852,7 @@ defmodule RecsDb.CLI do
        
          defp title(id, http), do: lookup(http).(id)
        
       +  # UI-170 §8: The reply recs-db gives when the service refuses a record change
          defp malformed(problems) do
            "The change is malformed:\n" <> Enum.map_join(problems, "", &"  #{&1["at"]}: #{&1["problem"]}\n")
          end

5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- 'recs_db/lib/recs_db/cli.ex' 'recs_db/test/recs_db/cli_test.exs'
       git commit -q -m "recs-db: a time given is a day, or a day and a time of day, and a proposal says where a moved edge is (IO-213, UI-173, UI-169)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- 'recs_db/lib/recs_db/cli.ex' 'recs_db/test/recs_db/cli_test.exs'
