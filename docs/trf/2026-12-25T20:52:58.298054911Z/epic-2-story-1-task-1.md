---
carried-out: d8ca3090137ead10cd84030ab42f19ceec9c4c67
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell. P is a new folder of your scratchpad, made with `mktemp -d` and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. The commands are

       plan=docs/trf/2026-12-25T20:52:58.298054911Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks of the seed to a file, and see each fail on the seed as it is, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them` and `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" of each line but the fifth, which says "so": it shows that the search the sixth line makes finds what it looks for.

       seed=skills/recs-kickstart/agents-seed.md
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       old=$(/usr/bin/grep -ciE 'realization|sweep|falsif|\bEARS\b|catalog|workflow|feature|requirement|user stor|\[\[' $seed)
       say "$old" 0 "no withdrawn word or form is in the seed"
       cited=$(/usr/bin/grep -cE '\b(BC|UL|UC|BR|UI|SG|IO|DD|ADR|PERF|MSG|UW|F)-[0-9X]+' $seed)
       say "$cited" 0 "the seed cites no record"
       say "$(/usr/bin/grep -c '<' $seed)" 5 "the seed has five places to fill, and no other <"
       hunks=$(diff AGENTS.md $seed | /usr/bin/grep '^[0-9]' | tr '\n' ' ')
       say "$hunks" "3c3 9c9 15c15 17,18c17,18 23,24c23,25 37,54c38,40 58c44 206a193,198 217,218d208 " "the seed is AGENTS.md but for the nine places"
       own='\brelate\b|records/store\b|start the service|\bmix\b|curl|RECS_|recs_db/|\./recs-db|CONTRIBUTING|evals'
       say "$(/usr/bin/grep -cE "$own" AGENTS.md | sed 's/^0$/none/; s/^[0-9]*$/some/')" some "the next check finds what is only this repository's in AGENTS.md"
       say "$(/usr/bin/grep -cE "$own" $seed; wc -l <$seed)" "$(printf '0\n208')" "none of it is in the seed, which is 208 lines"

2. Replace skills/recs-kickstart/agents-seed.md whole: `block 2 | bash`. The seed becomes AGENTS.md's text, line for line, but for five places to fill, each in `<` and `>`, and without what is only this repository's, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `UC-241 §9: Start a system's records from its reification`, `UC-159 §1: Read the system's reification modalities`, `BR-258 §1, §2, §3: Every system's service is at one usual place by default`, `BR-250 §1, §2: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once`, `BR-248: A search finds each record holding any one of its words, whole`, `UC-189: Answer a question the agent raises`, `UI-102: The reply that brings the record keeper a question`, `SG-18: Question card`, `SG-28: Citation`, `SG-32: Reference to a record` and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. From inferences 242 to 246. Then `bash $P/checks.sh` says "so" of all six lines, and `sha256sum skills/recs-kickstart/agents-seed.md` gives 9f402e4c7f92052cdb6f41a8029aa36baf2a8b003fe2e3051030aa1a4297c017. Where it does not, stop: AGENTS.md has changed since the plan. Read the seed whole once.

       seed=skills/recs-kickstart/agents-seed.md
       {
       cat <<'SEED'
       # How to work with this project

       This project keeps records as the source of truth for its reification, and uses strict taxonomy and
       SEED
       sed -n '4,8p' AGENTS.md
       cat <<'SEED'
       The records are the source of truth for the reification. The people working on the
       SEED
       sed -n '10,14p' AGENTS.md
       cat <<'SEED'
       ## The reification modalities

       This project's reification modalities: <each one the record keeper chose, such as
       code or skills, with where it lives and the command that runs its checks>.

       ## The records store (`recs-db`)

       The records are kept in the records store, behind the service on
       <`http://127.0.0.1:4790`, or the place the record keeper named for this
       project's service>, and read with `recs-db`; run with no arguments it prints
       its usage. Its read commands:
       SEED
       sed -n '25,36p' AGENTS.md
       cat <<'SEED'
       The records store is in <the folder that `docs/records-store.name` names under
       `~/.local/share/the-recs-files/stores/`, outside the repository, or the folder
       the record keeper named for it>.

       SEED
       sed -n '56,206p' AGENTS.md | sed 's/`\.\/recs-db show ID`/`recs-db show ID`/'
       cat <<'SEED'
       <Where the record keeper wants git worktrees: the folder they are made in, the
       setup and the baseline checks to run in each, and how its checks run its own
       files. Left out where they want none.>

       <How the work is recorded and a change is merged in version control.>

       SEED
       sed -n '207,216p' AGENTS.md
       } > $seed.new && mv $seed.new $seed

