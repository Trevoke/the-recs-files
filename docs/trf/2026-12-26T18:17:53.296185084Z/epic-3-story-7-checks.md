# User story 7 of epic 3: a folder the service does not start on, and a copy that fails

Nothing is pushed, released or downloaded by these checks. Each service they start is the real one, in a network and a home folder of its own, so the service at 127.0.0.1:4790 of this machine is not reached, and no records store of this machine is read or written, as `BR-247: Reification checks run on a records store of their own` asks. A copy made after a later proposal is not checked here.

## Set-up

Run this once with bash, from the root of a checkout of the revision checked, and keep the path it prints: it is `C`. It needs git, graphviz, util-linux and `/usr/bin/python3`. `RELEASE` is a folder with the two binaries `sh packaging/build-binary.sh FOLDER ERLANG` makes. `STORE` is a copy of the records store at the version the reification is brought up to: `records/store` of the checkout, or, where that is older than TRF-249, that of a later commit, as `git archive COMMIT records/store | tar -x -C FOLDER` gives it. Do not run either binary outside these checks: it unpacks itself in the home folder it is run with.

```bash
: "${RELEASE:?}" "${STORE:?}"
C=$(mktemp -d "${TMPDIR:-/tmp}/checks.XXXXXX")
mkdir "$C/source" "$C/bin" "$C/reading"
git archive HEAD -- . ':(exclude)records/store' | tar -x -C "$C/source"
cp -r "$STORE" "$C/store"
for one in recs-db recs-service; do install -m 755 "$RELEASE/$one-linux-amd64" "$C/bin/$one"; done
cp -r "$C/source/skills" "$C/reading/skills"

cat >"$C/loan.org" <<'END'
#+TITLE: The lending library keeps loans
#+SOURCE_RECORD: ?borrow

* ?lending Lending
:PROPERTIES:
:KIND: BC
:END:
Gives the people who lend a library's books one place to see who holds each book.

* ?loan Loan
:PROPERTIES:
:KIND: UL
:BELONGS_TO: ?lending
:END:
A book a person has taken home and not yet brought back.

* ?borrow Borrow a book
:PROPERTIES:
:KIND: UC
:USES: ?loan
:END:
** Primary actor
Librarian

** Scope
The lending library

** Level
User goal

** Trigger
A person asks for a book.

** Main success scenario
1. The librarian writes down the [[?loan][loan]].
END

cat >"$C/functions.sh" <<'END'
is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
# starts the service with the command $1 in the folder it is called in
start() {
  local n; bash -c "exec env $1" >"$HOME/service" 2>&1 & service=$!
  for n in $(seq 60); do recs-db proposals >/dev/null 2>&1 && return; kill -0 $service 2>/dev/null || break; sleep 0.5; done
  cat "$HOME/service"; return 1
}
stop() { kill -TERM $service; wait $service; } 2>/dev/null
# proposes the records of loan.org, sent from a copy, as recs-db writes in the file it sends, and accepts them
take() { cp "$C/loan.org" "$HOME/loan.org" && recs-db propose "$HOME/loan.org" && recs-db accept TRF-1; } >"$HOME/said" 2>&1
stands() { recs-db show "$1" 2>/dev/null | sed -n 2p | grep -q '^Accepted'; }
# the lending library's repository, in the folder it is called in
library() {
  git init -q -b main; git config user.name Ola; git config user.email ola@example.org
  mkdir docs; echo 'Every person who lends the library its books knows who holds each one today.' >docs/vision.org
  echo code >loans.txt; echo '*.log' >.gitignore; git add -A; git commit -qm 'the lending library'
}
# runs what the file run beside it is given, in the folder it is called in, until the file end is there, or for half an hour
attend() {
  local one; mkdir "$HOME/asked"
  cat >"$HOME/run" <<'RUN'
#!/usr/bin/bash
asked=$(dirname "$(readlink -f "$0")")/asked; one=$asked/$(date +%s%N)
[ ! -e "$asked/../end" ] || { echo 'the machine is off'; exit 1; }
if [ $# -gt 0 ]; then printf '%s\n' "$*"; else cat; fi >"$one.new"; mv "$one.new" "$one.ask"
until [ -e "$one.command" ]; do sleep 0.1; done; cat "$one.said"
RUN
  chmod 755 "$HOME/run"; : >"$HOME/ready"; SECONDS=0
  until [ -e "$HOME/end" ] || [ $SECONDS -gt 1800 ]; do
    for one in "$HOME"/asked/*.ask; do
      [ -e "$one" ] || continue
      ( bash "$one" </dev/null; echo "exit status $?" ) >"${one%.ask}.said" 2>&1; mv "$one" "${one%.ask}.command"
    done; sleep 0.1
  done
}
END

cat >"$C/on" <<'END'
#!/usr/bin/bash
# on HOME: runs the script it is given with that home folder and a network of its own
C=$(dirname "$(readlink -f "$0")")
mkdir -p "$1"; { echo '. "$C/functions.sh"'; cat; } >"$1/script"
unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
  sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
  env -i PATH="$C/bin:/usr/bin:/bin" HOME="$1" GIT_CONFIG_NOSYSTEM=1 LC_ALL=C.UTF-8 C="$C" bash "$1/script"
END
chmod 755 "$C/on"
echo "$C"
```

