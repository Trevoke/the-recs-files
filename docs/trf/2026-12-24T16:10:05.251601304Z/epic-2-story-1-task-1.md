---
carried-out: 4675fbe5bb1daba81bcdbbb5b4ccae0d75e5ea15
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-1-task-1.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }

1. Change the 24 comments of epic-2-story-1.md's task 1, one line for one line, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`; from inferences 149, 150, 157 and 159. No test is new and none changes, as no behaviour does.
   - 22 cite the section that carries the claim in place of the whole record: 20 in recs_db/lib/recs_db/cli.ex, 1 in record_text.ex beside it, and 1 in service/lib/recs_service/start.ex. In start.ex the comment above start_link cites `UI-143 §4: The reply the service gives when a start fails`, as start_link says "it was stopped first"; the one above fail, through which every other cause goes, stays whole.
   - 2 in service/priv/rules/ cite the heading of an entry of docs/knowledge-base/ by its file, as the other comments that cite one do.

   `git apply` takes the difference once the 7 spaces before each line are gone:

       sed -n '/^       diff --git/,/^2\. /p' $plan | sed -n 's/^       //p' | git apply

   The difference:

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index c1c17b6..b1d03b2 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -90,7 +90,7 @@ defmodule RecsDb.CLI do
            unread = Enum.find(invalid, fn {option, _} -> option not in @option_names end)
        
            cond do
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §2: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
              unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}
              invalid != [] or not takes?(args, Keyword.keys(flags)) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
       @@ -125,16 +125,16 @@ defmodule RecsDb.CLI do
          end
        
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       -  # UI-126: The reply recs-db gives when it is called wrongly
       +  # UI-126 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp takes?(args, options), do: options -- [:json, :service | options(args)] == [] and [:proposed, :as_of] -- options != []
        
       -  # UI-126: The reply recs-db gives when it is called wrongly
       +  # UI-126 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp json_holds?([cmd | args], values) when cmd in ~w(read accept abandon retire), do: Enum.all?(args ++ values, &(not is_binary(&1) or String.valid?(&1)))
          defp json_holds?(_args, _values), do: true
        
       -  # UI-126: The reply recs-db gives when it is called wrongly
       +  # UI-126 §3: The reply recs-db gives when it is called wrongly
          # UI-118: The reply that lists the records a search finds
          # IO-182 §2: Exit statuses and streams of recs-db
          defp of_their_kind?(args, flags) do
       @@ -142,7 +142,7 @@ defmodule RecsDb.CLI do
              Keyword.get(flags, :limit, 1) >= 1
          end
        
       -  # UI-126: The reply recs-db gives when it is called wrongly
       +  # UI-126 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp identifier?([cmd, ""]) when cmd in ~w(show uses cites cited-by lineage context proposal accept abandon retire), do: false
          defp identifier?(_args), do: true
       @@ -150,7 +150,7 @@ defmodule RecsDb.CLI do
          defp versions(["since", version]), do: [version]
          defp versions(_args), do: []
        
       -  # UI-126: The reply recs-db gives when it is called wrongly
       +  # UI-126 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          # docs/knowledge-base/relates-datetime-reads-a-date-alone-and-a-time-without-seconds-or-offset-and-refuses-a-day-that-does-not-exist.org: Relate's datetime reads a date alone and a time without seconds or offset, and refuses a day that does not exist
          defp version?(given) do
       @@ -169,7 +169,7 @@ defmodule RecsDb.CLI do
        
          defp command(["search" | given], f, http) when given != [] do
            if words(given) == [] do
       -      # UI-126: The reply recs-db gives when it is called wrongly
       +      # UI-126 §4: The reply recs-db gives when it is called wrongly
              # IO-182 §2: Exit statuses and streams of recs-db
              {2, "search needs a word.\n" <> @usage}
            else
       @@ -197,7 +197,7 @@ defmodule RecsDb.CLI do
          defp command(["cites", id], f, http) do
            held(http, id, f, fn held ->
              render = fn
       -        # UI-131: The reply that lists a record's edges
       +        # UI-131 §3: The reply that lists a record's edges
                [] -> held_name(held) <> " has no edges.\n"
                rows -> lines(rows, fn r -> cited(r) end)
              end
       @@ -343,7 +343,7 @@ defmodule RecsDb.CLI do
        
          defp command(args, _f, _http), do: called_wrongly(args)
        
       -  # UI-126: The reply recs-db gives when it is called wrongly
       +  # UI-126 §1, §3, §7: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp called_wrongly([cmd | _]) when cmd in @commands, do: {2, "#{cmd} was given the wrong arguments.\n" <> @usage}
          defp called_wrongly([cmd | _]), do: {2, "#{cmd} is no command recs-db reads.\n" <> @usage}
       @@ -413,8 +413,8 @@ defmodule RecsDb.CLI do
        
                case done.(answer) do
                  :ok -> {0, out}
       -          # UI-123: The reply recs-db gives when a proposal is made
       -          # UI-92: The reply recs-db gives when a proposal is revised
       +          # UI-123 §1: The reply recs-db gives when a proposal is made
       +          # UI-92 §2: The reply recs-db gives when a proposal is revised
                  # IO-179: recs-db's answer under --json
                  # IO-182 §0: Exit statuses and streams of recs-db
                  {:error, message} -> {0, out <> message <> "\n"}
       @@ -455,9 +455,9 @@ defmodule RecsDb.CLI do
          defp category(prefix), do: Map.fetch!(@categories, prefix)
        
          # IO-182 §1: Exit statuses and streams of recs-db
       -  # UI-131: The reply that lists a record's edges
       -  # UI-132: The reply that lists the records with an edge to a record
       -  # UI-117: The reply that lists the records a record supersedes and its successors
       +  # UI-131 §4: The reply that lists a record's edges
       +  # UI-132 §6: The reply that lists the records with an edge to a record
       +  # UI-117 §3: The reply that lists the records a record supersedes and its successors
          defp held(http, id, f, list) do
            case http.(:get, path("/records/#{seg(id)}", if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])), nil) do
              {:ok, 200, held} -> list.(held)
       @@ -467,7 +467,7 @@ defmodule RecsDb.CLI do
        
          defp held_name(%{"record" => r}), do: name(r["id"], r["title"])
        
       -  # UI-132: The reply that lists the records with an edge to a record
       +  # UI-132 §3, §4, §5: The reply that lists the records with an edge to a record
          defp no_edge_to(read, f, held) do
            who = if f[:all], do: "No record", else: "No standing record"
            edge = if read == "uses", do: "uses", else: "has an edge to"
       @@ -477,7 +477,7 @@ defmodule RecsDb.CLI do
          # BR-248: A search finds each record holding any one of its words, whole
          defp words(given), do: given |> Enum.flat_map(&String.split/1) |> Enum.filter(&String.match?(String.replace_invalid(&1), ~r/[\p{L}\p{N}]/u))
        
       -  # UI-118: The reply that lists the records a search finds
       +  # UI-118 §2, §3: The reply that lists the records a search finds
          defp holds_none(words, f) do
            who = if f[:all], do: "No record", else: "No standing record"
            "#{who} holds #{Enum.join(words, " or ")}.\n"
       @@ -501,14 +501,14 @@ defmodule RecsDb.CLI do
          # IO-182 §3: Exit statuses and streams of recs-db
          defp failed({:fails, status, answer}), do: {3, "the service answered #{status}: #{String.replace(answer, ~r/[\r\n]+\z/, "")}\n"}
          defp failed({:ok, status, answer}), do: {1, "the service answered #{status}: #{JSON.encode!(answer)}\n"}
       -  # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp failed({:error, {service, reason}}), do: {3, "cannot reach the service at #{service}: #{why(reason)}\n"}
       -  # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp failed({:error, why}), do: {3, "cannot reach the service: #{why}\n"}
        
       -  # UI-144: The reply recs-db gives when the service cannot be reached or fails
       +  # UI-144 §1: The reply recs-db gives when the service cannot be reached or fails
          # IO-182 §3: Exit statuses and streams of recs-db
          defp why(:timeout), do: why(:etimedout)
          defp why(reason) when reason in [:closed, :socket_closed_remotely, {:shutdown, :server_closed}], do: why(:econnreset)
       @@ -628,7 +628,7 @@ defmodule RecsDb.CLI do
            |> Kernel.<>("\n")
          end
        
       -  # UI-119: The reply that shows a record
       +  # UI-119 §3: The reply that shows a record
          defp proposed_by(%{"rel" => "RETIRES", "status" => nil} = q), do: ["Would be retired by " <> name(q["id"], q["title"]) <> " (Open)"]
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          defp proposed_by(%{"rel" => "RETIRES"}), do: []
       diff --git a/recs_db/lib/recs_db/record_text.ex b/recs_db/lib/recs_db/record_text.ex
       index 6d793e2..49e806b 100644
       --- a/recs_db/lib/recs_db/record_text.ex
       +++ b/recs_db/lib/recs_db/record_text.ex
       @@ -651,7 +651,7 @@ defmodule RecsDb.RecordText do
          defp io_entry(_line), do: []
        
          # IO-181: The text of an I/O record
       -  # UI-125: The reply recs-db gives when it refuses a file
       +  # UI-125 §1: The reply recs-db gives when it refuses a file
          # BR-229: A file or object not wholly in its form is refused whole
          defp io_key_form(keys, masked_keys) do
            edges = Regex.scan(@io_key_edge, keys) |> Enum.map(&hd/1)
       diff --git a/service/lib/recs_service/start.ex b/service/lib/recs_service/start.ex
       index 451b364..2add13b 100644
       --- a/service/lib/recs_service/start.ex
       +++ b/service/lib/recs_service/start.ex
       @@ -2,7 +2,7 @@ defmodule RecsService.Start do
          @quiet_until_started :recs_service_start
        
          # UC-239 §1a, §1a1, §4a, §4a1: Start the records service
       -  # UI-143: The reply the service gives when a start fails
       +  # UI-143 §4: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
          # docs/knowledge-base/a-function-given-to-system-trap-signal-runs-before-the-vms-own-the-last-given-first-taking-it-away-waits-for-one-that-runs-and-one-given-for-sighup-undoes-nohup.org: A function given to System.trap_signal runs before the VM's own, the last given first, taking it away waits for one that runs, and one given for SIGHUP undoes nohup
       diff --git a/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher b/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       index d5a16a3..0856847 100644
       --- a/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       +++ b/service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher
       @@ -28,7 +28,7 @@ CALL (standing, superseded, retired) {
            AND NOT (o)-[:SUPERSEDES]->(t)
          RETURN [y IN collect(DISTINCT t.id) WHERE y IS NOT NULL] AS cut
        }
       -// A reduce whose stages each match a pattern walks a chain of as many edges as it has stages in Relate, and one walk from the use cases costs less than one from each record
       +// docs/knowledge-base/a-reduce-whose-stages-each-match-a-pattern-walks-a-chain-of-as-many-edges-as-it-has-stages-in-relate-and-one-walk-from-the-use-cases-costs-less-than-one-from-each-record.org: A reduce whose stages each match a pattern walks a chain of as many edges as it has stages in Relate, and one walk from the use cases costs less than one from each record
        WITH p, would, retired, proposed + [y IN cut WHERE NOT y IN proposed] AS targets,
             reduce(walk = {seen: starts, frontier: starts, led: roots}, i IN range(1, size(would)) |
               CASE WHEN size(walk.frontier) = 0 THEN walk
       diff --git a/service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher b/service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher
       index 38b9dec..e549967 100644
       --- a/service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher
       +++ b/service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher
       @@ -1,5 +1,5 @@
        // BR-226: No chain of up to eleven edges leads back to its start
       -// A variable-length path with a node filter enumerates every path in Relate, and a staged expansion does not
       +// docs/knowledge-base/a-variable-length-path-with-a-node-filter-enumerates-every-path-in-relate-and-a-staged-expansion-does-not.org: A variable-length path with a node filter enumerates every path in Relate, and a staged expansion does not
        MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)
        WHERE x.at <= datetime($version)
        WITH s, x ORDER BY x.at DESC
