# The tests tidied: what each rests on is cited, and a check that fails says what it asserts

Each task below opens with its own `carried-out:` line, false until it is carried out.

**Goal:** who reads a test, or sees it fail, is told what it asserts and which record it rests on; nothing is checked less; and a test of each suite fails from then on where a test cites nothing. The record keeper's direction, 2026-12-31: (d) of "The list looked at again" in rework.org; the test of the citations was agreed after it.

**Why here, and not under docs/trf/:** `IO-188: The files of a change's plans and inferences` keeps there the plans of a change of the records, and no record changes here.

**From** congruence at 86a727fa, with the libraries of 2027-01-01 merged, in the worktree .worktrees/tests-2027-01-01, on the branch tests-2027-01-01.

## What is still so

Counted again at ee949b60, the tests read as Elixir reads them: 1,385 tests, 476 of recs-db and 909 of the service, a test made in a loop counted once. The merge of the libraries added two to the service's since, which cite a heading of the knowledge base.

| The box in rework.org | Then | Now | What is done |
|---|---|---|---|
| Check messages that name a record (epic check 34) | 19 | 0 | Nothing. The 30 messages that hold an identifier say which record a list gives: it is what is asserted. |
| Checks with no citation above them, in a test that has one elsewhere (epic check 34) | about 29 | 50 | 4 cited. The others stay: 41 set the case up, as that a vector is held before the search asked about, and rest on nothing; 5 are listed below. |
| Tests that cite nothing, in them or right above (tasks 4 and 5 of the comment pass) | 168 | 173 | 158 cited; fifteen are left, listed below. Of the 1,212 others, 1,207 cite a record and 5 a heading of the knowledge base. |
| `assert PATTERN = expression` with a message that is not shown | 79 | 133 | All: 124 in tests, 9 in helpers. |
| `BR-309: A file or object not wholly in its form is refused whole` cited whole | | 207 places | 19 take the section that holds the case: 18 in tests, 1 in proposal_file.ex. The others are of a form that no example holds, and stay whole. |
| start_test.exs citing BR-254 §5 with no name file | 1 | 0 | Nothing: the test has had its checkout with a name file since the third user story of the comment pass. |
| Held twice: checkout!, and what asks over HTTP | 2 | 2 | Held once. So is a query of a proposal's moves, which two files held word for word. |
| Variables unset that the service does not read | 3 | 3 | RECS_RUN_RELATE, RECS_RELATE_ADDRESS and XDG_DATA_HOME are left as they are. |
| The test that no Lean is left running reads every process of the machine | | 1 | It looks for its own. |

Not taken out: two tests of a file out of the form of a place, in place_test.exs and config_test.exs, and two of the order of rows, in two rules' files, have the same body. Each pair tries two things, recs-db and the service, or two rules, and `BR-238: A test is removed or loosened only where a record it cites was withdrawn` keeps both.

## What the records say

- `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`: a check's message says what it asserts; the record it rests on is a citation line above it.
- `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: no test goes, and none checks less.
- `BR-239 §1, §2: A test uses the tests' own fixtures and setup before adding its own`: what two files held goes to relate_case.ex, which they use.

## What counts as a citation

A line in the test or right above it, a tag between them or not, of a record or of a heading of docs/knowledge-base/. One above the test's describe, above its loop, or at the top of the file is not enough. `ADR-182 §Decision, §Context: A comment in code or a test is a citation and nothing else` has the record a check rests on cited on a line above it, and the agent reading code follows each citation from there: one at the top of a file says of no test that it rests on it, and 53 tests had no other. `ADR-182 §Consequences: A comment in code or a test is a citation and nothing else` leaves code that rests on no record with no comment; a test is there for what a record says, or for a technical operation a heading explains, so each test has one of the two.

Two tests made in a loop, in start_copy_test.exs, have their three citations moved from above the loop to above each. Four whose checks are in a helper that cites are given the same above them.

## Fifteen tests no record gives

Each was searched for by what it asserts, and the nearest records opened. The five of (8) to (10) were found after the citations were written: each had been given one, and the cited section does not carry what the test asserts. They wait for the record keeper, and task 7 for them. By what one rule could say:

- (1) A record asked for by the identifier it had before it was renumbered. former_id_test.exs, "lineage of an old identifier answers for the renumbered record" and "search matches an old identifier". Searched: renumbered identifier earlier; lineage successor earlier identifier renumbered. Nearest: `UI-185 §5: The reply that shows a record`, which gives it for show alone; `BR-281: A search finds by its words each record that holds any of them` even has a search find by title, text and section alone.
- (2) What the service answers to a request that lacks what it needs. web_test.exs, "since with no version is refused", and check_copy_test.exs, "a check that names no copy is refused". Searched: unknown path HTTP 404 answers; check copy; since. Nearest: `UI-183 §3: The reply recs-db gives when it is called wrongly`, which recs-db gives without asking the service, so recs-db never sends either; `UI-130: The reply that names each record standing at one version and not the other`; `UI-150: The reply that says whether the copy holds a record change the records store lacks`.
- (3) The order of identifiers of a prefix that is no category's. ordering_test.exs, "identifiers of any other prefix come after PERF", and proposal_file_test.exs, "the records whose edges move and whose prefix is F, UW or MSG come after PERF". Searched: other prefix; order prefix number. Nearest: `DD-63: Identifier`, which orders the ten categories, and `DD-54: Category`, which has no other. No record has such an identifier.
- (4) What a binary says where it cannot unpack itself. recs-db's binary_test.exs, "where HOME cannot be written into it ends 1, saying so in one line", and 4 checks of the same words in three tests beside it. Searched: unpacks HOME binary; cannot be unpacked; home folder. Nearest: `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own`, which says where it is unpacked, and `IO-182 §1: Exit statuses and streams of recs-db`, which does not have this outcome.
- (5) An agreement sent as a dry run. cli_test.exs, "a dry-run accept prints that the change would be applied". Searched: dry run agreement. Nearest: `UI-124: The reply recs-db gives to a dry run nothing refuses`, which names a proposal and a revision alone, and `IO-192 §dry_run: An agreement or an abandonment as sent to the service`, by which recs-db sends no such thing.
- (6) Words that stand twice in a record's text, where the move of an edge rewrites one of the two. edge_moves_test.exs, "a field that occurs twice in the text, decided differently, raises". Searched: twice text moved edge; field section text span; field of a record. Nearest: `ADR-225 §Decision: Move an edge to a superseded record's successor, in place` and `IO-230 §fields: A proposal as sent to the service`; neither says which of the two a field is read from.
- (7) A version that is none. stamp_test.exs, "nil stays nil". Searched: version string nanosecond; no version. Nearest: `ADR-151 §Consequences: Pass each version as a string, to the nanosecond`. With the line of stamp.ex taken out that the test is of, the suite of the service fails in this test alone (its search by vectors, its reads with Cypher and its fetching not run): nothing else tried gives the service a version that is none.
- (8) The move of an edge handed a field or a section that is no span of the record's text. edge_moves_test.exs, "a field that is no span of the text raises" and "a section that is no span of the text raises". Each lost `IO-230 §fields` or `IO-230 §sections: A proposal as sent to the service`, which say that the text holds them and nothing of what raises where it does not. Searched: span of the text raises field section move. Nearest: those two and `ADR-225 §Decision: Move an edge to a superseded record's successor, in place`.
- (9) Blank lines recs-db reads past. record_text_test.exs, "an architectural decision's section text has no blank line before or after" and "blank lines outside the lean block are read as blank". The first lost `IO-204 §section: The text of an architectural decision`, which gives a section's text as its body, every line up to the next heading, and nothing of leaving a blank one out; the second lost `IO-226: The text of a data description`, whose grammar gives no line outside the block but the one of citations. Searched: blank line section text; blank lines data description lean block. Nearest: those two and `BR-201: recs-db reads no line of a block as a heading, edge or section`.
- (10) A use of a UL term only proposed, listed by the check of the citations. reads_test.exs, "a use of a proposed UL term is stale as before". It lost `UI-178 §3: The reply that says what a check of the citations finds`, which is what is said where no such edge is found; the record lists the edges to a record that no longer stands, which says nothing of one that never stood. Searched: proposed UL term check citations. Nearest: `UI-178: The reply that says what a check of the citations finds`.

One check more has no record, in a test that cites one: what the service logs of a vector it could not make, in vectors_test.exs.

Cited for a part, as inference 164 of docs/trf/2026-12-24T16:10:05.251601304Z/inferences.md has it, the other part on no record: that a text is shown to its end where a block in it is not closed (cli_test.exs); and that of a file's several faults recs-db gives the one on the lowest line (proposal_file_test.exs 7, record_in_file_test.exs 3).

## Inferences

- Inference 1: The form of each citation is that of the comment pass, inferences 149 to 165 and 195 of docs/trf/2026-12-24T16:10:05.251601304Z/inferences.md: one line above the test for each record all its checks rest on, a line above a check that rests on another, an example where the test plays it out and the record whole where none is the case, nothing where no record gives it.
- Inference 2: A check that sets the case up is given no citation: it asserts that the case is the one meant, which no record says.
- Inference 3: `BR-309 §8: A file or object not wholly in its form is refused whole` is cited where the value refused breaks an invariant the test cites beside it, as the code's own citations have it; §1 where a file in its form is sent; §3 and §6 where the edge name or the title is the one not held.
- Inference 4: The message is shown by a macro, and the 133 checks are not rewritten as `assert match?(…)`: that would leave out the value and the variables the pattern binds, which later checks read. The macro's failure gives the message, the pattern and the value, as inference 195 of the comment pass asks.
- Inference 5: A helper of one line that two files hold stays in both: to share it would cost a name more than it saves. So with refused_lines and assert_refused, which differ in what they ask of standard error.
- Inference 6: The test of a Lean left running is not loosened: it ran on any Lean at the one path, and so it failed on another program's; its own Lean is still looked for by its arguments, and the folders by their names, and it is seen to fail on each.
- Inference 7: A numbered condition in the text of a UI record the store keeps no sections of, as `UI-157 §1: The reply that lists the records a search finds`, is cited by its number, as the tests already do.
- Inference 8: `UI-178 §3: The reply that says what a check of the citations finds` does not carry that a use of a UL term only proposed is listed: it is the line said where no standing record has an edge to a record that no longer stands, and the test asserts that an edge is listed. The test is one of the fifteen.
- Inference 9: `UI-184: The reply recs-db gives when the service cannot be reached or fails` carries the service's answer to a path it does not know, as it has the service answer that it does not know what it is asked.
- Inference 10: Three tests perform a technical operation no heading explained, and each has an entry of its own in the knowledge base, with its run: the codepoints of an offset, a child's shutdown, and the stop of a server that has ended. None restates a record.
- Inference 11: The test of the citations is one file in each suite, the same but for its module's name: the two share no code, and neither suite reads the other's folder. It excepts no test by name, as a list of exceptions would be where the next test without a record goes.
- Inference 12: The test of the citations comes after the record keeper's answers to the fifteen: with it in place before, the suites would fail.
- Inference 13: A runner is given scripts that find a test by its name, not patches, for tasks 2 to 5: congruence may change a file first, as the libraries' branch did to three.

