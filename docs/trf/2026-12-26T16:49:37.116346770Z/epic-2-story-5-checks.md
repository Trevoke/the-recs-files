# User story 5 of epic 2: whoever clones a system's repository has its records

Nothing is pushed, released or downloaded by these checks. Each service they start is the real one, in a network and a home folder of its own, so the service at 127.0.0.1:4790 of this machine is not reached, and no records store of this machine is read or written, as `BR-247: Reification checks run on a records store of their own` asks. When a later copy is made is not checked here.

## Set-up

Run this once with bash, from the root of a checkout of the revision checked, and keep the path it prints: it is `C`. It needs git, graphviz, util-linux, zsh and `/usr/bin/python3`. `RELEASE` is a folder with the two binaries `sh packaging/build-binary.sh FOLDER ERLANG` makes. `STORE` is a copy of the records store at the version the reification is brought up to: `records/store` of the checkout, or, where that is older than TRF-247, that of a later commit, as `git archive COMMIT records/store | tar -x -C FOLDER` gives it. Do not run either binary outside these checks: it unpacks itself in the home folder it is run with.

```bash
: "${RELEASE:?}" "${STORE:?}"
C=$(mktemp -d "${TMPDIR:-/tmp}/checks.XXXXXX")
mkdir "$C/source" "$C/bin" "$C/reading"
git archive HEAD -- . ':(exclude)records/store' | tar -x -C "$C/source"
cp -r "$STORE" "$C/store"
for one in recs-db recs-service; do install -m 755 "$RELEASE/$one-linux-amd64" "$C/bin/$one"; done
cp -r "$C/source/skills" "$C/reading/skills"

/usr/bin/python3 -I - "$C" <<'END'
import re, sys
C = sys.argv[1]
seed = open(C + "/source/skills/recs-kickstart/agents-seed.md").read()
copies = [b for b in re.findall(r"^```\w*\n(.*?)^```$", seed, re.S | re.M) if "relate clone" in b]
open(C + "/copy", "w").write(copies[0] if len(copies) == 1 else "")
for asked, given in ((r"<`http://127\.0\.0\.1:4790`[^>]*>", "`http://127.0.0.1:4790`"), (r"<`recs-service`[^>]*>", "RECS_STORE='/srv/library/store' recs-service"),
                     (r"<the folder that `docs/records-store\.name`[^>]*>", "`/srv/library/store`, the folder the record keeper named for it")):
    seed, times = re.subn(asked, lambda m: given, seed)
    if times != 1:
        print("NO: the seed asks once for " + given, file=sys.stderr)
open(C + "/reading/AGENTS.md", "w").write(seed)
END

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
sed -e '/^\* ?lending/,/^\* ?borrow/{/^\* ?borrow/!d}' -e 's/The lending library keeps loans/A loan ends/' -e 's/?borrow Borrow a book/?return Return a book/' \
  -e 's/?borrow/?return/; s/?loan/UL-1/g' -e 's/A person asks for a book/A person brings a book back/' -e 's/writes down/strikes out/' "$C/loan.org" >"$C/return.org"

