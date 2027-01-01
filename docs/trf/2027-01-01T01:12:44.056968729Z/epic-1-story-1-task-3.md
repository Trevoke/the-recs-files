---
carried-out: a998eb50d5fe283a633fd764eee891afcff99d5b
---
Every command is run in bash from the root of a worktree with the branch trf-2027-01-01-migration-over-skill in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T01:12:44.056968729Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Nothing here rests on tasks 1 and 2, and no file here is theirs. `git status --short -- skills docs/reification-skills-map.csv AGENTS.md` lists nothing.
2. Move the map's two rows, for `UC-219 §i2: Bring the reification up to the standing records`: `sed -i 's/^UI-181,/UI-185,/' docs/reification-skills-map.csv`. The lines they map, in AGENTS.md and agents-seed.md, say what `UI-185: The reply that shows a record` says, as they did of the record it supersedes, so no text changes.
3. See that it is whole: `block 3 >$P/whole.sh; bash $P/whole.sh` says "so" twice.

       if git grep -qE '\b(UI-181|IO-201|ADR-223)\b' -- skills docs/reification-skills-map.csv README.md CONTRIBUTING.md AGENTS.md docs/knowledge-base packaging; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] && [ "$(git diff --numstat HEAD -- docs/reification-skills-map.csv | cut -f1,2)" = "$(printf '2\t2')" ]; then echo "so: two rows of the map changed"; else echo "not so: the map"; fi

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "The skills' map cites the records that stand, up to 2027-01-01T01:12:44.056968729Z" -- docs/reification-skills-map.csv
