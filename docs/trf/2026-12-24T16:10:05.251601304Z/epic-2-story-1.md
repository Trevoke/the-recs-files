---
reviewed: false
---
The tasks of user story 1 of epic-2.md, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`. No line but a comment changes, so each task is reviewed as one difference with its comments put aside: what is left of it is empty. After each task both suites hold as many tests as before, service 839 and recs_db 416, and none fails. No run is needed to see a test fail first, as no behaviour changes.

The line numbers are those of 7ae9d90, before any task; a line that goes moves those after it. Each place is a line number, the comment there, the line of code or test the comments stand above, and what the comment becomes, written out as it is to stand, with the indentation of the line it replaces. A line ending in ... is cut here. The comments beside each stay as they are.

There are 148 places, where epic-2.md counts 143: judged one by one, two more of recs_db/test/recs_db/cli_test.exs cite whole a reply one of whose sections carries the claim, one it counts in recs_db/lib/recs_db/cli.ex is right as it is, from inference 157, and 4 more, marked "beyond the 143", lead to a reply no one gives in the tested situation, from inference 160. At 144 places one comment takes the place of the one there, at 4 of them of the line under it too, and at 4 places the comment goes, another there carrying the claim: 2322 comments become 2314. Every claim has a standing record, so none is left for the foreman to settle.

1. The comments of the code, 24 places in 5 files, lead to the section, or to the entry of docs/knowledge-base/, that carries the claim. The two files of service/priv/rules/ change in a comment alone.

   recs_db/lib/recs_db/cli.ex, 20:
   - 93, `# UI-126: The reply recs-db gives when it is called wrongly`, above `unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}`: `# UI-126 §2: The reply recs-db gives when it is called wrongly`
   - 128, `# UI-126: The reply recs-db gives when it is called wrongly`, above `defp takes?(args, options), do: options -- [:json, :service | options(args)] == [] and [:proposed...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 132, `# UI-126: The reply recs-db gives when it is called wrongly`, above `defp json_holds?([cmd | args], values) when cmd in ~w(read accept abandon retire), do: Enum.all?(...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 137, `# UI-126: The reply recs-db gives when it is called wrongly`, above `defp of_their_kind?(args, flags) do`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 145, `# UI-126: The reply recs-db gives when it is called wrongly`, above `defp identifier?([cmd, ""]) when cmd in ~w(show uses cites cited-by lineage context proposal acce...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 153, `# UI-126: The reply recs-db gives when it is called wrongly`, above `defp version?(given) do`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 172, `# UI-126: The reply recs-db gives when it is called wrongly`, above `{2, "search needs a word.\n" <> @usage}`: `# UI-126 §4: The reply recs-db gives when it is called wrongly`
   - 200, `# UI-131: The reply that lists a record's edges`, above `[] -> held_name(held) <> " has no edges.\n"`: `# UI-131 §3: The reply that lists a record's edges`
   - 346, `# UI-126: The reply recs-db gives when it is called wrongly`, above `defp called_wrongly([cmd | _]) when cmd in @commands, do: {2, "#{cmd} was given the wrong argumen...`: `# UI-126 §1, §3, §7: The reply recs-db gives when it is called wrongly`
   - 416, `# UI-123: The reply recs-db gives when a proposal is made`, above `{:error, message} -> {0, out <> message <> "\n"}`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 417, `# UI-92: The reply recs-db gives when a proposal is revised`, above `{:error, message} -> {0, out <> message <> "\n"}`: `# UI-92 §2: The reply recs-db gives when a proposal is revised`
   - 458, `# UI-131: The reply that lists a record's edges`, above `defp held(http, id, f, list) do`: `# UI-131 §4: The reply that lists a record's edges`
   - 459, `# UI-132: The reply that lists the records with an edge to a record`, above `defp held(http, id, f, list) do`: `# UI-132 §6: The reply that lists the records with an edge to a record`
   - 460, `# UI-117: The reply that lists the records a record supersedes and its successors`, above `defp held(http, id, f, list) do`: `# UI-117 §3: The reply that lists the records a record supersedes and its successors`
   - 470, `# UI-132: The reply that lists the records with an edge to a record`, above `defp no_edge_to(read, f, held) do`: `# UI-132 §3, §4, §5: The reply that lists the records with an edge to a record`
   - 480, `# UI-118: The reply that lists the records a search finds`, above `defp holds_none(words, f) do`: `# UI-118 §2, §3: The reply that lists the records a search finds`
   - 504, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `defp failed({:error, {service, reason}}), do: {3, "cannot reach the service at #{service}: #{why(...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 507, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `defp failed({:error, why}), do: {3, "cannot reach the service: #{why}\n"}`: `# UI-144 §2, §3, §4: The reply recs-db gives when the service cannot be reached or fails`
   - 511, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `defp why(:timeout), do: why(:etimedout)`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 631, `# UI-119: The reply that shows a record`, above `defp proposed_by(%{"rel" => "RETIRES", "status" => nil} = q), do: ["Would be retired by " <> name...`: `# UI-119 §3: The reply that shows a record`

   recs_db/lib/recs_db/record_text.ex, 1:
   - 654, `# UI-125: The reply recs-db gives when it refuses a file`, above `defp io_key_form(keys, masked_keys) do`: `# UI-125 §1: The reply recs-db gives when it refuses a file`

   service/lib/recs_service/start.ex, 1:
   - 5, `# UI-143: The reply the service gives when a start fails`, above `def start_link(children, opts) do`: `# UI-143 §4: The reply the service gives when a start fails`

   service/priv/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher, 1:
   - 31, `// A reduce whose stages each match a pattern walks a chain of as many edges as it has stages in Relate, and one walk from the use cases costs less than one from each record`, above `WITH p, would, retired, proposed + [y IN cut WHERE NOT y IN proposed] AS targets,`: `// docs/knowledge-base/a-reduce-whose-stages-each-match-a-pattern-walks-a-chain-of-as-many-edges-as-it-has-stages-in-relate-and-one-walk-from-the-use-cases-costs-less-than-one-from-each-record.org: A reduce whose stages each match a pattern walks a chain of as many edges as it has stages in Relate, and one walk from the use cases costs less than one from each record`

   service/priv/rules/no_chain_of_edges_leads_back_to_the_record_it_starts_from.cypher, 1:
   - 2, `// A variable-length path with a node filter enumerates every path in Relate, and a staged expansion does not`, above `MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)`: `// docs/knowledge-base/a-variable-length-path-with-a-node-filter-enumerates-every-path-in-relate-and-a-staged-expansion-does-not.org: A variable-length path with a node filter enumerates every path in Relate, and a staged expansion does not`

