---
carried-out: 4f5536325ff2805ea2f648927189a8bc4ae4c4cf
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These three lines come first:

       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-2-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md

Two sentences of skills/recs-writing-records/SKILL.md, found by the review of task 1. This task comes before task 2, and waits for nothing. No line is added or taken away, and each row of the reification map for the two lines still says what they do, so the map stays as it is.

1. Write the checks to a file, and see them fail on the text as it is, for `UI-151: The reply recs-db gives when the service cannot be reached or fails` and `UC-262 §8, §9: Agree to a proposal`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 2 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$1" skills/recs-writing-records/SKILL.md)" 1 "$2"; }
       has 'fails, give the record keeper its reply, in the words it said, and stop.' 'the reply is given in its words'
       has "run in the git worktree the system's AGENTS.md has the copy made in, says" 'the copy that is checked is the one that is replaced'

2. The two sentences, for `UC-243 §1b1, §2c1: Send a proposal`, `UC-262 §5d1, §5e1, §8, §8b1, §9: Agree to a proposal`, `UI-126: The reply recs-db gives when it is called wrongly`, `UI-150: The reply that says whether the copy holds a record change the records store lacks` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`. From inference 482. Run `block 2 >$P/edit.py; python3 $P/edit.py`, once; then `bash $P/checks.sh` says "so" 2 times, `git status --short` shows the file named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds it as it should be.

       SKILL = 'skills/recs-writing-records/SKILL.md'
       text = open(SKILL, encoding='utf-8').read()
       for old, new in (
           ("the service cannot be reached or fails, give the record keeper its reply, and stop.", "the service cannot be reached or fails, give the record keeper its reply, in the words it said, and stop."),
           ("`recs-db check copy`, run in the git worktree you work in, says", "`recs-db check copy`, run in the git worktree the system's AGENTS.md has the copy made in, says")):
           assert text.count(old) == 1, old
           text = text.replace(old, new)
       open(SKILL, 'w', encoding='utf-8').write(text)

3. The sum of the file step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       6e5b35bceebafabc3935fdd494713f6ceb8f483299b033755608e749891a5d46  skills/recs-writing-records/SKILL.md

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `(plan=$one; block 4) | bash` prints 1562 alone. Then read each row for lines 16 and 70 of skills/recs-writing-records/SKILL.md beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.
5. Commit the file of step 3, by its name, for `UC-262 §8, §9: Agree to a proposal` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
