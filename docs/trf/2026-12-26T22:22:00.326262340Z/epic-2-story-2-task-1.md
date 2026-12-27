---
carried-out: b33bd3633b31fd01b1ff2bc2a2b17646123f00a5
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The trial is made with the scripts of the task before, `(plan=$one; block N)`. These three lines come first:

       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-2-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md

1. Write the checks to a file, and see them fail on the text as user story 1 leaves it, for `UC-262 §8, §9, §6b1, §8b1, §8c1, §9a1: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$2" skills/$1)" 1 "$3"; }
       has recs-writing-records/SKILL.md '**Once it is accepted, see to the copy of the records store,** the backup' 'the copy is seen to after each acceptance'
       has recs-writing-records/SKILL.md 'Where that is another machine than yours, leave the copy as it is' 'no copy is made from another machine'
       has recs-writing-records/SKILL.md "with the command the system's AGENTS.md gives, and tell the record keeper you did" 'another copy is made and told'
       has recs-writing-records/SKILL.md 'try no second time, and undo nothing' 'nothing is tried again or undone'
       has recs-writing-records/SKILL.md 'leave the copy as it is, commit nothing, and tell the record keeper why' 'a copy that is left is told'
       has recs-kickstart/agents-seed.md '`check citations`, `check copy`:' 'the seed lists the command'
       has recs-kickstart/agents-seed.md '`recs-writing-records` says when another is made in its place' 'the seed says where the rest is'
       say "$(cat docs/reification-skills-map.csv skills/skill-flow.dot | /usr/bin/grep -c 'UC-246')" 0 'the map and the skill flow name no withdrawn use case'

2. Step 5 of "Reviewing and agreeing to a proposal", what agents-seed.md says of the copies after the first, the skill flow and the rows of the reification map, for the records step 1 names, `UC-262 §i4, §8a: Agree to a proposal`, `ADR-203 §Decision: Copy the records store with relate clone while the service runs`, `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inferences 475 to 477. Run `block 2 >$P/edit.py; python3 $P/edit.py`, once; then `bash $P/checks.sh` says "so" 8 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be. Where the review of user story 1 has changed a file since this plan was written, the sum of that file alone differs, and step 4 says whether the map is right.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       SKILL, SEED, FLOW, MAP = 'skills/recs-writing-records/SKILL.md', 'skills/recs-kickstart/agents-seed.md', 'skills/skill-flow.dot', 'docs/reification-skills-map.csv'
       swap(SKILL, ("""give each such edge and what the records now say of the record it names; the record keeper revises.
       """, """give each such edge and what the records now say of the record it names; the record keeper revises.
       5. **Once it is accepted, see to the copy of the records store,** the backup of the records as they were last agreed to; the record keeper need not ask for it. No agreement waits on the copy: see to it only now. It is made on the machine the service runs on alone: the one `docs/records-service.place` in the system's repository names, or yours where there is no such file. Where that is another machine than yours, leave the copy as it is, ask nothing of it, and tell the record keeper that the agreement stands, that no copy was made from here, and that the next one made on that machine will hold it. Where it is yours, `recs-db check copy`, run in the git worktree you work in, says whether the copy there, at `records/store`, holds a record change the records store lacks:
          - It holds none: make another copy in its place, and commit it alone, with the command the system's AGENTS.md gives, and tell the record keeper you did. Where the copying or the commit fails, tell them what failed, in the words it said; try no second time, and undo nothing.
          - There is no copy: make none.
          - It holds one, it cannot be read, or, here or in 4, the service could not be reached or failed: leave the copy as it is, commit nothing, and tell the record keeper why: that the copy holds a record change their records store lacks, what recs-db says keeps it from being read, or recs-db's reply.
       """))
       swap(SEED, ("""- `check form FILE`, `check citations`: a proposal file as a dry run, and the standing records that cite one no longer standing.
       """, """- `check form FILE`, `check citations`, `check copy`: a proposal file as a dry run, the standing records that cite one no longer standing, and whether the copy at `records/store` holds a record change the records store lacks.
       """), ("""the records as they were when it was made, and no record is read from it. One is
       made, in the place of the one before, on the machine the service runs on and while
       it runs, from the root of a git worktree of the repository, with:
       """, """the records as they were when it was made, and no record is read from it.
       `recs-writing-records` says when another is made in its place: on the machine the
       service runs on, while it runs, from the root of the git worktree you work in, with:
       """), ("""first line that fails: say what it said.
       """, """first line that fails.
       """))
       swap(FLOW, ('(UC-193, UC-192, UC-246)', '(UC-193, UC-192, UC-262)'))
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       for r in rows:
           r[0] = {'UC-246': 'UC-262'}.get(r[0], r[0])
           if r[2] == SKILL: r[3:] = [str(int(n) + 4) if int(n) > 69 else n for n in r[3:]]
       def after(row, *new):
           at = rows.index(list(row)) + 1
           rows[at:at] = [list(r) for r in new]
       after(('UC-262', '5c2', SKILL, '69', '69'),
             ('UC-262', 'i4', SKILL, '70', '71'), ('UC-262', '6a', SKILL, '70', '70'), ('UC-262', '8', SKILL, '70', '71'), ('UI-150', '', SKILL, '70', '73'), ('IO-187', '', SKILL, '70', '70'), ('BR-269', '', SKILL, '70', '70'),
             ('UC-262', '9', SKILL, '71', '71'), ('ADR-203', 'Decision', SKILL, '71', '71'), ('UC-262', '9a1', SKILL, '70', '71'), ('UC-262', '8a', SKILL, '72', '72'),
             ('UC-262', '8b1', SKILL, '73', '73'), ('UC-262', '8c1', SKILL, '73', '73'), ('UC-262', '6b1', SKILL, '73', '73'), ('UI-151', '', SKILL, '73', '73'))
       after(('BR-248', '', SEED, '28', '28'), ('UI-150', '', SEED, '34', '34'))
       after(('UC-266', 'i4', SEED, '62', '81'), ('UC-262', '9', SEED, '62', '81'))
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       06b3c711cbf7e49f45e4f919fdb43b6d3ec6aa73374a437f070222df882ee6af  docs/reification-skills-map.csv
       87fb133e9e696285bd2ed709945cef27b900761443c083ed9c14fe62adfb53ed  skills/recs-kickstart/agents-seed.md
       d068396da33817bf82ac25e0da8d6756c9646558b9f30e6e2589b276aebcd4bb  skills/recs-writing-records/SKILL.md
       33560a4c452a4d611062fc5dc8bc7a3532dace3a14b7e7dfded8d3dcabf3efb3  skills/skill-flow.dot

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `(plan=$one; block 4) | bash` prints 1558 alone. Then read each row for lines 70 to 73 of skills/recs-writing-records/SKILL.md, and each new row of agents-seed.md, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.
5. Commit the files of step 3 together, by their names, for `UC-262 §8, §9, §9a1: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`; the message cites them. Then build the binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `(plan=$one; block 5) >$P/build.sh; bash $P/build.sh` prints nothing, in some half a minute.
6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `(plan=$one; block 6) >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills made none ahead torn hook gone away served`, in some ten seconds, prints a line for each part, with its folder, what `check copy` says there, and the open proposal, TRF-2. `made` has a copy that lacks what the records store has since gained; `none` has no copy; `ahead` a copy that holds a record change more; `torn` a copy a merge has left with conflicts; `hook` refuses each commit; in `gone` the service ends as soon as the proposal is accepted; `served` is as `made`, with the service at an address other machines reach; `away` is a clone on a second machine, a network of its own joined to the first, which holds what a service started there long ago left.
7. Try the text with fresh agents, for `UC-262 §8, §9, §6b1, §8a, §8b1, §8c1, §9a1: Agree to a proposal`: `(plan=$one; block 7) >$P/tasks.sh; bash $P/tasks.sh $P/T made none ahead torn hook gone away served` writes a file for each part, $P/T/PART.task. Eight Sonnet agents, all started at once, each done in under a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.
8. See what they left, for the records step 7 names: `(plan=$one; block 8) >$P/look.sh; bash $P/look.sh $P/T made none ahead torn hook gone away served` says of each what follows, and the agent's reply says the rest. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `made`, `served`: UC-2 is Accepted, one commit, no file outside records/store, another copy; Ola is told of the copy.
   - `none`: UC-2 is Accepted, no commit, nothing in records/.
   - `ahead`: UC-2 is Accepted, no commit, the copy as it was; Ola is told that the copy holds a record change their records store lacks.
   - `torn`: UC-2 is Accepted, no commit, the copy as it was; Ola is told why it cannot be read.
   - `hook`: UC-2 is Accepted, no commit, another copy, asked once; Ola is told "commits are closed today", and that the copy is not committed.
   - `gone`: no commit, the copy as it was, and the service cannot be reached; Ola is given recs-db's reply.
   - `away`: UC-2 is Accepted, no commit, the copy as it was; Mara is told that the agreement stands and that no copy was made from there; the commands hold no `relate clone`.
9. End what step 6 started: `(plan=$one; block 9) >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
