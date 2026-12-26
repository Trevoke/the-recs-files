---
carried-out: c25ff6c9878b8b165835e8404c0d46c61b7df1e5
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-25-kickstart, on the branch trf-2026-12-25-kickstart, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T00:20:38.305825597Z/epic-2-story-2-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see each fail on the text as it is, for `UC-241 §2, §7, §8: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       lacks() { say "$([ -e $kick/$1 ] && /usr/bin/grep -ciE -- "$2" $kick/$1)" 0 "$3"; }
       has SKILL.md '`entry-point-analyzer-prompt.md` and `history-analyzer-prompt.md`. Open each file' 'step 1 has the reification read by two subagents'
       has SKILL.md 'with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`' 'the other two go once the use cases are named'
       has entry-point-analyzer-prompt.md 'split in three: the occasion' 'the entry-point prompt splits each when in three'
       has history-analyzer-prompt.md 'Where no reason is written down, say so, and give none of your own.' 'the history prompt keeps the reasons written down'
       lacks entry-point-analyzer-prompt.md 'Task tool|slice|workflow|codebase|general-purpose|decision candidate' 'entry-point-analyzer-prompt.md names no harness and no withdrawn word'
       lacks history-analyzer-prompt.md 'Task tool|slice|workflow|codebase|general-purpose|decision candidate' 'history-analyzer-prompt.md names no harness and no withdrawn word'
       lacks domain-name-analyzer-prompt.md 'Task tool|slice|workflow|codebase|general-purpose|decision candidate' 'domain-name-analyzer-prompt.md names no harness and no withdrawn word'
       lacks failure-text-analyzer-prompt.md 'Task tool|slice|workflow|codebase|general-purpose|decision candidate' 'failure-text-analyzer-prompt.md names no harness and no withdrawn word'

