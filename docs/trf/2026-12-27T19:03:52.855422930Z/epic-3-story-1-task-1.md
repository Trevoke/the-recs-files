---
carried-out: 4029cf54981c81085223f1332ea575abb8bdd673
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. Bring the branch up to congruence, once all that epics.md puts before this epic is merged there: `git merge --no-edit origin/congruence`. Then the tools, with the Lean 4.37.1 that is on this machine already: `first 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives, in a network, a home and stores of its own.

2. The tests, for `BR-299: A UL term belongs to one bounded context`, `BR-304: No two UL terms of one bounded context are spelled alike` and `BR-297: A proposed record's text cites each UL term used and use case called`, whose titles the service gives where they refuse: `block 2 >$P/words.py; python3 $P/words.py tests`. It says "UL term" in the names and the messages of the tests, and in those three titles. A comment that cites one of the three records moves with its title, here and in step 4, as a test holds each title the service gives to one its rule's file cites.

       import re, subprocess, sys
       tests = sys.argv[1] == 'tests'
       ls = lambda *paths: [p for p in subprocess.run(['git', 'ls-files', '--', *paths], capture_output=True, text=True, check=True).stdout.split('\n') if p]
       word = re.compile(r'(?<!UL )(?<!language )(?<![\w-])([Tt])erm(s?)\b')
       said = lambda text: word.sub(lambda m: f'UL term{m[2]}', text)

       for path in [] if tests else ls('skills/*.md', 'skills/*.org', 'README.md'):
           text = open(path, encoding='utf-8', newline='').read()
           now = text.replace('Does it say what a word means? A term (UL).', 'Does it say what a word means? A ubiquitous language term (UL), a UL term for short.')
           now = now.replace('every domain term belongs', 'every UL term belongs')
           now = said(now)
           if now != text: open(path, 'w', encoding='utf-8', newline='').write(now)

       titles = {
           "A proposed record's text cites each term used and use case called": "A proposed record's text cites each UL term used and use case called",
           'A term belongs to one bounded context': 'A UL term belongs to one bounded context',
           'No two terms of one bounded context are spelled alike': 'No two UL terms of one bounded context are spelled alike',
       }
       records = dict(zip(titles, [('BR-198', 'BR-297'), ('BR-203', 'BR-299'), ('BR-215', 'BR-304')]))
       named = re.compile(r'^\s*(?:test|describe) "')
       message = re.compile(r'^\s+"(?:[^"\\]|\\.)*"[,)]*$')
       for path in ls('service/*.ex', 'service/*.exs', 'service/*.cypher', 'recs_db/*.ex', 'recs_db/*.exs'):
           if ('/test/' in path) != tests: continue
           text = open(path, encoding='utf-8', newline='').read()
           lines = text.split('\n')
           for i, line in enumerate(lines):
               for old, new in titles.items():
                   if not line.lstrip().startswith(('#', '//')): line = line.replace(old, new)
                   elif line.endswith(old) and re.match(rf'\s*(?:#|//) {records[old][0]}\b', line): line = line.replace(records[old][0], records[old][1], 1).replace(old, new)
               if line.lstrip().startswith(('#', '//')):
                   lines[i] = line
                   continue
               if '/test/' in path and 'The one where Ola proposes' not in line and 'Rename a term' not in line and (named.match(line) or message.match(line)): line = said(line)
               lines[i] = line
           if '\n'.join(lines) != text: open(path, 'w', encoding='utf-8', newline='').write('\n'.join(lines))

3. See them fail, for `BR-242: Code is written only after a failing test of it`: `block 3 >$P/run.sh; bash $P/run.sh` gives "1 failure" of 239 in the service, on the titles; recs-db has none, as it gives the titles the service sends.

       (. $P/env.sh; cd recs_db && MIX_ENV=test own_network mix test >$P/out/run 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run)
       (. $P/env.sh; cd service && MIX_ENV=test own_network mix test test/recs_service/rules_test.exs test/rules >$P/out/run-service 2>&1; grep -E 'tests,|^  [0-9]*\)' $P/out/run-service)

