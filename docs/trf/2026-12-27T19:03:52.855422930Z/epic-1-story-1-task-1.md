---
carried-out: false
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Bring the branch up to congruence, for `UC-292: Agree to a proposal`'s place in a merged reification: `git merge --no-edit origin/congruence`, once trf-2026-12-27-newer-lean and trf-2026-12-27-search-model are merged there, as epics.md says. `block 1 >$P/ready.sh; bash $P/ready.sh` says "so" twice; where it does not, stop.

       if [ -n "$(git grep -l 'UC-289' -- service)" ]; then echo "so: the citations of UC-289 are here"; else echo "not so: trf-2026-12-27-newer-lean is not merged"; fi
       if [ -n "$(git grep -l 'BR-284' -- service)" ]; then echo "so: search by meaning is here"; else echo "not so: trf-2026-12-27-search-model is not merged"; fi

2. See the check fail on the text as it is, for `UC-219 §Success guarantee: Bring the reification up to the standing records`: `block 2 >$P/checks.sh; bash $P/checks.sh` says "not so".

       count=$(git grep -hE '\b(UC-281|UC-289|UC-277|UC-192|UC-204|UC-175|UI-112|UI-126|UI-156|IO-179)\b' -- . ':!docs/trf' ':!rework.org' ':!rework-material' ':!records/store' ':!.claude' | wc -l)
       if [ "$count" = 0 ]; then echo "so: no place names a withdrawn record of the change"; else echo "not so: $count lines name a withdrawn record of the change"; fi

3. Move each citation to the record that stands, for `UC-291: Learn what the system does in a situation`, `UC-292: Agree to a proposal`, `UC-293: Abandon a proposal`, `UC-294: Review a proposal`, `UC-295: Settle a change to the system`, `UI-164: The reply that lists a projection's records`, `UI-169: The reply recs-db gives when it is called wrongly`, `UI-170: The reply recs-db gives when the service refuses a record change` and `IO-214: recs-db's answer under --json`: `block 3 >$P/sweep.sh; bash $P/sweep.sh`. Each of the nine kept its title and the key of every section it had. The script changes only what is still to be moved, so it is run again after any later merge.

       git grep -lzE '\b(UC-281|UC-289|UC-277|UC-192|UC-204|UC-175|UI-112|UI-126|UI-156|IO-179)\b' -- README.md service recs_db packaging skills docs/reification-skills-map.csv docs/knowledge-base |
         xargs -0 sed -Ei 's/UC-(281|289)\b/UC-292/g; s/UC-277\b/UC-293/g; s/UC-192\b/UC-294/g; s/UC-204\b/UC-295/g; s/UC-175\b/UC-291/g; s/UI-112\b/UI-164/g; s/UI-126\b/UI-169/g; s/UI-156\b/UI-170/g; s/IO-179\b/IO-214/g'

4. See that nothing but the citations differs, in the map's rows and in the code once Elixir has parsed it, which leaves out its comments: `block 4 >$P/same.sh; bash $P/same.sh` says how many files of code were compared, and nothing of a difference; `bash $P/checks.sh` says "so".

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
       [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] || echo "the map holds a row twice" 

5. Commit by name what changed: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. No suite is run for it: step 4 shows that no code changed.

       git diff --name-only -z -- README.md service recs_db packaging skills docs | xargs -0 git commit -q -m "The records of TRF-274 to TRF-276 are cited as they stand" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
