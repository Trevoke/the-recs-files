---
carried-out: a98eaf14082722609e924ab8410c82ac2a12122d
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-lean-compiles in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:25:40.992265930Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

It is carried out once congruence holds the epics of docs/trf/2026-12-27T06:10:37.369041517Z/ and is merged into this branch, as both change the map, the skill flow and three files of service/test/; the scripts take each citation where it stands then. It changes citations alone, and no behaviour of the code: step 3 shows it, as each file of code is the same before and after once Elixir has parsed it, which leaves out its comments.

1. Write the checks to a file, and see them fail on the text as it is, for `BR-275: A proposal's data descriptions compile, with those that rest on them` and `IO-170: A reification map`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" twice.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       count() { git grep -hE "$1" -- . ':!docs/trf' ':!rework.org' ':!rework-material' ':!records/store' ':!.claude' | wc -l; }
       say "$(count 'UC-(156|243|268)\b')" 0 'no place names a withdrawn use case'
       say "$(/usr/bin/grep -c '^BR-275,,skills/recs-writing-records/references/data-description.md,27,27$' docs/reification-skills-map.csv)" 1 'the map says where the skills say that the Lean of a data description compiles'

2. The citations of `UC-270: Send a proposal`, `UC-271: Agree to a proposal` and `UC-272: Draft a record in its category's form`, in which every section cited has the same key and says the same as in the use case each supersedes, and the row of what recs-writing-records says already, that the Lean of a data description compiles: `block 2 >$P/edit.sh; bash $P/edit.sh` says nothing.

       git grep -lzE 'UC-(156|243|268)\b' -- service recs_db README.md docs/reification-skills-map.csv skills/skill-flow.dot | xargs -0 sed -Ei 's/UC-156\b/UC-272/g; s/UC-243\b/UC-270/g; s/UC-268\b/UC-271/g'
       sed -i '/^UC-272,2b1,skills\/recs-writing-records\/references\/data-description.md,27,27$/i BR-275,,skills/recs-writing-records/references/data-description.md,27,27' docs/reification-skills-map.csv

3. See that nothing but the citation differs: `block 3 >$P/same.sh; bash $P/same.sh` says "18 files of code compared", then "227 lines changed or added", and nothing else. Where the merge brought more places that cite one of the three, the numbers are higher, and that is no fault.

       git diff --name-only | while read -r file; do
         cmp -s <(git show "HEAD:$file" | sed -E 's/UC-156\b/UC-272/g; s/UC-243\b/UC-270/g; s/UC-268\b/UC-271/g') <(/usr/bin/grep -v '^BR-275,,' "$file") || echo "$file differs in more than the citation"
       done
       git diff --name-only -- service recs_db >$P/files
       while read -r file; do mkdir -p "$P/before/$(dirname "$file")"; git show "HEAD:$file" >"$P/before/$file"; done <$P/files
       cat >$P/same.exs <<'END'
       [before, now, list] = System.argv()
       files = list |> File.read!() |> String.split()
       for file <- files do
         [one, other] = for root <- [before, now], do: Path.join(root, file) |> File.read!() |> Code.string_to_quoted!()
         if one != other, do: IO.puts("#{file} differs in code")
       end
       IO.puts("#{length(files)} files of code compared")
       END
       root=$PWD; (cd recs_db && elixir $P/same.exs $P/before $root $P/files)
       git diff --numstat | awk '{ n += $1 } END { print n " lines changed or added" }'

4. See the checks pass: `bash $P/checks.sh` says "so" twice. No suite is run for this task: step 3 shows that no code changed, and task 2 runs both, for `BR-241: Work is reported done only on checks run after its last change`.

5. Commit by name what changed: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only -z -- service recs_db README.md docs/reification-skills-map.csv skills/skill-flow.dot | xargs -0 git commit -q -m "The use cases of sending, agreeing and drafting are cited as they stand (UC-270, UC-271, UC-272)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
