# Epic 2: the two binaries of a release are downloaded, validated and run

The checks take one path as given: `F`, the folder of the files of a release made on this machine. No release is published for them, so a copy of a file of `F` stands for its download. Run them with bash on x86-64 Linux with glibc 2.39 or later, one after another, never two at once.

## Set-up

Run the set-up of `epic-1-checks.md`, in this folder, with the binaries of the release as `B` and `V`, and keep the path it prints, `S`. What that file says of `"$S/check"`, of the lines "yes:" and "NO:", and of clearing up holds here too. These checks also need binutils, for `readelf`.

```bash
F=/path/of/the/folder/of/the/release
B=$F/recs-db-linux-amd64
V=$F/recs-service-linux-amd64
```

Then copy the files of the release, which a block does not otherwise see:

```bash
cp -r "$F" "$S/release"
```

Set `F` and `S` first in each shell the blocks are run in.

## Checks

1. List the files of the release: for the one platform it serves, linux-amd64, there is one binary of recs-db, one of the service, and one file of checksums, each under the name `IO-193 §program, §platform: The files of a release of the recs files` gives, and `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` says are shipped; there is nothing else.

   ```bash
   "$S/check" <<'END'
   is 'the files are the three' [ "$(ls -A "$S/release" | LC_ALL=C sort | tr '\n' ' ')" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]
   is 'each is a file' [ "$(find "$S/release" -mindepth 1 -type f | wc -l)" = 3 ]
   END
   ```

2. Read SHA256SUMS: each line is 64 lowercase hexadecimal digits, two spaces, the name of a binary and an LF, one line for each binary, as `IO-193 §checksum: The files of a release of the recs files` gives.

   ```bash
   "$S/check" <<'END'
   sums=$S/release/SHA256SUMS
   is 'every line is in the form' not grep -qvE '^[0-9a-f]{64}  recs-(db|service)-linux-amd64$' "$sums"
   is 'there are two lines, each ended by an LF' [ "$(wc -l <"$sums")" = 2 ]
   is 'the last line is ended' [ -z "$(tail -c 1 "$sums")" ]
   is 'one is for recs-db' [ "$(grep -c '  recs-db-linux-amd64$' "$sums")" = 1 ]
   is 'one is for the service' [ "$(grep -c '  recs-service-linux-amd64$' "$sums")" = 1 ]
   END
   ```

3. With no agent, download the three files to a folder, here by copying them, and validate the checksum of each binary by hand with `sha256sum --check`: it reads the file, and each binary is the one the release holds, as `UC-248 §var 3: Download the binaries of recs-db and the service` and `IO-193 §checksum: The files of a release of the recs files` say.

   ```bash
   "$S/check" <<'END'
   mkdir "$D/download"; cp "$S/release"/* "$D/download"; cd "$D/download"
   LC_ALL=C sha256sum --check --strict SHA256SUMS >"$D/out" 2>"$D/err"; status=$?
   is 'the exit status is 0' [ "$status" = 0 ]
   is 'recs-db is as the release holds it' holds "$D/out" 'recs-db-linux-amd64: OK'
   is 'the service is as the release holds it' holds "$D/out" 'recs-service-linux-amd64: OK'
   END
   ```

4. Do the same where the download of the service's binary was cut short: the checksum shows that this one did not arrive as the release holds it, and that recs-db did, so whoever downloads can tell which, as `UC-248 §3a: Download the binaries of recs-db and the service` and `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` say.

   ```bash
   "$S/check" <<'END'
   mkdir "$D/download"; cp "$S/release"/* "$D/download"; cd "$D/download"
   chmod u+w recs-service-linux-amd64
   truncate -s -4096 recs-service-linux-amd64
   LC_ALL=C sha256sum --check --strict SHA256SUMS >"$D/out" 2>"$D/err"; status=$?
   is 'the exit status is not 0' [ "$status" != 0 ]
   is 'the service is not as the release holds it' holds "$D/out" 'recs-service-linux-amd64: FAILED'
   is 'recs-db is' holds "$D/out" 'recs-db-linux-amd64: OK'
   END
   ```

5. Put the downloaded binaries in a folder on the `PATH`, by their programs alone, `recs-db` and `recs-service`, as `IO-193 §program: The files of a release of the recs files` says of the machine a binary is downloaded to, and run each by that name, with no Erlang, no Relate and no network: the service starts, as `UC-249 §4, §1b1: Start the records service` says once both are downloaded; recs-db sends it a proposal, and the term accepted stands; and no more than the one download was needed to bring Relate, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says.

   ```bash
   "$S/check" <<'END'
   new_library
   mkdir "$D/bin"
   install -m 755 "$S/release/recs-db-linux-amd64" "$D/bin/recs-db"
   install -m 755 "$S/release/recs-service-linux-amd64" "$D/bin/recs-service"
   run_path=$D/bin:/usr/bin:/bin; db_file=recs-db; service_file=recs-service
   is 'no way leads out of the machine' [ -z "$(ip route)" ]
   is 'no Erlang and no Relate are found' not command -v erl epmd relate
   start one
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   is 'the term stands' loan_stands
   is 'the service put Relate at its path' [ -x "$H/$SHARE/bin/relate" ]
   is 'a stop ends the service' stop
   is 'nothing is left running' none_left
   END
   ```

