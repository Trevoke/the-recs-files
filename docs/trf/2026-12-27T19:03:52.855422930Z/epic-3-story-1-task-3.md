---
carried-out: 1cf3d94b7384686bb70964fd84e4a330962d7f82
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-3-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

It is carried out last of all: once the reification checks of this change have run on the merged reification, every fault they found is mended, and the report is given, as `UC-219 §6: Bring the reification up to the standing records` has it.
1. See that nothing changed under the work, for `UC-219 §5b: Bring the reification up to the standing records`: `block 1 >$P/latest.sh; bash $P/latest.sh` says "so" and the version. Where it lists records, they are not in this change: stop, and give the coordinator the list.

       recs_db=/home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db
       $recs_db --service http://127.0.0.1:4790 since 2026-12-27T20:00:17.571217205Z </dev/null >$P/since
       if grep -q '^No record stands at one version and not the other' $P/since; then echo "so: the records are as they were at 2026-12-27T20:00:17.571217205Z"; else cat $P/since; fi

2. See again that no citation names a record that does not stand: write the script of step 2 of epic-3-story-1-task-2.md with `(plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-3-story-1-task-2.md; block 2) >$P/citations.py`, and run it as step 4 there has it, with `--check` alone. It ends 0.
3. The version files, for `ADR-201 §Decision: Keep the version the reification last followed in a file of its own per reification modality` and `IO-211 §version: A version file`: `block 3 >$P/version.sh; bash $P/version.sh` prints the version twice. docs/reification-code.version is new, as AGENTS.md names code a reification modality.

       for modality in skills code; do echo 2026-12-27T20:00:17.571217205Z >docs/reification-$modality.version; done
       cat docs/reification-skills.version docs/reification-code.version

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- docs/reification-skills.version docs/reification-code.version
       git commit -q -m "The reification in skills and code follows the records at 2026-12-27T20:00:17.571217205Z" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- docs/reification-skills.version docs/reification-code.version
