These go beyond `epic-1-checks.md`, and repeat none of its checks. The set-up and the end are that file's, with its `R`, `REV`, `S`, `W`, `MAP` and `db`, and what it says of a check that goes through the text. No check needs an eval run. Added to the set-up: `BASE`, the revision that first held the plan for the whole change; `cited.py`, which lists each citation of the map and the skill flow that names no standing record, or a section its record does not have; and `moved.py`, which lists each row of the map that gives other text at `REV` than it gave at `BASE`.

    V=2026-12-23T19:06:21.417218014Z; FLOW=$W/skills/skill-flow.dot
    BASE=$(git -C $R log --diff-filter=A --format=%H $REV -- docs/trf/$V/epics.md | tail -1); echo "BASE $BASE"
    cat >$S/cited.py <<'PY'
    import csv, json, re, sys
    map_file, flow_file, shown = sys.argv[1:4]
    ID = r'\b(?:BC|UL|UC|BR|UI|SG|IO|DD|ADR|PERF)-\d+'
    cited = [(f'map:{n}', r[0], r[1]) for n, r in enumerate(csv.reader(open(map_file)), 1) if n > 1]
    for n, line in enumerate(open(flow_file), 1):
        now, outer = None, []
        for t in re.findall(ID + r"""|§[A-Za-z0-9-]+|\bvar \d+'?|[()"]""", line.replace('\\n', ' \n ').replace('\\l', ' \n ')):
            if t == '(': outer.append(now)
            elif t == ')': now = outer.pop() if outer else None
            elif t == '"': now, outer = None, []
            elif re.fullmatch(ID, t): now = t; cited.append((f'flow:{n}', now, ''))
            else: cited.append((f'flow:{n}', now or 'no record', t.lstrip('§')))
    if shown == 'ids':
        print('\n'.join(sorted({i for _, i, _ in cited if i != 'no record'}))); sys.exit()
    for where, i, key in cited:
        try: d = json.load(open(f'{shown}/{i}.json'))
        except (OSError, ValueError): d = {}
        if 'record' not in d: print(where, i, key, 'no such record'); continue
        if d['status'] != 'Accepted': print(where, i, key, d['status']); continue
        keys = {s['key'] for s in d['sections']} | set(re.findall(r'^(\d+)\. ', d['record']['text'], re.M))
        if key and key not in keys: print(where, i, key, 'no such section')
    print(len(cited), 'citations read')
    PY
    cat >$S/moved.py <<'PY'
    import csv, subprocess, sys
    repo, base, rev = sys.argv[1:4]
    def show(r, path):
        return subprocess.run(['git', '-C', repo, 'show', f'{r}:{path}'], capture_output=True, text=True).stdout.split('\n')
    def rows(r):
        files = {}
        for i, key, path, first, last in list(csv.reader(show(r, 'docs/reification-skills-map.csv')[:-1]))[1:]:
            if path not in files: files[path] = show(r, path)
            text = files[path]
            yield (i, key, path), first, last, '\n'.join(text[int(first) - 1:int(last)])
    before = {}
    for name, _, _, text in rows(base): before.setdefault(name, set()).add(text)
    for name, first, last, text in rows(rev):
        if text not in before.get(name, ()): print(*name, first, last)
    PY

The map and the skill flow