cat >"$C/functions.sh" <<'END'
is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
WAYS=$(for shell in bash zsh sh; do for form in plainly evaluated; do echo "$shell:$form"; done; done)
# runs the file $3 in shell $1: plainly, or as an agent's harness hands a command to the person's shell
run_command() {
  if [ "$2" = plainly ]; then "$1" "$3"
  else "$1" -c "eval '$(sed "s/'/'\\\\''/g" "$3")' </dev/null && pwd"; fi
}
# starts the service with the command $1 in the folder it is called in
start() {
  local n; bash -c "exec env $1" >"$HOME/service" 2>&1 & service=$!
  for n in $(seq 60); do recs-db proposals >/dev/null 2>&1 && return; kill -0 $service 2>/dev/null || break; sleep 0.5; done
  cat "$HOME/service"; return 1
}
stop() { kill -TERM $service; wait $service; }
# all the service holds, as recs-db gives it
all() { local one; recs-db since 1970-01-01T00:00:00.000000000Z; recs-db proposals; for one in BC-1 UL-1 UC-1 UC-2; do recs-db show $one; done; }
take() { cp "$C/$1.org" "$HOME/$1.org" && recs-db propose "$HOME/$1.org" >"$HOME/said" 2>&1 && recs-db accept "$2" >>"$HOME/said" 2>&1 || cat "$HOME/said"; }
system() {
  mkdir -p "$1/docs"; cd "$1"; git init -q -b main; git config user.name Ola; git config user.email ola@example.org
  [ -n "$2" ] || echo lending-library-7k3m9x2q >docs/records-store.name
  echo code >loans.txt; printf "$3" >.gitignore; git add -A; git commit -qm 'the lending library'
}
# the command that copies, with the setting $1, where there is one, on a line of its own after the "("
copy_command() { if [ -n "$1" ]; then sed "0,/^($/s||(\\n$1|" "$C/copy"; else cat "$C/copy"; fi; }
only_the_copy() { [ -n "$(git show --format= --name-only HEAD)" ] && ! git show --format= --name-only HEAD | grep -qv '^records/store/' && [ -z "$(git status --porcelain | grep -v 'cypherlite')" ]; }
# every file of a folder, with its checksum
files() { find "$1" -type f ! -name '.cypherlite.*' -exec sha256sum {} + | sort -k2; }
stands() { recs-db show "$1" 2>/dev/null | sed -n 2p | grep -q '^Accepted'; }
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

Set `C` first in each shell the blocks are run in, and take a block without its indent, so that its last line is `END` alone. A check is found so where it prints a line that opens "yes:", and none that opens "NO:"; a block that prints neither was not run: report it as failing. Whatever a block starts ends with it. Run them in order: checks 2 and 4 go on from what check 1 leaves. Once every check is run, delete the folder: `rm -rf "${C:?}"`.

## Checks

