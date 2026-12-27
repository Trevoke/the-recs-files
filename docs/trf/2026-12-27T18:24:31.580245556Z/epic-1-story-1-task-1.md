---
carried-out: 011088d3eea8ee69586f98e467ad9e40ca618f1e
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the test, for `UI-126 §3: The reply recs-db gives when it is called wrongly` and `IO-182 §2: Exit statuses and streams of recs-db`, and see it fail: `block 1 >$P/test.patch; git apply $P/test.patch; (cd recs_db && mix test)` gives one failure, of a version that is no time.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index a9eae003..26342bcb 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -3220,7 +3220,8 @@ defmodule RecsDb.CLITest do
              no_times = [
                "", "garbage", " 2026-12-03T09:58:01Z", "2026-12-03T24:00:00Z", "2026-12-03T09:60:00Z", "2026-12-03T09:58:61Z",
                "2026-13-03T09:58:01Z", "2026-02-29T09:58:01Z", "2026-02-29", "20260229", "2026-12-03T09:58:01.Z", "2026-12-03T09:58:01,2Z",
       -        "2026-1", "2026-25", "20261", "202613", "2026-400", "2026-W60", "2026-12-03T10:00+25:00"
       +        "2026-1", "2026-25", "20261", "202613", "2026-400", "2026-W60", "2026-12-03T10:00+25:00",
       +        "2026-366", "2026366", "2026-000", "2026-366T10:00Z", "2025-W53", "2025-W53-1", "2025W531", "2026-W00-1", "2026-W0"
              ]
        
              for no_time <- no_times,
       @@ -3256,6 +3257,12 @@ defmodule RecsDb.CLITest do
                {"2026-W49", "2026-W49"},
                {"2026-W49-4", "2026-W49-4"},
                {"2026-337", "2026-337"},
       +        {"2026-365", "2026-365"},
       +        {"2024-366", "2024-366"},
       +        {"2024366", "2024366"},
       +        {"2026-W53-7", "2026-W53-7"},
       +        {"2026W531", "2026W531"},
       +        {"2026-W5", "2026-W5"},
                {"2026-12-03T09:58:01", "2026-12-03T09%3A58%3A01"},
                {"2026-12-03T09:58:01.2", "2026-12-03T09%3A58%3A01.2"},
                {"2026-12-03T09:58Z", "2026-12-03T09%3A58Z"},

2. Mend it, for the same: `block 2 >$P/mend.patch; git apply $P/mend.patch; (cd recs_db && mix test)` gives no failure.

       diff --git a/docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org b/docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org
       index 1b55ee28..f868590f 100644
       --- a/docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org
       +++ b/docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org
       @@ -48,3 +48,27 @@ done
        '2026-12-16T24:00:00Z' -> refused
        '2026-12-16T09:60:00Z' -> refused
        #+end_example
       +
       +* It refuses a day of the year, or a week, that the year does not have
       +
       +A run of the same command line on 2026-12-27: 2026 has 365 days, 2025 has 52
       +weeks, and 2020, 2024 and 2026 have the last day or week asked for here. No
       +year has a day or a week 0.
       +
       +#+begin_src sh
       +for t in 2026-365 2026-366 2024-366 2026-000 2020-W53 2025-W53 2026-W53-7 2026-W00-1; do
       +  read=$($R --csv --noheader --param "t=\"$t\"" 'RETURN toString(datetime($t)) AS t' 2>/dev/null </dev/null) || read=refused
       +  echo "'$t' -> $read"
       +done
       +#+end_src
       +
       +#+begin_example
       +'2026-365' -> 2026-12-31T00:00:00Z
       +'2026-366' -> refused
       +'2024-366' -> 2024-12-31T00:00:00Z
       +'2026-000' -> refused
       +'2020-W53' -> 2020-12-28T00:00:00Z
       +'2025-W53' -> refused
       +'2026-W53-7' -> 2027-01-03T00:00:00Z
       +'2026-W00-1' -> refused
       +#+end_example
       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index e36dd6e6..3d7a93f6 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -166,12 +166,17 @@ defmodule RecsDb.CLI do
          # docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org: Relate's datetime reads a date alone and a time without seconds or offset, and refuses a day that does not exist
          defp version?(given) do
            given =~ ~r/\A(?!\d{4}-\d\z)\d{4}(-?(0[1-9]|1[0-2]|[0-2]\d\d|3[0-5]\d|36[0-6]|W(([0-4]\d|5[0-3])(-?\d)?|\d(-\d)?))|-\d\d?-\d\d?|\d{4})?([T ]([01]?\d|2[0-3])(:?[0-5]\d(:?[0-5]\d(\.\d+)?)?)?)?(Z|[+-](0\d|1[0-8])(:?\d\d)?|[+-]\d(:\d\d)?)?\z/ and
       -      case Regex.run(~r/\A(\d{4})(?|-(\d\d?)-(\d\d?)|(\d\d)(\d\d))/, given, capture: :all_but_first) do
       +      case Regex.run(~r/\A(\d{4})(?|-(\d\d?)-(\d\d?)|(\d\d)(\d\d)|-?(\d{3})(?!\d)|-?(W)(\d\d?))/, given, capture: :all_but_first) do
                nil -> true
       +        [year, "W", week] -> String.to_integer(week) in 1..weeks(String.to_integer(year))
       +        [year, day] -> String.to_integer(day) in 1..if(Calendar.ISO.leap_year?(String.to_integer(year)), do: 366, else: 365)
                day -> apply(Calendar.ISO, :valid_date?, Enum.map(day, &String.to_integer/1))
              end
          end
        
       +  # docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org: It refuses a day of the year, or a week, that the year does not have
       +  defp weeks(year), do: {year, 12, 28} |> :calendar.iso_week_number() |> elem(1)
       +
          defp options(["check", check | _]), do: Map.get(@options, "check #{check}", [])
          defp options([cmd | _]), do: Map.get(@options, cmd, [])
          defp options([]), do: []

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add recs_db/lib/recs_db/cli.ex recs_db/test/recs_db/cli_test.exs docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org
       git commit -q -m "recs-db: a day of the year, or a week, that its year does not have is no version (UI-126)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