## Every task

Every command is run in bash, never zsh, from the root of the task's own worktree, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported; at the task's end it is removed after `chmod -R u+w $P`. The service at 127.0.0.1:4790 is read only, and only in the step that says so; its records store, port 4791, the graphics cards and the ~/.local/share/ of this machine are left alone; signal no process you did not start. Nothing is published, pushed or installed. Where a check does not say what its step has it say, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=rework-material/plans/2027-01-01-test-tidying.md
       block() { printf '%s\n' "$(sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p')" | sed '/./,$!d'; }
       n=0; for name in env.sh names.exs match.exs cite.py sect.py titles.txt rows.txt secs.txt same.sh; do n=$((n + 1)); block $n >$P/$name; done
       dd=test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs

The service's libraries are taken as the main checkout has them, which are at mix.lock: where mix says "lock mismatch", stop. Each run of tests is in a subshell that reads env.sh first; the first compiles for some 3 minutes, and gives two warnings of boltx's own code, which are as before: a check that says "no warning" means no other.

Task 1 goes first and alone. Tasks 2, 3, 4 and 5 go side by side, each by a runner of its own, in a worktree of its own made from tests-2027-01-01 once task 1 is committed: `git worktree add .worktrees/tests-2027-01-01-a -b tests-2027-01-01-a tests-2027-01-01`, and b, c and d. No two change one file, and each has processor cores of its own. Task 6 goes after them, and task 7 last, once the record keeper has answered for the ten tests.

## The tools

What each file of $P holds; the lines above write them.