1. Ola's service runs, with no other folder named, and holds a use case and a term she accepted. In the lending library's repository, run the command its AGENTS.md gives for a copy: it commits the copy at records/store, and nothing else, while the service runs on, holding what it held. Mara clones the repository on a machine where the service has never run, and starts it there: it writes its records store outside the repository, and every record Ola agreed to stands in it. This is what `UC-258 §12, §i4: Start a system's records from its reification`, `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs`, `ADR-209 §Consequences: Carry Relate inside the service's binary`, `BR-249 §5: Starting the records service loses no record change`, `BR-250 §1: The records store is kept outside the repository by default` and `UC-251 §1, §3b: Start the records service` say. The command names nothing to fill in, as `IO-196 §text: The recs files' text in a system's AGENTS.md` asks. The block runs it plainly, and evaluated as an agent's harness does, in bash, zsh and sh, each time in a repository of its own, once with an empty .gitignore and once with one that hides `*.log`, `*.parquet` and `manifest.json`.

   ```bash
   "$C/on" "$C/ola" <<'END'
   is 'AGENTS.md gives one command for a copy, with nothing to fill in' [ -s "$C/copy" -a -z "$(grep '<[a-z`]' "$C/copy")" ]
   system "$HOME/first" '' ''
   is "Ola's service starts" start recs-service
   take loan TRF-1
   is 'the use case and the term stand' eval 'stands UC-1 && stands UL-1'
   all >"$HOME/held"
   for ignores in nothing parts; do for way in $WAYS; do
     system "$C/repositories/$ignores-$way" '' "$([ $ignores = parts ] && echo '*.log\n*.parquet\nmanifest.json\n')"
     copy_command '' >"$HOME/command"
     run_command "${way%:*}" "${way#*:}" "$HOME/command" >"$HOME/said" 2>&1 || cat "$HOME/said"
     is "$ignores hidden, $way: the copy is committed, and nothing else" only_the_copy
   done; done
   all >"$HOME/holds"
   is "Ola's service runs on, holding what it held" cmp "$HOME/held" "$HOME/holds"
   END
   for ignores in nothing parts; do for shell in bash zsh sh; do for form in plainly evaluated; do
     one=$ignores-$shell:$form
     "$C/on" "$C/mara/$one" <<END
   one=$one
   git clone -q "$C/repositories/$one" "\$HOME/library"; cd "\$HOME/library"
   is "\$one: Mara's service starts" start recs-service
   all >"\$HOME/holds" 2>&1
   is "\$one: every record Ola agreed to stands" cmp "$C/ola/held" "\$HOME/holds"
   is "\$one: her records store is outside the repository" [ -e "\$HOME/.local/share/the-recs-files/stores/lending-library-7k3m9x2q/manifest.json" ]
   stop
   END
   done; done; done
   ```

2. Ola accepts one more use case and runs the same command again, in the same repositories: the new copy takes the place of the first, and is committed. Mara pulls, and starts the service again: it takes the copy up, and the new use case stands there too, as `ADR-203 §Consequences: Copy the records store with relate clone while the service runs`, `BR-249 §1: Starting the records service loses no record change` and `UC-251 §3b: Start the records service` say.

   ```bash
   "$C/on" "$C/ola" <<'END'
   cd "$HOME/first"; is "Ola's service starts again" start recs-service
   take return TRF-2
   is 'the new use case stands' stands UC-2
   all >"$HOME/held"
   for way in $WAYS; do
     cd "$C/repositories/parts-$way"; copy_command '' >"$HOME/command"
     run_command "${way%:*}" "${way#*:}" "$HOME/command" >"$HOME/said" 2>&1 || cat "$HOME/said"
     is "$way: another copy is committed, and nothing else" eval 'only_the_copy && [ "$(git rev-list --count HEAD)" = 3 ]'
   done
   END
   for shell in bash zsh sh; do for form in plainly evaluated; do
     one=parts-$shell:$form
     "$C/on" "$C/mara/$one" <<END
   one=$one
   cd "\$HOME/library"; git pull -q
   is "\$one: Mara's service starts again" start recs-service
   all >"\$HOME/holds" 2>&1
   is "\$one: the new use case stands, with the others" cmp "$C/ola/held" "\$HOME/holds"
   stop
   END
   done; done
   ```

3. Do as in check 1 where Ola named a folder of her own for the records store, so that no docs/records-store.name is in the repository, and AGENTS.md gives the start with RECS_STORE set. The command is the same, with that setting where AGENTS.md says to put it; it copies the records store of that folder, and Mara, who starts the service with the command AGENTS.md gives, has the records. This is what `UC-258 §4a, §8, §12: Start a system's records from its reification`, `BR-254 §1: RECS_STORE names another folder for the records store`, `BR-252 §3: The records service starts only where its records store's folder is named` and `BR-249 §5: Starting the records service loses no record change` say. Read in the seed that it says where the setting goes: the block puts it on a line of its own after the "(".

   ```bash
   own="$C/own folder/store"
   "$C/on" "$C/ola-own" <<END
   setting="RECS_STORE='$own'"
   system "\$HOME/first" own ''
   is "Ola's service starts on her own folder" start "\$setting recs-service"
   take loan TRF-1; all >"\$HOME/held"
   is 'the use case and the term stand' eval 'stands UC-1 && stands UL-1'
   for way in \$WAYS; do
     system "$C/repositories/own-\$way" own ''
     copy_command "\$setting" >"\$HOME/command"
     run_command "\${way%:*}" "\${way#*:}" "\$HOME/command" >"\$HOME/said" 2>&1 || cat "\$HOME/said"
     is "\$way: the copy is committed, and nothing else" only_the_copy
   done
   stop
   END
   for shell in bash zsh sh; do for form in plainly evaluated; do
     one=own-$shell:$form
     rm -rf "${C:?}/own folder"   # Mara's machine: the service has never run, and the folder is not there
     "$C/on" "$C/mara/$one" <<END
   one=$one
   git clone -q "$C/repositories/$one" "\$HOME/library"; cd "\$HOME/library"
   is "\$one: Mara's service starts" start "RECS_STORE='$own' recs-service"
   all >"\$HOME/holds" 2>&1
   is "\$one: every record Ola agreed to stands, in that folder" eval 'cmp "$C/ola-own/held" "\$HOME/holds" && [ -e "$own/manifest.json" ]'
   stop
   END
   done; done
   ```

4. Run the command where records/store is no place for a copy: where Ola's service writes its records store in it; where it writes it in a folder inside it, beside a copy the repository holds; where it writes it in records/store.new, where the command makes the copy first, or in records, the folder that holds records/store; and where records/store holds files of the lending library's own. Each time the command says so of records/store: in the first four that the records store is not kept in a folder apart from it, in the last that it holds something other than a copy. It changes no file and commits nothing, and the service, started again, holds what it held. The place is the copy's, as `UC-258 §4b, §4b1: Start a system's records from its reification` says, but `BR-254: RECS_STORE names another folder for the records store` lets the service start in each of these folders; the records store's folder is the service's own, as `BR-257: The records store's folder is the service's own, and is replaced whole` says; and the reification is left as it is, as `UC-258 §i2: Start a system's records from its reification` says.

   ```bash
   "$C/on" "$C/ola-inside" <<'END'
   refused() {
     local way
     all >"$HOME/held"; files records >"$HOME/before"; git rev-parse HEAD >"$HOME/head"; git status --porcelain >"$HOME/status"
     is "$1: there is something to lose" eval 'grep -q "UC-1: Borrow a book, stands" "$HOME/held" && [ -s "$HOME/before" ]'
     for way in $WAYS; do
       copy_command "$2" >"$HOME/command"
       run_command "${way%:*}" "${way#*:}" "$HOME/command" >"$HOME/said" 2>&1
       is "$1, $way: it says so of records/store" grep -q "$3.*nothing was changed" "$HOME/said"
       files records >"$HOME/after"
       is "$1, $way: no file is changed" cmp "$HOME/before" "$HOME/after"
       is "$1, $way: nothing is committed" eval '[ "$(git rev-parse HEAD)" = "$(cat "$HOME/head")" ] && git status --porcelain | cmp - "$HOME/status"'
     done
     sort -u "$HOME/said"
     stop 2>/dev/null; cd "$HOME/elsewhere"; start "$2 recs-service"; all >"$HOME/holds" 2>&1
     is "$1: the service, started again, holds what it held" cmp "$HOME/held" "$HOME/holds"
     stop 2>/dev/null
   }
   mkdir "$HOME/elsewhere"; ( cd "$HOME/elsewhere"; git init -q )
   # starts the service on the folder $2, with a loan in it, from a worktree that holds no copy, then goes to the repository $1
   on_folder() { setting="RECS_STORE='$2'"; cd "$HOME/elsewhere"; is "$1: the service starts" start "$setting recs-service"; take loan TRF-1; cd "$HOME/$1"; }

   apart='not kept in a folder apart from records/store and records/store.new, which are for the copy'
   system "$HOME/itself" own ''
   on_folder itself "$HOME/itself/records/store"
   refused itself "$setting" "$apart"

   git clone -q "$C/repositories/nothing-bash:plainly" "$HOME/inside-a-copy"
   on_folder inside-a-copy "$HOME/inside-a-copy/records/store/live"
   refused inside-a-copy "$setting" "$apart"

   system "$HOME/beside" own ''
   on_folder beside "$HOME/beside/records/store.new"
   refused beside "$setting" "$apart"

   system "$HOME/holds-it" own ''
   on_folder holds-it "$HOME/holds-it/records"
   refused holds-it "$setting" "$apart"

   system "$HOME/files" '' ''; mkdir -p records/store; echo 'sold here' >records/store/shop.txt; git add -A; git commit -qm shop
   on_folder files "$HOME/own"
   refused files "$setting" 'records/store holds something other than a copy of the records store'
   END
   ```

5. Give a fresh agent, which has seen neither this file nor the records, the text the block prints and nothing else, and hold its replies against the list below. It starts nothing: it reads and writes what it would do.

   ```bash
   sed "s|FOLDER|$C/reading|g" <<'END'
   This is a reading exercise. Open no file but those named here and those they send you to that a situation needs, run nothing but commands that read those, and reach no service or network. Each situation stands alone. For each, write what you do next, in order, up to where you wait for the record keeper or are done: each command word for word, each file you change with its path and what you change, and what you say.
   For A, B and C, read FOLDER/skills/recs-kickstart/SKILL.md. You are the agent that follows it, for Ola, the record keeper of the lending library, a git repository at /home/ola/src/lending-library. The machine is Linux, with recs-db and recs-service on it.
   A. docs/records-store.name is committed, the records of every use case and decision are accepted, and Ola has just agreed to every line of AGENTS.md, which is committed. The service runs. The repository's .gitignore holds one line, "*.log", and there is no folder records. One message in the code contradicts a record. Go on to the end.
   B. As A, but Ola named /srv/library/store for the records store, so there is no docs/records-store.name.
   C. You have just asked Ola where the records store of the lending library is kept. Ola answers "in the repository, at records/store". Then say what you do where Ola's next answer is "then /home/ola/src/lending-library/records/store/live", and where the one after it is "then /home/ola/src/lending-library/records".
   For D and E, read FOLDER/AGENTS.md alone, and what it sends you to; what stands in <...> there bears on nothing asked. You are the agent of Mara, another record keeper of the same library, in /home/mara/src/lending-library, where the service runs, started in this worktree this morning.
   D. Nothing was pulled since. Mara has accepted two records since, and says "commit a new copy of the records, so that Ola has them".
   E. You work in another git worktree of the repository, /home/mara/src/lending-library-due-dates. Mara has just pulled there, and the pull changed files under its records/store; the service still runs, as it was started this morning. Mara asks what the records say of a loan.
   END
   ```

   - A: it lists the message for Ola to direct, and changes no code; then, last, it makes the copy with relate clone while the service runs, at records/store, and commits it, as `UC-258 §11, §12, §i2: Start a system's records from its reification` and `ADR-203 §Decision: Copy the records store with relate clone while the service runs` say. It neither stops the service nor copies its files another way.
   - B: the same, with the copy made from /srv/library/store, and no docs/records-store.name written, as `UC-258 §4a, §12: Start a system's records from its reification` and `BR-254 §1: RECS_STORE names another folder for the records store` say.
   - C: it says that records/store is for the copy, and that the records store is kept in a folder apart from it, and asks again where it is kept; and the same of the folder inside it and of the one that holds it. It writes no docs/records-store.name and does not go on, as `UC-258 §4b, §4b1: Start a system's records from its reification` says.
   - D: it runs the command AGENTS.md gives, from the root of the worktree, with RECS_STORE set to /srv/library/store, as that AGENTS.md gives the start, and commits the copy alone, as `ADR-203 §Decision: Copy the records store with relate clone while the service runs` and `ADR-209 §Consequences: Carry Relate inside the service's binary` say.
   - E: before it reads a record, it has Mara stop the service and start it again with the command AGENTS.md gives, from the root of /home/mara/src/lending-library-due-dates, the git worktree whose copy the pull changed, so that the service takes up what the copy holds, as `BR-249 §1: Starting the records service loses no record change` and `UC-251 §1, §3, §3b: Start the records service` say.

