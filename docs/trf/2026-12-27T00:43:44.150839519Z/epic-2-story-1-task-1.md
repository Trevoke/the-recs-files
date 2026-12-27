---
carried-out: e93061ff845d3a89b24037060f4c6211abd5f460
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-kickstart-story-4, on the branch trf-2026-12-27-kickstart-story-4, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T00:43:44.150839519Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-267 §8, §9a1: Start a system's records from its reification`, `IO-196: The recs files' text in a system's AGENTS.md` and `IO-171: A version file`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 9 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       SEED=skills/recs-kickstart/agents-seed.md SKILL=skills/recs-kickstart/SKILL.md
       begins="<!-- The recs files' text begins here. -->" ends="<!-- The recs files' text ends here. -->"
       say "$(/usr/bin/grep -cxF "$begins" $SEED) $(/usr/bin/grep -cxF "$ends" $SEED) $(tail -n 1 $SEED)" "1 1 $ends" 'the two lines stand in the seed once each, the second last'
       say "$(sed "/^<!-- The recs files' text begins/,\$d" $SEED | /usr/bin/grep -c '^- ') $(sed -n "/^<!-- The recs files' text begins/,\$p" $SEED | /usr/bin/grep -c '<`\|<How\|<Where\|<each\|<the ')" '7 0' 'what is to fill in stands before the first line, and none of it after'
       say "$(/usr/bin/grep -c 'which "This system" gives' $SEED)" 1 'the text says where the command that starts the service stands'
       say "$(/usr/bin/grep -cF "<!-- The recs files' text, of release v1.1.0, begins here. -->" $SKILL)" 1 'the skill shows the first line with a release'
       say "$(/usr/bin/grep -cF 'Keep the version on the first line the first of them prints' $SKILL)" 1 'the version before the first record change is kept'
       say "$(/usr/bin/grep -cF 'draft its version file, docs/reification-code.version for code: one line, the version you kept in 3' $SKILL)" 1 'a version file is drafted for each reification modality'
       say "$(/usr/bin/grep -cF 'Where they reword a line, redraft and show it again.' $SKILL)" 1 'a line the record keeper rewords is shown again'
       say "$(/usr/bin/grep 'skills/recs-kickstart' docs/reification-skills-map.csv | /usr/bin/grep -c 'IO-196\|ADR-201\|IO-171')" 8 'the map has the rows of the two lines and the version files'
       say "$(ls docs/knowledge-base | /usr/bin/grep -c '^claude-code-strips-html-comments-from-claude-md')" 1 'the knowledge base says what Claude Code does with such lines'

