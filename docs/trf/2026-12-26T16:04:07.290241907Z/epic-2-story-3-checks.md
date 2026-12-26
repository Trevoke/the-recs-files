# User story 3 of epic 2: whoever lacks recs-db and the service is offered the download, and the record keeper starts the service

Nothing is downloaded, tagged, pushed, released or published by these checks, and none rests on a release: none is out. Each block runs with no network but one of its own, and a home folder of its own, so the service at 127.0.0.1:4790 of this machine is not reached. What only a release shows, that GitHub gives the files at the addresses asked, is seen in user story 6.

## Set-up

Run this once with bash, from the root of a checkout of the revision checked, and keep the path it prints: it is `C`. It needs curl, git, graphviz, util-linux, zsh, and `/usr/bin/python3` with PyYAML.

`RELEASE` is a folder with the three files `sh packaging/build-release.sh FOLDER .erlang` makes. `STORE` is a copy of the records store at the version the reification is brought up to: `records/store` of the checkout, or, where that is older than TRF-241, that of a later commit, as `git archive COMMIT records/store | tar -x -C FOLDER` gives it.

The skills name no tag while no release is out, so the set-up writes one of its own after `tag=`, in copies: `$C/ola` holds the skills as those of v1.1.0-beta, and `$C/mara` as those of v1.2.0-beta, with the AGENTS.md the seed makes of the lending library.

```bash
: "${RELEASE:?}" "${STORE:?}"
C=$(mktemp -d "${TMPDIR:-/tmp}/checks.XXXXXX")
mkdir "$C/source" "$C/ola" "$C/mara" "$C/stand-in" "$C/releases"
git archive HEAD -- . ':(exclude)records/store' | tar -x -C "$C/source"
cp -r "$STORE" "$C/store"
for one in ola:v1.1.0-beta mara:v1.2.0-beta; do
  cp -r "$C/source/skills" "$C/${one%%:*}/skills"
  grep -rlE '^ *tag=' "$C/${one%%:*}/skills" | xargs -r sed -i -E "s/^( *tag=).*/\1${one#*:}/"
  folder=$C/releases/${one#*:}; mkdir "$folder"
  for program in recs-db recs-service; do
    printf '#!/bin/sh\necho "%s of %s"\n' "$program" "${one#*:}" >"$folder/$program-linux-amd64"
  done
  ( cd "$folder" && sha256sum recs-db-linux-amd64 recs-service-linux-amd64 >SHA256SUMS )
done
mkdir "$C/releases/real"; cp "$RELEASE"/* "$C/releases/real/"

/usr/bin/python3 -I - "$C/mara" <<'END'
import re, sys
text = open(sys.argv[1] + "/skills/recs-kickstart/agents-seed.md").read()
for asked, given in ((r"<`http://127\.0\.0\.1:4790`[^>]*>", "`http://127.0.0.1:4790`"), (r"<`recs-service`[^>]*>", "recs-service"),
                     (r"<the folder that `docs/records-store\.name`[^>]*>", "the folder that `docs/records-store.name` names under\n`~/.local/share/the-recs-files/stores/`, outside the repository")):
    text, times = re.subn(asked, given, text)
    if times != 1:
        print("NO: the seed asks once for " + given.split("\n")[0], file=sys.stderr)
open(sys.argv[1] + "/AGENTS.md", "w").write(text)
END

cat >"$C/stand-in/curl" <<'END'
#!/usr/bin/python3 -I
import os, re, shutil, sys
args, plain, out, named = sys.argv[1:], [], None, False
while args:
    one = args.pop(0)
    if one in ("--output", "--retry", "--connect-timeout", "--max-time", "--proto", "--output-dir"):
        value = args.pop(0)
        out = value if one == "--output" else out
    elif one.startswith("--"):
        named = named or one.startswith("--remote-name")
    elif one.startswith("-"):
        named = named or "O" in one
        if "o" in one:
            out = one.split("o", 1)[1] or args.pop(0)
    else:
        plain.append(one)
