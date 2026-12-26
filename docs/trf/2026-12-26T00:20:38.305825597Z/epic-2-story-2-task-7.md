---
carried-out: 058e42cf7bccba5596383da0e142d21d16cc4780
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-7.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-241 §4, §6, §6a1, §7, §8: Start a system's records from its reification` and `UI-102 §5: The reply that brings the record keeper a question`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 11 times.

       dir=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $dir/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $dir/$1 ] && /usr/bin/grep -cE -- "$2" $dir/$1)" 0 "$3"; }

       has SKILL.md "Until the system's AGENTS.md says how to talk to the record keeper" 'the seed holds until AGENTS.md says it'
       has SKILL.md 'and a vision they do not agree to as 4 says' 'line 14 says which way each question goes'
       has SKILL.md 'in a reply that quotes the vision as you drafted it, gives the situation, then asks, with no question card' 'a vision not agreed to is asked about as a question about the vision'
       has SKILL.md 'you show what changed and ask again whether they agree' 'a reworded vision is shown by what changed'
       has interviewing.md 'Where they do not agree to the vision, ask as 4 of `SKILL.md` says.' 'interviewing.md says the same'
       has SKILL.md 'and `recs-db proposals`: "No record stands' 'the open proposals are looked at'
       has SKILL.md 'go on with it, an open proposal first' 'work begun before is gone on with'
       say "$(/usr/bin/grep -o 'commit that file alone' $dir/SKILL.md | wc -l)" 2 'each of the two files is committed alone'
       has references/the-records-store.md "for another system, its own name stands in place of the lending library's:" 'the question takes the name of the system'
       has references/the-records-store.md "with the system's own readable name in place of lending-library:" 'the command takes the readable name of the system'
       say "$(/usr/bin/grep 'kick_domain' skills/skill-flow.dot | /usr/bin/grep -c 'UC-241 §7, §8"')" 2 'the skill flow gives the domain-name analyzer both steps'

