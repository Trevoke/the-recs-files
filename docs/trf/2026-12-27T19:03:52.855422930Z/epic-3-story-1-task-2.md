---
carried-out: 3a0c96623ade0248018024527c9d4e9fd7c0761d
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-3-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. The tools, with the Lean 4.37.1 that is on this machine already: `first 1 >$P/env.sh`. Each run of tests is in a subshell that reads it first, as its step gives, in a network, a home and stores of its own.

2. The script that moves the citations, for `UC-305: Reify a change in the system's reification modalities` and `UC-219 §Success guarantee, §i2: Bring the reification up to the standing records`: `block 2 >$P/citations.py`. It asks the service for each record a comment, a line of the map, the skill flow, README.md, CONTRIBUTING.md or a page of docs/knowledge-base/ cites. Where it does not stand, it puts in its place the one that stands at the end of its line of successors, with its title, once it has seen that each section cited has its key there. It never touches docs/trf, whose plans keep the citations they were written with, as `ADR-224: A plan keeps the citations it was written with` says, nor a made-up record of a test. It only reads the service, with `show` and `lineage`, and can be run again at any time: a second run moves nothing.

       import json, re, subprocess, sys
       from concurrent.futures import ThreadPoolExecutor

       if len(sys.argv) < 3: sys.exit('usage: SERVICE RECS-DB [--check] [--read]')
       service, change = sys.argv[1], '--check' not in sys.argv
       RECS_DB = [sys.argv[2], '--service', service, '--json']
       ID = r'(?:UC|BR|DD|IO|UI|PERF|SG|UL|ADR|BC)-\d+'
       SECTIONS = r'(?: §[^:\n`"]*?)?'
       MAP, FLOW = 'docs/reification-skills-map.csv', 'skills/skill-flow.dot'
       BY_HAND = {}  # a withdrawn record with no one successor: the record that says what the line cites
       GONE = {('UC-278', '1b1')}  # a section no successor holds, whose line of comment goes

       def ask(*args):
           run = subprocess.run([*RECS_DB, *args], capture_output=True, text=True, stdin=subprocess.DEVNULL)
           if run.returncode > 1: sys.exit(run.stderr)
           return json.loads(run.stdout) if run.returncode == 0 else None

       def record(id):
           shown = ask('show', id)
           if shown is None: return id, None
           ends = [id] if shown['status'] == 'Accepted' else [s['id'] for s in ask('lineage', id)['successors'] if s['status'] == 'Accepted']
           return id, {'title': shown['record']['title'], 'text': shown['record']['text'], 'status': shown['status'], 'ends': ends, 'keys': {s['key']: s['text'] for s in shown['sections']}}

       def said(text): return re.sub(r'\bUL terms?\b', lambda m: m[0][3:], re.sub(r'\[\[[^\]]*\](?:\[([^\]]*)\])?\]', lambda m: m[1] or '[]', text))

       files = subprocess.run(['git', 'ls-files', 'README.md', 'CONTRIBUTING.md', '.github', 'service', 'recs_db', 'packaging', 'skills', 'docs/knowledge-base', MAP], capture_output=True, text=True, check=True).stdout.split('\n')
       texts = {}
       for path in filter(None, files):
           try: texts[path] = open(path, encoding='utf-8', newline='').read()
           except UnicodeDecodeError: pass

       comment = re.compile(rf'^([ \t]*(?:#|//) )({ID})({SECTIONS}): (.*)$', re.M)
       ticked = re.compile(rf'(`)({ID})({SECTIONS}): ([^`]*)(?=`)')
       row = re.compile(rf'^()({ID}),([^\n]*?),(?=[^,\n]*,\d+,\d+$)', re.M)
       drawn = re.compile(rf'((?:(?<=\\n)|(?<![\w-])))({ID})\b((?: §[^\s()\\",;:]+(?:, §[^\s()\\",;:]+)*)?)')
       page = re.compile(rf'(?<![\w\[])()({ID})({SECTIONS}):\s')
       def pattern(path): return page if path.endswith('.org') and path.startswith('docs/') else row if path == MAP else drawn if path == FLOW else ticked if path.endswith(('.md', '.org')) else comment

       cited = {m[2] for path, text in texts.items() for m in pattern(path).finditer(text)}
       with ThreadPoolExecutor(6) as pool: records = dict(pool.map(record, sorted(cited)))
       ends = {end for r in records.values() if r for end in r['ends']} | set(BY_HAND.values())
       with ThreadPoolExecutor(6) as pool: records.update(pool.map(record, sorted(ends - records.keys())))

       left, read, moved = [], set(), 0
       def keys(path, sections): return [sections.strip('"')] if path == MAP else re.findall(r'§([^,\s]+(?: \d+\'?)?)', sections)
       def settle(path, text):
           def one(m):
               global moved
               old, at = records[m[2]], f'{path}:{text.count(chr(10), 0, m.start(2)) + 1}'
               if old is None and pattern(path) is page: return m[0]
               if old is None: left.append(f'{at}: {m[2]} is no record'); return m[0]
               titled = path not in (MAP, FLOW) and pattern(path) is not page
               if titled and m[4] != old['title']:
                   if path.startswith('docs/'): return m[0]
                   left.append(f'{at}: {m[2]} has the title "{old["title"]}"'); return m[0]
               if pattern(path) is page:
                   whole = re.compile(r'\s+'.join(map(re.escape, old['title'].split())) + r'(?=[=`),.;\s]|$)').match(text, m.end())
                   if not whole or text.count('#+begin_', 0, m.start()) != text.count('#+end_', 0, m.start()): return m[0]
               end = BY_HAND.get(m[2]) or (old['ends'][0] if len(old['ends']) == 1 else None)
               if end is None: left.append(f'{at}: {m[2]} is {old["status"]}, and {len(old["ends"])} records stand for it'); return m[0]
               new = records[end]
               for key in keys(path, m[3]):
                   if key not in old['keys'] and not re.search(rf'(?m)^(?:- )?{re.escape(key)}[.:]', old['text']) and path != MAP: read.add(f'{at}: {m[2]} shows no §{key}')
                   elif key in old['keys'] and key not in new['keys']: left.append(f'{at}: {end} has no §{key}')
                   elif key in old['keys'] and said(old['keys'][key]) != said(new['keys'][key]): read.add(f'{m[2]} §{key} reads otherwise in {end}: {new["title"]}')
               if end == m[2]: return m[0]
               moved += 1
               rest = m[0][len(m[1]) + len(m[2]):]
               if pattern(path) is page and new['title'] != old['title']: left.append(f'{at}: put {end} by hand, whose title is "{new["title"]}"'); moved -= 1; return m[0]
               return m[1] + end + (rest[:len(rest) - len(m[4])] + new['title'] if titled else rest)
           if pattern(path) is comment:
               text = comment.sub(lambda m: '\0' if any((m[2], key) in GONE for key in keys(path, m[3])) else m[0], text).replace('\0\n', '')
           return pattern(path).sub(one, text)

       for path, text in texts.items():
           now = settle(path, text)
           if now != text and change: open(path, 'w', encoding='utf-8', newline='').write(now)
       for line in sorted(left): print(line)
       if '--read' in sys.argv:
           for line in sorted(read): print(line)
       print(f'{moved} citations {"moved" if change else "name a record that does not stand"}, {len(left)} left to settle')
       sys.exit(1 if left or (moved and not change) else 0)