1. env.sh: the home and the network the tests run in.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(command ls --color=never -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate RECS_LEAN_BIN=$lean
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       tests() {
         said=$P/out/$1 part=$2; shift 2
         (cd $part && TESTS_RUN=$said.names own_network taskset -c ${cores:-8-15} nice elixir -r $P/names.exs -S mix test --formatter ExUnit.CLIFormatter --formatter TestsRun "$@" >$said 2>&1)
         grep -E '^ +[0-9]+\) test|^[0-9]+ tests?, |warning:|error:' $said
       }

2. names.exs: each test run, by name, with how it ended and its milliseconds.

       defmodule TestsRun do
         use GenServer
         def init(_), do: {:ok, File.open!(System.fetch_env!("TESTS_RUN"), [:write, :utf8])}
         def handle_cast({:test_finished, t}, f) do
           state = case t.state do nil -> "passed"; {s, _} -> to_string(s) end
           IO.puts(f, "#{state}\t#{inspect(t.module)}\t#{t.name}\t#{div(t.time, 1000)}")
           {:noreply, f}
         end
         def handle_cast(_, f), do: {:noreply, f}
       end

3. match.exs: `assert PATTERN = expression, message` becomes assert_match.

       # match.exs FILES: each `assert PATTERN = expression, message` of these files calls assert_match, which the file imports
       for path <- System.argv() do
         source = File.read!(path)

         {_, at} =
           source
           |> Code.string_to_quoted!(columns: true)
           |> Macro.prewalk([], fn
             {:assert, m, [{:=, _, _}, _]} = n, acc -> {n, [{m[:line], m[:column]} | acc]}
             n, acc -> {n, acc}
           end)

         lines =
           Enum.reduce(at, String.split(source, "\n"), fn {l, c}, lines ->
             List.update_at(lines, l - 1, fn line ->
               {before, "assert" <> rest} = String.split_at(line, c - 1)
               before <> "assert_match" <> rest
             end)
           end)

         import_after_use = fn text, line -> Regex.replace(~r/^(  use ExUnit\.Case.*\n)/m, text, "\\1\n  #{line}\n", global: false) end

         imported =
           cond do
             at == [] -> & &1
             String.starts_with?(path, "recs_db/") -> &import_after_use.(&1, "import RecsDb.TestMatch")
             source =~ ~r/^  (use RecsService\.RelateCase.*|import RecsService\.RelateCase)$/m -> & &1
             source =~ "import RecsService.RelateCase, only: [" -> &String.replace(&1, "import RecsService.RelateCase, only: [", "import RecsService.RelateCase, only: [assert_match: 2, ")
             true -> &import_after_use.(&1, "import RecsService.RelateCase, only: [assert_match: 2]")
           end

         File.write!(path, lines |> Enum.join("\n") |> imported.())
         if at != [], do: IO.puts("#{length(at)} #{path}")
       end

4. cite.py: the citations, each above its test, or above its check where the row names one after ||.

       import re,sys
       # cite.py TITLES ROWS ROOT [FILE...]
       titles=dict(l.rstrip('\n').split(': ',1) for l in open(sys.argv[1]) if ': ' in l)
       root=sys.argv[3]; only=set(sys.argv[4:])
       path=None; lines=None; done=0
       def save():
           if path: open(f'{root}/{path}','w').write('\n'.join(lines))
       def whole(c):
           i=c.split(' ',1); return f'# {c}: {titles[i[0]]}'
       def find(what):
           hits=[i for i,l in enumerate(lines) if re.match(r' *test "',l) and what in l]
           if len(hits)!=1: sys.exit(f'{path}: {len(hits)} tests hold: {what}')
           return hits[0]
       for row in open(sys.argv[2]):
           row=row.rstrip('\n')
           if not row.strip(): continue
           if row.startswith('@ '):
               save(); path=row[2:]
               if only and path not in only: path=None; continue
               lines=open(f'{root}/{path}').read().split('\n'); continue
           if path is None: continue
           what,cites=row.rsplit(' | ',1)
           new=[whole(c) for c in cites.split('; ')]
           if ' || ' in what:
               what,check=what.split(' || ')
           else: check=None
           at=find(what); indent=re.match(' *',lines[at]).group()
           end=next(i for i in range(at+1,len(lines)) if lines[i]==indent+'end')
           if check:
               hits=[i for i in range(at+1,end) if check in lines[i]]
               if len(hits)!=1: sys.exit(f'{path}: {len(hits)} lines of "{what}" hold: {check}')
               at=hits[0]; indent=re.match(' *',lines[at]).group()
           else:
               while lines[at-1].strip().startswith('@tag'): at-=1
           lines[at:at]=[indent+n for n in new]; done+=1
       save(); print(done,'places cited')

5. sect.py: `BR-309 §1, §3, §6, §8: A file or object not wholly in its form is refused whole`, where it was cited whole.

       import re,sys
       # sect.py ROWS ROOT [FILE...]: each `# BR-309: ` above or in the test or function named takes its section
       root=sys.argv[2]; only=set(sys.argv[3:]); path=None; n=0
       def save():
           if path: open(f'{root}/{path}','w').write('\n'.join(lines))
       for row in open(sys.argv[1]):
           row=row.rstrip('\n')
           if not row: continue
           if row.startswith('@ '):
               save(); path=row[2:]
               if only and path not in only: path=None; continue
               lines=open(f'{root}/{path}').read().split('\n'); continue
           if path is None: continue
           what,sec=row.rsplit(' | ',1)
           hits=[i for i,l in enumerate(lines) if re.match(r' *(test "|def )',l) and what in l]
           if len(hits)!=1: sys.exit(f'{path}: {len(hits)} hold: {what}')
           at=hits[0]; indent=re.match(' *',lines[at]).group()
           end=next(i for i in range(at+1,len(lines)) if lines[i]==indent+'end')
           while lines[at-1].strip().startswith('#'): at-=1
           was=n
           for i in range(at,end):
               if lines[i].strip().startswith('# BR-309: '): lines[i]=lines[i].replace('# BR-309: ',f'# BR-309 §{sec}: '); n+=1
           if n==was: sys.exit(f'{path}: no whole BR-309 at: {what}')
       save(); print(n,'citations given their section')

6. titles.txt: the title of each record cited.

       ADR-151: Pass each version as a string, to the nanosecond
       ADR-175: Manage concurrent access to the records through a service we ship
       ADR-191: Keep a node for each move of an edge
       ADR-192: Hold each proposal as a node, agreed to or abandoned whole
       ADR-196: Keep the history of the records as times and status-change nodes
       ADR-221: Write each edge in a record's text with no record name
       ADR-228: Read what recs-db is called with by OptionParser's rules
       BR-201: recs-db reads no line of a block as a heading, edge or section
       BR-211: A proposal has a title
       BR-218: recs-db writes a review file whole, at the path asked for
       BR-256: However the service ends, nothing it started still holds its records store
       BR-266: --service names the service's place for one call of recs-db
       BR-273: A start takes only a folder not there or empty
       BR-278: recs-db points the service's refusal at the named record's heading
       BR-281: A search finds by its words each record that holds any of them
       BR-306: recs-db writes the identifiers the service drew into the file
       BR-309: A file or object not wholly in its form is refused whole
       BR-310: recs-db does not send a file twice
       BR-316: A file or object is read in any case or order only where this rule says
       BR-318: An identifier takes the place of a handle only inside an edge
       BR-322: A read with Cypher finds only records that stand, unless asked for all
       BR-324: recs-db refuses a file that shows it would break an invariant
       DD-54: Category
       DD-63: Identifier
       DD-64: Proposal
       IO-107: A block in a record's text
       IO-182: Exit statuses and streams of recs-db
       IO-191: A revision as sent to the service
       IO-197: The service's answer to a record change
       IO-203: A revision file
       IO-204: The text of an architectural decision
       IO-213: A time given to recs-db
       IO-215: recs-db's answer under --json
       IO-220: A review file
       IO-224: A proposal file
       IO-225: An edge in a record's text
       IO-226: The text of a data description
       IO-229: A record in a file
       IO-230: A proposal as sent to the service
       IO-231: A handle or an identifier in a file
       SG-42: A record name in a reply recs-db gives
       UC-313: Start the records service
       UI-93: The reply that lists the open proposals
       UI-117: The reply that lists the records a record supersedes and its successors
       UI-123: The reply recs-db gives when a proposal is made
       UI-124: The reply recs-db gives to a dry run nothing refuses
       UI-125: The reply recs-db gives when it refuses a file
       UI-148: The reply that lists the records with an edge to a record
       UI-157: The reply that lists the records a search finds
       UI-158: The reply the service gives when a start fails
       UI-162: The reply that says which data descriptions Lean does not compile
       UI-165: The reply recs-db gives to a read with Cypher
       UI-170: The reply recs-db gives when the service refuses a record change
       UI-173: The reply recs-db gives when asked for a proposal
       UI-177: The reply that lists a record's edges
       UI-178: The reply that says what a check of the citations finds
       UI-179: The reply that shows a use case and the records it has edges to
       UI-180: The reply that lists a projection's records
       UI-184: The reply recs-db gives when the service cannot be reached or fails
       UI-185: The reply that shows a record
       docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org: A raw file on /dev/stdout gives the cause of a failed write, which IO.write hides behind :terminated
       docs/knowledge-base/a-supervisor-kills-a-child-that-has-not-ended-within-its-shutdown-before-it-has-ended-what-it-started.org: A supervisor kills a child that has not ended within its shutdown, before it has ended what it started
       docs/knowledge-base/genserver-stop-of-a-server-that-has-ended-exits-and-a-caller-that-traps-exits-outlives-a-server-it-is-linked-to.org: GenServer.stop of a server that has ended exits, and a caller that traps exits outlives a server it is linked to
       docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org: String.length counts a carriage return and line feed as one character, and String.to_charlist gives two

7. rows.txt: the citations.

       @ recs_db/test/recs_db/proposal_file_test.exs
       a proposal file is read as the propose payload | IO-224; IO-230
       each handle's title is given | UI-170 §4
       each handle a revision file adds is given with its title | UI-170 §4
       each retired record's title is given for checking | BR-309 §6; BR-278
       a file with no title is refused at its first line | BR-309; IO-224 §title; UI-125
       a keyword the file does not read is refused at its line | BR-309; IO-224; UI-125
       a file that carries a proposal keyword was sent already | BR-310 §1
       a record headed by an identifier is refused at its heading | BR-309; IO-224 §record; UI-125
       a retirement with no reason is refused at its heading" | BR-309; IO-224 §retirement; UI-125
       a handle that heads no record of the file is refused | BR-324 §2
       the fault on the lowest line of the file is the one given | BR-324 §2; UI-125
       a handle headed by a record that cannot be read | BR-309; IO-229 §kind; UI-125
       a proposal keyword on line 3 is refused ahead | BR-310 §1
       a missing title is refused at line 1 ahead | BR-309; IO-224 §title; UI-125
       an unheaded handle in the edges of a record that cannot be read | BR-324 §2; UI-125
       a Move heading is sent as the moves | IO-224 §move; IO-230 §moves
       several edges of one kind under one Move | IO-224 §move; IO-230 §moves
       a Move under an edge name it does not read | BR-309 §3; IO-224 §move; UI-125
       a Move to a name that heads no record of the file | BR-324; DD-64 §v6; UI-125
       a moved record's title is given for checking | IO-224 §move
       a Move fault on a later line yields | BR-309; IO-229 §kind; UI-125
       a Move fault on an earlier line is given ahead | BR-324; DD-64 §v6; UI-125
       a Move with no drawer is refused | BR-309; IO-224 §move; UI-125
       a Move with a drawer of no edge line | BR-309; IO-224 §move; UI-125
       a Move line that is no move of an edge | BR-309; IO-224 §move; UI-125
       a title the records database holds passes | BR-309 §1, §6
       a title the records database does not hold for its identifier | BR-309 §6
       an identifier the records database does not hold | BR-309; IO-224 §retirement; UI-125
       write_pairs writes nothing into a block | BR-306 §1; BR-201
       write_pairs leaves the file as it was when it cannot write a temporary file | BR-306 §5; UI-123 §1
       write_pairs gives no IDENTIFIER | BR-306
       an open proposal shows each record's text | IO-220 §proposal-identifier, §proposal-title, §status, §entry, §retired
       an accepted proposal that only retires has no entry | IO-220 §status, §retired
       an abandoned proposal still shows what it proposed | IO-220 §status, §entry
       each entry's text shows each edge with the citation | IO-220 §entry; IO-225
       the review file gives each edge the proposal moves | IO-220 §moved
       the records whose edges move come after the retirements | IO-220 §moved, §retired; DD-63
       a revision replaces a record by its identifier and removes a retirement | IO-203 §title, §record-headed-by-an-identifier, §removal; IO-191
       a revision gives a new title and rewords | IO-203 §title, §retirement; IO-191 §title, §retires
       a revision's Move names its successor by identifier | IO-203 §move; IO-191 §moves
       a revision file with no revises is refused | BR-309; IO-203 §revises; UI-125
       a removal with text under it is refused at that line | BR-309 §4
       one identifier named twice is refused at the second | BR-309; IO-203; UI-125
       a Move to a handle the file does not add | BR-324; IO-203 §move; UI-125
       a record the file adds that already carries an identifier | BR-310 §2
       a keyword the revision file does not read | BR-309; IO-203; UI-125
       a revises that is no identifier is refused | BR-309; IO-203 §revises; UI-125
       a removal of a name that is no identifier is refused | BR-309; IO-203 §removal; IO-231 §identifier; UI-125
       a removal of a non-identifier with text under it | BR-309; IO-203 §removal; IO-231 §identifier; UI-125
       @ recs_db/test/recs_db/record_in_file_test.exs
       a UL term's bounded context is a BELONGS_TO edge | IO-229 §belongs_to
       edge names are read in any case, and the identifier drawn | BR-316 §1; IO-229 §identifier
       a record of a category with no form for fields and sections | IO-229 §text; IO-230 §fields, §sections
       an edge name written twice is refused | BR-309; IO-229; UI-125
       a line in the edges that is no edge | BR-309; IO-229; UI-125
       a record with no KIND is refused | BR-309; IO-229 §kind; UI-125
       a KIND that is no category's prefix is refused | BR-309; IO-229 §kind; DD-54; UI-125
       a feature or a user workflow is refused | BR-309; IO-229 §kind; DD-54; UI-125
       a handle in an edge or in the text that heads a record of the file is read | BR-324 §1
       a handle in an edge that heads no record of the file is refused at the edge's line | BR-324 §2
       a handle in the text that heads no record of the file is refused at its line, but not inside a block | BR-324; BR-201
       a bare handle in the text, in prose or in a block | BR-324; BR-318 §2; BR-201
       two records headed by one handle are refused at the second | BR-324 §3
       a KIND fault on an earlier line is given before | BR-309; IO-229 §kind; UI-125
       the earliest fault by line is given | BR-324 §2; UI-125
       a handle elsewhere in a lean block is plain text | BR-201
       the fault given is the one at the lowest line of the text | BR-324; UI-125
       @ recs_db/test/recs_db/record_text_test.exs
       a data description's invariants are its sections | BR-201 §3; IO-226 §violation
       a data description with anything outside its lean block | BR-309; IO-226
       a data description with a second block is refused | BR-309; IO-226
       invariants not numbered 1, 2, 3 in order | BR-309 §5; IO-226
       a data description's invariant after a line of citations | BR-309 §5; IO-226
       a data description's line of citations after its block | BR-309; IO-226
       a data description's second line of citations | BR-309; IO-226
       a data description's line before its block that is not citations | BR-309; IO-226
       a data description's line of citations holds its IMPORTS edges | IO-226
       @ recs_db/test/recs_db/main_test.exs
       an output that cannot take the write ends recs-db with an error | docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org
       an output closed early ends recs-db quietly | IO-182 §0
       --service=URL, before the command or after it, reaches the service at URL | BR-266 §1; ADR-228 §Consequences
       a service that fails with an answer holding bytes that are not UTF-8 | UI-184; IO-182 §3
       a service that fails with an answer of UTF-8 letters outside ASCII | UI-184; IO-182 §3
       under LC_ALL=C a service that fails ends 3 | UI-184; IO-182 §3
       @ recs_db/test/recs_db/cli_test.exs
       show names the record by its record name | UI-185
       show passes a stamp to read as of | IO-213
       show cites each cited record by record name | UI-185; UI-177
       show writes each edge in the text with the citation | UI-185; IO-225
       an edge with no sections is shown with the record name alone | UI-185; IO-225
       text inside a block is shown as it is | UI-185; IO-107
       show --as-of fills in from the edges | UI-185; ADR-191 §Consequences
       a citation of a record that is not among the edges is shown | UI-185; ADR-221 §Decision
       an unclosed block runs to the end of the text | UI-185
       show fills the text of a section | UI-185; IO-225
       a section holds no space, so a citation with one | IO-225
       context fills the text of a section of a cited record | UI-179; IO-225
       context writes each edge in the texts | UI-179; IO-225
       a record not in the store is said to be missing | UI-185 §4; IO-182 §1
       search lists each record by record name | UI-157 §1; SG-42
       uses, cites and cited-by list records by record name | UI-148; SG-42
       lineage lists predecessors and successors by record name | UI-117 §1; SG-42
       projection lists the record names of a kind | UI-180; SG-42
       projection with --json gives the raw answer | IO-215
       propose sends the proposal file as one propose operation | UI-123; IO-230
       check form sends the proposal file as a dry run | UI-124; IO-230 §dry_run
       retire proposes one retirement, with its reason | IO-230 §title, §source, §retires; UI-123
       a refused record change names each broken rule | UI-170; IO-182 §1
       --json prints the service's answer as it came | IO-215
       proposal --file writes the review file | UI-173 §4; BR-218 §1; IO-220
       read sends Cypher and prints the rows || JSON.decode!(out) == | UI-165
       @ recs_db/test/recs_db/binary_test.exs
       an answer that cannot be written leaves no crash dump || no space left on device | docs/knowledge-base/a-raw-file-on-dev-stdout-gives-the-cause-of-a-failed-write-which-io-write-hides-behind-terminated.org
       @ service/test/recs_service/reads_test.exs
       show gives a record with its status, history, sections and citations | UI-185; ADR-196 §Consequences
       show of a record not in the store is not found | UI-185 §4
       cited_by gives what cites a record | UI-148
       uses gives the records that use a UL term | UI-148
       search finds standing records by title, text and section | BR-281; UI-157
       search leaves out records that are not standing | UI-157
       lineage gives what a record superseded | UI-117
       a read as of a stamp gives the records | ADR-196 §Consequences
       projection gives a kind's standing records by record name | UI-180; DD-63
       projection orders a kind's records by the number | UI-180; DD-63
       context orders the records a workflow cites | UI-179; DD-63
       projection gives the proposed records of a kind | UI-180
       projection as of a stamp gives the records | UI-180; ADR-196 §Consequences
       a use of a superseded UL term with a standing successor is stale | UI-178
       a use of a UL term superseded twice is stale | UI-178
       a use of a UL term whose successor is retired is stale | UI-178
       a citation of a superseded UL term is still stale | UI-178
       context gives a use case, its sections, and the records they cite | UI-179
       context gives each cited record the edges of its own | UI-179
       a Cypher read is never written | BR-322 §4
       show names the proposal that proposed a record | UI-185
       @ service/test/recs_service/web_test.exs
       a record change is applied and answered with its stamp | IO-197 §version; ADR-151 §Decision
       a malformed record change says where | BR-309; IO-197 §malformed
       a list of record-level operations is no record change | BR-309; IO-197 §malformed
       a dry run is answered and writes nothing | IO-230 §dry_run; IO-197 §dry_run
       a record is shown, as of now or as of a stamp | UI-185; ADR-196 §Consequences
       named reads answer by path | UI-148; UI-177; UI-117; UI-179; UI-157; UI-178
       a segment that holds bytes that are not UTF-8 | UI-185 §4; UI-173 §6
       a Cypher read answers rows and writes nothing | BR-322 §4
       a temporal value read through Cypher comes back | ADR-151 §Decision
       a projection answers by kind, standing or proposed | UI-180; ADR-196 §Consequences
       a projection of an unknown kind is not found | DD-54
       a malformed proposal operation says where | BR-309; BR-211; IO-197 §malformed
       an unknown path is not found | UI-184
       an abandonment's answer names the records it abandoned | IO-197 §abandoned
       a shown record names its proposals | UI-185
       @ service/test/recs_service/proposal_reads_test.exs
       the open proposals, each with how many records | UI-93
       one proposal: its status, its records by record name | UI-173
       one proposal with each record's text, for review | IO-220 §entry
       a read of proposals as of a version is refused | ADR-192 §Consequences
       a proposal that does not exist is not found | UI-173 §6
       @ service/test/recs_service/ordering_test.exs
       uses lists the citing records in the order | UI-148; DD-63
       a projection lists its records in the order | UI-180; DD-63
       @ service/test/recs_service/former_id_test.exs
       search by an old identifier as of before the record | ADR-196 §Consequences
       @ service/test/recs_service/check_compile_test.exs
       one whose text holds no Lean block is named | UI-162
       while it runs a read and a record change are answered | ADR-175 §Consequences
       @ service/test/recs_service/edge_moves_test.exs
       an offset counts codepoints | docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org
       @ service/test/recs_service/relate_process_test.exs
       the child spec allows the shutdown | BR-256; docs/knowledge-base/a-supervisor-kills-a-child-that-has-not-ended-within-its-shutdown-before-it-has-ended-what-it-started.org
       a relate serve killed while it is held | docs/knowledge-base/genserver-stop-of-a-server-that-has-ended-exits-and-a-caller-that-traps-exits-outlives-a-server-it-is-linked-to.org
       @ service/test/recs_service/relate_test.exs
       a statement #{why} is answered with what Relate says | UI-165 §2
       @ service/test/recs_service/writer_test.exs
       a dry run reports what the change || assert {:ok, %{version: _, dry_run: true}} = | IO-230 §dry_run; IO-197 §dry_run
       @ service/test/recs_service/start_copy_test.exs
       a folder that holds no records store but a person's files | BR-273 §1, §7; UC-313 §3d, §3d1; UI-158 §13
       a folder whose files are named like Relate's | BR-273 §1, §7; UC-313 §3d, §3d1; UI-158 §13

8. secs.txt: the sections.

       @ recs_db/test/recs_db/cli_test.exs
       recs-db sends a proposal file whose edge holds a tab or a no-break space | 1
       recs-db sends a proposal file or a revision file whose record's text holds, inside a block | 1
       the proposal file of the loan slip in its form is sent | 1
       @ recs_db/test/recs_db/record_in_file_test.exs
       an edge name recs-db does not read is refused at its line | 3
       @ recs_db/lib/recs_db/proposal_file.ex
       def check_titles | 6
       @ service/test/recs_service/change_test.exs
       a handle is a question mark and lowercase letters | 8
       a proposal proposes or retires at least one record | 8
       an edge that names a handle is malformed | 8
       a supersession is no edge that moves | 8
       an edge moved twice is malformed | 8
       a move to a record of the proposal that does not supersede | 8
       a duplicate is reported at its place in the list | 8
       @ service/test/recs_service/edge_moves_revise_test.exs
       removing the successor a held move goes to is malformed | 8
       an abandoned record withdraws nothing | 8
       @ service/test/rules/retirement_gives_reason_test.exs
       refuses a retirement whose reason is blank | 8
       @ service/test/recs_service/rules_test.exs
       a write rule whose file cites more than one record | 8

9. same.sh: what differs in more than citations and the macro's name.

       # same BEFORE AFTER: the files of the two suites that differ in more than their citations and the macro's name
       bare() { sed -E '/^  import RecsDb\.TestMatch$/d; /^  import RecsService\.RelateCase, only: \[assert_match: 2\]$/d; s/only: \[assert_match: 2, /only: [/; s/\bassert_match\b/assert/g; /^ *# ([A-Z]{1,4}-[0-9]+( §[^:]*)?: |docs\/knowledge-base\/)/d' | cat -s; }
       same() {
         for file in $(git diff --name-only $1 $2 -- recs_db service); do
           cmp -s <(git show $1:$file | bare) <(git show $2:$file | bare) || echo "$file"
         done
       }

## Task 1: what the tests share

carried-out: f71ee571

First, where congruence has commits this branch lacks: `git merge --no-edit congruence`.

10. The shared support, and the tests that held it themselves: `git apply <(block 10)`, then `(. $P/env.sh; tests support service test/recs_service/config_test.exs test/recs_service/start_test.exs test/recs_service/edge_moves_propose_test.exs test/recs_service/edge_moves_revise_test.exs $dd)` ends `149 tests, 0 failures`, as the same files do before it; some 6 minutes, the first compiling among them.
   - assert_match, once for each suite, with the knowledge base heading that says why, and three more headings, which tests of tasks 4 and 5 cite.
   - make_checkout! writes what the two checkout! wrote: each stays as the one line in which the two differ, the folder it is given and the folder it gives back.
   - try_get is the one that asks over HTTP; http_get is it with no limit on the wait for the connection, as before.
   - held_moves is the query the two tests of a proposal's moves each held.
   - RECS_RUN_RELATE, RECS_RELATE_ADDRESS and XDG_DATA_HOME are left as they are: the service reads none. The tests that set XDG_DATA_HOME to show that it changes nothing stay.
   - The test that no Lean is left running runs Lean by a link in a folder of its own, looks for that link alone in the list of processes, and looks for the folders its own Lean ran in, where it looked for any Lean's. It asserts besides that Lean ran.

       diff --git a/docs/knowledge-base/a-supervisor-kills-a-child-that-has-not-ended-within-its-shutdown-before-it-has-ended-what-it-started.org b/docs/knowledge-base/a-supervisor-kills-a-child-that-has-not-ended-within-its-shutdown-before-it-has-ended-what-it-started.org
       new file mode 100644
       index 00000000..1e9ec12e
       --- /dev/null
       +++ b/docs/knowledge-base/a-supervisor-kills-a-child-that-has-not-ended-within-its-shutdown-before-it-has-ended-what-it-started.org
       @@ -0,0 +1,34 @@
       +#+TITLE: A supervisor kills a child that has not ended within its shutdown, before it has ended what it started
       +
       +*What it establishes.* A supervisor that stops a child waits for its =terminate=
       +no longer than the child's =shutdown=, which is 5,000 ms for a worker where its
       +child specification names none, and then kills it. What =terminate= had yet to do
       +is not done: a program it was to end runs on. So the part that holds
       +=relate serve= names a =shutdown= longer than the waits of its =terminate= together.
       +
       +*On the sources.* The documentation of =Supervisor= in Elixir 1.19.5, "Shutdown
       +values (:shutdown)". Run of 2027-01-01 on Elixir 1.19.5 and Erlang/OTP 28.3, as
       +=elixir desk.exs 300= and =elixir desk.exs 900=:
       +
       +#+begin_src elixir
       +defmodule Desk do
       +  use GenServer, shutdown: String.to_integer(hd(System.argv()))
       +  def start_link(_), do: GenServer.start_link(__MODULE__, nil)
       +  def init(_), do: {:ok, Process.flag(:trap_exit, true)}
       +  def terminate(_, _), do: Process.sleep(600) && IO.puts("the desk is closed")
       +end
       +
       +{:ok, supervisor} = Supervisor.start_link([Desk], strategy: :one_for_one)
       +[{_, desk, _, _}] = Supervisor.which_children(supervisor)
       +Process.monitor(desk)
       +Supervisor.stop(supervisor)
       +receive do: ({:DOWN, _, _, _, why} -> IO.puts("it ended: #{inspect(why)}"))
       +#+end_src
       +
       +#+begin_example
       +$ elixir desk.exs 300
       +it ended: :killed
       +$ elixir desk.exs 900
       +the desk is closed
       +it ended: :shutdown
       +#+end_example
       diff --git a/docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org b/docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org
       new file mode 100644
       index 00000000..f64feb6b
       --- /dev/null
       +++ b/docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org
       @@ -0,0 +1,47 @@
       +#+TITLE: ExUnit's assert of a match with a message fails with the value and no message
       +
       +*What it establishes.* =assert PATTERN = expression, "message"= is
       +=assert/2=, a function: its first argument is the match itself, evaluated before
       +=assert/2= is called. Where the value does not match, the test ends with a
       +MatchError, which gives the value and not the message: the message is seen only
       +in the line of code ExUnit quotes, as it is written there. =assert PATTERN =
       +expression=, with no message, is =assert/1=, a macro that reads the match, and
       +fails with the pattern and the value. So the tests that say what such a check
       +asserts call =assert_match=, which fails with the message, the pattern and the
       +value, and binds the pattern's variables where it matches. It copies the pattern
       +with =generated: true= on each variable into =match?=, as the compiler warns of a
       +variable that =match?= alone binds.
       +
       +*On the sources.* =assert/1= and =assert/2= of =lib/ex_unit/assertions.ex= in
       +Elixir 1.19.5. Run of 2027-01-01 on Elixir 1.19.5 and Erlang/OTP 28.3, on Linux:
       +
       +#+begin_src elixir
       +ExUnit.start(colors: [enabled: false])
       +
       +defmodule LoanTest do
       +  use ExUnit.Case
       +
       +  test "a match with a message" do
       +    assert {:ok, _} = Process.get(:loan, {:error, "overdue"}), "the loan is renewed"
       +  end
       +
       +  test "a match with none" do
       +    assert {:ok, _} = Process.get(:loan, {:error, "overdue"})
       +  end
       +end
       +#+end_src
       +
       +#+begin_example
       +  1) test a match with none (LoanTest)
       +     match (=) failed
       +     code:  assert {:ok, _} = Process.get(:loan, {:error, "overdue"})
       +     left:  {:ok, _}
       +     right: {:error, "overdue"}
       +
       +  2) test a match with a message (LoanTest)
       +     ** (MatchError) no match of right hand side value:
       +
       +         {:error, "overdue"}
       +
       +     code: assert {:ok, _} = Process.get(:loan, {:error, "overdue"}), "the loan is renewed"
       +#+end_example
       diff --git a/docs/knowledge-base/genserver-stop-of-a-server-that-has-ended-exits-and-a-caller-that-traps-exits-outlives-a-server-it-is-linked-to.org b/docs/knowledge-base/genserver-stop-of-a-server-that-has-ended-exits-and-a-caller-that-traps-exits-outlives-a-server-it-is-linked-to.org
       new file mode 100644
       index 00000000..24de37d2
       --- /dev/null
       +++ b/docs/knowledge-base/genserver-stop-of-a-server-that-has-ended-exits-and-a-caller-that-traps-exits-outlives-a-server-it-is-linked-to.org
       @@ -0,0 +1,38 @@
       +#+TITLE: GenServer.stop of a server that has ended exits, and a caller that traps exits outlives a server it is linked to
       +
       +*What it establishes.* =GenServer.stop/1= of a server that is no longer there
       +exits with =:noproc=, and a server that ends with an error ends each process
       +linked to it that does not trap exits. So a caller that starts a
       +=relate serve= of its own, asks it something and stops it gives its answer even
       +where that =relate serve= was killed meanwhile only if it traps exits while it
       +holds it, and catches the exit of the stop.
       +
       +*On the sources.* The documentation of =GenServer.stop/3= and of
       +=Process.flag/2= in Elixir 1.19.5. Run of 2027-01-01 on Elixir 1.19.5 and
       +Erlang/OTP 28.3:
       +
       +#+begin_src elixir
       +defmodule Desk do
       +  use GenServer
       +  def init(_), do: {:ok, nil}
       +  def handle_cast(:end, _), do: {:stop, :gone, nil}
       +end
       +
       +Logger.configure(level: :none)
       +Process.flag(:trap_exit, true)
       +{:ok, desk} = GenServer.start_link(Desk, nil)
       +GenServer.cast(desk, :end)
       +Process.sleep(100)
       +IO.puts("the caller goes on")
       +
       +try do
       +  GenServer.stop(desk)
       +catch
       +  :exit, why -> IO.puts("stop exits: #{inspect(why)}")
       +end
       +#+end_src
       +
       +#+begin_example
       +the caller goes on
       +stop exits: {:noproc, {GenServer, :stop, [#PID<0.102.0>, :normal, :infinity]}}
       +#+end_example
       diff --git a/docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org b/docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org
       new file mode 100644
       index 00000000..e2a1147b
       --- /dev/null
       +++ b/docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org
       @@ -0,0 +1,18 @@
       +#+TITLE: String.length counts a carriage return and line feed as one character, and String.to_charlist gives two
       +
       +*What it establishes.* =String.length/1= counts graphemes, and a carriage return
       +with the line feed after it is one; =String.to_charlist/1= gives a codepoint for
       +each. So the place of a moved edge in a record's text, kept as a number and found
       +again by splitting a charlist, is counted in codepoints: counted by
       +=String.length/1=, it is one too few for each line before it that ends in both.
       +
       +*On the sources.* The documentation of =String= in Elixir 1.19.5, "Codepoints
       +and graphemes". Run of 2027-01-01 on Elixir 1.19.5 and Erlang/OTP 28.3:
       +
       +#+begin_src elixir
       +IO.inspect({String.length("a\r\nb"), length(String.to_charlist("a\r\nb"))}, label: "graphemes, codepoints")
       +#+end_src
       +
       +#+begin_example
       +graphemes, codepoints: {3, 4}
       +#+end_example
       diff --git a/recs_db/test/test_helper.exs b/recs_db/test/test_helper.exs
       index 51b0833e..e51cadfe 100644
       --- a/recs_db/test/test_helper.exs
       +++ b/recs_db/test/test_helper.exs
       @@ -9,6 +9,24 @@ defmodule RecsDb.TestTmp do
          def path(name), do: Path.join(dir(), name)
        end
        
       +defmodule RecsDb.TestMatch do
       +  # docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org: ExUnit's assert of a match with a message fails with the value and no message
       +  defmacro assert_match({:=, _, [pattern, expression]}, message) do
       +    wanted = Macro.to_string(pattern)
       +    binding_nothing = Macro.prewalk(pattern, &Macro.update_meta(&1, fn meta -> Keyword.put(meta, :generated, true) end))
       +
       +    quote do
       +      value = unquote(expression)
       +
       +      if not match?(unquote(binding_nothing), value) do
       +        ExUnit.Assertions.flunk(unquote(message) <> "\n\nwanted: " <> unquote(wanted) <> "\n\ngiven: " <> inspect(value, pretty: true))
       +      end
       +
       +      unquote(pattern) = value
       +    end
       +  end
       +end
       +
        defmodule RecsDb.TestBinary do
          def path, do: System.get_env("RECS_DB_BINARY")
        
       diff --git a/service/test/recs_service/config_test.exs b/service/test/recs_service/config_test.exs
       index 0181ac8f..2853b6ca 100644
       --- a/service/test/recs_service/config_test.exs
       +++ b/service/test/recs_service/config_test.exs
       @@ -1,7 +1,7 @@
        defmodule RecsService.ConfigTest do
          use ExUnit.Case, async: false
        
       -  import RecsService.RelateCase, only: [make_folder!: 1]
       +  import RecsService.RelateCase, only: [make_checkout!: 3, make_folder!: 1]
        
          alias RecsService.Config
        
       @@ -67,14 +67,7 @@ defmodule RecsService.ConfigTest do
          @place_file "docs/records-service.place"
          @kept "~/.local/share/the-recs-files/stores/"
        
       -  defp checkout!(name, content, place \\ nil) do
       -    folder = make_folder!(name)
       -    File.mkdir_p!(Path.join(folder, "docs"))
       -    File.mkdir_p!(Path.join(folder, ".git"))
       -    if content, do: File.write!(Path.join(folder, @file_name), content)
       -    if place, do: File.write!(Path.join(folder, @place_file), place)
       -    folder
       -  end
       +  defp checkout!(name, content, place \\ nil), do: name |> make_folder!() |> make_checkout!(content, place)
        
          defp store_in(folder) do
            with_env("RECS_STORE", nil)
       diff --git a/service/test/recs_service/edge_moves_propose_test.exs b/service/test/recs_service/edge_moves_propose_test.exs
       index db4d2705..cd790c0e 100644
       --- a/service/test/recs_service/edge_moves_propose_test.exs
       +++ b/service/test/recs_service/edge_moves_propose_test.exs
       @@ -5,13 +5,6 @@ defmodule RecsService.EdgeMovesProposeTest do
        
          alias RecsService.Reads
        
       -  defp held(c, p),
       -    do: rows!(c, """
       -        MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
       -        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
       -               m.successor AS successor, m.sections AS sections ORDER BY h.order
       -        """, %{p: p})
       -
          # DD-64: Proposal
          # DD-58: Edge move
          test "the proposal holds each move, its successor by the identifier drawn", %{writer: w, conn: c} do
       @@ -20,7 +13,7 @@ defmodule RecsService.EdgeMovesProposeTest do
            assert {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} = propose(w, renew_successor(), moves: [return_move()])
            # DD-55: Handle
            assert [%{"record" => "UC-2", "rel" => "CITES", "from" => "2", "to" => "UC-1", "edge_sections" => ["4"],
       -              "successor" => "UC-3", "sections" => ["5"]}] = held(c, "TRF-2")
       +              "successor" => "UC-3", "sections" => ["5"]}] = held_moves(c, "TRF-2")
          end
        
          # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
       @@ -135,7 +128,7 @@ defmodule RecsService.EdgeMovesProposeTest do
        
            move = return_move(%{"edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"]}})
            assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [move])
       -    assert [%{"record" => "UC-2", "from" => nil, "to" => "UC-1"}] = held(c, "TRF-2")
       +    assert [%{"record" => "UC-2", "from" => nil, "to" => "UC-1"}] = held_moves(c, "TRF-2")
          end
        
          defp return_citing_two_steps!(w) do
       @@ -154,7 +147,7 @@ defmodule RecsService.EdgeMovesProposeTest do
          test "a move names the held edge's sections in any order", %{writer: w, conn: c} do
            _ = return_citing_two_steps!(w)
            assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [move_of_steps(["4", "3"])])
       -    assert [%{"edge_sections" => ["4", "3"]}] = held(c, "TRF-2")
       +    assert [%{"edge_sections" => ["4", "3"]}] = held_moves(c, "TRF-2")
          end
        
          # BR-309 §8: A file or object not wholly in its form is refused whole
       @@ -201,6 +194,6 @@ defmodule RecsService.EdgeMovesProposeTest do
        
            second = return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "1"}})
            assert {:ok, %{proposal: "TRF-2"}} = propose(w, renew_successor(), moves: [return_move(), second])
       -    assert [%{"record" => "UC-2"}, %{"record" => "UC-3"}] = held(c, "TRF-2")
       +    assert [%{"record" => "UC-2"}, %{"record" => "UC-3"}] = held_moves(c, "TRF-2")
          end
        end
       diff --git a/service/test/recs_service/edge_moves_revise_test.exs b/service/test/recs_service/edge_moves_revise_test.exs
       index ce58d9c9..34b421b2 100644
       --- a/service/test/recs_service/edge_moves_revise_test.exs
       +++ b/service/test/recs_service/edge_moves_revise_test.exs
       @@ -3,13 +3,6 @@ defmodule RecsService.EdgeMovesReviseTest do
        
          @rule "a_move_of_an_edge_acts_on_a_standing_record"
        
       -  defp held(c, p),
       -    do: rows!(c, """
       -        MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
       -        RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
       -               m.successor AS successor, m.sections AS sections ORDER BY h.order
       -        """, %{p: p})
       -
          setup %{writer: w} do
            _ = library!(w)
            {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
       @@ -21,13 +14,13 @@ defmodule RecsService.EdgeMovesReviseTest do
            {:ok, _} = revise(w, "TRF-2", %{"records" => [renew_successor(%{"handle" => nil, "id" => "UC-3", "sections" => [
                         %{"kind" => "Step", "key" => "5", "text" => "a"}, %{"kind" => "Step", "key" => "6", "text" => "b"}]}) |> Map.delete("handle")],
                       "moves" => [return_move(%{"successor" => "UC-3", "sections" => ["6"]})]})
       -    assert [%{"record" => "UC-2", "successor" => "UC-3", "sections" => ["6"]}] = held(c, "TRF-2")
       -    [returned] = held(c, "TRF-2")
       +    assert [%{"record" => "UC-2", "successor" => "UC-3", "sections" => ["6"]}] = held_moves(c, "TRF-2")
       +    [returned] = held_moves(c, "TRF-2")
        
            _ = standing!(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}, %{"kind" => "Step", "key" => "2", "text" => "y"}],
                                                    "cites" => [%{"to" => "UC-1", "from" => "1"}, %{"to" => "UC-1", "from" => "2"}]}))
            lend_move = fn from, sections -> %{"record" => "UC-4", "edge" => %{"to" => "UC-1", "from" => from}, "successor" => "UC-3", "sections" => sections} end
       -    moves = fn -> for m <- held(c, "TRF-2"), do: {m["record"], m["from"], m["sections"]} end
       +    moves = fn -> for m <- held_moves(c, "TRF-2"), do: {m["record"], m["from"], m["sections"]} end
        
            {:ok, _} = revise(w, "TRF-2", %{"moves" => [lend_move.("1", []), lend_move.("2", [])]})
            both = moves.()
       @@ -39,7 +32,7 @@ defmodule RecsService.EdgeMovesReviseTest do
            assert left == [{"UC-2", "2", ["6"]}, {"UC-4", "2", ["5"]}],
                   "the one move of the revision replaces both the proposal held of UC-4's edges, beside the move of UC-2, and does not leave #{inspect(left)}"
        
       -    kept = hd(held(c, "TRF-2"))
       +    kept = hd(held_moves(c, "TRF-2"))
            assert kept == returned, "the move of UC-2 stays as the proposal held it, and is not #{inspect(kept)}"
          end
        
       @@ -48,13 +41,13 @@ defmodule RecsService.EdgeMovesReviseTest do
            _ = standing!(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                                    "cites" => [%{"to" => "UC-1", "from" => "1"}]}))
            {:ok, _} = revise(w, "TRF-2", %{"moves" => [%{"record" => "UC-4", "edge" => %{"to" => "UC-1", "from" => "1"}, "successor" => "UC-3"}]})
       -    assert ["UC-2", "UC-4"] = held(c, "TRF-2") |> Enum.map(& &1["record"])
       +    assert ["UC-2", "UC-4"] = held_moves(c, "TRF-2") |> Enum.map(& &1["record"])
          end
        
          # IO-203: A revision file
          test "removing a record whose edges the proposal moves removes those moves, and abandons no record", %{writer: w, conn: c} do
            {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-2"]})
       -    assert [] = held(c, "TRF-2")
       +    assert [] = held_moves(c, "TRF-2")
            # BR-152: Only a proposed or an accepted record changes status
            assert {:ok, %{status: "Accepted"}} = RecsService.Reads.show(c, "UC-2")
            assert {:ok, %{status: "Proposed"}} = RecsService.Reads.show(c, "UC-3")
       @@ -196,6 +189,6 @@ defmodule RecsService.EdgeMovesReviseTest do
          # IO-203: A revision file
          test "a revision of the title alone keeps the moves", %{writer: w, conn: c} do
            {:ok, _} = revise(w, "TRF-2", %{"title" => "Renew loans for a fixed period"})
       -    assert [%{"record" => "UC-2"}] = held(c, "TRF-2")
       +    assert [%{"record" => "UC-2"}] = held_moves(c, "TRF-2")
          end
        end
       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index fbce33a7..7a4a8ff4 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -456,12 +456,9 @@ defmodule RecsService.StartTest do
          @no_folder " is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart"
        
          defp checkout!(folder, content, git \\ :folder, place \\ nil) do
       -    File.mkdir_p!(Path.join(folder, "docs"))
       -    File.mkdir_p!(Path.join(folder, "service"))
       -    if git == :folder, do: File.mkdir_p!(Path.join(folder, ".git")), else: File.write!(Path.join(folder, ".git"), "gitdir: elsewhere\n")
       -    if content, do: File.write!(Path.join(folder, @file_name), content)
       -    if place, do: File.write!(Path.join(folder, @place_file), place)
       -    Path.join(folder, "service")
       +    service = folder |> make_checkout!(content, place, git) |> Path.join("service")
       +    File.mkdir_p!(service)
       +    service
          end
        
          # BR-251 §1, §4, §5: A committed file names the records store's folder, once
       @@ -1113,13 +1110,4 @@ defmodule RecsService.StartTest do
            assert Start.reason({:relate_serve_exited, 137, "serve: Bolt listening on bolt://127.0.0.1:4000 (auth: none)\n"}) ==
                     "relate serve ended with exit status 137"
          end
       -
       -  defp try_get(port, path) do
       -    with {:ok, socket} <- :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false], 500) do
       -      :ok = :gen_tcp.send(socket, "GET #{path} HTTP/1.0\r\n\r\n")
       -      reply = read_all(socket, "")
       -      :gen_tcp.close(socket)
       -      {:ok, reply}
       -    end
       -  end
        end
       diff --git a/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs b/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       index cb082ca3..51d8b4d8 100644
       --- a/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       +++ b/service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       @@ -233,16 +233,21 @@ defmodule RecsService.Rules.AProposalsDataDescriptionsCompileWithThoseThatRestOn
                     "the answer says that the file cannot be run"
            end
        
       -    test "does not end in time, it is ended, the change is not applied, with why, and the next one is", %{writer_with: writer_with} do
       -      w = writer_with.(within: 2_000)
       +    test "does not end in time, it is ended, the change is not applied, with why, and the next one is", %{writer_with: writer_with, dir: dir} do
       +      {bin, lean, folders} = {Path.join(dir, "lean"), Path.join(dir, "lean-of-this-test"), Path.join(dir, "folders")}
       +      File.ln_s!(Config.lean_bin(), lean)
       +      File.write!(bin, "#!/bin/sh\npwd >>'#{folders}'\nexec '#{lean}' \"$@\"\n")
       +      File.chmod!(bin, 0o755)
       +      w = writer_with.(bin: bin, within: 2_000)
              endless = "structure A where\n  a : Nat\n\npartial def on (n : Nat) : Nat := on (n + 1)\n#eval on 0\n"
        
              # IO-197 §error: The service's answer to a record change
              assert propose(w, led([described("?a", endless)])) == {:error, "Lean had not compiled ?a 2.0 seconds after the first data description was begun"},
                     "the answer names the data description by its handle, and says how long Lean was given"
              {running, 0} = System.cmd("ps", ["-eo", "args"])
       -      refute running =~ "#{Config.lean_bin()} --json", "no Lean is left running"
       -      assert Path.wildcard(Path.join(System.tmp_dir!(), "recs-lean-????????????????")) == [], "no folder of Lean's is left"
       +      refute running =~ "#{lean} --json", "no Lean is left running"
       +      ran_in = folders |> File.read!() |> String.split("\n", trim: true)
       +      assert ran_in != [] and not Enum.any?(ran_in, &File.exists?/1), "Lean ran, and no folder of its is left"
              assert match?({:ok, _}, propose(w, draft("UC", "?lend"))), "the next record change is applied"
            end
          end
       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index 1ea4bae6..a10975ea 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -7,6 +7,22 @@ defmodule RecsService.RelateCase do
            end
          end
        
       +  # docs/knowledge-base/exunits-assert-of-a-match-with-a-message-fails-with-the-value-and-no-message.org: ExUnit's assert of a match with a message fails with the value and no message
       +  defmacro assert_match({:=, _, [pattern, expression]}, message) do
       +    wanted = Macro.to_string(pattern)
       +    binding_nothing = Macro.prewalk(pattern, &Macro.update_meta(&1, fn meta -> Keyword.put(meta, :generated, true) end))
       +
       +    quote do
       +      value = unquote(expression)
       +
       +      if not match?(unquote(binding_nothing), value) do
       +        ExUnit.Assertions.flunk(unquote(message) <> "\n\nwanted: " <> unquote(wanted) <> "\n\ngiven: " <> inspect(value, pretty: true))
       +      end
       +
       +      unquote(pattern) = value
       +    end
       +  end
       +
          setup do: start_records_store!()
        
          def start_records_store!(id \\ & &1) do
       @@ -41,6 +57,14 @@ defmodule RecsService.RelateCase do
            dir
          end
        
       +  def make_checkout!(folder, store_named, place_named, git \\ :folder) do
       +    File.mkdir_p!(Path.join(folder, "docs"))
       +    if git == :folder, do: File.mkdir_p!(Path.join(folder, ".git")), else: File.write!(Path.join(folder, ".git"), "gitdir: elsewhere\n")
       +    if store_named, do: File.write!(Path.join(folder, "docs/records-store.name"), store_named)
       +    if place_named, do: File.write!(Path.join(folder, "docs/records-service.place"), place_named)
       +    folder
       +  end
       +
          @service_wait 30_000
        
          # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
       @@ -99,17 +123,13 @@ defmodule RecsService.RelateCase do
            started_by = if binary, do: [quoted(binary)], else: from_source
            command = Enum.join(exported ++ ["exec"] ++ started_by ++ [">#{quoted(out)} 2>#{quoted(err)}"], " ")
        
       -    unset =
       -      for name <- ~w(RECS_RUN_RELATE RECS_RELATE_ADDRESS XDG_DATA_HOME), not Map.has_key?(env, name),
       -          do: {String.to_charlist(name), false}
       -
            set =
              for {name, value} <- env, value not in [nil, ""], do: {String.to_charlist(name), String.to_charlist(value)}
        
            absent = for {name, value} <- env, value in [nil, ""], do: {String.to_charlist(name), false}
        
            port =
       -      Port.open({:spawn_executable, "/bin/sh"}, [:exit_status, args: ["-c", command], env: unset ++ set ++ absent, cd: folder || dir])
       +      Port.open({:spawn_executable, "/bin/sh"}, [:exit_status, args: ["-c", command], env: set ++ absent, cd: folder || dir])
        
            {:os_pid, os_pid} = Port.info(port, :os_pid)
            service = {{Integer.to_string(os_pid), start_time(os_pid)}, started}
       @@ -203,13 +223,19 @@ defmodule RecsService.RelateCase do
          end
        
          def http_get(port, path) do
       -    {:ok, socket} = :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false])
       -    :ok = :gen_tcp.send(socket, "GET #{path} HTTP/1.0\r\n\r\n")
       -    reply = read_all(socket, "")
       -    :gen_tcp.close(socket)
       +    {:ok, reply} = try_get(port, path, :infinity)
            reply
          end
        
       +  def try_get(port, path, within \\ 500) do
       +    with {:ok, socket} <- :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false], within) do
       +      :ok = :gen_tcp.send(socket, "GET #{path} HTTP/1.0\r\n\r\n")
       +      reply = read_all(socket, "")
       +      :gen_tcp.close(socket)
       +      {:ok, reply}
       +    end
       +  end
       +
          def read_all(socket, acc) do
            case :gen_tcp.recv(socket, 0, 5_000) do
              {:ok, data} -> read_all(socket, acc <> data)
       @@ -540,6 +566,14 @@ defmodule RecsService.RelateCase do
            rows
          end
        
       +  def held_moves(conn, proposal) do
       +    rows!(conn, """
       +    MATCH (:Proposal {id: $p})-[h:MOVES]->(m:EdgeMove)
       +    RETURN m.record AS record, m.rel AS rel, m.from AS from, m.to AS to, m.edge_sections AS edge_sections,
       +           m.successor AS successor, m.sections AS sections ORDER BY h.order
       +    """, %{p: proposal})
       +  end
       +
          def rows!(conn, cypher, params \\ %{}) do
            {:ok, rows} = RecsService.Relate.query(conn, cypher, params)
            rows