1. Run `mkdir $S/shown; for i in $(python3 $S/cited.py $MAP $FLOW ids); do db --json show $i >$S/shown/$i.json </dev/null; done; python3 $S/cited.py $MAP $FLOW $S/shown`: it shows its last line alone, the number of citations read, as each row of the map and each citation in the skill flow names a standing record, by a section it has, as `IO-170 §record, §section: A reification map` gives. Fails where a line above the last names a record superseded or retired, no such record, or no such section, whether or not this change withdrew it.
2. Run `grep -nvE '^(record,section,file,first,last|(BC|UL|UC|BR|UI|SG|IO|DD|ADR|PERF)-[0-9]+,[^,]*,[^, ]+,[0-9]+,[0-9]+)$' $MAP; sort $MAP | uniq -d; tail -n +2 $MAP | while IFS=, read -r r s f a b; do [ -f "$W/$f" ] && [ "$a" -ge 1 ] && [ "$b" -ge "$a" ] && [ "$b" -le "$(wc -l <"$W/$f")" ] || echo "$r,$s,$f,$a,$b"; done`: nothing is shown, as `IO-170 §file, §first, §last: A reification map` gives. Fails where a row is out of the form, is there twice, or gives a file or a line that is not there.
3. Run `python3 $S/moved.py $R $BASE $REV`, and read each row it lists, at the lines it gives, beside `db show` of its record: the lines say what that section says, and none is a blank line or a neighbour's line, as the writer of `IO-170: A reification map` keeps each row on the lines that reify its section. Fails where a row of a record this change does not touch was left on its old line numbers in a file whose lines moved.
4. Read each line of `$FLOW` that cites `UC-240: Reify a change in the system's reification modalities`, `UC-236: Send a proposal`, `UC-222: Find what a proposal changes` or `UC-223: Validate that a record still stands`, beside that record: the node or the edge does what the section it cites says. The writing of an epic's reification checks cites `UC-240 §4: Reify a change in the system's reification modalities`, where the flow shows it, and that of a user story's `UC-240 §6: Reify a change in the system's reification modalities`. Fails where a citation was given the successor's identifier and its node or edge still shows what the superseded record said, such as both kinds of checks written at step 4.
5. Run `grep -rnE '\b(BC|UL|UC|BR|UI|SG|IO|DD|ADR|PERF)-[0-9]+' $W/skills $W/AGENTS.md --exclude=skill-flow.dot`: nothing is shown, as the text cites no record and the map holds the citations, as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` gives. Fails where a line this user story added says which record it rests on.

What the agent does

6. Go through each skill that carries out a task's plan, for the last task of an epic's first user story, where the epic has a second: the text leads the agent from there to breaking down the second user story and to having another agent write `epic-n-story-2-checks.md`, before the first task of that user story is carried out, as `UC-240 §6: Reify a change in the system's reification modalities` and `IO-188 §story-checks: The files of a change's plans and inferences` give. Fails where one of those skills goes from the tasks of one user story to those of the next without the checks, or says they were all written with the epics' checks.
7. Go through sending the revision of an open proposal, `proposals/loan-revision.org`, where recs-db answers, in turn, `proposals/loan-revision.org:14: USE is no edge name recs-db reads`; `cannot read proposals/loan-revision.org: no such file or directory`; and `cannot reach the service at http://127.0.0.1:4800: connection refused`: each time the agent gives the record keeper that reply, and the use case fails, as `UC-236 §1, §1a1, §1b1, §2c1: Send a proposal` gives. Fails where the text says this of a new proposal alone, or takes the second reply, which has no list of commands under it, for a refused file.
8. Go through superseding `EX-36: Loan`, where `show` gives it as superseded, and its lineage reads `Superseded by:`, `EX-46: Loan (Superseded)`, `EX-47: Loan (Accepted)`: the agent finds the successors from the lineage, nearest first, and names `EX-46: Loan` as what superseded it in the change of that version, as `UC-223 §1a1: Validate that a record still stands` and `UI-97: The reply that tells the record keeper a record no longer stands` give. Then where `show` gives the record as retired and its lineage names no successor: it says the record was retired in the change of its version, as `UI-97 §1: The reply that tells the record keeper a record no longer stands` gives. Fails where the text looks for successors by a search or in the record's own text, names only the one that stands, or has no way on where there is none.
9. Go through finding what a proposal about a loan's fine changes, where the search for `loan fine` lists `EX-36: Loan`, which holds "loan" and not "fine", among the rest, and the search for `renewl overdew` answers `No standing record holds renewl or overdew.`: the agent takes the first list as records holding either word, and keeps only those that bear on the proposal; it takes the second as no record found, and not as a call that failed; as `UC-222 §2, §3: Find what a proposal changes`, `BR-248 §1: A search finds each record holding any one of its words, whole` and `UI-118 §2: The reply that lists the records a search finds` give. Fails where the text has the agent keep each record listed, or give the record keeper the second reply as a failure.