6. Read, in each binary and in each program and library they unpack, the version of glibc it asks for: none asks for one later than 2.39, so the binaries run on each machine `IO-193 §platform: The files of a release of the recs files` names, and not only on one whose glibc is as new as this machine's. The block prints each file that asks for a later one.

   ```bash
   "$S/check" <<'END'
   new_library
   rdb >"$D/out" 2>"$D/err"
   start one
   is 'the service answers at its place' up
   is 'a stop ends it' stop
   { printf '%s\0' "$S/recs-db" "$S/recs-service"
     find "$H/$SHARE" -path "$H/$SHARE/stores" -prune -o -type f -print0; } >"$D/files"
   count=0
   while IFS= read -r -d '' file; do
     [ "$(head -c 4 "$file" | od -An -tx1 | tr -d ' ')" = 7f454c46 ] || continue
     count=$((count + 1))
     newest=$(readelf --version-info --wide "$file" 2>/dev/null | grep -o 'GLIBC_2\.[0-9]*' | sort -uV | tail -n 1)
     if [ -n "$newest" ] && [ "${newest#GLIBC_2.}" -gt 39 ]; then echo "$newest ${file#"$H/"}"; fi
   done <"$D/files" >"$D/later"
   cat "$D/later"
   is "programs and libraries were read: $count" [ "$count" -gt 2 ]
   is 'none asks for a glibc later than 2.39' [ ! -s "$D/later" ]
   END
   ```

7. Run both binaries with the loader saying which libraries it loads: each library what they unpack asks for is glibc's own or one they unpack themselves, as they run with nothing else installed, as `ADR-170 §Context: Write the records service in Elixir` says, on any machine `IO-193 §platform: The files of a release of the recs files` names, which gives a glibc and no other library. The block prints each other library asked for.

   ```bash
   "$S/check" <<'END'
   new_library
   db_env=(LD_DEBUG=files LD_DEBUG_OUTPUT="$D/ld-db")
   start one LD_DEBUG=files LD_DEBUG_OUTPUT="$D/ld-service"
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   is 'a stop ends the service' stop
   for one in db service; do
     cat "$D/ld-$one".* >"$D/all-$one"
     sed -nE 's/.*file=([^ ]+) \[[0-9]+\]; +(needed|dynamically loaded) by ([^ ]+) \[[0-9]+\].*/\1 \3/p' "$D/all-$one" |
       awk -v s="$S/" 'index($2, s) == 1 { print $1 }' | sort -u >"$D/asked-$one"
     is "$one: the libraries it asks for were read" [ -s "$D/asked-$one" ]
     while read -r lib; do
       case ${lib##*/} in
         ld-linux-x86-64.so.2 | libc.so.6 | libm.so.6 | libdl.so.2 | libpthread.so.0 | librt.so.1 | libresolv.so.2 | libutil.so.1 | libnss_*.so.2) continue ;;
       esac
       case $lib in "$S"/*) continue ;; esac
       if grep -F "calling init: $S/" "$D/all-$one" | grep -qF "/${lib##*/}"; then continue; fi
       echo "$one: $lib"
     done <"$D/asked-$one" >"$D/other-$one"
     cat "$D/other-$one"
     is "$one: it asks for no library of the machine but glibc's" [ ! -s "$D/other-$one" ]
   done
   END
   ```

8. Look in what the release's binary of the service unpacks for Relate's license and notices, as check 18 of `epic-1-checks.md` does, with this file's `S`: both are there, so that whoever downloads the binary has them with it, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says.

9. Look for the release's binaries among the files of this repository, in a checkout of the revision checked: neither is committed in it, by name or by content, since a harness's package holds the skills and no binary, as `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` says. This one runs outside `"$S/check"`, from the root of the checkout, and starts nothing; it is found so where both commands print nothing.

   ```bash
   git ls-files | grep -E '(^|/)(recs-db|recs-service)-linux-amd64$'
   git ls-tree -r HEAD | grep -F -e "$(git hash-object "$F/recs-db-linux-amd64")" -e "$(git hash-object "$F/recs-service-linux-amd64")"
   ```