11. Commit: `git add docs/knowledge-base recs_db service && git commit -m "The tests' shared support: a match that fails says its message; the checkout, the question over HTTP and the moves held once; Lean looked for by the test's own"`. Write the commit in `carried-out:` above.

## Task 2: recs-db's replies (branch a)

carried-out: 5dc455f7

12. `files="recs_db/test/recs_db/cli_test.exs recs_db/test/recs_db/main_test.exs recs_db/test/recs_db/binary_test.exs"`. Then `python3 $P/cite.py $P/titles.txt $P/rows.txt . $files` says `33 places cited`, `python3 $P/sect.py $P/secs.txt . $files` says `6 citations given their section`, and `(. $P/env.sh; elixir $P/match.exs $files)` lists 31 checks in all.
13. `. $P/same.sh; git add -u; git commit -m "recs_db: the replies' tests cite what they rest on, and a match that fails says its message"; same HEAD~1 HEAD` prints nothing: no more than citations and the macro's name differ.
14. `(. $P/env.sh; cores=0-2 tests a recs_db)` ends `465 tests, 0 failures (11 excluded)`, with no warning.

## Task 3: recs-db's reading of files (branch b)

carried-out: 55e8141c

15. `files="recs_db/test/recs_db/proposal_file_test.exs recs_db/test/recs_db/record_in_file_test.exs recs_db/test/recs_db/record_text_test.exs recs_db/lib/recs_db/proposal_file.ex"`. Then `python3 $P/cite.py $P/titles.txt $P/rows.txt . $files` says `75 places cited`, `python3 $P/sect.py $P/secs.txt . $files` says `2 citations given their section`, and `(. $P/env.sh; elixir $P/match.exs $files)` lists 8 checks in all.
16. `. $P/same.sh; git add -u; git commit -m "recs_db: the tests of reading a file cite what they rest on, and a match that fails says its message"; same HEAD~1 HEAD` prints nothing: no more than citations and the macro's name differ.
17. `(. $P/env.sh; cores=3-5 tests b recs_db)` ends `465 tests, 0 failures (11 excluded)`, with no warning.