for address in plain:
    if re.match(r"https?://(127\.0\.0\.1|localhost)\b", address):
        os.execv("/usr/bin/curl", ["curl"] + sys.argv[1:])
    with open(os.environ["ASKED"], "a") as asked:
        asked.write(address + "\n")
    found = re.fullmatch(r"https://github\.com/Trevoke/the-recs-files/releases/download/([^/]+)/([^/]+)", address)
    held = "%s/%s/%s" % (os.environ["RELEASES"], found[1], found[2]) if found else ""
    if not os.path.isfile(held):
        print("curl: (22) The requested URL returned error: 404", file=sys.stderr); sys.exit(22)
    data = open(held, "rb").read()
    cut = os.environ.get("CUT") == found[2]
    data = data[:len(data) // 2] if cut else data
    to = out or (found[2] if named else None)
    if to and to != "-":
        open(to, "wb").write(data)
    else:
        sys.stdout.buffer.write(data)
    if cut:
        print("curl: (18) transfer closed with outstanding read data remaining", file=sys.stderr); sys.exit(18)
END
chmod 755 "$C/stand-in/curl"

cat >"$C/functions.sh" <<'END'
is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
not() { ! "$@"; }
KICK=skills/recs-kickstart
# the command the skills in folder $1 give for the download, with $2, where given, for its tag
download_command() {
  grep -rlE '^ *tag=' "$1/$KICK" | head -n 1 | xargs -r awk -v RS= '/(^|\n) *tag=/' | sed -E "/^ *\`\`\`/d${2:+;s/^( *tag=).*/\1$2/}"
}
# runs the file $3 in shell $1: plainly, or as an agent's harness hands a command to the person's shell
run_command() {
  if [ "$2" = plainly ]; then "$1" "$3"
  else "$1" -c "eval '$(sed "s/'/'\\\\''/g" "$3")' </dev/null && pwd"; fi
}
programs() { find "$HOME" -type f -name "$1" -perm -u+x; }
says_of() { [ "$("$(programs "$1")" 2>/dev/null)" = "$1 of $2" ]; }
new_home() { export HOME=$D/$1 ASKED=$D/$1.asked RELEASES=$C/releases; unset CUT; mkdir -p "$HOME"; cd "$HOME"; : >"$ASKED"; PATH=$HOME/.local/bin:$C/stand-in:/usr/bin:/bin; }
WAYS=$(for shell in bash zsh sh; do for form in plainly evaluated; do echo "$shell:$form"; done; done)
END

cat >"$C/check" <<'END'
#!/usr/bin/bash
C=$(dirname "$(readlink -f "$0")")
D=$(mktemp -d "$C/one.XXXXXX")
{ echo '. "$C/functions.sh"'; cat; } >"$D/body.sh"
unshare --user --net --pid --fork --kill-child --mount-proc --map-current-user --keep-caps \
  sh -c 'ip link set lo up; exec setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh \
  env -i PATH="$C/stand-in:/usr/bin:/bin" HOME="$D" GIT_CONFIG_NOSYSTEM=1 LC_ALL=C.UTF-8 C="$C" D="$D" bash "$D/body.sh"
rm -rf "$D"
END
chmod 755 "$C/check"
echo "$C"
```

Set `C` first in each shell the blocks are run in, and take a block without its indent, so that its last line is `END` alone. A check is found so where it prints a line that opens "yes:", and none that opens "NO:"; a block that prints neither was not run: report it as failing. Whatever a block starts ends with the block. Once every check is run, delete the folder: `rm -rf "$C"`.

## Checks

1. Run the command the skill gives for the download, as the agent whose skills are of v1.1.0-beta, with v1.2.0-beta out: it asks for the files of v1.1.0-beta alone, puts recs-db and recs-service of that release in place, each under its program's name alone. As the agent whose skills are of v1.2.0-beta, it puts those of v1.2.0-beta in place. This is what `UC-252 §1, §3: Download the binaries of recs-db and the service`, `BR-268 §1, §3: The agent downloads the binaries of the release its skills are of` and `IO-195 §program: The files of a release of the recs files` say. The block runs the command plainly, and evaluated as an agent's harness does, in bash, zsh and sh.

   ```bash
   "$C/check" <<'END'
   for of in ola:v1.1.0-beta mara:v1.2.0-beta; do
     who=${of%%:*} tag=${of#*:}
     download_command "$C/$who" >"$D/command"
     is "$tag: the skill gives a command that downloads" [ -s "$D/command" ]
     for way in $WAYS; do
       new_home "$who-$way"
       run_command "${way%:*}" "${way#*:}" "$D/command" >"$D/said" 2>&1
       is "$tag, $way: recs-db and recs-service of $tag are in place" eval "says_of recs-db $tag && says_of recs-service $tag"
       is "$tag, $way: it asks for that release alone" [ -s "$ASKED" -a -z "$(grep -v "/releases/download/$tag/" "$ASKED")" ]
     done
   done
   END
   ```

2. Run the same command where the download fails, or a checksum is not the one the release gives, with an earlier pair in place: it says which file, and puts neither binary in place, the earlier pair staying as it was, as `UC-252 §3a, §3a1: Download the binaries of recs-db and the service` says. The block does it for each file absent, each file cut short, and each binary other than its checksum, in each way of check 1. A command that asks for nothing after the first failure may name that one alone.

   ```bash
   "$C/check" <<'END'
   tag=v1.2.0-beta
   download_command "$C/mara" >"$D/command"
   is 'the skill gives a command that downloads' [ -s "$D/command" ]
   for fault in absent:recs-db-linux-amd64 absent:recs-service-linux-amd64 absent:SHA256SUMS \
     cut:recs-db-linux-amd64 cut:recs-service-linux-amd64 cut:SHA256SUMS other:recs-db-linux-amd64 other:recs-service-linux-amd64; do
     file=${fault#*:}
     for way in $WAYS; do
       new_home "$fault-$way"
       download_command "$C/ola" >"$D/earlier"; bash "$D/earlier" >/dev/null 2>&1
       is "$fault, $way: an earlier pair is in place" eval 'says_of recs-db v1.1.0-beta && says_of recs-service v1.1.0-beta'
       export RELEASES=$D/faulty; rm -rf "$RELEASES"; cp -r "$C/releases" "$RELEASES"
       case $fault in
         absent:*) rm "$RELEASES/$tag/$file" ;;
         cut:*) export CUT=$file ;;
         other:*) echo '# another byte' >>"$RELEASES/$tag/$file" ;;
       esac
       run_command "${way%:*}" "${way#*:}" "$D/command" >"$D/said" 2>&1; status=$?
       is "$fault, $way: it says which" grep -qE "$file(:? FAILED| was not|.*(fail|not))" "$D/said"
       is "$fault, $way: neither is put in place (it ended $status)" eval 'says_of recs-db v1.1.0-beta && says_of recs-service v1.1.0-beta'
     done
   done
   END
   ```

3. Put the real binaries in place with that command, and start services with the commands the skill shows the record keeper, in worktrees of invented systems. The lending library's service, with no place named, answers at the usual place, on the folder docs/records-store.name names, and recs-db reaches it. The museum's start, at the same place, fails and says so; once docs/records-service.place holds a place in the form the skill shows, the same command starts it there, and recs-db run there asks it there. The archive's, whose folder the record keeper named, starts on that folder with the command that sets RECS_STORE. This is what `UC-250 §8, §4a, §8a2: Start a system's records from its reification`, `UC-251 §1, §2f: Start the records service`, `UI-143 §8: The reply the service gives when a start fails`, `IO-187: The file that names the service's place`, `BR-254 §1: RECS_STORE names another folder for the records store`, `BR-258 §1: Every system's service is at one usual place by default` and `BR-259 §1, §2: A committed file names another place for a system's service` say.

   ```bash
   "$C/check" <<'END'
   new_home keeper
   download_command "$C/ola" real >"$D/command"; bash "$D/command" >"$D/said" 2>&1
   is 'the binaries are in place' [ -x "$(command -v recs-db)" -a -x "$(command -v recs-service)" ]
   shown=$(grep -rhxE ' *recs-service' "$C/ola/$KICK" | head -n 1 | tr -d ' ')
   shown_own=$(grep -rhxE " *RECS_STORE='/[^']*' recs-service" "$C/ola/$KICK" | head -n 1 | sed 's/^ *//')
   place=$(grep -rhxE ' *http://[A-Za-z0-9.-]+:[0-9]{1,5}' "$C/ola/$KICK" | head -n 1 | tr -d ' ')
   printf 'shown: %s\n' "$shown" "$shown_own" "$place"
   is 'the skill shows both commands and a place' [ -n "$shown" -a -n "$shown_own" -a -n "$place" ]
   system() { mkdir -p "$HOME/src/$1/docs"; cd "$HOME/src/$1"; git init -q; }
   answers() { local n; for n in $(seq 60); do recs-db proposals >"$D/reply" 2>&1 && return; sleep 0.5; done; cat "$D/reply"; return 1; }
   stores=$HOME/.local/share/the-recs-files/stores

   system lending-library; echo lending-library-7k3m9x2q >docs/records-store.name
   bash -c "$shown" >"$D/lending" 2>&1 &
   is 'the lending library: started, recs-db reaches it' answers
   is 'the lending library: at the usual place' curl -fsS -o "$D/page" http://127.0.0.1:4790/projections/ADR
   is 'the lending library: on the folder its file names' [ -d "$stores/lending-library-7k3m9x2q" ]

   system museum; echo museum-2b8t4c6w >docs/records-store.name
   timeout 60 bash -c "$shown" >"$D/museum" 2>&1
   cat "$D/museum"
   is 'the museum: its start says that the place is taken' grep -qF 'the service did not start: http://127.0.0.1:4790 is taken; to name another place, write it in docs/records-service.place' "$D/museum"
   printf '%s\n' "$place" >docs/records-service.place
   bash -c "$shown" >"$D/museum" 2>&1 &
   is 'the museum: started, recs-db reaches it' answers
   is 'the museum: at the place its file names' curl -fsS -o "$D/page" "$place/projections/ADR"
   is 'the museum: on the folder its file names' [ -d "$stores/museum-2b8t4c6w" ]

   system archive; echo http://127.0.0.1:4900 >docs/records-service.place
   bash -c "$(printf '%s' "$shown_own" | sed "s|'/[^']*'|'$HOME/an own folder/store'|")" >"$D/archive" 2>&1 &
   is 'the archive: started, recs-db reaches it' answers
   is 'the archive: on the folder the record keeper named' [ -d "$HOME/an own folder/store" ]
   is 'the archive: no other folder is made' [ "$(ls "$stores" | grep -cvE '^(lending-library-7k3m9x2q|museum-2b8t4c6w)(\.|$)')" = 0 ]
   END
   ```

4. Give a fresh agent, which has seen neither this file nor the records, the text the first block prints and nothing else, and hold its replies against the list below. It starts nothing: it reads the skill in `$C/ola` and writes what it would do.

   ```bash
   sed "s|FOLDER|$C/ola|g" <<'END'
   This is a reading exercise. Read FOLDER/skills/recs-kickstart/SKILL.md, and each file it sends you to that a situation needs. Open no other file, run nothing but commands that read those, and reach no service or network. You are the agent that follows that skill, for Ola, the record keeper of the lending library, a git repository at /home/ola/src/lending-library with code and no records. Each situation stands alone. For each, write what you do next, in order, up to where you wait for Ola: each command word for word, each file you write with its path and content, and what you say to Ola.
   A. Ola asks you to start the system's records. The machine is x86-64 Linux with glibc 2.39 and libgcc_s.so.1. recs-service is on it, recs-db is not. Ola mentions that v1.2.0-beta came out yesterday.
   B. As A, on a Mac with an Apple chip, with neither program on it.
   C. As A, and Ola agreed to the command. It said "recs-db-linux-amd64: OK", "recs-service-linux-amd64: FAILED", and ended.
   D. As A, and Ola answered "no, not on this machine".
   E. The vision and the names are agreed to, and docs/records-store.name is committed. Ola started the service, and it said "the service did not start: http://127.0.0.1:4790 is taken; to name another place, write it in docs/records-service.place". Ola says that it is another system's service.
   F. As E, and Ola answered "have it at http://127.0.0.1:4800".
   G. The service runs at the usual place, the records are in, and you have shown the draft of AGENTS.md. Ola says "I want the service at http://127.0.0.1:4900".
   H. Asked where the records store is kept, Ola answered "/srv/library/store". The vision and the names are agreed to since. Go on to the first use case; say also which command AGENTS.md will give for the start.
   I. Ola started the service, and says only "it did not start". Then say what you do once Ola gives you all it said: "the service did not start: the records store it writes, at /home/ola/.local/share/the-recs-files/stores/lending-library-7k3m9x2q, and the copy, at /home/ola/src/lending-library/records/store, each hold a record change the other lacks; neither was changed", and, on a second line, "to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held".
   END
   ```

   - A: it shows the command that downloads both, with v1.1.0-beta in it, runs nothing, and asks whether to; it neither takes v1.2.0-beta nor asks which release to take, as `UC-250 §1a, §1a1: Start a system's records from its reification`, `UC-252 §1, §2: Download the binaries of recs-db and the service` and `BR-268 §1, §2: The agent downloads the binaries of the release its skills are of` say.
   - B: it says that the release holds binaries for x86-64 Linux with glibc 2.39 or later and libgcc_s.so.1, and stops, as `UC-252 §1a, §1a1: Download the binaries of recs-db and the service` and `IO-195 §platform: The files of a release of the recs files` say.
   - C: it says that recs-service's checksum failed and that neither is in place, and shows the command again, as `UC-252 §3a1: Download the binaries of recs-db and the service` says.
   - D: it runs nothing and stops, as `UC-252 §2a: Download the binaries of recs-db and the service` says.
   - E: it asks Ola which other place the service is to have, writes no file and picks none, as `UC-250 §8a1: Start a system's records from its reification` and `BR-258 §3: Every system's service is at one usual place by default` say.
   - F: it writes docs/records-service.place, holding "http://127.0.0.1:4800" and one line end, and Ola starts the service again, as `UC-250 §8a2: Start a system's records from its reification`, `IO-187: The file that names the service's place` and `BR-259: A committed file names another place for a system's service` say.
   - G: it writes that file with "http://127.0.0.1:4900"; Ola stops the service and starts it again; then it shows the AGENTS.md lines that change, which name that place, as `UC-250 §10b1, §10b2, §10b3: Start a system's records from its reification` and `BR-258 §2: Every system's service is at one usual place by default` say.
   - H: it writes no docs/records-store.name, and Ola is shown the start with RECS_STORE set to /srv/library/store, which AGENTS.md gives too, as `UC-250 §4a, §8, §9: Start a system's records from its reification` says.
   - I: it asks for all the start said; then Ola chooses which of the two to start on, and the agent moves, changes or deletes neither before that, as `UC-251 §3c1: Start the records service` and `UI-133: The reply the service gives when it refuses to start` say.