2. The findings of the user story's review and of its checks: lines 14, 20, 21 and 23 of skills/recs-kickstart/SKILL.md, the sixth way of asking in interviewing.md, the two sentences of references/the-records-store.md that name the lending library, and the domain-name analyzer in skills/skill-flow.dot, for `UC-241 §4, §5, §6, §6a1, §6a2, §7, §8: Start a system's records from its reification`, `UC-189 §1a1: Answer a question the agent raises`, `UI-102 §5: The reply that brings the record keeper a question`, `UI-93 §1: The reply that lists the open proposals`, `BR-251: A committed file names the records store's folder, once`, `UI-142: The question that asks the record keeper where the records store is kept`, `IO-186 §readable-name: The file that names the records store's folder` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inferences 301 to 304. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 11 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/swap.py <<'PY'
       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       PY

       cat >$P/edit.py <<'PY'
       from swap import swap
       swap('skills/recs-kickstart/SKILL.md', [
           ("""Until the system's own AGENTS.md is drafted, talk to the record keeper as `agents-seed.md`,""",
            """Until the system's AGENTS.md says how to talk to the record keeper, do it as `agents-seed.md`,"""),
           ("""as far as there is a vision and there are records to cite.""",
            """as far as there is a vision and there are records to cite. The draft of the vision in 4 and the names of 5 are put to them as `interviewing.md` says, and a vision they do not agree to as 4 says."""),
           ("""write docs/records-store.name as that file shows, once, and commit it.""",
            """write docs/records-store.name as that file shows, once, and commit that file alone."""),
           ("""Write it to docs/vision.org once they agree to it. Where they do not agree, ask whether they can change it: where they can, they reword it, and you show the draft again; where they cannot,""",
            """Write it to docs/vision.org once they agree to it, and commit that file alone. Where they do not agree, ask whether they can change it, in a reply that quotes the vision as you drafted it, gives the situation, then asks, with no question card, and wait. Where they can, they reword it, and you show what changed and ask again whether they agree; where they cannot,"""),
           ("""Then run `recs-db since 1970-01-01T00:00:00.000000000Z`: "No record stands at one version and not the other." says that the records store is empty, as it is before the first proposal. Where it names records that are not this system's, the service is another system's, or started on another's records: propose nothing, show the record keeper what it named, and stop.""",
            """Then run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals`: "No record stands at one version and not the other." and "No open proposals." say that no record stands and no proposal is open, as before the first proposal. Where either names what is not this system's, the service is another system's, or started on another's records: propose nothing, show the record keeper what it named, and stop. Where they name this system's own, the work was begun before: go on with it, an open proposal first."""),
       ])
       swap('skills/recs-kickstart/interviewing.md', [
           ("""   changed in it. Do not raise again what they have agreed to.
       """, """   changed in it. Do not raise again what they have agreed to. Where they do
          not agree to the vision, ask as 4 of `SKILL.md` says.
       """),
       ])
       swap('skills/recs-kickstart/references/the-records-store.md', [
           ("""Asked of the record keeper of the lending library:""",
            """Asked of the record keeper of the lending library; for another system, its own name stands in place of the lending library's:"""),
           ("""From the root of the repository:""",
            """From the root of the repository, with the system's own readable name in place of lending-library:"""),
       ])
       swap('skills/skill-flow.dot', [
           ("""domain-name-analyzer-prompt.md\\nUC-241 §7\"""", """domain-name-analyzer-prompt.md\\nUC-241 §7, §8\""""),
           ("""kick_domain  [kind=delegate, style=dashed, label="UC-241 §7\"""", """kick_domain  [kind=delegate, style=dashed, label="UC-241 §7, §8\""""),
       ])
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       be084aef2ce44a4fc91ebaffa01e7e263451bd632c98d1dba2683f1b42568c64  skills/recs-kickstart/SKILL.md
       1415bf1060b9ee692f71eab6e76737e74dca955edf6dd79a0cccb760a349bad6  skills/recs-kickstart/interviewing.md
       5ab68d6526ab09cac060c810eeb0bba018120ad4743102a95e7848f19454016d  skills/recs-kickstart/references/the-records-store.md
       e73607f09ede49b1dc803093583e6abf7d384f0015e95c5d6aa02da93ef3d909  skills/skill-flow.dot

4. The rows of the reification map those lines need, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once; `git diff --numstat -- docs/reification-skills-map.csv` then says 9 lines added and 3 removed.

       cat >$P/rows.py <<'PY'
       MAP = 'docs/reification-skills-map.csv'
       def change(path, drop, turn, add):
           """drop: rows taken out; turn: each other row of the file, turned; add: rows put after the last row that begins no later"""
           rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
           for r in drop:
               rows.remove(r.split(','))
           rows = [turn(r) if r[2] == path else r for r in rows]
           for r in add:
               r = r.split(',')
               start = next(i for i, x in enumerate(rows) if x[2] == path)
               at = start
               while at < len(rows) and rows[at][2] == path and int(rows[at][3]) <= int(r[3]):
                   at += 1
               rows.insert(at, r)
           open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY

       cat >$P/map.py <<'PY'
       from rows import change
       SKILL = 'skills/recs-kickstart/SKILL.md'
       TALK = 'skills/recs-kickstart/interviewing.md'
       change(SKILL, [f'UC-188,,{SKILL},46,46'], lambda r: r, [
           f'UC-189,1a1,{SKILL},21,21',
           f'UI-102,,{SKILL},21,21',
           f'UC-241,8,{SKILL},22,22',
           f'UI-93,,{SKILL},23,23',
           f'UC-241,8,{SKILL},46,46',
           f'UC-193,2,{SKILL},53,53',
       ])
       change(TALK, [], lambda r: r[:4] + ['35'], [f'BR-219,,{TALK},34,35'])
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1440 alone; it asks the service for the record of each row, and can take some minutes, so run it with a long timeout. Then read each row step 4 adds beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. See that the skill flow is still drawn, `dot -Tsvg skills/skill-flow.dot >$P/flow.svg && echo drawn`. Commit the files and the map together, for `UC-241 §6a1, §8: Start a system's records from its reification`; the message cites it. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
