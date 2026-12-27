---
carried-out: 730f20932630f0eea055a642ded75bac287d7854
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-skills in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. The model in ~/.cache/the-recs-files-model/ is never changed. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Bring the branch up to congruence: `git merge --no-edit origin/congruence`. Then see the checks fail on the text as it is, for `UC-300 §2: Find what a proposal changes` and `UC-285 §2g1, §2h1: Start the records service`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 6 times.

       say() { if [ "$1" -ge 1 ]; then echo "so: $2"; else echo "not so: $2"; fi; }
       has() { /usr/bin/grep -cF -- "$1" "skills/$2"; }
       say "$(has 'one search for each thing it says' recs-writing-records/SKILL.md)" 'the agent searches in its own words for what a proposal says'
       say "$(has 'then the ten standing records nearest in meaning' recs-writing-records/SKILL.md)" 'it is told what a search gives'
       say "$(has 'which may not bear: open one before' recs-brainstorming/SKILL.md)" 'one that is near is opened before it is taken to bear'
       say "$(has 'the standing records nearest in meaning' recs-kickstart/agents-seed.md)" 'an AGENTS.md says what a search gives'
       say "$(has '7,000 MB of memory free' recs-kickstart/agents-seed.md)" 'an AGENTS.md says what a start takes'
       say "$(has '7,000 MB of memory free' recs-kickstart/references/the-service.md)" 'so does the reference on the service'