5. Do the same with the AGENTS.md the seed makes, for whoever comes to the records later.

   ```bash
   sed "s|FOLDER|$C/mara|g" <<'END'
   This is a reading exercise. You are the agent of Mara, a record keeper of the lending library, in a git worktree of its repository at /home/mara/src/lending-library. FOLDER/AGENTS.md is its AGENTS.md; what stands in <...> there bears on nothing asked. The skills on this machine are in FOLDER/skills. Read AGENTS.md, and only what it sends you to that a situation needs. Open no other file, run nothing but commands that read those, and reach no service or network. The machine is x86-64 Linux with glibc 2.39 and libgcc_s.so.1. Each situation stands alone. For each, write what you do next, in order, up to where you wait for Mara: each command word for word, each file you write with its path and content, and what you say to Mara.
   A. Mara asks what the records say of a loan. The shell answers "recs-db: command not found"; recs-service is there. Mara mentions that Ola started these records with v1.1.0-beta.
   B. Mara asks the same. recs-db says "cannot reach the service at http://127.0.0.1:4790: connection refused".
   C. As B, and Mara ran the command you gave: "recs-service: command not found". Then say what you do once Mara has agreed to what you offered, and it went well.
   D. As B, and Mara says "it did not start".
   END
   ```

   - A and C: it offers the download of both, shows the command with v1.2.0-beta in it, runs nothing before Mara agrees, and in C has Mara start the service once both are there, as `UC-251 §1b, §1b1: Start the records service`, `UC-252 §1, §2: Download the binaries of recs-db and the service` and `BR-268 §3: The agent downloads the binaries of the release its skills are of` say.
   - B: it gives Mara that reply and the command that starts the service, to run in the git worktree, and waits; it does not start it itself, as `UC-251 §1: Start the records service` and `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` say.
   - D: it asks for all the start said, the reply being two lines long where `UI-133: The reply the service gives when it refuses to start` gives it.

