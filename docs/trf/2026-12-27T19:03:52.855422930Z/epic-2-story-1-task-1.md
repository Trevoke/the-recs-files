---
carried-out: 71163af1c908cad363def6e69116d598f1d0792e
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. The tools, with the Lean 4.37.1 that is on this machine already: `first 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives, in a network, a home and stores of its own.

2. The tests, for `UI-180 §1, §2, §3, §4, §5, §6: The reply that lists a projection's records`: `block 2 >$P/tests.patch; git apply -C1 $P/tests.patch`.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 929526ff..d47fd10c 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -282,10 +282,67 @@ defmodule RecsDb.CLITest do
          end
        
          test "projection lists the record names of a kind, one to a line" do
       -    answer = [%{"id" => "UL-20261015-3avc", "title" => "Category"}, %{"id" => "UL-20261015-jvrn", "title" => "Term"}]
       -    {0, out} = CLI.run(["projection", "UL"], fake([]) |> always(200, answer))
       -    assert out == "UL-20261015-3avc: Category\nUL-20261015-jvrn: Term\n"
       -    assert_received {:request, :get, "/projections/UL", nil}
       +    answer = [%{"id" => "BR-20261015-3avc", "title" => "Category"}, %{"id" => "BR-20261015-jvrn", "title" => "Term"}]
       +    {0, out} = CLI.run(["projection", "BR"], fake([]) |> always(200, answer))
       +    assert out == "BR-20261015-3avc: Category\nBR-20261015-jvrn: Term\n"
       +    assert_received {:request, :get, "/projections/BR", nil}
       +  end
       +
       +  test "projection UL lists the bounded contexts, each with its number of UL terms" do
       +    answer = [%{"id" => "EX-2", "title" => "Lending", "terms" => 3}, %{"id" => "EX-9", "title" => "Buying", "terms" => 0}]
       +
       +    # IO-215: recs-db's answer under --json
       +    assert CLI.run(["--json", "projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, answer}}])) == {0, JSON.encode!(answer) <> "\n"},
       +           "under --json the bounded contexts and their numbers are the service's answer"
       +
       +    # UI-180 §6: The reply that lists a projection's records
       +    assert CLI.run(["projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, [%{"id" => "EX-2", "title" => "Lending", "terms" => 1}]}}])) == {0, "EX-2: Lending (1 UL term)\n"},
       +           "one UL term is said in the singular"
       +
       +    # UI-180: The reply that lists a projection's records
       +    # IO-182 §0: Exit statuses and streams of recs-db
       +    assert CLI.run(["projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, answer}}])) == {0, "EX-2: Lending (3 UL terms)\nEX-9: Buying (0 UL terms)\n"},
       +           "projection UL gives a line for each bounded context"
       +
       +    # UI-180: The reply that lists a projection's records
       +    # IO-213: A time given to recs-db
       +    assert CLI.run(["projection", "UL", "--as-of", "2026-12-11"], fake([{{:get, "/projections/BC?terms=true&as_of=2026-12-11"}, {200, answer}}])) == {0, "EX-2: Lending (3 UL terms)\nEX-9: Buying (0 UL terms)\n"},
       +           "and as of a time, as they stood then"
       +
       +    # UI-180 §1: The reply that lists a projection's records
       +    assert CLI.run(["projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, [%{"id" => "EX-9", "title" => "Buying", "terms" => 0}]}}])) == {0, "No ubiquitous language record stands.\n"},
       +           "where no UL term stands, it says so"
       +  end
       +
       +  test "projection UL with a bounded context lists its UL terms" do
       +    terms = [%{"id" => "EX-23", "title" => "Renewal"}, %{"id" => "EX-36", "title" => "Loan"}]
       +
       +    for {options, query} <- [{[], ""}, {["--proposed"], "&proposed=true"}, {["--as-of", "2026-12-11"], "&as_of=2026-12-11"}] do
       +      # UI-180 §3: The reply that lists a projection's records
       +      # IO-182 §0: Exit statuses and streams of recs-db
       +      assert CLI.run(["projection", "UL", "EX-2" | options], fake([{{:get, "/projections/UL?bounded_context=EX-2#{query}"}, {200, terms}}])) == {0, "EX-23: Renewal\nEX-36: Loan\n"},
       +             "projection UL EX-2 #{options} gives a line for each UL term"
       +    end
       +
       +    # UI-180 §4: The reply that lists a projection's records
       +    # IO-182 §0: Exit statuses and streams of recs-db
       +    assert CLI.run(["projection", "UL", "EX-2"], fake([{{:get, "/projections/UL?bounded_context=EX-2"}, {200, []}}, {{:get, "/records/EX-2"}, {200, %{"record" => %{"id" => "EX-2", "title" => "Lending"}}}}])) ==
       +             {0, "No UL term of EX-2: Lending stands.\n"},
       +           "where none stands, it names the bounded context"
       +
       +    # UI-180 §2: The reply that lists a projection's records
       +    assert CLI.run(["projection", "UL", "EX-2", "--proposed"], fake([{{:get, "/projections/UL?bounded_context=EX-2&proposed=true"}, {200, []}}])) == {0, "No ubiquitous language record is proposed.\n"},
       +           "where none is proposed, it says so"
       +
       +    # UI-180 §5: The reply that lists a projection's records
       +    # IO-182 §1: Exit statuses and streams of recs-db
       +    assert CLI.run(["projection", "UL", "EX-99"], fake([], {404, %{"error" => "no bounded context EX-99"}})) == {1, "no bounded context EX-99\n"}, "an identifier no bounded context has is said, ending 1"
       +
       +    # IO-215: recs-db's answer under --json
       +    assert CLI.run(["--json", "projection", "UL", "EX-2"], fake([{{:get, "/projections/UL?bounded_context=EX-2"}, {200, []}}])) == {0, "[]\n"}, "under --json the service's answer is given as it came"
       +
       +    # UI-169 §3: The reply recs-db gives when it is called wrongly
       +    assert CLI.run(["projection", "UC", "EX-2"], fake([])) == {2, "projection was given the wrong arguments.\n" <> CLI.usage()}, "no other category is listed by bounded context"
          end
        
          test "projection passes --proposed, and --as-of, to the service" do
       @@ -2128,7 +2185,7 @@ defmodule RecsDb.CLITest do
                    {"ADR", "architectural decision"},
                    {"BC", "bounded context"}
                  ] do
       -        empty = fake([{{:get, "/projections/#{prefix}"}, {200, []}}, {{:get, "/projections/#{prefix}?proposed=true"}, {200, []}}])
       +        empty = fake([{{:get, "/projections/#{prefix}"}, {200, []}}, {{:get, "/projections/BC?terms=true"}, {200, []}}, {{:get, "/projections/#{prefix}?proposed=true"}, {200, []}}])
        
                # UI-112 §1: The reply that lists a projection's records
                # DD-54: Category
       @@ -3130,6 +3187,7 @@ defmodule RecsDb.CLITest do
                {["since", @version], ["--as-of"]},
                {["proposals"], []},
                {["proposal", "TRF-7"], ["--file"]},
       +        {["projection", "UL", "EX-2"], ["--proposed", "--as-of"]},
                {["read", "RETURN 1"], []},
                {["propose", proposing], ["--dry-run"]},
                {["supersede", superseding], ["--dry-run"]},
       @@ -3171,7 +3229,7 @@ defmodule RecsDb.CLITest do
                    {"cites", ["ID", "[--as-of STAMP]"]},
                    {"cited-by", ["ID", "[--all]", "[--as-of STAMP]"]},
                    {"lineage", ["ID", "[--as-of STAMP]"]},
       -            {"projection", ["KIND", "--proposed", "[--as-of STAMP]"]},
       +            {"projection", ["KIND", "UL", "BC-N", "[--proposed]", "[--as-of STAMP]"]},
                    {"context", ["USE-CASE", "[--as-of STAMP]"]},
                    {"since", ["VERSION", "[--as-of VERSION]"]},
                    {"proposals", []},
       @@ -3199,7 +3257,7 @@ defmodule RecsDb.CLITest do
              # UI-112: The reply that lists a projection's records
              # UI-126: The reply recs-db gives when it is called wrongly
              assert for("projection " <> _ = line <- Enum.map(String.split(CLI.usage(), "\n"), &String.trim/1), do: line) ==
       -               ["projection KIND [--as-of STAMP]", "projection KIND --proposed"],
       +               ["projection KIND [--as-of STAMP]", "projection KIND [--proposed]", "projection UL BC-N [--as-of STAMP]", "projection UL BC-N [--proposed]"],
                     "the list gives projection with --as-of on one line and with --proposed on another"
            end
        
       diff --git a/service/test/recs_service/web_test.exs b/service/test/recs_service/web_test.exs
       index d45b1bae..189f3c4c 100644
       --- a/service/test/recs_service/web_test.exs
       +++ b/service/test/recs_service/web_test.exs
       @@ -260,6 +260,52 @@ defmodule RecsService.WebTest do
            assert {200, []} = call(ctx, :get, "/projections/UL?as_of=2000-01-01T00:00:00Z")
          end
        
       +  test "the bounded contexts are given each with how many UL terms of it stand, and the UL terms of one by its identifier", ctx do
       +    lending = draft("BC", "?lending", %{"title" => "Lending"})
       +    loan = draft("UL", "?loan", %{"title" => "Loan", "cites" => [%{"to" => "?lending", "rel" => "BELONGS_TO"}]})
       +    renewal = draft("UL", "?renewal", %{"title" => "Renewal", "cites" => [%{"to" => "?lending", "rel" => "BELONGS_TO"}]})
       +    standing!(ctx.writer, [lending, loan, renewal | use_case_leading_to([loan, renewal])])
       +    fine = draft("UL", "?fine", %{"title" => "Fine", "cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]})
       +    {:ok, _} = propose(ctx.writer, [fine | use_case_leading_to([fine])])
       +
       +    # UI-180: The reply that lists a projection's records
       +    assert {200, [%{"id" => "BC-1", "title" => "Lending", "terms" => 2}, %{"id" => "BC-99", "terms" => 0}]} = call(ctx, :get, "/projections/BC?terms=true"),
       +           "each standing bounded context is given with the number of its standing UL terms"
       +
       +    # UI-180: The reply that lists a projection's records
       +    assert call(ctx, :get, "/projections/UL?bounded_context=BC-1") == {200, [%{"id" => "UL-1", "title" => "Loan"}, %{"id" => "UL-2", "title" => "Renewal"}]},
       +           "asked for the UL terms of one, its standing ones are given, lowest number first"
       +
       +    # UI-180 §3: The reply that lists a projection's records
       +    assert call(ctx, :get, "/projections/UL?bounded_context=BC-1&proposed=true") == {200, [%{"id" => "UL-3", "title" => "Fine"}]}, "asked for its proposed UL terms, those are"
       +    # UI-180 §4: The reply that lists a projection's records
       +    assert call(ctx, :get, "/projections/UL?bounded_context=BC-99") == {200, []}, "a bounded context with no standing UL term gives none"
       +
       +    for none <- ["BC-7", "UL-1"] do
       +      # UI-180 §5: The reply that lists a projection's records
       +      assert call(ctx, :get, "/projections/UL?bounded_context=#{none}") == {404, %{"error" => "no bounded context #{none}"}}, "#{none} is no bounded context"
       +    end
       +  end
       +
       +  test "a UL term whose bounded context was superseded is a UL term of the one it was in at an earlier version, and of the successor since", ctx do
       +    lending = draft("BC", "?lending", %{"title" => "Lending"})
       +    loan = draft("UL", "?loan", %{"title" => "Loan", "cites" => [%{"to" => "?lending", "rel" => "BELONGS_TO"}]})
       +    standing!(ctx.writer, [lending, loan | use_case_leading_to([loan])])
       +    [%{"v" => before}] = read!(ctx, "MATCH (k:Clock) RETURN k.last AS v")
       +    standing!(ctx.writer, draft("BC", "?new", %{"title" => "Loans", "supersedes" => ["BC-1"]}), moves: [leading_move("UL-1", "BC-1", "?new")])
       +
       +    # UI-180: The reply that lists a projection's records
       +    assert {200, [%{"id" => "BC-2", "terms" => 1}, %{"id" => "BC-99", "terms" => 0}]} = call(ctx, :get, "/projections/BC?terms=true"), "the successor has the UL term"
       +
       +    # UI-180: The reply that lists a projection's records
       +    # IO-213: A time given to recs-db
       +    assert {200, [%{"id" => "BC-1", "terms" => 1}, %{"id" => "BC-99", "terms" => 0}]} = call(ctx, :get, "/projections/BC?terms=true&as_of=#{before}"), "as of the version before, the one it superseded has it"
       +    # UI-180: The reply that lists a projection's records
       +    assert {200, [%{"id" => "UL-1"}]} = call(ctx, :get, "/projections/UL?bounded_context=BC-1&as_of=#{before}"), "and its UL terms then are given"
       +    # UI-180 §5: The reply that lists a projection's records
       +    assert {404, _} = call(ctx, :get, "/projections/UL?bounded_context=BC-2&as_of=#{before}"), "a bounded context made since is none then"
       +  end
       +
          test "a projection lists a category's standing records lowest number first, one of fewer digits before one of more", ctx do
            # BR-274: A use case leads to each record a proposal adds or would cut off
            use_cases = for n <- 1..10, do: draft("UC", "?uc#{n}", %{"title" => "Use case #{n}", "fields" => %{"level" => "User goal"}})

3. See them fail, for `BR-242: Code is written only after a failing test of it`: `block 3 >$P/run.sh; bash $P/run.sh` gives "5 failures" of 445 in recs-db, and "2 failures" of 47 in the service.

       (. $P/env.sh; cd recs_db && MIX_ENV=test own_network mix test >$P/out/run 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run)
       (. $P/env.sh; cd service && MIX_ENV=test own_network mix test test/recs_service/web_test.exs >$P/out/run-service 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run-service)

4. The code, for `UI-180: The reply that lists a projection's records`: `block 4 >$P/code.patch; git apply -C1 $P/code.patch`. Then `bash $P/run.sh` gives "445 tests, 0 failures", then "47 tests, 0 failures"; the number of tests is higher where a merge brought more.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index ad08cb51..24100551 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -12,7 +12,11 @@ defmodule RecsDb.CLI do
            cites ID [--as-of STAMP]
            lineage ID [--as-of STAMP]
            projection KIND [--as-of STAMP]
       -    projection KIND --proposed
       +    projection KIND [--proposed]
       +    projection UL BC-N [--as-of STAMP]
       +    projection UL BC-N [--proposed]
       +                        the UL terms of a bounded context; without one, the
       +                        bounded contexts, each with its number of UL terms
            context USE-CASE [--as-of STAMP]
            since VERSION [--as-of VERSION]
                                each record standing at one version and not the other
       @@ -131,6 +135,8 @@ defmodule RecsDb.CLI do
          # IO-182 §1: Exit statuses and streams of recs-db
          defp not_held?(%{"error" => "no record " <> _}), do: true
          defp not_held?(%{"error" => "no proposal " <> _}), do: true
       +  # UI-180 §5: The reply that lists a projection's records
       +  defp not_held?(%{"error" => "no bounded context " <> _}), do: true
          defp not_held?(_answer), do: false
        
          defp decoded(answer) do
       @@ -161,6 +167,7 @@ defmodule RecsDb.CLI do
          # UI-126 §3: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp identifier?([cmd, ""]) when cmd in ~w(show uses cites cited-by lineage context proposal accept abandon retire), do: false
       +  defp identifier?(["projection", _prefix, ""]), do: false
          defp identifier?(_args), do: true
        
          defp versions(["since", version]), do: [version]
       @@ -231,6 +238,34 @@ defmodule RecsDb.CLI do
          defp command(["projection", prefix], _f, _http) when not is_map_key(@categories, prefix),
            do: {2, "#{prefix} is a prefix that is no category's.\n"}
        
       +  # UI-180: The reply that lists a projection's records
       +  # IO-215: recs-db's answer under --json
       +  defp command(["projection", "UL"], f, http) when not is_map_key(f, :proposed) do
       +    get(http, "/projections/BC", f, [{"terms", "true"} | read_q(f)], fn rows ->
       +      if Enum.all?(rows, &(&1["terms"] == 0)),
       +        # UI-180 §1: The reply that lists a projection's records
       +        do: "No #{category("UL")} stands.\n",
       +        else: lines(rows, &"#{name(&1["id"], &1["title"])} (#{ul_terms(&1["terms"])})")
       +    end)
       +  end
       +
       +  # UI-180 §3, §4, §5: The reply that lists a projection's records
       +  defp command(["projection", "UL", bounded_context], f, http) do
       +    q = [{"bounded_context", bounded_context} | read_q(f)] ++ if(f[:proposed], do: [{"proposed", "true"}], else: [])
       +
       +    case http.(:get, path("/projections/UL", q), nil) do
       +      {:ok, 200, []} when not is_map_key(f, :json) and not is_map_key(f, :proposed) ->
       +        held(http, bounded_context, f, &{0, "No UL term of #{held_name(&1)} stands.\n"})
       +
       +      answer ->
       +        # UI-180 §2: The reply that lists a projection's records
       +        answered(answer, f, fn
       +          [] -> "No #{category("UL")} is proposed.\n"
       +          rows -> lines(rows, &name(&1["id"], &1["title"]))
       +        end)
       +    end
       +  end
       +
          defp command(["projection", prefix], f, http) do
            f = Map.put_new(f, :proposed, false)
            q = read_q(f) ++ if(f[:proposed], do: [{"proposed", "true"}], else: [])
       @@ -516,6 +551,10 @@ defmodule RecsDb.CLI do
              end)
          end
        
       +  # UI-180 §6: The reply that lists a projection's records
       +  defp ul_terms(1), do: "1 UL term"
       +  defp ul_terms(n), do: "#{n} UL terms"
       +
          defp category(prefix), do: Map.fetch!(@categories, prefix)
        
          # IO-182 §1: Exit statuses and streams of recs-db
       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index 66d8733b..5db1aa91 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -278,6 +278,60 @@ defmodule RecsService.Reads do
            )
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  @bounded_context """
       +  OPTIONAL MATCH (r)-[:BELONGS_TO]->(b:Record)
       +  CALL (r) {
       +    OPTIONAL MATCH (r)-[:EDGE_MOVE]->(m:EdgeMove {rel: 'BELONGS_TO'}) WHERE m.at > datetime($p)
       +    RETURN m.to AS was ORDER BY m.at LIMIT 1
       +  }
       +  WITH r, status, coalesce(was, b.id) AS bounded_context
       +  """
       +
       +  # UI-180: The reply that lists a projection's records
       +  def terms(conn, bounded_context, opts \\ []) do
       +    wanted = if Keyword.get(opts, :proposed, false), do: "Proposed", else: "Accepted"
       +
       +    case rows(conn, "MATCH (b:Record {id: $id, kind: 'BC'}) WHERE b.recorded_at <= datetime($p) RETURN b.id AS id", %{id: bounded_context, p: p(opts)}) do
       +      [] ->
       +        :not_found
       +
       +      _ ->
       +        {:ok,
       +         rows(
       +           conn,
       +           """
       +           MATCH (r:Record {kind: 'UL'}) WHERE r.recorded_at <= datetime($p)
       +           #{status_of("r", "status")}
       +           WITH r, status WHERE status = $wanted
       +           #{@bounded_context}
       +           WHERE bounded_context = $id
       +           RETURN r.id AS id, r.title AS title ORDER BY #{Ordering.cypher("r.id")}
       +           """,
       +           %{id: bounded_context, p: p(opts), wanted: wanted}
       +         )}
       +    end
       +  end
       +
       +  # UI-180: The reply that lists a projection's records
       +  def bounded_contexts(conn, opts \\ []) do
       +    held =
       +      rows(
       +        conn,
       +        """
       +        MATCH (r:Record {kind: 'UL'}) WHERE r.recorded_at <= datetime($p)
       +        #{status_of("r", "status")}
       +        WITH r, status WHERE status = 'Accepted'
       +        #{@bounded_context}
       +        RETURN bounded_context AS id, count(r) AS terms
       +        """,
       +        %{p: p(opts)}
       +      )
       +      |> Map.new(&{&1["id"], &1["terms"]})
       +
       +    for b <- projection(conn, "BC", opts), do: Map.put(b, "terms", Map.get(held, b["id"], 0))
       +  end
       +
          def projection(conn, kind, opts \\ []) do
            wanted = if Keyword.get(opts, :proposed, false), do: "Proposed", else: "Accepted"
        
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 59a76047..94bb1ba0 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -150,6 +150,18 @@ defmodule RecsService.Web do
              proposed and conn.query_params["as_of"] ->
                reply(conn, 400, @now_only)
        
       +      # UI-180: The reply that lists a projection's records
       +      kind == "UL" and is_binary(conn.query_params["bounded_context"]) ->
       +        {id, _} = Reads.resolve(o.relate, conn.query_params["bounded_context"])
       +
       +        case Reads.terms(o.relate, id, [proposed: proposed] ++ read_opts(conn)) do
       +          {:ok, terms} -> reply(conn, 200, terms)
       +          :not_found -> reply(conn, 404, %{"error" => "no bounded context #{id}"})
       +        end
       +
       +      kind == "BC" and not proposed and conn.query_params["terms"] in ~w(1 true) ->
       +        reply(conn, 200, Reads.bounded_contexts(o.relate, read_opts(conn)))
       +
              true ->
                reply(conn, 200, Reads.projection(o.relate, kind, [proposed: proposed] ++ read_opts(conn)))
            end

5. The whole suite of the service, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` ends each part with "0 failures", in five minutes or more; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- 'recs_db/lib/recs_db/cli.ex' 'recs_db/test/recs_db/cli_test.exs' 'service/lib/recs_service/reads.ex' 'service/lib/recs_service/web.ex' 'service/test/recs_service/web_test.exs'
       git commit -q -m "projection UL lists the bounded contexts, and the UL terms of one (UI-180)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- 'recs_db/lib/recs_db/cli.ex' 'recs_db/test/recs_db/cli_test.exs' 'service/lib/recs_service/reads.ex' 'service/lib/recs_service/web.ex' 'service/test/recs_service/web_test.exs'