## Task 4: the service's changes and reads (branch c)

carried-out: 2146425c

18. `others="service/test/recs_service/binary_test.exs service/test/recs_service/check_copy_test.exs service/test/recs_service/cypher_read_test.exs service/test/recs_service/fetch_test.exs service/test/recs_service/model_test.exs service/test/recs_service/relate_process_test.exs service/test/recs_service/relate_test.exs service/test/recs_service/start_copy_test.exs service/test/recs_service/start_test.exs service/test/recs_service/vectors_test.exs"; files=$(git ls-files 'service/test/*_test.exs' | grep -vxF -f <(tr ' ' '\n' <<<"$others"))`: every test file of the service but task 5's. Then `python3 $P/cite.py $P/titles.txt $P/rows.txt . $files` says `48 places cited`, `python3 $P/sect.py $P/secs.txt . $files` says `11 citations given their section`, and `(. $P/env.sh; elixir $P/match.exs $files)` lists 56 checks in all.
19. `. $P/same.sh; git add -u; git commit -m "service: the tests of changes and reads cite what they rest on, and a match that fails says its message"; same HEAD~1 HEAD` prints nothing: no more than citations and the macro's name differ.
20. `(. $P/env.sh; cores=6-10 tests c service ${files//service\/test/test})` ends with 0 failures and no warning; some 4 minutes.

