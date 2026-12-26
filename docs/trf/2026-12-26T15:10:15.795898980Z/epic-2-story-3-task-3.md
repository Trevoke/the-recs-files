---
carried-out: false
---
This task waits for the record keeper's answer to the question of which release's binaries are downloaded, (a), (b) or (c) of epic-2-story-3.md, from inference 395. The agent that gives you the task gives you the answer, and for (b) the tag as well. Without it, stop here.

Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-3, on the branch trf-2026-12-26-kickstart-story-3, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T15:10:15.795898980Z/epic-2-story-3-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

Set `export answer=a`, or b or c, as given, and for b `export next=` the tag.

1. Write the checks to a file, and see each fail on the text as it is, for `UC-248: Download the binaries of recs-db and the service` and `UC-250 §1a, §1a1: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       kick=skills/recs-kickstart
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(cat $kick/$1 2>/dev/null | tr '\n' ' ' | tr -s ' ' | /usr/bin/grep -cF -- "$2")" 1 "$3"; }
       has SKILL.md 'offer the record keeper the download of both, as `references/the-binaries.md` says' 'the download is offered before anything is read'
       has agents-seed.md 'Where `recs-db` or `recs-service` is not on this machine, offer the record keeper' 'AGENTS.md has it offered on any machine'
       has references/the-binaries.md 'x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`' 'the machines served are said'
       has references/the-binaries.md 'Show the record keeper the command' 'the command is shown first'
       has references/the-binaries.md 'sha256sum --check --strict SHA256SUMS' 'the checksum of each is validated'
       has references/the-binaries.md 'neither program is put in place' 'a download that fails puts neither in place'
       say "$(/usr/bin/grep -cE '^ +tag=' $kick/references/the-binaries.md 2>/dev/null)" 1 'the command names one release'
       say "$(/usr/bin/grep -c 'UC-250 §1a1 (UC-248)' skills/skill-flow.dot)" 1 'the skill flow names the step'