2. The text and its new rows of the map, for the records of the reading list: `block 2 >$P/text.py; python3 $P/text.py`, once. No line is added or taken away, so each row of the map holds. Then `bash $P/checks.sh` says "so" 6 times, and `git diff --numstat -- skills | awk '$1 != $2'` says nothing.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old[:60])
               assert old.count('\n') == new.count('\n'), (path, old[:60])
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('skills/recs-kickstart/agents-seed.md',
       ('- `search WORDS`: the records whose title, text or a section holds any one of the words, whole.\n',
        '- `search WORDS`: the records whose title, text or a section holds any one of the words, whole, then the standing records nearest in meaning to all of them, whether or not they bear.\n'),
       ('''Say with the command that a start on a machine that lacks the Lean its release
       pins downloads it, which needs the network: 661 MB, 3.3 GB on disk, a minute or
       two, or as long as the download takes. A later start, another system's service on
       that machine included, finds it there and needs no network. Until the service has
       it, it says that it is fetching it, and `recs-db` cannot reach the service: wait.
       ''', '''Say with the command that each start needs 7,000 MB of memory free, and that the
       first on a machine downloads Lean, 661 MB, and the model that searches compare records
       with, 3,450 MB, 6.7 GB on disk together. A later start, another system's service there
       included, finds both and needs no network. Until the service has them, it says which
       it is fetching, and `recs-db` cannot reach the service: wait.
       '''),
       ('''move those files to another folder and start it again. Where it says that Lean could
       not be fetched, they put right what kept it, such as no network or no room on disk, and
       start it again. Where it says that Lean does not have its checksum, they start it again,
       once, and put no other Lean in its place. Where it says anything else about how to
       start, that is what they do; where it names nothing to put right, stop.
       ''', '''move those files to another folder and start it again. Where it says that Lean or the model
       could not be fetched, they put right what kept it, such as no network or no room on disk, and
       start it again. Where it says that one does not have its checksum, they start it again,
       once, and put nothing else in its place. Where it says anything else about how to
       start, that is what they do; where it names nothing to put right, stop.
       '''))
       swap('skills/recs-kickstart/references/the-service.md',
       ('Tell them, before they run it, that a start on a machine that lacks the Lean its release pins downloads it, which needs the network: 661 MB, 3.3 GB on disk, a minute or two, or as long as the download takes. A later start, another system\'s service on that machine included, finds it there and needs no network. The service says that it is fetching it, and answers once it has it.',
        'Tell them, before they run it, that each start needs 7,000 MB of memory free, of which the service holds some 4 GB while it runs, and that the first start on a machine downloads two things, which needs the network: Lean, 661 MB, and the model that searches compare records with, 3,450 MB, 6.7 GB on disk together. A later start, another system\'s service on that machine included, finds both there and needs no network. The service says which it is fetching, and answers once it has both.'),
       ('Where they say that Lean could not be fetched, the record keeper puts right what kept it, such as no network or no room on disk, and starts the service again. Where they say that it does not have its checksum, they start it again, once, and put no other Lean in its place.',
        'Where they say that Lean or the model could not be fetched, the record keeper puts right what kept it, such as no network or no room on disk, and starts the service again. Where they say that one does not have its checksum, they start it again, once, and put nothing else in its place.'))
       swap('skills/recs-kickstart/references/the-binaries.md',
       ('for x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`.', 'for x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`, and `libstdc++.so.6` of GCC 13.2 or later.'),
       ('ldconfig -p | grep -F libgcc_s.so.1\n', 'ldconfig -p | grep -F -e libgcc_s.so.1 -e libstdc++.so.6\n'),
       ('then where `libgcc_s.so.1` is.', 'then where `libgcc_s.so.1` is and where `libstdc++.so.6` is.'))
       swap('skills/recs-writing-records/SKILL.md',
       ('`recs-db search WORDS` for the records whose title, text or a section holds any one of the words, whole (at most twenty, without saying that more were found; `--limit N` for up to N),',
        '`recs-db search WORDS` for the records whose title, text or a section holds any one of the words, whole (at most twenty, without saying that more were found; `--limit N` for up to N), then the ten standing records nearest in meaning, near or not (where it says that some cannot be compared yet, search again later),'),
       ('from the category\'s projection and `recs-db search`.', 'from the category\'s projection and `recs-db search`, asked what it would decide in a sentence of your own.'),
       ('Add the standing records `recs-db search` finds related to the proposal, keeping only those that bear on it: a sentence of the record applies where a sentence of the proposal applies.',
        'Then `recs-db search`, in words of your own, for what the proposal says, one search for each thing it says. Open each standing record listed, those nearest in meaning too, whose title does not rule it out, and keep only those that bear on it: a sentence of the record applies where a sentence of the proposal applies.'))
       swap('skills/recs-brainstorming/SKILL.md',
       ('`recs-db search WORDS` for the records whose title, text or a section holds any one of the words, whole.',
        '`recs-db search WORDS`, in words of your own for what the change is about, for the records whose title, text or a section holds any one of the words, whole, then the standing records nearest in meaning, which may not bear: open one before you take it for one that does.'))

       MAP = 'docs/reification-skills-map.csv'
       rows = open(MAP, encoding='utf-8').read().split('\n')
       def cite(path, opens, last, *cited):
           lines = open(path, encoding='utf-8').read().split('\n')
           first, = (n for n, line in enumerate(lines, 1) if opens in line)
           end, = (n for n, line in enumerate(lines, 1) if last in line)
           new = [row for row in (f'{record},{path},{first},{end}' for record in cited) if row not in rows]
           at = max((n for n, row in enumerate(rows) if f',{path},' in row), default=len(rows) - 2)
           rows[at + 1:at + 1] = new
       seed = 'skills/recs-kickstart/agents-seed.md'
       cite(seed, '- `search WORDS`', '- `search WORDS`', 'BR-280,', 'UI-157,')
       cite(seed, 'Say with the command', 'it is fetching, and `recs-db` cannot', 'BR-283,', 'ADR-216,Consequences')
       service = 'skills/recs-kickstart/references/the-service.md'
       cite(service, 'Tell them, before they run it', 'Tell them, before they run it', 'BR-283,', 'ADR-216,Consequences')
       cite(service, 'Wait until they say what became of it', 'Wait until they say what became of it', 'UC-285,2h1', 'UI-158,16')
       writing = 'skills/recs-writing-records/SKILL.md'
       cite(writing, 'Read the records with recs-db:', 'Read the records with recs-db:', 'BR-280,')
       cite(writing, 'Validate that no standing record decides it', 'Validate that no standing record decides it', 'BR-280,', 'BR-281,')
       cite(writing, 'one search for each thing it says', 'one search for each thing it says', 'BR-280,', 'BR-281,', 'UI-157,')
       cite('skills/recs-brainstorming/SKILL.md', 'Read the records that bear on the change', 'Read the records that bear on the change', 'BR-280,', 'UI-157,')
       open(MAP, 'w', encoding='utf-8').write('\n'.join(rows))

3. A trial by fresh Sonnet agents, one at a time, for `BR-247: Reification checks run on a records store of their own`, on a small records store with the real model. It was made as this plan was written, with this text, and inference 682 says what came of it: it is made again only where a review changes the text of step 7 of recs-writing-records or of the seed. Otherwise go on to 4.

4. Commit by name: `block 4 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- skills docs/reification-skills-map.csv
       git commit -q -m "skills: search in words of your own, open what is near before it is taken to bear, and say what a start takes (UC-300, BR-280, UI-157, UC-285, BR-283)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- skills docs/reification-skills-map.csv