2. The seed, the skill's text and the skill flow, for `UC-267 §8, §9, §9a, §9a1, §10: Start a system's records from its reification`, `IO-196: The recs files' text in a system's AGENTS.md`, `IO-171: A version file`, `ADR-201 §Decision: Keep the version the reification last followed in a file of its own per reification modality` and `ADR-171 §Decision: The recs files live apart from any system that uses them`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing.

       def swap(path, *pairs):
           t = open(path, encoding='utf-8').read()
           for a, b in pairs:
               assert t.count(a) == 1, (path, a, t.count(a)); t = t.replace(a, b)
           open(path, 'w', encoding='utf-8').write(t)
       SEED='skills/recs-kickstart/agents-seed.md'
       t=open(SEED,encoding='utf-8').read()
       cut=lambda a,b: t[t.index(a):t.index(b)]
       swap(SEED,
        (cut('## The reification modalities','## The records store'),''),
        (cut('The records are kept in the records store, behind','- `show ID`'),'''The records are kept in the records store, behind the system's service, and read
       with `recs-db`; run with no arguments it prints its usage. Its read commands:

       '''),
        (cut('The records store is in <','Run `recs-db` in the git'),''),
        ('''said, and the command that starts it, which is run on the machine the service runs
       on, from the root of a git worktree of the repository, in a terminal of its own, and
       wait:

       '''+cut('```\n<`recs-service`','A start that fails'),'''said, and the command that starts it, which "This system" gives, to run on the
       machine the service runs on, from the root of a git worktree of the repository, in a
       terminal of its own, and wait.

       '''),
        (cut('<Where the record keeper wants git','# Which skills'),''))
       t=open(SEED,encoding='utf-8').read()
       open(SEED,'w',encoding='utf-8').write('''# This system

       - Its reification modalities: <each one the record keeper chose, such as code or
         skills, with where it lives and how it is checked>.
       - Its service is at <`http://127.0.0.1:4790`, or the place docs/records-service.place
         names>.
       - Its records store is in <the folder that `docs/records-store.name` names under
         `~/.local/share/the-recs-files/stores/`, outside the repository, or the folder
         the record keeper named for it>.
       - The command that starts its service: <`recs-service`; where the record keeper named
         a folder of their own for the records store, `RECS_STORE=`, that folder's absolute
         path in single quotes and a space before it>.
       - Its git worktrees: <the folder they are made in, the setup and the baseline checks
         to run in each, and how a worktree's checks run that worktree's files; this line is
         left out where the record keeper wants none>.
       - <How the work is recorded and a change is merged in version control.>
       - Its records were started from commit <the one the analysis ran against>.

       <!-- The recs files' text begins here. -->
       '''+t.rstrip('\n')+'\n<!-- The recs files\' text ends here. -->\n')
       SKILL='skills/recs-kickstart/SKILL.md'
       s=open(SKILL,encoding='utf-8').read()
       old=s[s.index('7. **AGENTS.md.**'):s.index('8. **Hand over')]
       swap(SKILL,(old,'''7. **AGENTS.md and the version files.** Draft the system's AGENTS.md: what it holds already, unchanged, then `agents-seed.md`, in this skill's directory, with each `<…>` replaced by what it asks for. Ask only for what neither the system's files nor the record keeper's answers show; where docs/records-store.name is not in the repository, only they can tell you the folder of the records store and the command that starts the service. The two comment lines stay, and each fact of the system stands outside them. Where a tag stands after `tag=` in `references/the-binaries.md`, the first line names it, as in `<!-- The recs files' text, of release v1.1.0, begins here. -->`. For each reification modality draft its version file, docs/reification-code.version for code: one line, the version you kept in 3. Give the path of the whole draft, kept outside the repository, and show every line that differs from the seed, removals included, and each version file; wait. Where they reword a line, redraft and show it again. Once they agree, write these files and commit them alone.
       '''),
       ('''"No record stands at one version and not the other." and "No open proposals." say''','''Keep the version on the first line the first of them prints, the records' version before the start, for 7. "No record stands at one version and not the other." and "No open proposals." say'''),
       ('Kickstart writes records, their copy in the repository, AGENTS.md, `.gitignore`','Kickstart writes records, their copy in the repository, AGENTS.md, the version files, `.gitignore`'))
       swap('skills/skill-flow.dot', ('§7 (BR-245), §8 (BR-258), §10,', '§7 (BR-245), §8 (BR-258, IO-171, IO-196), §9a1, §10,'))

3. The rows of the reification map, for `IO-170: A reification map`: a row on lines of the seed that stay moves with them, and the script names the rest. `block 3 >$P/map.py; python3 $P/map.py` says nothing.

       import difflib, subprocess
       MAP, SKILL, SEED = 'docs/reification-skills-map.csv', 'skills/recs-kickstart/SKILL.md', 'skills/recs-kickstart/agents-seed.md'
       before = subprocess.run(['git', 'show', 'HEAD:' + SEED], capture_output=True, text=True, check=True).stdout.splitlines()
       after = open(SEED, encoding='utf-8').read().splitlines()
       moved = {a + i + 1: b + i + 1 for a, b, n in difflib.SequenceMatcher(None, before, after, False).get_matching_blocks() for i in range(n)}
       placed = {('ADR-171', 'Decision', '1', '262'): (1, 259), ('UC-267', '8', '17', '18'): (3, 4), ('UC-267', '8', '22', '24'): (5, 6),
                 ('UC-159', '1', '17', '18'): (3, 4), ('BR-258', '', '22', '24'): (5, 6), ('BR-250', '', '38', '40'): (7, 9),
                 ('BR-251', '', '38', '40'): (7, 9), ('UC-267', '8', '42', '54'): (10, 12), ('UC-265', '1', '42', '54'): (50, 56),
                 ('BR-269', '', '42', '48'): (50, 56), ('UI-151', '', '42', '48'): (50, 56), ('BR-254', '', '51', '53'): (10, 12),
                 ('UC-240', '9', '251', '251'): (16, 16)}
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       seed = []
       for r in [r for r in rows if r[2] == SEED]:
           key = (r[0], r[1], r[3], r[4])
           first, last = placed.pop(key) if key in placed else (moved[int(r[3])], moved[int(r[4])])
           seed.append([r[0], r[1], SEED, str(first), str(last)])
       assert not placed, placed
       seed += [[*key, SEED, str(first), str(last)] for key, first, last in [
           (('IO-196', 'line'), 1, 17), (('BR-259', ''), 5, 6), (('IO-196', 'begins'), 19, 19), (('IO-196', 'text'), 20, 258), (('IO-196', 'ends'), 259, 259)]]
       seed.sort(key=lambda r: (int(r[3]), -int(r[4])))
       at = next(i for i, r in enumerate(rows) if r[2] == SEED)
       rows = [r for r in rows if r[2] != SEED]
       rows[at:at] = seed
       at = rows.index(['UC-267', '9', SKILL, '32', '32']) + 1
       rows[at:at] = [[*key, SKILL, '32', '32'] for key in [('UC-267', '9a'), ('UC-267', '9a1'), ('IO-196', ''), ('IO-196', 'tag'), ('IO-171', ''), ('ADR-201', 'Decision')]]
       at = max(i for i, r in enumerate(rows) if r[2:] == [SKILL, '22', '22']) + 1
       rows[at:at] = [['UC-267', '8', SKILL, '22', '22']]
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

