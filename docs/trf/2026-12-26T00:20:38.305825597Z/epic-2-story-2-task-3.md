---
carried-out: 888157a71c9046508ca2d261a53dc177ada1c086
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-241 §4, §5, §4a: Start a system's records from its reification`, `UI-142: The question that asks the record keeper where the records store is kept` and `IO-186: The file that names the records store's folder`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 5 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $kick/$1 ] && /usr/bin/grep -ciE -- "$2" $kick/$1)" 0 "$3"; }
       has SKILL.md '3. **The folder of the records store.**' 'step 3 asks where the records store is kept'
       has SKILL.md 'write docs/records-store.name as that file shows, once, and commit it' 'the file is written once, and committed'
       has SKILL.md 'Where they name a folder of their own, write no such file' 'a folder of their own is written in no such file'
       has references/the-records-store.md 'Where is the records store of the lending library kept? We recommend a folder outside its repository. Name one, or it is kept under ~/.local/share/the-recs-files/stores/. Either way, the folder is the service'\''s own: keep no file of yours in it.' 'the question is asked in its words'
       has references/the-records-store.md 'eight characters drawn at random' 'the reference gives the form of the name'

2. Step 3 of skills/recs-kickstart/SKILL.md and a new file, skills/recs-kickstart/references/the-records-store.md, for `UC-241 §4, §5, §4a: Start a system's records from its reification`, `UI-142: The question that asks the record keeper where the records store is kept` and `IO-186: The file that names the records store's folder`, `BR-250: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once`, `BR-254: RECS_STORE names another folder for the records store` and `BR-257: The records store's folder is the service's own, and is replaced whole`. What stood as steps 3 and 4 becomes step 4, its words as they are, so that no later step changes its number. From inferences 292 and 293. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 5 times, `git status --short` shows the files named below alone, and `sha256sum -c $P/sums`, with $P/sums written by `block 3 >$P/sums`, finds each as it should be.

       cat >$P/swap.py <<'PY'
       import sys
       path, first, stop, new = sys.argv[1:]
       lines = open(path, encoding='utf-8').read().splitlines(True)
       a = next(i for i, line in enumerate(lines) if line.startswith(first))
       b = next(i for i in range(a + 1, len(lines)) if lines[i].startswith(stop))
       lines[a:b] = open(new, encoding='utf-8').read().splitlines(True)
       open(path, 'w', encoding='utf-8').write(''.join(lines))
       PY
       cat >$P/new-1 <<'NEW'
       3. **The folder of the records store.** Where docs/records-store.name is in the repository, the folder is named: ask nothing, and change nothing in the file. Otherwise ask the record keeper where the system's records store is kept, in the words `references/the-records-store.md` gives, and wait. Where they name no folder, write docs/records-store.name as that file shows, once, and commit it. Where they name a folder of their own, write no such file: keep the folder's absolute path, which the service is started with in 6 and AGENTS.md gives in 7.
       4. **Framing interview** (`interviewing.md`). Domain, who the user is, the core user workflow — the most baseline value the system delivers — and the one or two workflows in active development. Once the use cases are named, dispatch two subagents in parallel, with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`, and open what their claims cite, as in 1. Where one goes against a name agreed to, ask again.
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '3. **Framing' '5. **' $P/new-1
       mkdir -p skills/recs-kickstart/references
       cat >skills/recs-kickstart/references/the-records-store.md <<'NEW'
       # Where the records store is kept

       ## The question

       Asked of the record keeper of the lending library:

           Where is the records store of the lending library kept? We recommend a folder outside its repository. Name one, or it is kept under ~/.local/share/the-recs-files/stores/. Either way, the folder is the service's own: keep no file of yours in it.

       ## docs/records-store.name

       Written only where the record keeper names no folder. It holds one line, the name of the records store's folder under `~/.local/share/the-recs-files/stores/`:

           lending-library-7k3m9x2q

       - First a name by which a person knows the system's folder from another's: words of lowercase letters a to z and digits, a hyphen between two words.
       - Then a hyphen, and eight characters drawn at random, each a lowercase letter a to z or a digit.
       - Then one line end, and nothing after it.

       Have a command draw the eight characters, as characters you think of yourself repeat from one system to another. From the root of the repository:

           mkdir -p docs
           printf 'lending-library-%s\n' "$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c 8)" >docs/records-store.name

       The file is written once. Drawn again, the characters name another folder, and the service no longer finds the records it wrote.
       NEW

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       4307c3290ec4a2d31c1e49b51271d1bca282c2c90a045ff008926c48d2918e6f  skills/recs-kickstart/SKILL.md
       c9c44c3243d5636b8dbc23fd4eb8d862160e66c565094199bac1af53dc290477  skills/recs-kickstart/references/the-records-store.md

4. The rows of the reification map for skills/recs-kickstart/, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once. 

       map=docs/reification-skills-map.csv
       cat >$P/rows <<'ROWS'
       UC-241,1,skills/recs-kickstart/SKILL.md,3,3
       UC-241,,skills/recs-kickstart/SKILL.md,10,10
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,14,14
       UC-189,,skills/recs-kickstart/SKILL.md,14,14
       SG-32,,skills/recs-kickstart/SKILL.md,14,14
       UC-241,2,skills/recs-kickstart/SKILL.md,18,18
       UC-241,3,skills/recs-kickstart/SKILL.md,19,19
       UL-120,,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a1,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a2,skills/recs-kickstart/SKILL.md,19,19
       UC-241,2a2a,skills/recs-kickstart/SKILL.md,19,19
       UC-241,4,skills/recs-kickstart/SKILL.md,20,20
       UC-241,5,skills/recs-kickstart/SKILL.md,20,20
       UC-241,4a,skills/recs-kickstart/SKILL.md,20,20
       BR-250,,skills/recs-kickstart/SKILL.md,20,20
       BR-251,,skills/recs-kickstart/SKILL.md,20,20
       BR-254,,skills/recs-kickstart/SKILL.md,20,20
       UC-241,9,skills/recs-kickstart/SKILL.md,27,27
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,27,27
       BR-258,,skills/recs-kickstart/SKILL.md,27,27
       UC-241,7,skills/recs-kickstart/domain-name-analyzer-prompt.md,1,42
       UC-241,8,skills/recs-kickstart/domain-name-analyzer-prompt.md,1,42
       UC-241,2,skills/recs-kickstart/entry-point-analyzer-prompt.md,1,39
       UC-241,8,skills/recs-kickstart/failure-text-analyzer-prompt.md,1,42
       UC-241,2,skills/recs-kickstart/history-analyzer-prompt.md,1,37
       UC-241,8,skills/recs-kickstart/history-analyzer-prompt.md,1,37
       UI-142,,skills/recs-kickstart/references/the-records-store.md,3,7
       BR-257,,skills/recs-kickstart/references/the-records-store.md,7,7
       IO-186,,skills/recs-kickstart/references/the-records-store.md,9,24
       ADR-183,Consequences,skills/recs-kickstart/references/the-records-store.md,19,22
       BR-251,,skills/recs-kickstart/references/the-records-store.md,24,24
       ROWS
       awk -F, -v rows=$P/rows '
       $3 ~ "^skills/recs-kickstart/" && $3 != "skills/recs-kickstart/agents-seed.md" {
         if (!n++) while ((getline line < rows) > 0) print line
         next
       }
       { print }' $map >$map.new && mv $map.new $map

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1413 alone. Then read each row of a line this task changed beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the files and the map together, for `UC-241 §4, §5, §4a: Start a system's records from its reification`, `UI-142: The question that asks the record keeper where the records store is kept` and `IO-186: The file that names the records store's folder`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
