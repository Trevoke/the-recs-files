---
carried-out: 1812cd74862bba3c2c13269d7b73c86f92364315
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-newer-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

It changes citations alone: step 3 shows it, as each file of code is the same before and after once Elixir has parsed it, which leaves out its comments.
1. See the check fail on the text as it is, for `UC-219 §Success guarantee: Bring the reification up to the standing records`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so".

       count() { git grep -hE '\b(UC-240|UC-286|UC-272|UC-281|UC-269|UI-111)\b' -- . ':!docs/trf' ':!rework.org' ':!rework-material' ':!records/store' ':!.claude' | wc -l; }
       if [ "$(count)" = 0 ]; then echo "so: no place names a withdrawn record of the change"; else echo "not so: a place names a withdrawn record of the change"; fi

2. The citations, for `UC-287: Draft a record in its category's form`, `UC-288: Reify a change in the system's reification modalities`, `UC-289: Agree to a proposal`, `UC-290: Start a system's records from its reification` and `UI-163: The report that tells the record keeper a change is reified`, in which every section cited has the same key as in the record each supersedes, and whose titles are the same: `block 2 >$P/edit.sh; bash $P/edit.sh` says nothing, and `bash $P/checks.sh` then says "so".

       git grep -lzE '(UC-240|UC-272|UC-281|UC-269|UI-111)\b' -- README.md service recs_db skills docs/reification-skills-map.csv |
         xargs -0 sed -Ei 's/UC-240\b/UC-288/g; s/UC-272\b/UC-287/g; s/UC-281\b/UC-289/g; s/UC-269\b/UC-290/g; s/UI-111\b/UI-163/g'

3. See that nothing but the citation differs: `block 3 >$P/same.sh; bash $P/same.sh` says "16 files of code compared", then "459 lines changed", and nothing else. Where a merge brought more places, the numbers are higher, and that is no fault.

       sed='s/UC-240\b/UC-288/g; s/UC-272\b/UC-287/g; s/UC-281\b/UC-289/g; s/UC-269\b/UC-290/g; s/UI-111\b/UI-163/g'
       git diff --name-only | while read -r file; do
         cmp -s <(git show "HEAD:$file" | sed -E "$sed") "$file" || echo "$file differs in more than the citation"
       done
       git diff --name-only -- '*.ex' '*.exs' >$P/files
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
       git diff -U0 -- packaging | grep '^+[^+]' | grep -vE '^\+ *#'
       git diff --numstat | awk '{ n += $1 } END { print n " lines changed" }'

4. Commit by name what changed: `block 4 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. No suite is run for this task: step 3 shows that no code changed, and task 2 runs them, for `BR-241: Work is reported done only on checks run after its last change`.

       git diff --name-only -z -- README.md service recs_db skills docs/reification-skills-map.csv | xargs -0 git commit -q -m "The records of TRF-271 to TRF-273 are cited as they stand" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