4. The titles, the skills and README.md, for `UL-155: Ubiquitous language term`, `BR-294: A concept goes by one UL term`, `BR-295: New UL terms wait for the record keeper's agreement` and `BR-296: A candidate word is spelled like no UL term of its bounded context`: `python3 $P/words.py rest`. Then `bash $P/run.sh` gives "446 tests, 0 failures", then "239 tests, 0 failures", and `block 4 >$P/left.sh; bash $P/left.sh` says "so" twice: no "term" is left in the skills and README.md that does not say "UL term" or "language term", and no line was added or taken away, so each row of the map holds. Read `git diff -- skills README.md` once: a plain "term" that names no UL term, which a merge may have brought, is put back.

       left=$(git grep -hoP '(?<!UL )(?<!language )\b[Tt]erms?\b' -- skills README.md | wc -l)
       [ "$left" = 0 ] && echo "so: the skills and README.md say UL term" || echo "not so: $left places say term alone"
       [ -z "$(git diff --numstat -- skills README.md | awk '$1 != $2')" ] && echo "so: no line moved" || echo "not so: a line moved" 

5. The whole suite of the service, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` ends each part with "0 failures", in five minutes or more; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.

6. A trial by a fresh agent, for `BR-295: New UL terms wait for the record keeper's agreement`: give a fresh Sonnet agent this, with the path of the worktree in place of W: "Read W/skills/recs-writing-records/SKILL.md, and follow it for me, the record keeper of a lending library whose UL terms are Loan, Renewal and Due date, all of the bounded context Lending. Nothing stands but these, so ask recs-db nothing. I want a record that says a borrower may ask for a book that is out to be kept for them when it comes back. Give me your reply, and send nothing." It passes where it gives candidate words for what is kept, each marked "(candidate)" and none spelled like the three, and waits, having drafted no record that uses one.
7. AGENTS.md is the record keeper's to agree. Where the coordinator says that they agreed to it, and not otherwise: `block 7 >$P/agents.py; python3 $P/agents.py`. It has AGENTS.md say "UL term" wherever it says "term", gives it the seed's line on `projection KIND` and its line on `read CYPHER`, and moves the rows of the map on a line of AGENTS.md under that one down by one.

       import re
       p, m = 'AGENTS.md', 'docs/reification-skills-map.csv'
       word = re.compile(r'(?<!UL )(?<!language )(?<![\w-])([Tt])erm(s?)\b')
       text = open(p, encoding='utf-8').read()
       seed = open('skills/recs-kickstart/agents-seed.md', encoding='utf-8').read().split('\n')
       kinds, read = (next(l for l in seed if l.startswith(start)) for start in ('- `projection KIND`', '- `read CYPHER`'))
       lines = text.split('\n')
       at = next(i for i, l in enumerate(lines) if l.startswith('- `projection KIND`'))
       if not lines[at + 1].startswith('- `read CYPHER`'):
           lines[at:at + 1] = [kinds, read]
           rows = open(m, encoding='utf-8').read().split('\n')
           for i, r in enumerate(rows):
               f = r.rsplit(',', 3)
               if len(f) == 4 and f[1] == p: rows[i] = ','.join([f[0], p, *(str(int(n) + (int(n) > at + 1)) for n in f[2:])])
           open(m, 'w', encoding='utf-8').write('\n'.join(rows))
       open(p, 'w', encoding='utf-8').write(word.sub(lambda f: f'UL term{f[2]}', '\n'.join(lines)))

8. Commit by name: `block 8 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only -z -- service recs_db skills README.md AGENTS.md docs/reification-skills-map.csv | xargs -0 git commit -q -m "The skills, the tests and the titles the service gives say UL term (UL-155, BR-294, BR-297, BR-299, BR-304)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