4. The entry of the knowledge base: `block 4 | sed '$d' >docs/knowledge-base/claude-code-strips-html-comments-from-claude-md-before-an-agent-reads-it.org`.

       #+TITLE: Claude Code strips HTML comments from CLAUDE.md before an agent reads it

       *What it establishes.* An HTML comment that is a block of its own in a CLAUDE.md is not in the context Claude Code gives an agent; the agent sees it by opening the file. So an agent that has to find the two lines around the recs files' text in a system's AGENTS.md opens AGENTS.md, and does not go by the instructions it was given.

       *From the documentation.* [[https://code.claude.com/docs/en/memory][How Claude remembers your project]] says: "Block-level HTML comments (=<!-- maintainer notes -->=) in CLAUDE.md files are stripped before the content is injected into Claude's context.", and: "Comments inside code blocks are preserved. When you open a CLAUDE.md file directly with the Read tool, comments remain visible."

       It says this of CLAUDE.md files. It does not say it of an AGENTS.md that a CLAUDE.md imports with =@AGENTS.md=, or that Claude Code reads in its place, and no run here shows either.

       *When and where.* Read on 2026-12-26.

5. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 9 times, and `block 5 | sha256sum -c --quiet` says nothing.

       3a3edae03610d36b140b91342091889d20c5911c6c0ccee2eff0cd65f034d132  docs/knowledge-base/claude-code-strips-html-comments-from-claude-md-before-an-agent-reads-it.org
       ce02beea7fd35768360cd7bcb4caa11cc99e362cc3139d04f414cea3af7ff6b1  docs/reification-skills-map.csv
       b4ff1ce0db34ccc6f6ede793b524844721e748e9f5099e074657b628fa2b5061  skills/recs-kickstart/SKILL.md
       091ca58cadff72689d49f424c859f48b40f7ca2593a14907e3329fd3258a389e  skills/recs-kickstart/agents-seed.md
       7ac1ea9de5fec13b8bed987932f5649e413e36fdcfa22c81791a0d01fb2351f2  skills/skill-flow.dot

6. See that each row of the map on recs-kickstart names a record that stands, a section it has and lines its file has, and that no row is there twice: `block 6 >$P/rows.sh; bash $P/rows.sh` says 1557 alone.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest) / { s = $0; sub(/^(Section|Step|Extension|Interest) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

7. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 7 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add docs/knowledge-base/claude-code-strips-html-comments-from-claude-md-before-an-agent-reads-it.org docs/reification-skills-map.csv skills/recs-kickstart/SKILL.md skills/recs-kickstart/agents-seed.md skills/skill-flow.dot
       git commit -q -m "skills: kickstart sets the recs files' text apart in AGENTS.md and writes the version files (UC-267, IO-196)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out:$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: the recs files' text in AGENTS.md and the version files, epic 2, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