2. The new references/the-binaries.md, the paragraph under "The Flow" of skills/recs-kickstart/SKILL.md, two sentences of agents-seed.md, and the skill flow, for `UC-248 §1, §2, §3, §1a, §1a1, §2a, §3a, §3a1: Download the binaries of recs-db and the service`, `UC-250 §1a, §1a1: Start a system's records from its reification`, `UC-251 §1b, §1b1: Start the records service`, `IO-195 §program, §platform: The files of a release of the recs files` and `ADR-207 §Decision: Ship the binaries as files of a release on GitHub`. From inferences 394 to 398. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 8 times, `git status --short` shows the files named in 3 and references/the-binaries.md alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/swap.py <<'PY'
       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       PY
       case $answer in
       a) said='The command takes the newest release, whether or not GitHub marks it as a prerelease.'
          tag='tag=$(curl -fsSL "https://api.github.com/repos/Trevoke/the-recs-files/releases?per_page=1" | sed -n "s/.*\"tag_name\": *\"\([^\"]*\)\".*/\1/p")' ;;
       b) said='The command takes the release these skills are of.'
          tag="tag=${next:?}" ;;
       c) said='Ask the record keeper which release to take, of those https://github.com/Trevoke/the-recs-files/releases lists, and put its tag in the command.'
          tag='tag="<the tag of the release they name>"' ;;
       *) echo 'the record keeper has not answered'; exit 1 ;;
       esac
       { cat <<'NEW'
       # Downloading recs-db and the service

       The records are read and changed with two programs, `recs-db` and `recs-service`, the service. They come apart from the skills, as files of a release of the recs files, for x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`. Where either is missing, both are downloaded.

       1. See that this machine is one they run on:

              uname -sm; getconf GNU_LIBC_VERSION; PATH=$PATH:/usr/sbin:/sbin ldconfig -p | grep -F libgcc_s.so.1

          It says "Linux x86_64", then "glibc" and 2.39 or a later version, then where `libgcc_s.so.1` is. Where it does not, tell the record keeper which machines the programs are for, and stop.
       2. Show the record keeper the command, say that it puts both programs in `~/.local/bin`, in place of any there by those names, and ask whether to run it. Wait. Where they do not agree, run nothing, and stop.
       NEW
       printf '   %s\n\n' "$said"
       sed "s|^       TAG\$|       $(printf %s "$tag" | sed 's/[\\&|]/\\&/g')|" <<'NEW'
              (
              set -e
              TAG
              [ -n "$tag" ] || { echo "no release was found"; exit 1; }
              folder=$(mktemp -d)
              trap 'rm -rf "$folder"' EXIT
              cd "$folder"
              for file in recs-db-linux-amd64 recs-service-linux-amd64 SHA256SUMS; do
                curl -fsSLO "https://github.com/Trevoke/the-recs-files/releases/download/$tag/$file" || { echo "$file was not downloaded"; exit 1; }
              done
              sha256sum --check --strict SHA256SUMS
              mkdir -p ~/.local/bin
              install -m 755 recs-db-linux-amd64 ~/.local/bin/recs-db
              install -m 755 recs-service-linux-amd64 ~/.local/bin/recs-service
              )

       3. Run it. Where it says that no release was found, that a file was not downloaded, or that a checksum failed, neither program is put in place: tell the record keeper which, and show them the command again.
       4. `command -v recs-db recs-service` then names both. Where it does not, `~/.local/bin` is not on the `PATH`: tell the record keeper so, and wait until it is.
       NEW
       } >skills/recs-kickstart/references/the-binaries.md
       cat >$P/edit.py <<'PY'
       from swap import swap
       swap('skills/recs-kickstart/SKILL.md', [
           ("""## The Flow

       """, """## The Flow

       Before anything else, see that `command -v recs-db recs-service` names both: the records are read and changed with these two programs. Where either is missing, offer the record keeper the download of both, as `references/the-binaries.md` says; where they are not put in place, stop.

       """),
       ])
       swap('skills/recs-kickstart/agents-seed.md', [
           ("""A start that fails says why in one line: ask them for it.
       """, """A start that fails says why in one line: ask them for it.

       Where `recs-db` or `recs-service` is not on this machine, offer the record keeper
       the download of both, as `references/the-binaries.md`, in the directory of the
       `recs-kickstart` skill, says. Read no more of that skill: the records are started.
       """),
       ])
       swap('skills/skill-flow.dot', [
           ("""recs-kickstart\\nUC-250 §1, §2,""", """recs-kickstart\\nUC-250 §1a1 (UC-248)\\nUC-250 §1, §2,"""),
       ])
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       b3f04e550ec708a454003ada6b9afae039633721c5d83dc6bd686b2f5998ab83  skills/recs-kickstart/SKILL.md
       ff98aa90c4bc95c4e46bfb181a1db0498025aadba55acbdf5d2af153b52e8ad4  skills/recs-kickstart/agents-seed.md
       5621c50a5ebdaf6acf2325012eb95a22f7ccb3de8c64e3751b3da637f69919e6  skills/skill-flow.dot

4. The rows of the reification map, for `UC-240 §8d1: Reify a change in the system's reification modalities` and `IO-170: A reification map`: `block 4 | bash`, once.

       cat >$P/rows.py <<'PY'
       MAP = 'docs/reification-skills-map.csv'
       def change(path, after, by, add):
           """moves the rows of path whose lines come after a line down by so many, then puts each new row after the last that begins no later"""
           rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
           for r in rows:
               if r[2] == path:
                   r[3:] = [str(int(n) + by) if int(n) > after else n for n in r[3:]]
           for r in add:
               key, first, last = r.rsplit(' ', 2)
               r = key.split(',') + [path, first, last]
               at = next((i for i, x in enumerate(rows) if x[2] == path), None)
               if at is None:
                   at = max(i for i, x in enumerate(rows) if x[2].startswith('skills/recs-kickstart/')) + 1
               while at < len(rows) and rows[at][2] == path and int(rows[at][3]) <= int(first):
                   at += 1
               rows.insert(at, r)
           open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))
       PY
       cat >$P/map.py <<'PY'
       from rows import change
       change('skills/recs-kickstart/SKILL.md', 17, 2, ['UC-250,1a 18 18', 'UC-250,1a1 18 18', 'UC-248, 18 18'])
       change('skills/recs-kickstart/agents-seed.md', 51, 4, ['UC-248, 53 55', 'UC-251,1b 53 55', 'UC-251,1b1 53 55'])
       change('skills/recs-kickstart/references/the-binaries.md', 0, 0, [
           'ADR-207,Decision 3 3', 'IO-195, 3 9', 'UC-248,1a 5 9', 'UC-248,1a1 9 9',
           'UC-248,1 10 27', 'UC-248,2 10 10', 'UC-248,2a 10 10', 'IO-195, 13 27',
           'UC-248,3 29 29', 'UC-248,3a 29 29', 'UC-248,3a1 29 29', 'IO-195, 30 30',
       ])
       PY
       python3 $P/map.py

5. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 5 | bash` prints 1499 alone. Then read each row this task adds beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension) / { s = $0; sub(/^(Section|Step|Extension) /, "", s); if (index(s, k ":") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Try the command as the text gives it, with stand-ins for GitHub and for the programs, since no release is there to download, for `UC-248 §3, §3a, §3a1: Download the binaries of recs-db and the service`: `block 6 >$P/try.sh; bash $P/try.sh` says "so" 12 times. It asks nothing of the network, and writes in $P alone.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       sed -n '/^       ($/,/^       )$/s/^       //p' skills/recs-kickstart/references/the-binaries.md >$P/command
       [ "$answer" = c ] && sed -i 's/^tag=.*/tag=v0.0.1-try/' $P/command
       mkdir -p $P/release $P/stand-in
       printf '#!/bin/sh\necho recs-db\n' >$P/release/recs-db-linux-amd64
       printf '#!/bin/sh\necho recs-service\n' >$P/release/recs-service-linux-amd64
       (cd $P/release && sha256sum recs-db-linux-amd64 recs-service-linux-amd64 >SHA256SUMS)
       cat >$P/stand-in/curl <<'CURL'
       #!/bin/sh
       for last; do :; done
       case $last in
       https://api.github.com/repos/Trevoke/the-recs-files/releases\?per_page=1) cat "$RELEASES" ;;
       https://github.com/Trevoke/the-recs-files/releases/download/v*/*) cp "$FILES/${last##*/}" . 2>/dev/null || { echo "curl: (22) 404" >&2; exit 22; } ;;
       *) echo "an address the stand-in does not know: $last" >&2; exit 6 ;;
       esac
       CURL
       chmod 755 $P/stand-in/curl
       printf '[\n  {\n    "tag_name": "v0.0.1-try",\n    "prerelease": true\n  }\n]\n' >$P/one; echo '[]' >$P/none
       try() { # the shell, the case, the files, the releases
         mkdir -p $P/home-$1-$2
         HOME=$P/home-$1-$2 PATH=$P/stand-in:$PATH FILES=$3 RELEASES=$4 LC_ALL=C $1 $P/command >$P/said-$1-$2 2>&1
       }
       cp -r $P/release $P/short; echo more >>$P/short/recs-service-linux-amd64
       cp -r $P/release $P/without; rm $P/without/recs-service-linux-amd64
       for shell in bash sh; do
         try $shell whole $P/release $P/one
         say "$($P/home-$shell-whole/.local/bin/recs-db) $($P/home-$shell-whole/.local/bin/recs-service)" 'recs-db recs-service' "$shell: both are in place, by their programs' names"
         try $shell short $P/short $P/one
         say "$(/usr/bin/grep -c '^recs-service-linux-amd64: FAILED' $P/said-$shell-short)" 1 "$shell: a wrong checksum is said"
         say "$(ls -A $P/home-$shell-short)" '' "$shell: and neither is in place"
         try $shell without $P/without $P/one
         say "$(/usr/bin/grep -c '^recs-service-linux-amd64 was not downloaded' $P/said-$shell-without)" 1 "$shell: a file not downloaded is said"
         say "$(ls -A $P/home-$shell-without)" '' "$shell: and neither is in place"
         if [ "$answer" = a ]; then
           try $shell none $P/release $P/none
           say "$(cat $P/said-$shell-none)" 'no release was found' "$shell: no release is said"
         else echo "so: $shell: the command asks for no list of releases"; fi
       done

7. Commit the files and the map together, for `UC-248: Download the binaries of recs-db and the service` and `UC-250 §1a, §1a1: Start a system's records from its reification`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