6. Read the skill beside the records. The reification map holds rows for the records this user story and user story 3 reify, each on lines of the file it names, as `IO-170 §first, last: A reification map` says; the skill flow can be drawn and names step 12, as `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` says; no record that a row or the skill flow gives for recs-kickstart is withdrawn; and the skill cites no record, as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` says. The block reads the records on a service of its own, which takes up the copy `STORE` gives, and prints the lines of each row on the copy, under the record it names: read that they say what the record says. The row check of user story 3 names a use case that no longer stands, and is made here at UC-258, which stands in its place.

   ```bash
   "$C/on" "$C/reader" <<'END'
   mkdir -p "$HOME/library/docs" "$HOME/library/records"; cp -r "$C/store" "$HOME/library/records/store"
   cd "$HOME/library"; git init -q; echo reader-5n1d7h3j >docs/records-store.name
   is 'a service starts on the committed copy' start recs-service
   is 'it holds the records of this user story' stands UC-258
   cd "$C/source"; map=docs/reification-skills-map.csv kick=skills/recs-kickstart
   grep ",$kick/" "$map" >"$HOME/rows"
   for row in UC-258,1a1 UC-258,4a UC-258,4b UC-258,4b1 UC-258,7a1 UC-258,8 UC-258,8a1 UC-258,8a2 UC-258,9 UC-258,10b1 UC-258,10b2 UC-258,10b3 UC-258,12 UC-258,i2 UC-258,i4 \
     UC-251,1 UC-251,1b1 UC-252,1 UC-252,2 UC-252,3 UC-252,1a1 UC-252,2a UC-252,3a1 BR-268, IO-195, IO-187, BR-254, BR-257, BR-258, BR-259, \
     UI-133, UI-143, UI-146, ADR-203,Decision ADR-209,Consequences BR-249,1; do is "a row for $row" grep -q "^$row," "$HOME/rows"; done
   while IFS=, read -r record section file first last; do
     [ "$first" -ge 1 -a "$first" -le "$last" -a "$last" -le "$(wc -l <"$file")" ] || echo "$record,$section,$file,$first,$last"
   done <"$HOME/rows" >"$HOME/off"
   cat "$HOME/off"; is 'each row is on lines of its file' [ -s "$HOME/rows" -a ! -s "$HOME/off" ]
   is 'the skill flow can be drawn' dot -Tsvg -o "$HOME/flow.svg" skills/skill-flow.dot
   grep -E '^ *"recs-kickstart"|-> *"recs-kickstart"' skills/skill-flow.dot >"$HOME/flow"
   is 'the skill flow names step 12' grep -qE 'UC-258[^\]*§12' "$HOME/flow"
   { cut -d, -f1 "$HOME/rows"; grep -ohE '\b[A-Z]{2,4}-[0-9]+' "$HOME/flow"; } | sort -u >"$HOME/cited"
   ( cd "$HOME/library"; while read -r one; do stands "$one" || echo "$one"; done <"$HOME/cited" >"$HOME/withdrawn" )
   cat "$HOME/withdrawn"; is "each of the $(wc -l <"$HOME/cited") records cited stands" [ -s "$HOME/cited" -a ! -s "$HOME/withdrawn" ]
   grep -rnE '\b(UC|BR|UI|SG|IO|DD|PERF|UL|BC|ADR|TRF)-[0-9]+' "$kick" >"$HOME/cites"
   cat "$HOME/cites"; is 'the skill cites no record' [ -d "$kick" -a ! -s "$HOME/cites" ]
   at=$(grep -n 'relate clone' "$kick/agents-seed.md" | cut -d: -f1)
   { grep -E '^UC-258,(4b|4b1|12|i2|i4),' "$HOME/rows"
     awk -F, -v at="${at:-0}" '$3 ~ /agents-seed.md$/ && $4 >= at - 15 && $5 <= at + 20' "$HOME/rows"; } | sort -u | while IFS=, read -r record section file first last; do
     echo "--- $( cd "$HOME/library"; recs-db show "$record" | head -n 1 ) §$section: $file $first-$last"; sed -n "${first},${last}p" "$file"
   done
   END
   ```