## Task 5: the service's starts and processes (branch d)

carried-out: 89d9cb96

21. `files="service/test/recs_service/binary_test.exs service/test/recs_service/check_copy_test.exs service/test/recs_service/cypher_read_test.exs service/test/recs_service/fetch_test.exs service/test/recs_service/model_test.exs service/test/recs_service/relate_process_test.exs service/test/recs_service/relate_test.exs service/test/recs_service/start_copy_test.exs service/test/recs_service/start_test.exs service/test/recs_service/vectors_test.exs"`. `sed -i '/^  # BR-273 §1, §7: /,/^  for {copy, from} <- /{/^  # /d}' service/test/recs_service/start_copy_test.exs` takes out the three citations above a loop, which each of its two tests is now given. Then `python3 $P/cite.py $P/titles.txt $P/rows.txt . $files` says `5 places cited`, `python3 $P/sect.py $P/secs.txt . $files` says `0 citations given their section`, and `(. $P/env.sh; elixir $P/match.exs $files)` lists 38 checks in all.
22. `. $P/same.sh; git add -u; git commit -m "service: the tests of starts and processes cite what they rest on, and a match that fails says its message"; same HEAD~1 HEAD` prints nothing: no more than citations and the macro's name differ.
23. `(. $P/env.sh; cores=11-15 tests d service ${files//service\/test/test})` ends with 0 failures and no warning; some 12 minutes.