3. The rows of the reification map of AGENTS.md and of the seed, for `UC-240 §8d1: Reify a change in the system's reification modalities`, `IO-170: A reification map` and `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`: `export P; block 3 | bash`, once. The 14 rows the two files have go, and 75 stand in their place, 36 of AGENTS.md, whose text does not change, and 39 of the seed. From inference 247.

       map=docs/reification-skills-map.csv
       cat >$P/rows <<'ROWS'
       ADR-198,Decision,AGENTS.md,3,7
       ADR-183,Consequences,AGENTS.md,12,13
       UC-159,1,AGENTS.md,17,18
       BR-258,,AGENTS.md,22,23
       BR-248,,AGENTS.md,27,27
       BR-250,,AGENTS.md,37,38
       BR-251,,AGENTS.md,37,38
       ADR-203,Decision,AGENTS.md,39,45
       UC-242,1,AGENTS.md,49,54
       ADR-183,Consequences,AGENTS.md,61,64
       SG-28,,AGENTS.md,77,80
       SG-32,,AGENTS.md,81,101
       UI-102,,AGENTS.md,110,165
       UC-189,6,AGENTS.md,110,117
       UC-189,2a1,AGENTS.md,112,113
       SG-36,,AGENTS.md,115,116
       UC-189,4a1,AGENTS.md,115,116
       UC-189,7,AGENTS.md,117,118
       UC-189,8,AGENTS.md,118,119
       SG-18,,AGENTS.md,138,146
       UC-189,3a1,AGENTS.md,153,165
       UC-189,1c1,AGENTS.md,167,169
       BR-219,,AGENTS.md,169,170
       UC-189,1a1,AGENTS.md,172,173
       UI-102,,AGENTS.md,172,173
       UC-189,1b1,AGENTS.md,174,175
       UI-102,,AGENTS.md,174,175
       UC-189,9b1,AGENTS.md,176,177
       UC-189,9c1,AGENTS.md,178,179
       UC-189,9d1,AGENTS.md,180,180
       BR-195,,AGENTS.md,184,185
       UC-189,3b1,AGENTS.md,185,187
       BR-197,,AGENTS.md,185,187
       ADR-182,Decision,AGENTS.md,191,199
       UC-151,2,AGENTS.md,201,205
       ADR-202,Decision,AGENTS.md,209,213
       ADR-171,Decision,skills/recs-kickstart/agents-seed.md,1,208
       UC-241,9,skills/recs-kickstart/agents-seed.md,17,18
       UC-241,9,skills/recs-kickstart/agents-seed.md,22,24
       ADR-198,Decision,skills/recs-kickstart/agents-seed.md,3,7
       ADR-183,Consequences,skills/recs-kickstart/agents-seed.md,12,13
       UC-159,1,skills/recs-kickstart/agents-seed.md,17,18
       BR-258,,skills/recs-kickstart/agents-seed.md,22,24
       BR-248,,skills/recs-kickstart/agents-seed.md,28,28
       BR-250,,skills/recs-kickstart/agents-seed.md,38,40
       BR-251,,skills/recs-kickstart/agents-seed.md,38,40
       ADR-183,Consequences,skills/recs-kickstart/agents-seed.md,47,50
       SG-28,,skills/recs-kickstart/agents-seed.md,63,66
       SG-32,,skills/recs-kickstart/agents-seed.md,67,87
       UI-102,,skills/recs-kickstart/agents-seed.md,96,151
       UC-189,6,skills/recs-kickstart/agents-seed.md,96,103
       UC-189,2a1,skills/recs-kickstart/agents-seed.md,98,99
       SG-36,,skills/recs-kickstart/agents-seed.md,101,102
       UC-189,4a1,skills/recs-kickstart/agents-seed.md,101,102
       UC-189,7,skills/recs-kickstart/agents-seed.md,103,104
       UC-189,8,skills/recs-kickstart/agents-seed.md,104,105
       SG-18,,skills/recs-kickstart/agents-seed.md,124,132
       UC-189,3a1,skills/recs-kickstart/agents-seed.md,139,151
       UC-189,1c1,skills/recs-kickstart/agents-seed.md,153,155
       BR-219,,skills/recs-kickstart/agents-seed.md,155,156
       UC-189,1a1,skills/recs-kickstart/agents-seed.md,158,159
       UI-102,,skills/recs-kickstart/agents-seed.md,158,159
       UC-189,1b1,skills/recs-kickstart/agents-seed.md,160,161
       UI-102,,skills/recs-kickstart/agents-seed.md,160,161
       UC-189,9b1,skills/recs-kickstart/agents-seed.md,162,163
       UC-189,9c1,skills/recs-kickstart/agents-seed.md,164,165
       UC-189,9d1,skills/recs-kickstart/agents-seed.md,166,166
       BR-195,,skills/recs-kickstart/agents-seed.md,170,171
       UC-189,3b1,skills/recs-kickstart/agents-seed.md,171,173
       BR-197,,skills/recs-kickstart/agents-seed.md,171,173
       ADR-182,Decision,skills/recs-kickstart/agents-seed.md,177,185
       UC-151,2,skills/recs-kickstart/agents-seed.md,187,191
       ADR-202,Decision,skills/recs-kickstart/agents-seed.md,201,205
       ADR-202,Decision,skills/recs-kickstart/agents-seed.md,193,197
       UC-240,9,skills/recs-kickstart/agents-seed.md,197,197
       ROWS
       awk -F, -v rows=$P/rows '
       $3 == "AGENTS.md" || $3 == "skills/recs-kickstart/agents-seed.md" {
         if (!n++) while ((getline line < rows) > 0) print line
         next
       }
       { print }' $map >$map.new && mv $map.new $map

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1373 alone. Then read each row of the two files at the lines it gives, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^(AGENTS.md|skills/recs-kickstart/agents-seed.md)$"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the seed and the map together, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them` and `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`: `git status --short` shows those two files alone; the message says that the kickstart seed is AGENTS.md's text with places to fill, and cites both. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