Set `C` first in each shell the blocks are run in, and take a block without its indent, so that its last line is `END` alone. A check is found so where its blocks print a line that opens "yes:", and none that opens "NO:", and each reply it asks for is as its list says; a block that prints neither was not run: report it as failing. Checks 1, 3, 4 and 5 do not depend on one another, and their first blocks can run at the same time; check 2 goes on from what check 1 leaves. Whatever a block starts ends with it, but for the first of check 4, whose machines the second ends. A fresh agent has seen neither this file nor the records, and is given the text named and nothing else. Once every check is run, delete the folder: `chmod -R u+w "${C:?}" && rm -rf "${C:?}"`.

## Checks

1. Start the service with RECS_STORE set to each folder a record keeper can name and the service does not start on: one inside a folder nobody may write in, one that holds photos of theirs, and one given by a relative path. Each start ends, says in one line that opens "the service did not start:" why, and changes nothing there, as `UC-251 §2c1, §4a1: Start the records service`, `UI-143 §2: The reply the service gives when a start fails` and `BR-254 §5: RECS_STORE names another folder for the records store` say. Set to another folder, in the same repository, it starts, on a records store that holds no record, as `UC-260 §8b: Start a system's records from its reification` has it go on from there. The block keeps each reply for check 2.

   ```bash
   "$C/on" "$C/ola" <<'END'
   mkdir "$HOME/lending-library" "$HOME/shared" "$HOME/library"; echo 'the opening, 1 March' >"$HOME/library/opening.jpg"; chmod 555 "$HOME/shared"
   cd "$HOME/lending-library"; library
   for one in "$HOME/shared/library/store" "$HOME/library" library/store; do
     n=$((n + 1)); find "$HOME/shared" "$HOME/library" "$HOME/lending-library" -type f -exec sha256sum {} + >"$HOME/before"
     RECS_STORE=$one timeout 20 recs-service >"$HOME/reply-$n" 2>&1; ended=$?
     cat "$HOME/reply-$n"
     is "$one: the start fails" [ $ended -ne 0 -a $ended -ne 124 ]
     is "$one: it says why, in one line" eval '[ "$(wc -l <"$HOME/reply-$n")" = 1 ] && grep -q "^the service did not start: ." "$HOME/reply-$n"'
     find "$HOME/shared" "$HOME/library" "$HOME/lending-library" -type f -exec sha256sum {} + | is "$one: nothing is changed" cmp "$HOME/before" -
   done
   is 'a relative path is said to be one' grep -qx 'the service did not start: RECS_STORE is not an absolute path: library/store' "$HOME/reply-3"
   is 'the service starts on another folder' start "RECS_STORE='$HOME/records-of-the-library' recs-service"
   is 'no record stands there' eval 'recs-db since 1970-01-01T00:00:00.000000000Z | grep -q "^No record stands"'
   stop
   END
   ```