## Task 6: the proof

carried-out: ac2c7cae

That nothing is checked less rests on three things. The tests are the same but for citations and the macro's name, by comparing the files, except in the seven of task 1. Each test that ran before runs after, by its name, and passes. And each kind of check changed is seen to fail where what it asserts is broken.

before is the commit task 1 was made on: `before=$(git log --format=%P -1 <task 1's commit>)`.

24. The four branches, in tests-2027-01-01's worktree, each merge with no conflict, as no two hold one file: `for b in a b c d; do git merge --no-edit tests-2027-01-01-$b || break; done`.
25. What is changed: `. $P/same.sh; same $before HEAD` lists the 7 files of task 1 and no other:

       recs_db/test/test_helper.exs
       service/test/recs_service/config_test.exs
       service/test/recs_service/edge_moves_propose_test.exs
       service/test/recs_service/edge_moves_revise_test.exs
       service/test/recs_service/start_test.exs
       service/test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       service/test/support/relate_case.ex
26. What is left without a citation, by the test task 7 adds, here only run: `for s in RecsDb:recs_db RecsService:recs_service; do f=${s#*:}; d=${f/recs_service/service}; block 26 | sed "s/MODULE/${s%%:*}/" >$d/test/$f/citations_test.exs; done`, then `(. $P/env.sh; tests left-db recs_db test/recs_db/citations_test.exs; tests left service test/recs_service/citations_test.exs); cat $P/out/left-db $P/out/left`. Each ends `2 tests, 1 failure`, and the failure names the fifteen tests of "Fifteen tests no record gives" above and no other, five in recs_db and ten in service: the test is seen to fail where a test cites nothing. `rm recs_db/test/recs_db/citations_test.exs service/test/recs_service/citations_test.exs`. And `(. $P/env.sh; elixir $P/match.exs $(git ls-files "*_test.exs"))` lists no file.

       defmodule MODULE.CitationsTest do
         use ExUnit.Case, async: true

         @citation ~r/\A# (?:[A-Z]{1,4}-\d+(?: §[^:]+)?|docs\/knowledge-base\/[^ :]+\.org): \S/

         # ADR-182 §Decision: A comment in code or a test is a citation and nothing else
         test "each test cites the record it rests on, or a heading of the knowledge base" do
           uncited = for file <- Path.wildcard("test/**/*_test.exs"), {line, name} <- uncited(File.read!(file)), do: "\n  #{file}:#{line} #{name}"

           assert uncited == [], "each test has a citation in it or right above it, but for:" <> Enum.join(uncited)
         end

         @sample """
         # BR-1: A loan renews twice
         defmodule LoanTest do
           # BR-1: A loan renews twice
           test "above it" do
           end

           # docs/knowledge-base/a-loan-is-a-row.org: A loan is a row
           @tag :slow
           test "above its tag", %{desk: desk} do
           end

           test "in it", ctx do
             # BR-1 §1, §2: A loan renews twice
             assert ctx
           end

           # BR-1: A loan renews twice
           describe "a loan" do
             test "its describe alone" do
             end
           end

           # BR-1: A loan renews twice
           for day <- 1..2 do
             test "its loop alone, on day \#{day}", %{desk: desk} do
               assert desk
             end
           end

           # a loan renews twice
           test "a comment that cites nothing" do
             assert "# BR-1: A loan renews twice"
           end

           # BR-1: A loan renews twice

           test "a line between" do
             test = self()
             send(test, :renewed)
           end

           test "no body"
         end
         """

         # ADR-182 §Decision: A comment in code or a test is a citation and nothing else
         test "a test with no citation in it or right above it is named, one above its describe, its loop or its module being none of its own" do
           assert uncited(@sample) == [
                    {19, "its describe alone"},
                    {25, ~S(its loop alone, on day #{day})},
                    {31, "a comment that cites nothing"},
                    {37, "a line between"},
                    {42, "no body"}
                  ]
         end

         defp uncited(source) do
           {tree, comments} = Code.string_to_quoted_with_comments!(source, token_metadata: true)
           lines = source |> String.split("\n") |> Enum.with_index(1) |> Map.new(fn {line, at} -> {at, String.trim(line)} end)
           cited = for %{line: line, text: text} <- comments, text =~ @citation, into: MapSet.new(), do: line

           {_, tests} =
             Macro.prewalk(tree, [], fn
               {:test, meta, [name | _]} = test, found -> {test, [{meta[:line], get_in(meta, [:end, :line]) || meta[:line], name} | found]}
               other, found -> {other, found}
             end)

           for {first, last, name} <- Enum.reverse(tests), not Enum.any?(above(lines, first - 1) ++ Enum.to_list(first..last), &(&1 in cited)) do
             {first, if(is_binary(name), do: name, else: name |> Macro.to_string() |> String.trim("\""))}
           end
         end

         defp above(lines, at) do
           case lines[at] do
             "#" <> _ -> [at | above(lines, at - 1)]
             "@" <> _ -> above(lines, at - 1)
             _ -> []
           end
         end
       end
27. The citations: `block 27 >$P/valid.py; python3 $P/valid.py $P/titles.txt $P/rows.txt $main/recs_db`, with main=/home/stag/src/workbench/recs-files-relatedb, says `60 records, 0 wrong`. It reads the live service and writes nothing.

       # valid.py TITLES ROWS...: each record cited stands, under the title given, and holds each section named
       import json,re,subprocess,sys
       titles=dict(l.rstrip('\n').split(': ',1) for l in open(sys.argv[1]) if ': ' in l and not l.startswith('docs/')); want={i:set() for i in titles}
       for l in open(sys.argv[2]):
           if ' | ' not in l: continue
           for c in l.rstrip('\n').rsplit(' | ',1)[1].split('; '):
               if c.startswith('docs/'): continue
               i,_,s=c.partition(' '); want[i].update(x.strip()[1:] for x in s.split(',') if x.strip())
       query="MATCH (r:Record) WHERE r.id IN %s OPTIONAL MATCH (r)-[:HAS_SECTION]->(s:Section) RETURN r.id AS id, r.title AS title, r.text AS text, collect(s.key) AS keys"%json.dumps(sorted(want))
       held={r['id']:r for r in json.loads(subprocess.run(['./recs-db','read',query],cwd=sys.argv[3],capture_output=True,text=True).stdout)}
       wrong=0
       for i in sorted(want):
           r=held.get(i)
           if not r or r['title']!=titles[i]: print(i,'does not stand under this title'); wrong+=1; continue
           for s in want[i]:
               if s not in r['keys'] and not re.search(rf'^{re.escape(s)}\. ',r['text'],re.M): print(i,'holds no',s); wrong+=1
       print(len(want),'records,',wrong,'wrong')
28. The same tests, each passed: the suites as they were and as they are, side by side. `git clone -q --shared --no-checkout . $P/was && git -C $P/was checkout -q $before && cp -a service/deps $P/was/service/deps`, then the two at once, some 16 minutes: `(mkdir $P/first; cp $P/names.exs $P/first; cd $P/was; P=$P/first; . $P/../env.sh; tests was-db recs_db; tests was-service service) & (. $P/env.sh; cores=0-7 tests is-db recs_db; cores=0-7 tests is-service service); wait`. Each pair gives one number of tests and 0 failures: 465 and 943 in the trial. Then `for s in db service; do diff <(cut -f1-3 $P/first/out/was-$s.names | sort) <(cut -f1-3 $P/out/is-$s.names | sort) && echo same; done` says `same` twice. No run of is- gives a warning. In one trial a test of start_copy_test.exs failed on "once the service says that it answers …", a check this plan does not change, which gives the service 2 seconds to answer once; alone it then passed 12 times of 12 as it was and as it is, and its cause was not found. Where that one check alone fails, run its test alone, 3 times on each side, and then the suite it failed in again: give each result in the report, and go on only where the suite is whole.
29. Each kind of changed check, seen to fail: `block 29 >$P/red.sh; (. $P/env.sh; . $P/red.sh)`, with everything committed first, as it puts back what it breaks with git checkout. Five matches, in each suite and in a helper, are given a wrong pattern, and each fails with its message on a line of its own; the first two of the Lean test's checks fail where Lean is left running and where its folder is left; and the last line says `1 test, 0 failures`, with another program's Lean running, where the test of today fails. Nothing says NOT AS ASKED. `pgrep -f lean-of-this-test` then prints nothing.

       # red.sh: each broken on purpose, seen to fail with its message on a line of its own, and put back
       fails() { # name part file test-words said
         line=$(grep -nF "test \"$4" $2/$3 | cut -d: -f1)
         (tests red-$1 $2 $3:$line) >/dev/null
         if grep -qE '^[0-9]+ tests?, 1 failure' $P/out/red-$1 && grep -qE "^ +$5\$" $P/out/red-$1; then echo "$1: fails, saying: $5"; else echo "$1: NOT AS ASKED, see $P/out/red-$1"; fi
         git checkout -q -- recs_db service
       }
       since=recs_db/test/recs_db/cli_test.exs
       sed -i 's/assert_match {0, out} = CLI.run(\["since"/assert_match {9, out} = CLI.run(["since"/' $since
       fails since recs_db test/recs_db/cli_test.exs 'since names the later version' 'since ends with status 0'
       sed -i 's/assert_match {:ok, %{}, sections} = result/assert_match {:no, %{}, sections} = result/' recs_db/test/recs_db/record_text_test.exs
       fails sections recs_db test/recs_db/record_text_test.exs "an I/O record's entries are its sections" "the text is read as an I/O record's text, not refused"
       sed -i 's/assert_match {:ok, %{proposal: "TRF-2", ids: %{"?hold" => "UC-3"}}}/assert_match {:ok, %{proposal: "TRF-3", ids: %{"?hold" => "UC-3"}}}/' service/test/recs_service/edge_moves_propose_test.exs
       fails once service test/recs_service/edge_moves_propose_test.exs 'a proposal, or a revision, one of whose records holds an edge twice' 'the same record with the edge once is proposed'
       sed -i 's/assert_match {404, _} = call(ctx, :get, "\/projections\/UL?bounded_context=BC-2&as_of/assert_match {405, _} = call(ctx, :get, "\/projections\/UL?bounded_context=BC-2\&as_of/' service/test/recs_service/web_test.exs
       fails none-then service test/recs_service/web_test.exs 'a UL term whose bounded context was superseded' 'a bounded context made since is none then'
       sed -i 's/assert_match \[line, ""\] = String.split(stderr/assert_match [line, "x"] = String.split(stderr/' service/test/recs_service/start_test.exs
       fails one-line service test/recs_service/start_test.exs 'a records store in a folder that cannot be made' 'standard error holds one line, ended by a line end'

       dd=test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
       sed -i 's/    if os_pid, do: System.cmd("\/bin\/sh"/    if false \&\& os_pid, do: System.cmd("\/bin\/sh"/' service/lib/recs_service/lean.ex
       fails lean-left service $dd 'does not end in time' 'no Lean is left running'
       for pid in $(pgrep -f "^$P/tmp/recs-lean-test-[0-9a-f]*/lean-of-this-test "); do kill $pid; done
       sed -i 's/^      File.rm_rf(folder)$/      _ = folder/' service/lib/recs_service/lean.ex
       fails folder-left service $dd 'does not end in time' 'Lean ran, and no folder of its is left'
       rm -rf $P/tmp/recs-lean-*
       printf 'partial def on (n : Nat) : Nat := on (n + 1)\n#eval on 0\n' >$P/tmp/endless.lean
       $RECS_LEAN_BIN --json $P/tmp/endless.lean >/dev/null 2>&1 & other=$!
       tests other-lean service $dd:$(grep -n 'test "does not end in time' service/$dd | cut -d: -f1)
       kill $other
30. Write `carried-out:` above, commit this file by its name, and remove P and the four worktrees of tasks 2 to 5 (`git worktree remove`). Push nothing, and merge nothing into congruence.


## Task 7: a test that each test has a citation

carried-out: 0ac15efd2828936931f2857878913ea495d26dd8

Not before each of the fifteen tests above has one: a record the record keeper agrees to gives it, or has the test go with what it tries, and that is work of its own, done on this branch first. The test rests on `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. It reads the files of its suite alone. It shows that a citation is there, and not that it is the right one: the work and its review hold that.

31. `for s in RecsDb:recs_db RecsService:recs_service; do f=${s#*:}; d=${f/recs_service/service}; block 26 | sed "s/MODULE/${s%%:*}/" >$d/test/$f/citations_test.exs; done`, the text of step 26.
32. `(. $P/env.sh; tests cited-db recs_db test/recs_db/citations_test.exs; tests cited service test/recs_service/citations_test.exs)` ends twice `2 tests, 0 failures`. Where a test is named, it is one of the fifteen, and its citation is still owed: stop.
33. Seen to fail on the real files: `f=recs_db/test/recs_db/place_test.exs; cp $f $P/kept; sed -i "/^ *# /d" $f`, and `(. $P/env.sh; tests uncited recs_db test/recs_db/citations_test.exs); grep -c place_test.exs: $P/out/uncited` gives one failure and as many lines as place_test.exs has tests; `cp $P/kept $f; git status --short` then lists the two new files alone.
34. Both suites whole, `(. $P/env.sh; tests all-db recs_db; tests all service)`: 2 tests more than in step 28 each, 0 failures. Commit: `git add recs_db/test/recs_db/citations_test.exs service/test/recs_service/citations_test.exs && git commit -m "Each test cites the record it rests on, or a heading of the knowledge base: a test of each suite holds it"`; then `carried-out:` above, in a commit of its own.
