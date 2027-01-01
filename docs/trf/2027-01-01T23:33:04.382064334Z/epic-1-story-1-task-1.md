---
carried-out: 912bfc26
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-file-forms in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T23:33:04.382064334Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for a minute or two.
2. The citations: run `block 2` in this shell, `eval "$(block 2)"`. TRF-293 superseded UI-179 and UC-312, whose successors carry each section cited under the same key, and retired BR-211. What cites BR-211 rests on `DD-64 §v1: Proposal`, that a proposal's title holds a character other than a space or a line end: each place is where a proposal with no title is refused, or is given its title, and where one is refused as out of its form, `BR-309: A file or object not wholly in its form is refused whole` is cited on the line above already. Plans keep the citations they were written with.

       withdrawn='UI-179|UC-312|BR-211' where='README.md docs/reification-skills-map.csv recs_db service'
       git grep -lE "$withdrawn" -- $where | xargs sed -i -E 's/UI-179/UI-189/g; s/UC-312/UC-314/g; s/BR-211( §[0-9]+(, §[0-9]+)*)?: A proposal has a title/DD-64 §v1: Proposal/g'
       git diff --shortstat
       git grep -cE "$withdrawn" -- $where skills site

   It says `17 files changed, 157 insertions(+), 157 deletions(-)`, and the last line says nothing. Six places now cite `DD-64 §v1: Proposal`: `git grep -n 'DD-64 §v1: Proposal' -- recs_db service` lists them in cli.ex, cli_test.exs, change.ex, change_test.exs, proposals_test.exs and web_test.exs.
3. Nothing but comments, README.md and the map has changed: `git diff -U0 -- recs_db service | grep '^[-+]' | grep -vE '^(---|[+]{3}) |^[-+] *# '` says nothing. `(. $P/env.sh; tests t1 recs_db)` ends with `474 tests, 0 failures (11 excluded)`.
4. Commit: `git commit -q -m "Every citation in the code names a record that stands, up to 2027-01-01T23:14:34.066710768Z" -- README.md docs/reification-skills-map.csv recs_db service`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
