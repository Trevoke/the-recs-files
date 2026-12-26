# Epic 1, user story 2: the record keeper with no agent downloads the two binaries, validates the checksum of each and puts them in place, from what README.md says

Checks 12 and 13 of `epic-1-checks.md`, in this folder, see that README.md names the files, the release, the validation and the names in place, and that both binaries run once what it says is done. They are not repeated here: run them first.

## Set-up

Run the set-up of `epic-1-checks.md`, in this folder, and set `F` and `S` as it says. What it says of `"$S/check"`, of the lines "yes:" and "NO:", of taking a block without its indent and of clearing up holds here too. Check 4 alone needs the network, and curl.

## Checks

1. Read README.md as a person who has another machine: before they download anything, it tells them which machines the binaries are for, x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`, as `UC-248 §1a, §1a1: Download the binaries of recs-db and the service` and `IO-195 §platform: The files of a release of the recs files` say. The block looks only in the parts of README.md, each under a heading of the second level, that name SHA256SUMS, and prints them: read there that the machines are named before the download, and that nothing says otherwise. Where a line opens "NO:", read whether README.md says it in other words.

   ```bash
   "$S/check" <<'END'
   awk '/^## / { if (part ~ /SHA256SUMS/) printf "%s", part; part = "" } { part = part $0 "\n" } END { if (part ~ /SHA256SUMS/) printf "%s", part }' "$S/README.md" >"$D/part"
   sed 's/^/    /' "$D/part"
   tr -d '`' <"$D/part" | tr -s '[:space:]' ' ' >"$D/text"
   is 'it says x86-64 Linux' holds "$D/text" 'x86-64 Linux'
   is 'it says glibc 2.39 or later' holds "$D/text" 'glibc 2.39 or later'
   is 'it says libgcc_s.so.1' holds "$D/text" 'libgcc_s.so.1'
   END
   ```

2. Read, in what check 1 printed, what README.md tells a person to do where a file did not arrive, or a checksum is not the one the release gives: how they see which file it is, that they put neither binary in place, and that they download again, as `UC-248 §3a, §3a1: Download the binaries of recs-db and the service` says. The block sees only that downloading again is spoken of; the rest is read.

   ```bash
   "$S/check" <<'END'
   awk '/^## / { if (part ~ /SHA256SUMS/) printf "%s", part; part = "" } { part = part $0 "\n" } END { if (part ~ /SHA256SUMS/) printf "%s", part }' "$S/README.md" | tr -s '[:space:]' ' ' >"$D/text"
   is 'it says to download again' grep -qiE 'download[^.]*again|again[^.]*download' "$D/text"
   END
   ```

3. Do what README.md tells that person where the download went wrong: a binary was cut short, or one of the three files did not arrive. What they see says which file it is, and neither binary is put in place, as `UC-248 §3a, §3a1: Download the binaries of recs-db and the service` says, since a checksum shows whether a file arrived as the release holds it, as `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` says. In the block, write README.md's commands in place of the marked line, leaving out those that download, for which the copies in `~/download` stand; where README.md says in words when to go no further, write a `return` there that does so. Set `bin` to the folder it puts the binaries in, as a path from the home folder. The download that arrived whole comes first: where its line opens "NO:", the lines on neither binary being in place show nothing.

   ```bash
   "$S/check" <<'END'
   follow() {
     : the commands of README.md, in place of this line
   }
   bin=the/folder/README.md/names
   db=recs-db-linux-amd64; service=recs-service-linux-amd64
   download() {
     export HOME=$D/$1 LC_ALL=C
     mkdir -p "$HOME/download"; install -m 644 "$S/release"/* "$HOME/download"; cd "$HOME/download"
   }
   do_it() { ( follow ) >"$D/out" 2>&1 </dev/null; }
   both() { [ -x "$HOME/$bin/recs-db" ] && [ -x "$HOME/$bin/recs-service" ]; }
   neither() { [ ! -e "$HOME/$bin/recs-db" ] && [ ! -e "$HOME/$bin/recs-service" ]; }

   download whole; do_it
   is 'all arrived whole: both binaries are in place' both
   for one in "$db" "$service"; do
     download "short-$one"; truncate -s -4096 "$one"; do_it
     is "$one was cut short: what is seen says so" grep -q "^$one: FAILED" "$D/out"
     is "$one was cut short: neither binary is in place" neither
   done
   for one in "$db" "$service" SHA256SUMS; do
     download "without-$one"; rm "$one"; do_it
     is "$one did not arrive: what is seen says so" grep -qE "$one: (FAILED|No such file)" "$D/out"
     is "$one did not arrive: neither binary is in place" neither
   done
   END
   ```

4. Download from the release README.md names, the newest, whether or not it is marked as a prerelease, as it says: the release on GitHub holds the two binaries and the file of checksums under the names README.md gives, as `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` and `IO-195 §program, §platform: The files of a release of the recs files` say, and each binary downloaded is the one it holds, as `UC-248 §var 3: Download the binaries of recs-db and the service` and `IO-195 §checksum: The files of a release of the recs files` say. The block reads the first release GitHub lists, and takes the addresses of its files from that answer. While no release is published, the list is empty, and this check is not found so: report it as failing, with a published release as what it needed. Once one is, this block runs outside `"$S/check"`, in bash, since it needs the network: where README.md gives commands that download, write them, and no others, in place of the marked line, leaving out a change of folder; where it says it in words, the marked line stands for them. It runs no binary.

   ```bash
   (
     is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
     N=$(mktemp -d "$S/published.XXXXXX") && cd "$N" || exit
     repository=$(grep -oE 'github\.com/[^/ ]+/[^/ ]+/releases' "$S/README.md" | sort -u | cut -d / -f 2,3)
     curl -fsSL --max-time 60 "https://api.github.com/repos/$repository/releases?per_page=1" >"$N/release" 2>"$N/said"
     grep -oE '"browser_download_url": *"[^"]+"' "$N/release" | sed 's/"$//; s/.*"//' >"$N/addresses"
     names=$(sed 's/.*\///' "$N/addresses" | LC_ALL=C sort | tr '\n' ' ')
     mkdir download; cd download
     {
       while read -r address; do curl -fsSLO --max-time 600 "$address"; done <"$N/addresses" # the marked line
     } >>"$N/said" 2>&1 </dev/null
     cd "$N"
     is 'the newest release holds the three files, and no other' [ "$names" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]
     is 'the three were downloaded under those names' [ "$(ls -A download | LC_ALL=C sort | tr '\n' ' ')" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]
     (cd download && LC_ALL=C sha256sum --check --strict SHA256SUMS) >"$N/summed" 2>&1
     is 'recs-db is as the release holds it' grep -qx 'recs-db-linux-amd64: OK' "$N/summed"
     is 'the service is as the release holds it' grep -qx 'recs-service-linux-amd64: OK' "$N/summed"
     cat "$N/said"
   )
   ```
