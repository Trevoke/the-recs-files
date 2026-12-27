---
carried-out: a61809e1338616a361002b3307ac4a290e55369c
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-5.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. See that nothing says it yet, for `BR-247: Reification checks run on a records store of their own`: `grep -c 'never on the one that holds' skills/recs-systematic-debugging/SKILL.md` says 0.

2. Say it where a failing check is made to fail again, in the words of recs-reification-checks, with its row in the reification map, for the same and `IO-210: A reification map`: `block 2 >$P/mend.patch; git apply $P/mend.patch; grep -c 'never on the one that holds' skills/recs-systematic-debugging/SKILL.md` says 1, and `sort docs/reification-skills-map.csv | uniq -d` nothing. Where the patch does not apply because the map has moved, put the sentence in by hand and the row after the last one of that line.

       diff --git a/docs/reification-skills-map.csv b/docs/reification-skills-map.csv
       index a55748e9..de3e5bc6 100644
       --- a/docs/reification-skills-map.csv
       +++ b/docs/reification-skills-map.csv
       @@ -1002,6 +1002,7 @@ ADR-202,Consequences,skills/recs-systematic-debugging/SKILL.md,20,20
        UL-118,,skills/recs-systematic-debugging/SKILL.md,20,20
        UL-133,,skills/recs-systematic-debugging/SKILL.md,20,20
        UL-141,,skills/recs-systematic-debugging/SKILL.md,20,20
       +BR-247,,skills/recs-systematic-debugging/SKILL.md,20,20
        UC-240,8a1a,skills/recs-systematic-debugging/SKILL.md,21,21
        UC-240,8a1a1,skills/recs-systematic-debugging/SKILL.md,21,21
        UC-151,1,skills/recs-systematic-debugging/SKILL.md,21,21
       diff --git a/skills/recs-systematic-debugging/SKILL.md b/skills/recs-systematic-debugging/SKILL.md
       index 18fbd176..d5f5b460 100644
       --- a/skills/recs-systematic-debugging/SKILL.md
       +++ b/skills/recs-systematic-debugging/SKILL.md
       @@ -17,7 +17,7 @@ No fix before the cause is found. A failing test is neither removed nor made to
        
        ## The four phases
        
       -1. **Find the cause.** Read the failure whole: its messages, warnings and traces. Make it fail again, the same way each time; where it does not, gather more evidence rather than guess. Look at what changed in the system's version control since the check last passed. Read the records the step cites: where the code does not do what a standing record says, the code is brought to the record. Where the system has several components, see what enters and leaves each before deciding where it breaks. Where the failure lies deep in a call stack, trace the bad value back to where it starts, as root-cause-tracing.md shows.
       +1. **Find the cause.** Read the failure whole: its messages, warnings and traces. Make it fail again, the same way each time; where it does not, gather more evidence rather than guess. A reification check that reads or writes records is run again on a records store made for the checks, never on the one that holds the system's records. Look at what changed in the system's version control since the check last passed. Read the records the step cites: where the code does not do what a standing record says, the code is brought to the record. Where the system has several components, see what enters and leaves each before deciding where it breaks. Where the failure lies deep in a call stack, trace the bad value back to where it starts, as root-cause-tracing.md shows.
           Where finding the cause takes a run to establish a fact about the system's subject or its tools, add the fact to the knowledge base under a heading that says what it establishes, with where it came from and, where it can be run, the code that shows it and its output; then go on finding the cause.
        2. **Find the pattern.** Find code like it that works, read whole what it follows, and list each difference between them, however small.
        3. **Test one hypothesis.** Say what you take the cause to be and why, and make the smallest change that tests it, one at a time; where it proves wrong, form a new one rather than add a fix on top. Where you do not understand something, say so in what you report.

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add skills/recs-systematic-debugging/SKILL.md docs/reification-skills-map.csv
       git commit -q -m "skills: a failing reification check is run again on a records store made for the checks (BR-247)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 5 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