3. See the check fail, and what is to be read: `python3 $P/citations.py http://127.0.0.1:4790 $main/recs_db/recs-db --check --read`, with `main=/home/stag/src/workbench/recs-files-relatedb`, ends 1 and says how many citations name a record that does not stand: some 2,000 when this was written, and "0 left to settle". Before them it lists each cited section that says otherwise in the successor: nine then, of `ADR-220: Copy the records store with relate clone while the service runs`, `IO-220: A review file`, `UC-294: Review a proposal`, `UC-295: Settle a change to the system`, `UC-298: Abandon a proposal`, `UC-302: Agree to a proposal` and `UC-306: Answer a question the agent raises`. Open each, and see that the lines citing it still do what it says. One that does not is work left undone by another plan: stop and say so.

   Where some are left to settle, each is a line of its own: a record with several that stand for it, or none, goes into BY_HAND with the one that says what the line cites; a section no successor has goes into GONE where its line of comment has nothing left to cite; a title that differs from its record's is put right by hand.
4. Move them: the same command without `--check --read`, then with `--check` alone, which ends 0 and says "0 citations name a record that does not stand, 0 left to settle". `block 4 >$P/same.sh; bash $P/same.sh` then says how many files of code were compared, and nothing of a difference.

       git diff --name-only -- '*.ex' '*.exs' >$P/files
       mkdir -p $P/before $P/out; git archive HEAD | tar -x -C $P/before
       cat >$P/same.exs <<'END'
       [before, now, list] = System.argv()
       files = list |> File.read!() |> String.split()
       for file <- files do
         [one, other] = for root <- [before, now], do: Path.join(root, file) |> File.read!() |> Code.string_to_quoted!() |> Macro.prewalk(&Macro.update_meta(&1, fn _ -> [] end))
         if one != other, do: IO.puts("#{file} differs in code")
       end
       IO.puts("#{length(files)} files of code compared")
       END
       root=$PWD; (. $P/env.sh; cd recs_db && elixir $P/same.exs $P/before $root $P/files)
       git diff -U0 -- '*.cypher' '*.yml' '*.sh' '*.c' | grep '^+[^+]' | grep -vE '^\+\s*(#|//) '
       [ -z "$(sort docs/reification-skills-map.csv | uniq -d)" ] || echo "the map holds a row twice" 

5. The suites, for `BR-241: Work is reported done only on checks run after its last change`: `(. $P/env.sh; cd recs_db && MIX_ENV=test own_network mix test 2>&1 | tail -1)` gives "0 failures", and `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` ends each part so, in the background, with its output in a file of $P.

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git diff --name-only -z -- README.md CONTRIBUTING.md .github service recs_db packaging skills docs/knowledge-base docs/reification-skills-map.csv | xargs -0 git commit -q -m "Every citation names a record that stands" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