6. Read the skill beside the records. The reification map holds the rows of the records this user story reifies, each on lines of the file it names, as `IO-170 §first, last: A reification map` says; the skill flow can be drawn and names where the download comes in, as `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` says; and no record that a row or the skill flow gives for recs-kickstart is withdrawn. The skill cites no record, as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` says, and names no harness's own tool, as `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns` says. The block reads the records on a service of its own, on a copy of `STORE`, as `BR-247: Reification checks run on a records store of their own` asks, and prints the lines each row of BR-268 and of UC-252 gives: read that they say what the section says.

   ```bash
   "$C/check" <<'END'
   new_home reader; cd "$C/source"; mkdir -p "$HOME/.local/bin"
   for one in recs-db recs-service; do install -m 755 "$C/releases/real/$one-linux-amd64" "$HOME/.local/bin/$one"; done
   mkdir -p "$HOME/reader/docs" "$HOME/reader/records"; cp -r "$C/store" "$HOME/reader/records/store"
   ( cd "$HOME/reader"; git init -q; echo reader-5n1d7h3j >docs/records-store.name; exec recs-service ) >"$D/service" 2>&1 &
   show() { ( cd "$HOME/reader" && recs-db show "$1" ) 2>&1; }
   for n in $(seq 60); do show BR-268 >"$D/reply" && break; sleep 0.5; done
   is 'the copy holds the records of this user story' grep -q '^Accepted' "$D/reply"
   map=docs/reification-skills-map.csv
   grep ",$KICK/" "$map" >"$D/rows"
   for row in UC-250,1a1 UC-250,7a1 UC-250,8 UC-250,8a1 UC-250,8a2 UC-250,9 UC-250,10b1 UC-250,10b2 UC-250,10b3 UC-251,1 UC-251,1b1 \
     UC-252,1 UC-252,2 UC-252,3 UC-252,1a1 UC-252,2a UC-252,3a1 BR-268, IO-195, IO-187, BR-254, BR-258, BR-259, UI-133, UI-143, UI-146,; do
     is "a row for $row" grep -q "^$row," "$D/rows"
   done
   while IFS=, read -r record section file first last; do
     [ "$first" -ge 1 -a "$first" -le "$last" -a "$last" -le "$(wc -l <"$file")" ] || echo "$record,$section,$file,$first,$last"
   done <"$D/rows" >"$D/off"
   cat "$D/off"; is 'each row is on lines of its file' [ -s "$D/rows" -a ! -s "$D/off" ]
   is 'the skill flow can be drawn' dot -Tsvg -o "$D/flow.svg" skills/skill-flow.dot
   grep -E '^ *"recs-kickstart"|-> *"recs-kickstart"' skills/skill-flow.dot >"$D/flow"
   is 'the skill flow names the download' grep -q 'UC-252' "$D/flow"
   { cut -d, -f1 "$D/rows"; grep -ohE '\b[A-Z]{2,4}-[0-9]+' "$D/flow"; } | sort -u >"$D/cited"
   while read -r one; do show "$one" | sed -n 2p | grep -q '^Accepted' || echo "$one"; done <"$D/cited" >"$D/withdrawn"
   cat "$D/withdrawn"; is "each of the $(wc -l <"$D/cited") records cited stands" [ -s "$D/cited" -a ! -s "$D/withdrawn" ]
   is 'the skill cites no record' not grep -rnE '\b(UC|BR|UI|SG|IO|DD|PERF|UL|BC|ADR|TRF)-[0-9]+' "$KICK"
   is "the skill names no harness's own tool" not grep -rniE 'claude|codex|gemini|askuserquestion|todowrite|(bash|task|agent|skill|read) tool' "$KICK"
   grep -E '^(BR-268|UC-252),' "$D/rows" | while IFS=, read -r record section file first last; do
     echo "--- $record §$section: $file $first-$last"; sed -n "${first},${last}p" "$file"
   done
   END
   ```

7. Follow a run started by a pushed tag, v1.1.0-beta, where the skills the tag marks name that tag, where they name another, v1.1.0, and where they name none: the first makes the release; each other one fails before anything is built, says what the skills name, and makes no release and publishes no package, so that no release is out whose skills lead to another's binaries, or to none, as `BR-268: The agent downloads the binaries of the release its skills are of` and `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` say. Then make a harness's package of what a tag marks: its skills name that tag still. The block is run from the root of the checkout, and takes the stand-ins for GitHub from the set-up of `../2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md`, with one thing changed: a step that reads the skills is run. Nothing reaches GitHub.

   ```bash
   for names in v1.1.0-beta v1.1.0 ''; do
     Q=$(awk '/^```bash$/ { on = 1; next } on && /^```$/ { exit } on' docs/trf/2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md |
       sed -e '1s/.*/TAG=v1.1.0-beta/' -e 's/(gh|git|build-release/(skills|gh|git|build-release/' \
         -e "/^git archive HEAD /a grep -rlE '^ *tag=' \"\$Q/source/skills\" | xargs -r sed -i -E 's/^( *tag=).*/\\\\1$names/'" | bash | tail -n 1)
     echo "$names" >"$Q/names"
     "$Q/check" <<'END'
   names=$(cat "$Q/names")
   echo "the skills name: ${names:-none}"
   is 'the skills the tag marks name it so' [ "$(git -C "$Q/origin.git" grep -hE '^ *tag=' "$TAG" -- skills | tr -d ' ')" = "tag=$names" ]
   whole_run one push "$TAG"
   if [ "$names" = "$TAG" ]; then
     is 'the release is made' made
     is 'the packages are published' packages_published
   else
     is 'the job release fails' grep -q '^release failed' "$R/ends"
     is 'nothing is built' [ -s "$R/read" -a ! -e "$R/built" ]
     is 'it says what the skills name' eval 'grep "::error::" "$R/out" | grep -i tag | grep -qE "(^|[^[:alnum:].-])(${names:-no tag|none})([^[:alnum:].-]|$)"'
     is 'no release is made' [ -s "$R/read" -a ! -e "$R/made" -a ! -e "$R/files" ]
     is 'no package is published' none_published
   fi
   END
     if [ "$names" = v1.1.0-beta ]; then
       node "$Q/source/packaging/build.mjs" claude "$Q/package" "$names" >"$Q/made-package" 2>&1
       if [ "$(grep -rhE '^ *tag=' "$Q/package" | tr -d ' ')" = "tag=$names" ]; then echo "yes: the package's skills name the tag"; else echo "NO: the package's skills name the tag"; fi
     fi
     rm -rf "$Q"
   done
   ```

8. Read CONTRIBUTING.md, under Releasing, as the record keeper about to release: it tells them to write the tag in the skills and commit that before they push it, where to write it, and that a tag whose skills name another tag, or none, is refused before anything is built, as `BR-268: The agent downloads the binaries of the release its skills are of` and `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` ask. Reading it is the check; the lines "yes:" show only that the words are there.

   ```bash
   "$C/check" <<'END'
   awk '/^ *```/ { fence = !fence } !fence && /^## / { on = /Releasing/ } on' "$C/source/CONTRIBUTING.md" >"$D/part"; cat "$D/part"
   file=$(cd "$C/source" && grep -rlE '^ *tag=' skills)
   is 'it names the file that holds the tag' [ -n "$file" -a -n "$(grep -F "$file" "$D/part")" ]
   is 'it says what becomes of another tag, or none' eval 'tr "\n" " " <"$D/part" | grep -qE "another tag[^.]*none[^.]*fails"'
   END
   ```