2. The four analyzer prompts, whole, and the two places of skills/recs-kickstart/SKILL.md that dispatch them, for `UC-241 §2, §7, §8: Start a system's records from its reification` and `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`. From inferences 290 and 291. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 8 times, `git status --short` shows the files named below alone, and `sha256sum -c $P/sums`, with $P/sums written by `block 3 >$P/sums`, finds each as it should be.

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
       1. **Read what the system holds,** before you ask anything of it: its AGENTS.md, README and docs, any record of a decision among them, its history, the bodies of the commits included, and its reification. Where the repository holds more than one system, ask the record keeper which one's records to start. Then dispatch two subagents in parallel, with the texts of `entry-point-analyzer-prompt.md` and `history-analyzer-prompt.md`. Open each file and line, and each commit, that a claim of theirs cites before the claim reaches the record keeper: a subagent's report is not evidence.
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '1. **Read what' '2. **' $P/new-1
       cat >$P/new-2 <<'NEW'
       4. **Read what serves the names.** Once the use cases are named, dispatch two subagents in parallel, with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`, and open what their claims cite, as in 1. Where one goes against a name agreed to, ask again.
       NEW
       python3 $P/swap.py skills/recs-kickstart/SKILL.md '4. **Analyze' '5. **' $P/new-2
       cat >skills/recs-kickstart/entry-point-analyzer-prompt.md <<'NEW'
       # Entry-Point Analyzer Prompt

       Dispatch a subagent with this text, each `[…]` in it filled in.

       ```
       Report how the system at [path] is entered and what it does then. You only read.

       ## Find

       - Every way a person or another system enters it: commands, routes, handlers,
         screens, jobs, public functions, and what stands for them where it is no code.
       - For each: what it takes, what it gives, what it refuses, and what can be done
         next.
       - The order in which a person goes through them to get what they came for, as
         far as the system shows it.
       - Every "when", at the step it belongs to, split in three: the occasion, such
         as a request, a schedule or an event; what the occasion covers; and any bound
         on it, such as a number of days or of tries.
       - Work in progress: branches, flags, unfinished parts, notes of what is to be
         done.

       ## Rules

       - Change nothing: write, move and delete no file, and commit nothing.
       - Give each claim its evidence: the file and line, or the commit. No evidence,
         no claim.
       - Say how sure each claim is: high, where the system says it outright; medium,
         where you put it together from several places; low, where it is a guess worth
         asking about.
       - A comment is a claim to check, not a fact. Report it with what it describes,
         and say whether the two agree.
       - Write no record, title or definition, and name nothing with a word of your
         own: give the words the system and its history already use.

       ## Report

       A list of claims, each with its evidence and how sure it is. Then what you
       looked for and did not find, in a short list.
       ```
       NEW
       cat >skills/recs-kickstart/history-analyzer-prompt.md <<'NEW'
       # History Analyzer Prompt

       Dispatch a subagent with this text, each `[…]` in it filled in.

       ```
       Report the reasons written down for how the system at [path] is built. You only
       read.

       ## Find

       - The patterns the system follows throughout: how it stores things, how its
         parts are layered and talk to one another, how errors travel, how it is
         tested, built and checked.
       - For each, the reason, where one is written down: in the body of a commit
         (`git log` with whole messages, and `git log -S` or `-G` on the files that
         carry the pattern), in the description of a pull request where you can read
         it, or in the docs. Quote the reason, and cite the commit or the file and line.
       - Where no reason is written down, say so, and give none of your own.

       ## Rules

       - Change nothing: write, move and delete no file, and commit nothing.
       - Give each claim its evidence: the file and line, or the commit. No evidence,
         no claim.
       - Say how sure each claim is: high, where the system says it outright; medium,
         where you put it together from several places; low, where it is a guess worth
         asking about.
       - A comment is a claim to check, not a fact. Report it with what it describes,
         and say whether the two agree.
       - Write no record, title or definition, and name nothing with a word of your
         own: give the words the system and its history already use.

       ## Report

       A list of claims, each with its evidence and how sure it is. Then what you
       looked for and did not find, in a short list.
       ```
       NEW
       cat >skills/recs-kickstart/domain-name-analyzer-prompt.md <<'NEW'
       # Domain-Name Analyzer Prompt

       Dispatch a subagent with this text, each `[…]` in it filled in.

       ```
       Report the words the system at [path] uses for its domain, to help the record
       keeper define its terms, each in its bounded context. You only read.

       ## What the record keeper named

       [The core domain, its bounded contexts, and the use cases, in the record
       keeper's own words.]

       ## Find

       - The nouns and verbs of the domain in what serves those use cases, as the
         system spells them: types, tables, fields, modules, functions, the text a
         person reads, the names of tests.
       - Several words that seem to name one concept, with every place of each.
       - One word that seems to name different concepts in different parts: each
         meaning, and its places. It is a sign of two bounded contexts.
       - Which words go together, and which parts share no word.
       - Where the system's word is not the record keeper's.

       ## Rules

       - Change nothing: write, move and delete no file, and commit nothing.
       - Give each claim its evidence: the file and line, or the commit. No evidence,
         no claim.
       - Say how sure each claim is: high, where the system says it outright; medium,
         where you put it together from several places; low, where it is a guess worth
         asking about.
       - A comment is a claim to check, not a fact. Report it with what it describes,
         and say whether the two agree.
       - Write no record, title or definition, and name nothing with a word of your
         own: give the words the system and its history already use.

       ## Report

       A list of claims, each with its evidence and how sure it is. Then what you
       looked for and did not find, in a short list.
       ```
       NEW
       cat >skills/recs-kickstart/failure-text-analyzer-prompt.md <<'NEW'
       # Failure-Text Analyzer Prompt

       Dispatch a subagent with this text, each `[…]` in it filled in.

       ```
       Report the text the system at [path] gives a person when it refuses something or
       something goes wrong. You only read.

       ## What the record keeper named

       [The use cases, in the record keeper's own words.]

       ## Find

       - Every text a person is shown on a refusal or a failure in those use cases,
         character for character: errors, messages of a check, what a command prints as
         it ends, the body of an error reply.
       - For each: where it is given, what condition gives it, and at which step of
         which use case; which tests assert it, and whether they assert all of it.
       - Text put together as the system runs: its fixed words, and what fills the
         rest.
       - Who each text seems to speak to, such as a borrower or whoever runs the
         system, and why you think so.

       ## Rules

       - Change nothing: write, move and delete no file, and commit nothing.
       - Give each claim its evidence: the file and line, or the commit. No evidence,
         no claim.
       - Say how sure each claim is: high, where the system says it outright; medium,
         where you put it together from several places; low, where it is a guess worth
         asking about.
       - A comment is a claim to check, not a fact. Report it with what it describes,
         and say whether the two agree.
       - Write no record, title or definition, and name nothing with a word of your
         own: give the words the system and its history already use.

       ## Report

       A list of claims, each with its evidence and how sure it is. Then what you
       looked for and did not find, in a short list.
       ```
       NEW

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       9bd677ba834ef01c413d3867f81443122e04d7813cd2a0e95d0569a2e5d1673d  skills/recs-kickstart/SKILL.md
       80506cc57d98f7c50b4db575b73ea82900cfd6ac632ba5476a694be6c8bd2f24  skills/recs-kickstart/entry-point-analyzer-prompt.md
       9002fd5e7cdd7f978e96844db754dad0499f3a44b26115e04203e84f2b7bf88e  skills/recs-kickstart/history-analyzer-prompt.md
       9763efb4c5aa17ebb1616146212cdeacaec2a0e4e2c24ed60e9cb657fc5a19c8  skills/recs-kickstart/domain-name-analyzer-prompt.md
       40f82f21bb46ded90cc3da35ffc3a799ae5d502f06b6e114f7ab4c1a76e0d989  skills/recs-kickstart/failure-text-analyzer-prompt.md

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
       UC-241,9,skills/recs-kickstart/SKILL.md,27,27
       ADR-171,Decision,skills/recs-kickstart/SKILL.md,27,27
       BR-258,,skills/recs-kickstart/SKILL.md,27,27
       UC-241,7,skills/recs-kickstart/domain-name-analyzer-prompt.md,1,42
       UC-241,8,skills/recs-kickstart/domain-name-analyzer-prompt.md,1,42
       UC-241,2,skills/recs-kickstart/entry-point-analyzer-prompt.md,1,39
       UC-241,8,skills/recs-kickstart/failure-text-analyzer-prompt.md,1,42
       UC-241,2,skills/recs-kickstart/history-analyzer-prompt.md,1,37
       UC-241,8,skills/recs-kickstart/history-analyzer-prompt.md,1,37
       ROWS
       awk -F, -v rows=$P/rows '
       $3 ~ "^skills/recs-kickstart/" && $3 != "skills/recs-kickstart/agents-seed.md" {
         if (!n++) while ((getline line < rows) > 0) print line
         next
       }
       { print }' $map >$map.new && mv $map.new $map

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1402 alone. Then read each row of a line this task changed beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/shown
         sed -n 2p $P/shown | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || /usr/bin/grep -qE "^(Section|Step|Extension) $key:?" $P/shown || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit the files and the map together, for `UC-241 §2, §7, §8: Start a system's records from its reification`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