2. Show that comments alone changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Elixir's own reader reads each .ex file at HEAD and as it is now, and gives its code, with the line and column of each piece, apart from its comments. Nothing here reads Cypher apart from Relate, so of a .cypher file the lines that open with // are put aside and the rest is compared as text; no string of the two files runs over a line, so such a line is a comment:

       elixir -e '
         {files, 0} = System.cmd("git", ~w(diff --name-only HEAD))

         for f <- String.split(files, "\n", trim: true) do
           {before, 0} = System.cmd("git", ["show", "HEAD:" <> f])

           read = fn text ->
             if Path.extname(f) == ".cypher" do
               {comments, code} = text |> String.split("\n") |> Enum.split_with(&String.starts_with?(&1, "//"))
               {code, length(comments)}
             else
               {code, comments} = Code.string_to_quoted_with_comments!(text, columns: true, token_metadata: true)
               {code, length(comments)}
             end
           end

           {{code, n}, {code_now, n_now}} = {read.(before), read.(File.read!(f))}
           IO.puts("#{Path.basename(f)}: #{if code == code_now, do: "the same code", else: "OTHER CODE"}, #{n} comments before, #{n_now} after")
         end'

   It gives "the same code" of each of 5 files, with as many comments after as before: cli.ex 98, record_text.ex 44, start.ex 10, a_use_case_leads_to_….cypher 4 and no_chain_of_edges_….cypher 2. `git diff --shortstat` gives 5 files changed, 24 insertions(+), 24 deletions(-), and `git diff --check` gives nothing.