2. The comments of the tests of recs-db, 99 places in 5 files, lead to the section, or to the business rule, that carries the claim.

   recs_db/test/recs_db/cli_test.exs, 85, of which the last 3 go, as `BR-229: A file or object not wholly in its form is refused whole`, cited under each, carries the claim alone:
   - 230, `# UI-130: The reply that names each record standing at one version and not the other`, above `test "since where no record stands at one version and not the other says so under the later versi...`: `# UI-130 §1: The reply that names each record standing at one version and not the other`
   - 234, `# UI-130: The reply that names each record standing at one version and not the other`, above `assert {0, out} =`: `# UI-130 §1: The reply that names each record standing at one version and not the other`
   - 239, `# UI-130: The reply that names each record standing at one version and not the other`, above `assert out == "2026-12-11T22:30:10.735039770Z\nNo record stands at one version and not the other....`: `# UI-130 §1: The reply that names each record standing at one version and not the other`
   - 247, `# UI-130: The reply that names each record standing at one version and not the other`, above `test "since where the later version is earlier than the other says only that, with status 1" do`: `# UI-130 §2: The reply that names each record standing at one version and not the other`
   - 252, `# UI-130: The reply that names each record standing at one version and not the other`, above `assert {1, out} =`: `# UI-130 §2: The reply that names each record standing at one version and not the other`
   - 258, `# UI-130: The reply that names each record standing at one version and not the other`, above `assert out == "2026-12-01T09:14:02.118400310Z is earlier than 2026-12-11T22:30:10.735039770Z.\n",`: `# UI-130 §2: The reply that names each record standing at one version and not the other`
   - 265, `# IO-182: Exit statuses and streams of recs-db`, above `test "since with --json gives the service's answer, with the same status" do`: `# IO-182 §0, §1: Exit statuses and streams of recs-db`
   - 303, `# UI-112: The reply that lists a projection's records`, above `assert out == "No performance record stands.\n", "an empty projection of PERF says no performance...`: `# UI-112 §1: The reply that lists a projection's records`
   - 306, `# UI-112: The reply that lists a projection's records`, above `assert out == "No use case is proposed.\n", "an empty projection of UC under --proposed says no u...`: `# UI-112 §2: The reply that lists a projection's records`
   - 317, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(["projection", "XYZ"], fake([]) |> always(404, %{"error" => "no projection of kind...`: `# UI-126 §5: The reply recs-db gives when it is called wrongly`
   - 957, `# UI-125: The reply recs-db gives when it refuses a file`, above `assert out == refusal,`: `# UI-125 §1: The reply recs-db gives when it refuses a file`
   - 1034, `# IO-182: Exit statuses and streams of recs-db`, above `assert json_status == status, "under --json the refusal ends with the exit status it ends with wi...`: `# IO-182 §1: Exit statuses and streams of recs-db`
   - 1178, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert CLI.run(["propose", path], unwritable_after_post(path, @made)) ==`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1184, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as i...`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1192, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert CLI.run(["supersede", path], unwritable_after_post(path, @renew, [@ex5])) ==`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1199, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert File.read!(path) == File.read!("test/fixtures/move-proposal"), "the proposal file is as it...`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1208, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert CLI.run(["--json", "propose", path], unwritable_after_post(path, @made)) ==`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1219, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as i...`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1227, `# UI-92: The reply recs-db gives when a proposal is revised`, above `assert CLI.run(["revise", path], unwritable_after_post(path, revised)) ==`: `# UI-92 §2: The reply recs-db gives when a proposal is revised`
   - 1300, `# UI-92: The reply recs-db gives when a proposal is revised`, above `assert CLI.run(["revise", path], unwritable_after_post(path, revised, proposed)) ==`: `# UI-92 §1, §2: The reply recs-db gives when a proposal is revised`
   - 1402, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(["reject", "UL-20261015-jvrn"], fake([])) == {2, "reject is no command recs-db rea...`: `# UI-126 §1: The reply recs-db gives when it is called wrongly`
   - 1421, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(["retire", "ADR-4", "--reason", "No longer holds."], fake([])) == {2, "retire was...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 1459, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(["show", "X"], down) == {3, "cannot reach the service at http://127.0.0.1:1: conne...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1476, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(flags ++ ["proposals"], fn _, _, _ -> {:error, {"http://library.example", reason}}...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1486, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1496, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1506, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1528, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ argv, fake([])) == {2, "#{cmd} was given the wrong arguments.\n" <> CLI.u...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 1565, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert answers == for({service, flags, _} <- answers, do: {service, flags, {3, "cannot reach the...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1573, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(["proposals"], fn _, _, _ -> {:error, {service, :nxdomain}} end) ==`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1583, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert CLI.run(flags ++ ["proposals"], &RecsDb.HTTP.request(service, &1, &2, &3)) ==`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 1592, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(["frobnicate"], fake([])) == {2, "frobnicate is no command recs-db reads.\n" <> CL...`: `# UI-126 §1: The reply recs-db gives when it is called wrongly`
   - 1608, `# UI-119: The reply that shows a record`, above `test "show of an old identifier says the record was renumbered" do`: `# UI-119 §5: The reply that shows a record`
   - 1638, `# UI-119: The reply that shows a record`, above `refute out =~ "TRF-15", "show names no abandoned proposal TRF-15 that would have retired the record"`: `# UI-119 §3: The reply that shows a record`
   - 1666, `# UI-93: The reply that lists the open proposals`, above `test "no open proposal is said so" do`: `# UI-93 §1: The reply that lists the open proposals`
   - 1760, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(cmd ++ [path], fake([])) == {2, "cannot read #{path}: no such file or directory\n"},`: `# UI-126 §6: The reply recs-db gives when it is called wrongly`
   - 1774, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ ["projection", "XX"], no_projection) == {2, "XX is a prefix that is no ca...`: `# UI-126 §5: The reply recs-db gives when it is called wrongly`
   - 1788, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ ["projection", prefix], served) == {2, "#{prefix} is a prefix that is no...`: `# UI-126 §5: The reply recs-db gives when it is called wrongly`
   - 1850, `# UI-131: The reply that lists a record's edges`, above `assert CLI.run([read, "EX-99" | flags], not_held()) == {1, "no record EX-99\n"},`: `# UI-131 §4: The reply that lists a record's edges`
   - 1851, `# UI-132: The reply that lists the records with an edge to a record`, above `assert CLI.run([read, "EX-99" | flags], not_held()) == {1, "no record EX-99\n"},`: `# UI-132 §6: The reply that lists the records with an edge to a record`
   - 1852, `# UI-117: The reply that lists the records a record supersedes and its successors`, above `assert CLI.run([read, "EX-99" | flags], not_held()) == {1, "no record EX-99\n"},`: `# UI-117 §3: The reply that lists the records a record supersedes and its successors`
   - 1905, `# UI-92: The reply recs-db gives when a proposal is revised`, above `assert CLI.run(["--json", "revise", path], unwritable_after_post(path, revised)) == {0, JSON.enco...`: `# UI-92 §2: The reply recs-db gives when a proposal is revised`
   - 1929, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert CLI.run(["--json", cmd, path], unwritable_after_post(path, answer, routes)) == {0, JSON.en...`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1939, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert File.read!(path) == File.read!("test/fixtures/#{fixture}"), "the file sent with #{cmd} is...`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 1961, `# UI-112: The reply that lists a projection's records`, above `assert CLI.run(["projection", prefix], empty) == {0, "No #{words} stands.\n"},`: `# UI-112 §1: The reply that lists a projection's records`
   - 1967, `# UI-112: The reply that lists a projection's records`, above `assert CLI.run(["projection", prefix, "--proposed"], empty) == {0, "No #{words} is proposed.\n"},`: `# UI-112 §2: The reply that lists a projection's records`
   - 1991, `# UI-131: The reply that lists a record's edges`, above `assert CLI.run(["cites", "EX-36"], held_with_none()) == {0, "EX-36: Loan has no edges.\n"},`: `# UI-131 §3: The reply that lists a record's edges`
   - 1998, `# UI-132: The reply that lists the records with an edge to a record`, above `assert CLI.run(["cited-by", "EX-36"], held_with_none()) == {0, "No standing record has an edge to...`: `# UI-132 §3: The reply that lists the records with an edge to a record`
   - 2005, `# UI-132: The reply that lists the records with an edge to a record`, above `assert CLI.run(["uses", "EX-36"], held_with_none()) == {0, "No standing record uses EX-36: Loan.\...`: `# UI-132 §4: The reply that lists the records with an edge to a record`
   - 2012, `# UI-132: The reply that lists the records with an edge to a record`, above `assert CLI.run(["cited-by", "EX-36", "--all"], held_with_none()) == {0, "No record has an edge to...`: `# UI-132 §3, §5: The reply that lists the records with an edge to a record`
   - 2017, `# UI-132: The reply that lists the records with an edge to a record`, above `assert CLI.run(["uses", "EX-36", "--all"], held_with_none()) == {0, "No record uses EX-36: Loan.\...`: `# UI-132 §4, §5: The reply that lists the records with an edge to a record`
   - 2024, `# UI-117: The reply that lists the records a record supersedes and its successors`, above `assert CLI.run(["lineage", "EX-36"], held_with_none()) == {0, "Nothing supersedes it, and it supe...`: `# UI-117 §2: The reply that lists the records a record supersedes and its successors`
   - 2055, `# UI-117: The reply that lists the records a record supersedes and its successors`, above `assert CLI.run(["lineage", "EX-36"], fake([{{:get, "/records/EX-36"}, {200, @loan}}, {{:get, "/re...`: `# UI-117 §1: The reply that lists the records a record supersedes and its successors`
   - 2068, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(["search", "renewl", "overdew"], found_none()) == {0, "No standing record holds re...`: `# UI-118 §2: The reply that lists the records a search finds`
   - 2075, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(["search", "renewl", "overdew", "--all"], found_none()) == {0, "No record holds re...`: `# UI-118 §3: The reply that lists the records a search finds`
   - 2082, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(["search", "renewl"], found_none()) == {0, "No standing record holds renewl.\n"},`: `# UI-118 §2: The reply that lists the records a search finds`
   - 2089, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(["search", "renewl overdew"], found_none()) == {0, "No standing record holds renew...`: `# UI-118 §2: The reply that lists the records a search finds`
   - 2097, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(["search", "renewl", "—", "overdew" | all], fake([], {200, []})) == {0, "#{who} ho...`: `# UI-118 §2, §3: The reply that lists the records a search finds`
   - 2108, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(["search", word], fake([{{:get, "/search?q=x%E9"}, {200, []}}])) == {0, "No standi...`: `# UI-118 §2: The reply that lists the records a search finds`
   - 2143, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ ["search" | words], fake([], {200, []})) == {2, "search needs a word.\n"...`: `# UI-126 §4: The reply recs-db gives when it is called wrongly`
   - 2155, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(["search", <<0xE9>>], fake([], {200, []})) == {2, "search needs a word.\n" <> CLI....`: `# UI-126 §4: The reply recs-db gives when it is called wrongly`
   - 2169, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ ["search", "--all"], fake([], {200, []})) == {2, "search was given the wr...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 2390, `# UI-119: The reply that shows a record`, above `assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])) ==`: `# UI-119 §2: The reply that shows a record`
   - 2410, `# UI-119: The reply that shows a record`, above `refute elem(CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}]))...`: `# UI-119 §3: The reply that shows a record`
   - 2436, `# UI-119: The reply that shows a record`, above `assert CLI.run(["show", "EX-4"], fake([{{:get, "/records/EX-4"}, {200, @pub_sub_to_retire}}])) ==`: `# UI-119 §3: The reply that shows a record`
   - 2521, `# UI-119: The reply that shows a record`, above `assert CLI.run(["show", "EX-20261201-k3v9"], fake([{{:get, "/records/EX-20261201-k3v9"}, {200, sh...`: `# UI-119 §5: The reply that shows a record`
   - 2541, `# UI-131: The reply that lists a record's edges`, above `assert CLI.run(["cites", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}, {{:get...`: `# UI-131 §2: The reply that lists a record's edges`
   - 2563, `# UI-132: The reply that lists the records with an edge to a record`, above `assert CLI.run([read, "EX-36", "--all"], fake([{{:get, "/records/EX-36"}, {200, @loan}}, {{:get,...`: `# UI-132 §2: The reply that lists the records with an edge to a record`
   - 2584, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args, fake([], {200, []})) == {2, "#{option} is no option recs-db reads.\...`: `# UI-126 §2: The reply recs-db gives when it is called wrongly`
   - 2614, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args, fake([], {200, []})) == {2, sentence <> CLI.usage()},`: `# UI-126 §1, §3, §7: The reply recs-db gives when it is called wrongly`
   - 2741, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2,...`: `# UI-126 §2: The reply recs-db gives when it is called wrongly`
   - 2770, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2,...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 2797, `# UI-112: The reply that lists a projection's records`, above `assert CLI.run(argv, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {0, reply},...`: `# UI-112 §2: The reply that lists a projection's records`
   - 2798, `# UI-118: The reply that lists the records a search finds`, above `assert CLI.run(argv, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {0, reply},...`: `# UI-118 §3: The reply that lists the records a search finds`
   - 2826, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(args, fake([], {200, []})) == {2, sentence <> CLI.usage()},`: `# UI-126 §1, §2, §3, §7: The reply recs-db gives when it is called wrongly`
   - 2885, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert {2, list} = CLI.run([], fake([])), "recs-db with no arguments ends 2"`: `# UI-126 §7: The reply recs-db gives when it is called wrongly`
   - 2934, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(args, fake([], {200, []})) == {2, "projection was given the wrong arguments.\n" <>...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 2951, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(args, held_with_none()) == {2, "cites was given the wrong arguments.\n" <> CLI.usa...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 2967, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args ++ option, fake([@ex4], {200, Map.merge(@term, @dry)})) == {2, "#{hd...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 2982, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ ["search", "loan" | limit], fake([], {200, []})) == {2, "search was given...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 3008, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args, fake([])) == {2, "#{hd(args)} was given the wrong arguments.\n" <>...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 3040, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert CLI.run(flags ++ args, fake([], {500, ""})) == {2, "#{hd(args)} was given the wrong argume...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 3181, `# UC-236 §var 2: Send a proposal`, above `assert {1, reply} = CLI.run(sent.(path), malformed), "#{said} sent without --dry-run and answered...`: goes, with nothing in its place
   - 3186, `# UC-236 §var 2: Send a proposal`, above `assert CLI.run(dry.(path), malformed) == {1, reply},`: goes, with nothing in its place
   - 3225, `# UC-236 §var 2: Send a proposal`, above `assert CLI.run(["--json" | dry.(path)], fake(routes ++ [{{:post, "/changes"}, {400, @malformed}}]...`: goes, with nothing in its place

   recs_db/test/recs_db/main_test.exs, 10:
   - 171, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert {status, File.read!(out), errors} == {"2\n", "", "show was given the wrong arguments.\n" <...`: `# UI-126 §3: The reply recs-db gives when it is called wrongly`
   - 256, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert ended(args, 1) == {"2\n", "", said},`: `# UI-126 §1, §6: The reply recs-db gives when it is called wrongly`
   - 271, `# UI-123: The reply recs-db gives when a proposal is made`, above `assert ended(["propose", path], serve(JSON.encode!(made))) == {"0\n", "#{named} proposed at V\n#{...`: `# UI-123 §1: The reply recs-db gives when a proposal is made`
   - 281, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert ended(flags ++ cmd, service) == {"3\n", "", "cannot reach the service at #{service}: conne...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 308, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{servi...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 320, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert (Task.yield(run, 30_000) || Task.shutdown(run, :brutal_kill)) == {:ok, {"3\n", "", "cannot...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 331, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert ended(flags ++ ["proposals"], service) == {"3\n", "", "cannot reach the service at #{servi...`: `# UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`
   - 371, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, above `assert_received {:request, ^named}, "#{said} reaches the service at port #{named}"`: `# BR-260 §1: --service names the service's place for one call of recs-db`; beyond the 143, as the service answers
   - 556, `# UI-125: The reply recs-db gives when it refuses a file`, above `assert ended(["propose", path], {:place, place}) == {"1\n", "#{path}:6: a record of KIND F is no...`: `# BR-229: A file or object not wholly in its form is refused whole`
   - 647, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert ended == {"2\n", "", warned <> said},`: `# UI-126 §1, §2, §5, §6: The reply recs-db gives when it is called wrongly`

   recs_db/test/recs_db/proposal_file_test.exs, 2:
   - 73, `# UI-125: The reply recs-db gives when it refuses a file`, above `assert ProposalFile.read(p) ==`: `# UI-125 §1: The reply recs-db gives when it refuses a file`
   - 84, `# UI-125: The reply recs-db gives when it refuses a file`, above `assert ProposalFile.read_revision(r) ==`: `# UI-125 §1: The reply recs-db gives when it refuses a file`

   recs_db/test/recs_db/record_in_file_test.exs, 1:
   - 327, `# UI-125: The reply recs-db gives when it refuses a file`, above `assert refused(text) ==`: `# UI-125 §1: The reply recs-db gives when it refuses a file`

   recs_db/test/recs_db/record_text_test.exs, 1:
   - 578, `# UI-125: The reply recs-db gives when it refuses a file`, above `assert form("IO", io_list("rule", entries)) == {:error, at, refused},`: `# UI-125 §1: The reply recs-db gives when it refuses a file`

3. The comments of the tests of the service, 25 places in 7 files, lead to the section, or to the record, that carries the claim.

   service/test/recs_service/edge_moves_reads_test.exs, 6:
   - 312, `# UI-131: The reply that lists a record's edges`, above `assert Reads.cites(c, "UC-2") == [edge("2", "CITES", "UC-4", "Renew a loan", ["5"]) | named],`: `# UI-131 §2: The reply that lists a record's edges`
   - 316, `# UI-131: The reply that lists a record's edges`, above `assert Reads.cites(c, "UC-2", as_of: made) == [edge("2", "CITES", "UC-1", "Renew a loan", ["4"])...`: `# UI-131 §2: The reply that lists a record's edges`
   - 320, `# UI-131: The reply that lists a record's edges`, above `assert Reads.cites(c, "UC-3") == [edge(nil, "CITES", "UC-1", "Renew a loan", [], "Superseded")],`: `# UI-131 §2: The reply that lists a record's edges`
   - 333, `# UI-132: The reply that lists the records with an edge to a record`, above `assert given.(c, "UC-1", all: true) == having,`: `# UI-132 §2: The reply that lists the records with an edge to a record`
   - 341, `# UI-132: The reply that lists the records with an edge to a record`, above `assert Reads.cited_by(c, "UC-1", all: true, as_of: made) == [citing("UC-2", "2", "CITES", "Return...`: `# UI-132 §2: The reply that lists the records with an edge to a record`
   - 347, `# UI-132: The reply that lists the records with an edge to a record`, above `assert Reads.cited_by(c, "UC-4", all: true) == [citing("UC-2", "2", "CITES", "Return a book", ["5...`: `# UI-132 §2: The reply that lists the records with an edge to a record`

   service/test/recs_service/web_test.exs, 5:
   - 101, `# UI-119: The reply that shows a record`, above `assert {404, %{"error" => "no record #{id}"}} == call(ctx, :get, "/records/#{segment}"),`: `# UI-119 §4: The reply that shows a record`
   - 182, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, with 183, `# IO-182 §3: Exit statuses and streams of recs-db`, under it, above `assert match?({200, %{"record" => %{"id" => "BC-99"}}}, call(ctx, :get, "/records/BC-99")), "the...`: both give way to `# ADR-175 §Consequences: Manage concurrent access to the records through a service we ship`
   - 284, `# UI-126: The reply recs-db gives when it is called wrongly`, above `assert {404, %{"error" => error}} = call(ctx, :get, path),`: `# UI-126 §5: The reply recs-db gives when it is called wrongly`
   - 306, `# UI-130: The reply that names each record standing at one version and not the other`, above `assert {200, %{"version" => ^before, "records" => []}} =`: `# UI-130 §1: The reply that names each record standing at one version and not the other`
   - 312, `# UI-130: The reply that names each record standing at one version and not the other`, above `test "since refuses a later version earlier than the other with 422, naming both", ctx do`: `# UI-130 §2: The reply that names each record standing at one version and not the other`

   service/test/recs_service/reads_test.exs, 3:
   - 348, `# UI-130: The reply that names each record standing at one version and not the other`, above `test "since names no record where none stands at one version and not the other", %{writer: w, con...`: `# UI-130 §1: The reply that names each record standing at one version and not the other`
   - 361, `# UI-130: The reply that names each record standing at one version and not the other`, above `test "since refuses a later version earlier than the other, naming both", %{writer: w, conn: c} do`: `# UI-130 §2: The reply that names each record standing at one version and not the other`
   - 368, `# UI-130: The reply that names each record standing at one version and not the other`, above `test "since against the same version names no record", %{writer: w, conn: c} do`: `# UI-130 §1: The reply that names each record standing at one version and not the other`

   service/test/recs_service/edge_moves_agree_test.exs, 1:
   - 191, `# UC-198: Abandon a proposal`, above `test "abandoning the proposal moves nothing", %{writer: w, conn: c} do`: `# UC-198 §2: Abandon a proposal`

   service/test/recs_service/relate_test.exs, 3:
   - 86, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, with 87, `# IO-182 §3: Exit statuses and streams of recs-db`, under it, above `assert [{:ok, [%{"n" => 1}]}, {:ok, [%{"n" => 1}]}] == on_every_connection(c, &Relate.query(&1, "...`: both give way to `# ADR-175 §Consequences: Manage concurrent access to the records through a service we ship`
   - 99, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, with 100, `# IO-182 §3: Exit statuses and streams of recs-db`, under it, above `assert match?({:ok, %{proposal: _}}, propose(w, use_case_leading_to([draft("BR", "?late")]) ++ [d...`: both give way to `# ADR-175 §Decision: Manage concurrent access to the records through a service we ship`
   - 129, `# UI-144: The reply recs-db gives when the service cannot be reached or fails`, with 130, `# IO-182 §3: Exit statuses and streams of recs-db`, under it, above `assert {:ok, [%{"n" => n}]} == Reads.read(c, "RETURN #{n} AS n"), "the read after #{2 * n} refuse...`: both give way to `# ADR-175 §Consequences: Manage concurrent access to the records through a service we ship`

   service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs, 5:
   - 133, `# UI-96: The end of a reply that refuses a record change`, above `assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],`: `# ADR-175 §Consequences: Manage concurrent access to the records through a service we ship`; beyond the 143
   - 153, `# UI-96: The end of a reply that refuses a record change`, above `assert match?({:ok, %{"history" => [], "retires" => [], "moves" => [],`: `# UC-194 §i1: Agree to a proposal`; beyond the 143
   - 159, `# UC-194: Agree to a proposal`, above `assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-1")),`: `# UC-194 §i1: Agree to a proposal`
   - 178, `# UI-96: The end of a reply that refuses a record change`, above `assert match?({:ok, %{"history" => [], "records" => [], "moves" => [],`: `# UC-194 §i1: Agree to a proposal`; beyond the 143
   - 184, `# UC-194: Agree to a proposal`, above `assert match?({:ok, %{status: "Accepted"}}, Reads.show(c, "UC-1")) and match?({:ok, %{status: "Ac...`: `# UC-194 §i1: Agree to a proposal`

   service/test/rules/a_proposed_records_text_cites_a_record_with_no_words_of_its_own_test.exs, 2:
   - 25, `# UI-106: The reply that says why a write rule refused a record change`, above `assert propose(w, fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]")) ==`: goes, with nothing in its place; `BR-244 §2: A proposed record's text cites a record with no words of its own`, cited two lines above it, carries the claim
   - 128, `# UI-96: The end of a reply that refuses a record change`, above `assert Reads.show(c, "UC-2") == proposed,`: `# BR-244: A proposed record's text cites a record with no words of its own`

Citations of a whole record in these files that stay, each judged beside what it stands above:
- recs_db/lib/recs_db/cli.ex, `UI-126: The reply recs-db gives when it is called wrongly` at lines 55, 80 and 102: which commands and options recs-db reads is in its opening words, and no section says it, from inference 159.
- recs_db/lib/recs_db/cli.ex, lines 221, 287 and 647, and cli_test.exs, lines 2130, 2339 and 2530: the code or the test covers the opening words of its reply and what a section of it says, and a citation of the whole holds both, from inference 157.
- cli_test.exs, UI-126 above each check that no request is sent and the file left as it was, and above the checks that an option is read or listed: the opening words, from inference 159.
- Each other citation of `UI-125: The reply recs-db gives when it refuses a file` in these files, but where one entry's keys hold more than one thing out of their form; of `UI-144: The reply recs-db gives when the service cannot be reached or fails` where the service answers 500 or more, or 404 for a category's projection; and of the replies that show, list or name records: the situation is the one of the opening words.
- main_test.exs line 537, UI-144 above a file for the place that cannot be read: no section names that situation, and the opening words are the nearest.
