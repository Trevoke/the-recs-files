---
carried-out: 1750c4d42caf568eed9e14c1a296277d70d0e75d
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-newer-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-3-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

It is carried out once trf-2026-12-27-search-model is merged into congruence, and congruence into this branch: `git merge-base --is-ancestor trf-2026-12-27-search-model HEAD; echo $?` gives 0. Until then, leave it. It changes citations alone.
1. See the check fail on the text as it is, for `UC-219 §Success guarantee: Bring the reification up to the standing records`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so".

       count() { git grep -hE "$1" -- . ':!docs/trf' ':!rework.org' ':!rework-material' ':!records/store' ':!.claude' | wc -l; }
       if [ "$(count '\bUC-28[02]\b')" = 0 ] && [ "$(count '\bUC-285\b')" -gt 0 ]; then echo "so: what cites the start cites UC-285"; else echo "not so: a place cites a start that no longer stands"; fi

2. The citations, for `UC-285: Start the records service`, in which every section cited has the same key as in UC-282, and whose title is the same: `block 2 >$P/edit.sh; bash $P/edit.sh` says nothing, and `bash $P/checks.sh` then says "so".

       git grep -lzE 'UC-28[02]\b' -- .github README.md service recs_db packaging skills docs/reification-skills-map.csv docs/knowledge-base |
         xargs -0 sed -Ei 's/UC-28[02]\b/UC-285/g'

3. See that nothing but the citation differs: `block 3 >$P/same.sh; bash $P/same.sh` says how many files of code it compared, then how many lines changed, and nothing else: 13 files and 115 lines with that branch as it stood at 7b39f2a5, and as many or more now.

       sed='s/UC-28[02]\b/UC-285/g'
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

4. Commit by name what changed: `block 4 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. No suite is run for this task: step 3 shows that no code changed.

       git diff --name-only -z -- .github README.md service recs_db packaging skills docs/reification-skills-map.csv docs/knowledge-base | xargs -0 git commit -q -m "The start of the records service is cited as it stands (UC-285)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