3. Show that each new citation is the record's own name and holds sections the record has, or the heading of an entry that is there, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. It only reads, from the service at 127.0.0.1:4790, so it is not run in a network of its own:

       cited() (
         root=$PWD
         cd /home/stag/src/workbench/recs-files-relatedb/recs_db || exit
         git -C "$root" diff -U0 HEAD | sed -nE 's/^\+ *(#|\/\/) //p' | sort | uniq -c | while read -r n c; do
           said=right
           if [ "${c#docs/}" != "$c" ]; then
             grep -qxF "#+TITLE: ${c#*.org: }" "$root/${c%%.org: *}.org" || said=WRONG
           else
             id=${c%% *}
             shown=$(./recs-db show "$id")
             sed -n 1p <<<"$shown" | grep -qxF "$id: ${c#*: }" || said=WRONG
             sed -n 2p <<<"$shown" | grep -q '^Accepted since ' || said=WRONG
             for k in $(sed -E 's/^[^ ]+ ([^:]*):.*/\1/; s/[§,]//g' <<<"$c"); do grep -q "^$k\. " <<<"$shown" || said=WRONG; done
           fi
           echo "$n $said: $c"
         done
       )
       cited

   It gives 19 lines, each "right", whose numbers add up to 24: 5 of `UI-126 §3: The reply recs-db gives when it is called wrongly`, 2 of `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`, and 1 of each other.
4. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change` and `BR-238: A test is removed or loosened only where a record it cites was withdrawn`. First see that `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Then
   - from recs_db/, `own_network mix test`, about half a minute: 416 tests, 0 failures;
   - from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures. The service reads each file of priv/rules/ whole as it starts, comments too, and sends it to Relate with each record change; the tests of test/rules/ run both changed rules so. ordering_test.exs reads each file too, for its ORDER BY alone, and no test reads a comment.
   Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run that suite once more. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
5. `git status --short` names the 5 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 5 files changed, 24 insertions(+), 24 deletions(-), with this message above the attribution lines your session gives you:

       service, recs_db: each comment of the code leads to what carries its claim

       22 comments cite the section of the reply that carries the claim, where
       they cited the whole record, and 2 of the write rules cite an entry of
       the knowledge base by its file. No line but a comment changes.

       ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else