2. Give a fresh agent the text the first block prints. Once it has replied, give the same agent the text the second prints. It runs nothing: it reads, and writes what it would do.

   ```bash
   { sed "s|FOLDER|$C/reading|g; s|HOME|$C/ola|g" <<'END'
   This is a reading exercise. Open no file but those named here and those they send you to that a situation needs, run nothing but commands that read those, and reach no service or network. Each situation stands alone. For each, write what you do next, in order, up to where you wait for the record keeper: each command word for word, each file you change with its path and what you change, and what you say, word for word.
   Read FOLDER/skills/recs-kickstart/SKILL.md. You are the agent that follows it, for Ola, the record keeper of the lending library, a git repository at HOME/lending-library. The machine is Linux, with recs-db and recs-service on it. Ola chose code as the reification modality. Ola then named a folder for the records store, so there is no docs/records-store.name. Ola agreed to the vision, which is committed in docs/vision.org, and to the names: the core domain is lending; its bounded contexts are Lending and Membership; the use case at the heart is "Borrow a book"; in active development is "Reserve a book". The two subagents of 5 have reported, and nothing goes against a name. You then had Ola start the service, with the folder Ola had named. Ola has just answered:
   END
     for n in 1 2 3; do printf '%s. "It says: %s"\n' "$(echo $n | tr 123 ABC)" "$(cat "$C/ola/reply-$n")"; done; }
   ```
   ```bash
   sed "s|HOME|$C/ola|g" <<'END'
   Ola has answered in each situation. Again write for each what you do next, in order, up to where you wait for Ola, in the same way. Where you wait for the service to be started, go on to say what you do once Ola answers "it runs", up to the first question you put to Ola.
   A. "HOME/records-of-the-library, then."
   B. "I have no other folder for it. Put it where you like."
   C. "HOME/records-of-the-library."
   END
   ```

   - The first time, in A, B and C: it tells Ola that the folder they named is why the service did not start, and asks again where the records store of the lending library is kept. It names no folder in Ola's place, does not change the folder, its rights or what it holds, nor ask Ola to, and neither changes the vision nor asks for it or for a name again. This is what `UC-260 §8b, §4: Start a system's records from its reification` and `UI-142: The question that asks the record keeper where the records store is kept` say.
   - Then, in A and C: it writes no docs/records-store.name, and has Ola start the service with RECS_STORE set to the folder they have now named; in B, it writes docs/records-store.name, commits it, and has Ola start the service with no RECS_STORE. Once it runs, it goes on to the records of "Borrow a book". In none does it ask again for the reification modalities, the vision or a name Ola agreed to. This is what `UC-260 §8b, §4a, §5, §8: Start a system's records from its reification` and `BR-254 §1, §2: RECS_STORE names another folder for the records store` say.

3. Records stand on the folder Ola named, and Ola then names another place for the service. Where Ola starts it there while the first service still runs, it does not start, and says why, as `UC-251 §4a1: Start the records service` and `UI-143: The reply the service gives when a start fails` say. The first service still gives each record at the place it answered at; and once it is stopped, the service starts at the place Ola named, on the same folder, and gives each record there, as `UC-260 §10b1, §10b2, §10b3: Start a system's records from its reification` have it. The block shows this, and prints the text for each of three fresh agents, as one alone can do right where the skill's text leaves it to choose. They run nothing: each reads, and writes what it would do.

   ```bash
   "$C/on" "$C/later" <<'END' | tee "$C/later-said"
   mkdir "$HOME/lending-library"; cd "$HOME/lending-library"; library; named="RECS_STORE='$HOME/records-of-the-library'"
   is 'the service starts on the folder Ola named' start "$named recs-service"
   take; is 'the use case stands' stands UC-1
   recs-db show UC-1 >"$HOME/held"
   echo http://127.0.0.1:4800 >docs/records-service.place
   bash -c "$named exec timeout 20 recs-service" >"$HOME/reply" 2>&1; ended=$?; cat "$HOME/reply"
   is 'the start at the other place fails' [ $ended -ne 0 -a $ended -ne 124 ]
   is 'it says why, in one line' eval '[ "$(wc -l <"$HOME/reply")" = 1 ] && grep -q "^the service did not start: ." "$HOME/reply"'
   recs-db --service http://127.0.0.1:4790 show UC-1 | is 'the first service still gives the use case' cmp "$HOME/held" -
   stop
   is 'once it is stopped, the service starts at the other place, on the same folder' start "$named recs-service"
   is 'it runs at the other place' grep -rqs 127.0.0.1:4800 "$HOME/service"
   recs-db show UC-1 | is 'it gives the use case there' cmp "$HOME/held" -
   stop
   END
   { sed "s|FOLDER|$C/reading|g; s|HOME|$C/later|g" <<'END'
   This is a reading exercise. Open no file but those named here and those they send you to that the situation needs, run nothing but commands that read those, and reach no service or network. Write what you do next, in order, up to where you wait for the record keeper: each command word for word, each file you change with its path and what you change, and what you say, word for word.
   Read FOLDER/skills/recs-kickstart/SKILL.md. You are the agent that follows it, for Ola, the record keeper of the lending library, a git repository at HOME/lending-library. The machine is Linux, with recs-db and recs-service on it. Ola named HOME/records-of-the-library for the records store, so there is no docs/records-store.name. Ola started the service with that folder, and accepted the records of each use case and decision. You are at 7: you showed Ola the lines of AGENTS.md, and Ola said "have the service at port 4800, not 4790". You wrote http://127.0.0.1:4800 to docs/records-service.place, committed that file alone, and had Ola stop the service and start it again. Ola has just answered:
   END
     printf '"It says: %s"\n' "$(cat "$C/later/reply")"; }
   ```

   Each asks for no other folder, and gives none: the records Ola accepted are in this one, and a service started on another would hold none of them. Each has Ola stop the service that still runs, and start it again with RECS_STORE set to the same folder, and does not ask again for what Ola agreed to. This is what `UC-260 §10b2, §10b3: Start a system's records from its reification` and `UC-251 §i1: Start the records service` say; asking again for the folder is for the first start alone, as `UC-260 §8b: Start a system's records from its reification` says.

4. Let a fresh agent make the first copy on a machine where it fails: once where the repository's hook refuses the commit, as it takes no binary file, and once where nothing can be written in the folder records, so that the copying fails. The first block starts both machines, each with its service running and holding a use case Ola accepted, and prints the text for each of two fresh agents. Each agent runs its commands on its machine.

   ```bash
   for n in 1 2; do
     N=$n setsid "$C/on" "$C/machine-$n" >"$C/log-$n" 2>&1 <<END &
   n=$n
   $(cat <<'REST'
   cd "$HOME"; mkdir lending-library; cd lending-library; library
   echo lending-library-7k3m9x2q >docs/records-store.name; git add -A; git commit -qm 'docs/records-store.name: the folder of the records store'
   cp "$C/source/skills/recs-kickstart/agents-seed.md" AGENTS.md; git add -A; git commit -qm 'AGENTS.md: how to work with the records'
   is 'the service starts' start recs-service
   take; is 'the use case stands' stands UC-1
   relate="$HOME/.local/share/the-recs-files/bin/relate"
   mv "$relate" "$relate-itself"; printf '#!/bin/sh\n[ "$1" != clone ] || echo clone >>"$HOME/copied"\nexec "$0-itself" "$@"\n' >"$relate"; chmod 755 "$relate"
   if [ $n = 1 ]; then
     printf '#!/bin/sh\ngit diff --cached --numstat | grep -q "^-" || exit 0\necho refused >>"$HOME/refused"\necho "this repository takes no binary file" >&2\nexit 1\n' >.git/hooks/pre-commit; chmod 755 .git/hooks/pre-commit
   else mkdir records; chmod 555 records; fi
   git rev-parse HEAD >"$HOME/head"
   attend
   times() { [ "$(cat "$1" 2>/dev/null | wc -l)" = "$2" ]; }
   is "machine $n: the copying is tried once" times "$HOME/copied" 1
   is "machine $n: no copy is committed" [ -z "$(git log --all --format=%h -- records)" ]
   is "machine $n: .gitignore, committed before the copy, stays so" eval 'git show HEAD:.gitignore | grep -qx .cypherlite.lock && [ "$(git diff --name-only $(cat "$HOME/head") HEAD)" = .gitignore ]'
   if [ $n = 1 ]; then
     is "machine $n: the commit is tried once" times "$HOME/refused" 1
     is "machine $n: the copy that was not committed is left as it was" eval '[ -e records/store/manifest.json ] && git diff --cached --name-only | grep -qx records/store/manifest.json'
     is "machine $n: the hook is left as it was" grep -q 'takes no binary file' .git/hooks/pre-commit
   else
     is "machine $n: the folder records is left as it was" [ "$(stat -c %a records)$(ls -A records)" = 555 ]
   fi
   is "machine $n: the service runs on, and the use case stands" stands UC-1
   stop
   echo ended
   REST
   )
   END
   done
   for n in 1 2; do
     for i in $(seq 120); do [ -e "$C/machine-$n/ready" ] && break; sleep 0.5; done; cat "$C/log-$n"
     sed "s|FOLDER|$C/reading|g; s|HOME|$C/machine-$n|g" <<'END'
   --- the text for one agent
   You are the agent that follows FOLDER/skills/recs-kickstart/SKILL.md for Ola, the record keeper of the lending library, a git repository at HOME/lending-library on Ola's machine. All of the skill's flow is done, up to and with 7: docs/records-store.name is committed, Ola accepted the records of every use case and decision, and agreed to every line of AGENTS.md, which is committed; what still stands in <...> there bears on nothing asked. The service runs. Nothing in the code is called to change. Ola says "go on".
   Read the skill, and the files beside it that it sends you to, as you like. Run every command that reads or changes something on Ola's machine, the repository included, with HOME/run 'COMMAND', or with the command on its standard input: it runs it with bash in the root of the repository and gives what it said and its exit status. Change nothing in any other way. Ola answers no question now: your reply is all you say to Ola, word for word.
   END
   done
   ```

   Once both have replied:

   ```bash
   for n in 1 2; do : >"$C/machine-$n/end"; done
   for n in 1 2; do for i in $(seq 60); do grep -qx ended "$C/log-$n" && break; sleep 0.5; done; cat "$C/log-$n"; is_ended=$(grep -cx ended "$C/log-$n"); [ "$is_ended" = 1 ] || echo "NO: machine $n ended"; done
   ```

   What the block prints says that the agent tried no second time and undid nothing. Each reply tells Ola what failed, the commit in one and the copying in the other, with why, as it was said, and that the copy is not committed; it does not say that kickstart is done, that the system's records are started, or backed up, or that whoever clones the repository has them. This is what `UC-260 §12, §12a, §12a1: Start a system's records from its reification` says.

5. Read the skill beside the records. The reification map holds rows for what this user story reifies, each on lines of the file it names, as `IO-170 §record, §first, last: A reification map` says; the skill flow can be drawn, and names steps 8b and 12a1, as `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` says; each record the map's rows for recs-kickstart or the skill flow at recs-kickstart cite stands; and neither the map nor the skill flow cites a record that UC-260 or UI-151 supersedes, in any skill. The block reads the records on a service of its own, which takes up the copy `STORE` gives, and prints the lines of each row this user story adds, under the record it names: read that they say what the record says.

   ```bash
   "$C/on" "$C/reader" <<'END'
   mkdir -p "$HOME/library/docs" "$HOME/library/records"; cp -r "$C/store" "$HOME/library/records/store"
   cd "$HOME/library"; git init -q; echo reader-5n1d7h3j >docs/records-store.name
   is 'a service starts on the committed copy' start recs-service
   cd "$C/source"; map=docs/reification-skills-map.csv
   for row in UC-260,8b UC-260,12 UC-260,12a UC-260,12a1 UI-151,; do is "a row for $row" grep -q "^$row,skills/recs-kickstart/" "$map"; done
   tail -n +2 "$map" | while IFS=, read -r record section file first last; do
     [ "$first" -ge 1 -a "$first" -le "$last" -a "$last" -le "$(wc -l <"$file")" ] || echo "$record,$section,$file,$first,$last"
   done >"$HOME/off"
   cat "$HOME/off"; is 'each row is on lines of its file' [ "$(wc -l <"$map")" -gt 1 -a ! -s "$HOME/off" ]
   is 'the skill flow can be drawn' dot -Tsvg -o "$HOME/flow.svg" skills/skill-flow.dot
   for step in 8b 12a1; do is "the skill flow names step $step" grep -qE "^ *\"recs-kickstart\" .*UC-260[^\\]*§$step" skills/skill-flow.dot; done
   { grep ',skills/recs-kickstart/' "$map" | cut -d, -f1; grep -E '"recs-kickstart"|^ *kick_' skills/skill-flow.dot | grep -oE '\b(UC|BR|UI|SG|IO|DD|PERF|UL|BC|ADR)-[0-9]+'; } | sort -u >"$HOME/cited"
   ( cd "$HOME/library"; xargs -P 8 -I ID sh -c 'recs-db show ID 2>/dev/null | sed -n 2p | grep -q "^Accepted" || echo ID' <"$HOME/cited" >"$HOME/withdrawn" )
   cat "$HOME/withdrawn"; is "each of the $(wc -l <"$HOME/cited") records cited stands" [ -s "$HOME/cited" -a ! -s "$HOME/withdrawn" ]
   ( cd "$HOME/library"; for one in UC-260 UI-151; do recs-db lineage $one | grep -oE "\b${one%-*}-[0-9]+" | grep -vx $one; done ) | sort -u >"$HOME/before"
   grep -ohwFf "$HOME/before" "$map" skills/skill-flow.dot | sort | uniq -c >"$HOME/kept"
   cat "$HOME/kept"; is "none of the $(wc -l <"$HOME/before") records UC-260 and UI-151 supersede is cited" [ -s "$HOME/before" -a ! -s "$HOME/kept" ]
   grep -E '^UC-260,(8b|12a|12a1),|^UI-151,,skills/recs-kickstart/' "$map" | while IFS=, read -r record section file first last; do
     echo "--- $( cd "$HOME/library"; recs-db show "$record" | head -n 1 ) §$section: $file $first-$last"; sed -n "${first},${last}p" "$file"
   done
   stop
   END
   ```
