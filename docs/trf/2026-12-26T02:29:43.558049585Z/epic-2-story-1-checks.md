# Epic 2, user story 1: the two binaries run on a machine that has a glibc and nothing else for them, and hold the license of all they hold

The checks take two paths as given: `B`, the binary of recs-db, and `V`, the binary of the service. Run them with bash on x86-64 Linux with glibc 2.39 or later, one after another, never two at once.

## Set-up

Run the set-up of `epic-1-checks.md`, in this folder, with `B` and `V`, and keep the path it prints, `S`. What that file says of `"$S/check"`, of the lines "yes:" and "NO:", and of clearing up holds here too. These checks also need binutils, for `readelf`, curl, and podman, with the image named below already pulled: nothing is downloaded.

Then set `S` and run this once, from the root of a checkout of the revision checked. It makes `"$S/clean"`, which runs a block as `"$S/check"` does, but in a container of Ubuntu 24.04, which has glibc 2.39 and no Erlang:

```bash
cp service/mix.lock "$S/mix.lock"
mkdir -p "$S/library/docs"
echo lending-library-7k3m9x2q >"$S/library/docs/records-store.name"
git -C "$S/library" init -q

cat >"$S/clean" <<'END'
#!/usr/bin/bash
S=$(dirname "$(readlink -f "$0")")
cat >"$S/body.sh"
exec podman run --rm --cgroups=disabled --network none --pull never --timeout 600 \
  --name recs-checks-clean --volume "$S:/given:ro" \
  --env LIBRARIES="${1:-away}" --env OUTSIDE="$(readlink /proc/self/ns/net)" \
  docker.io/library/ubuntu:24.04@sha256:2cdbdced2e493da98397988c0b9d4da21e8d4e4294a9bda51ee17d2df95e246a \
  bash /given/clean-enter.sh
END
chmod 755 "$S/clean"

cat >"$S/clean-enter.sh" <<'END'
set -eu
[ "$(readlink /proc/self/ns/net)" != "$OUTSIDE" ]
mkdir /checks /aside
cp -r /given/recs-db /given/recs-service /given/library /given/functions.sh \
  /given/clean-functions.sh /given/body.sh /checks
export S=/checks D=/checks/one
mkdir "$D"
dpkg -L libc6 | sed 's|.*/||' | grep '\.so' | sort -u >/checks/glibc
printf '%s\n' libgcc_s.so.1 libselinux.so.1 libpcre2-8.so.0 libacl.so.1 libattr.so.1 >/checks/kept
chown -R 1000:1000 /checks
folder=/usr/lib/x86_64-linux-gnu
if [ "$LIBRARIES" = away ]; then
  away=("$folder/ossl-modules" "$folder/engines-3")
  for file in "$folder"/*.so*; do
    name=${file##*/}
    if [[ $name == lib@(selinux|pcre2-8|acl|attr).so* ]] || grep -qxF "$name" /checks/glibc /checks/kept; then continue; fi
    away+=("$file")
  done
  mv "${away[@]}" /aside
  export LD_LIBRARY_PATH=/aside
fi
exec setpriv --reuid=1000 --regid=1000 --clear-groups bash "$S/clean-functions.sh"
END

cat >"$S/clean-functions.sh" <<'END'
set -u
. "$S/functions.sh"
loan=none
new_library() { cp -r "$S/library" "$W"; mkdir -p "$H"; }
up() {
  local i
  for ((i = 0; i < 120; i++)); do
    if ended "$pid"; then return 1; fi
    if db proposals >/dev/null 2>&1; then return 0; fi
    sleep 0.5
  done
  return 1
}
clear_up() {
  local n exe
  while read -r n exe; do
    if [ -n "$n" ]; then echo "ended at the close of the check: $n $exe"; kill -KILL "$n"; fi
  done <<<"$(others)"
}
trap clear_up EXIT
. "$S/body.sh"
END
```

In the container:

- there is no network but the loopback interface, and the block runs as an ordinary user, not root;
- each library of the image is moved away to `/aside`, OpenSSL's, the GNU C++ library, ncurses, tinfo and zlib among them, but glibc's own, `libgcc_s.so.1`, which Relate asks the machine for, and the four that the image's own `mkdir` and `tar` ask for, SELinux's, PCRE2's, and those of ACLs and attributes, which check 4 sees nothing in the binaries load. The tools of the check find theirs in `/aside`, through `LD_LIBRARY_PATH`; the binaries are run without it, and so find none. `"$S/clean" whole` leaves the libraries where the image has them;
- everything written is gone with the container, which is removed when the block ends.

No check here counts it as a fault that Relate asks the machine for `libgcc_s.so.1`.

## Checks

1. Look at the clean machine: it is x86-64 with glibc 2.39, the earliest `IO-193 §platform: The files of a release of the recs files` names, with no Erlang, no Relate and no library the binaries could borrow. Where this check is not found so, checks 2 and 3 show nothing.

   ```bash
   "$S/clean" <<'END'
   is 'the machine is x86-64' [ "$(uname -m)" = x86_64 ]
   is 'its glibc is 2.39' [ "$(getconf GNU_LIBC_VERSION)" = 'glibc 2.39' ]
   is 'no Erlang, no Elixir and no Relate are found' not command -v erl epmd beam.smp escript elixir mix relate
   is 'only the loopback interface is there' [ "$(sed 1,2d /proc/net/dev | cut -d: -f1 | tr -d ' ')" = lo ]
   is 'the user is not root' [ "$(id -u)" = 1000 ]
   ls /usr/lib/x86_64-linux-gnu | grep '\.so' | grep -vxFf "$S/glibc" | grep -vxFf "$S/kept" | grep -vE '^lib(pcre2-8|acl|attr)\.so' >"$D/left"
   is 'no other library is left than the set-up says' empty "$D/left"
   is 'no OpenSSL module is left' [ ! -e /usr/lib/x86_64-linux-gnu/ossl-modules ]
   is 'a program that asks for another does not run' not env -i /usr/bin/bash -c true 2>/dev/null
   END
   ```

2. On the clean machine, run recs-db with no arguments, then start the service, and with recs-db send it a proposal, agree to it, and read the record by its identifier, by a word and among the terms: each binary runs with nothing else installed to run it, as `ADR-170 §Context: Write the records service in Elixir` says, on the machine `IO-193 §platform: The files of a release of the recs files` names, and no start needs the network, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says. Neither writes a word of its own as it is unpacked, since the exit status and the streams are the VM's own, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says.

   ```bash
   "$S/clean" <<'END'
   new_library
   rdb >"$D/out" 2>"$D/err"; status=$?
   is 'recs-db with no arguments ends 2' [ "$status" = 2 ]
   is 'its standard output is empty' empty "$D/out"
   is 'its standard error opens with the usage' grep -q '^usage: recs-db' <(head -n 1 "$D/err")
   start one
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   is 'the term stands' loan_stands
   db search borrower >"$D/out" 2>"$D/err"; status=$?
   is 'a search ends 0' [ "$status" = 0 ]
   is 'it finds the term' holds "$D/out" "$loan: Loan"
   db projection UL >"$D/out" 2>"$D/err"
   is 'the term is among the terms' holds "$D/out" "$loan: Loan"
   is 'the service wrote nothing on standard error' empty "$D/one.err"
   is 'a stop ends the service' stop
   for file in "$D"/*.err "$D/err"; do if [ -s "$file" ]; then echo "== $file"; cat "$file"; fi; done
   END
   ```

3. On the clean machine, stop the service with SIGTERM, and start it again: the signal reaches the VM and nothing outlives the service, no epmd included, as `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own` says; Relate is at the path `ADR-209 §Consequences: Carry Relate inside the service's binary` gives, and runs there; and the second start holds the record.

   ```bash
   "$S/clean" <<'END'
   new_library
   start one
   is 'the service answers at its place' up
   is 'Relate runs beside it' relate_runs
   is 'no epmd runs' not grep -q '/epmd$' <(others)
   is 'the proposal is made and accepted' accept_loan
   is 'a stop ends the service' stop
   is 'nothing it started is left running' none_left
   is 'Relate at its path runs' env -i HOME="$H" PATH=/usr/bin:/bin "$H/$SHARE/bin/relate" --version >/dev/null
   start two
   is 'the service starts again' up
   is 'the term still stands' loan_stands
   is 'a stop ends it again' stop
   is 'nothing is left running' none_left
   END
   ```

4. In the same container with its libraries where the image has them, run both binaries with the loader saying which libraries it loads: though the machine has an OpenSSL, a GNU C++ library, an ncurses and a zlib, no program or library the binaries hold loads one, only glibc's, those the binaries bring, and, for Relate, `libgcc_s.so.1`; as `ADR-170 §Context: Write the records service in Elixir` says that nothing else is installed to run them. The block prints each other library loaded, and what loaded it.

   ```bash
   "$S/clean" whole <<'END'
   is 'the machine has an OpenSSL' [ -e /usr/lib/x86_64-linux-gnu/libcrypto.so.3 -a -e /usr/lib/x86_64-linux-gnu/ossl-modules/legacy.so ]
   new_library
   db_env=(LD_DEBUG=files LD_DEBUG_OUTPUT="$D/ld-db")
   start one LD_DEBUG=files LD_DEBUG_OUTPUT="$D/ld-service"
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   is 'a stop ends the service' stop
   is 'the service loads the crypto library of Erlang' grep -q '/crypto\.so ' <(cat "$D/ld-service".*)
   # a program is named as it was started, some with no path: those are the binaries' own where they hold one of that name
   find "$H/$SHARE" -path "$H/$SHARE/stores" -prune -o -type f -printf '%f\n' | sort -u >"$D/brought"
   for one in db service; do
     cat "$D/ld-$one".* |
       sed -nE 's/.*file=([^ ]+) \[[0-9]+\]; +(needed|dynamically loaded) by ([^ ]+) \[[0-9]+\].*/\1 \3/p' |
       awk -v s="$S/" 'NR == FNR { own[$0]; next } index($2, s) == 1 || (index($2, "/") == 0 && $2 in own)' "$D/brought" - | sort -u >"$D/loaded-$one"
     is "$one: what the VM loads was read" grep -q '/beam\.smp$' "$D/loaded-$one"
     while read -r lib by; do
       if grep -qxF "${lib##*/}" "$S/glibc"; then continue; fi
       case $lib in "$S"/*) continue ;; esac
       if [ "${lib##*/}" = libgcc_s.so.1 ] && [ "${by##*/}" = relate ]; then continue; fi
       echo "$one: $lib, by ${by#"$H/"}"
     done <"$D/loaded-$one" >"$D/other-$one"
     cat "$D/other-$one"
     is "$one: it loads no other library of the machine" empty "$D/other-$one"
   done
   END
   ```

5. Read what each program and library in the binaries asks the machine for, whether or not a run comes to it: only the libraries of glibc, one the same binary brings, and, for Relate, `libgcc_s.so.1`, by glibc's own loader, and none looks for a library in a folder of the machine that built it; so they run on each machine `IO-193 §platform: The files of a release of the recs files` names, with nothing else installed, as `ADR-170 §Context: Write the records service in Elixir` says. The block prints each other thing asked for, and what asks for it.

   ```bash
   "$S/check" <<'END'
   curl -s -m 2 http://127.0.0.1:4790/; is 'no other service is reached' [ "$?" = 7 ]
   new_library
   rdb >"$D/out" 2>"$D/err"
   start one
   is 'the service answers at its place' up
   is 'a stop ends it' stop
   { printf '%s\0' "$S/recs-db" "$S/recs-service"
     find "$H/$SHARE" -path "$H/$SHARE/stores" -prune -o -type f -print0; } >"$D/files"
   : >"$D/asked"; : >"$D/read"
   while IFS= read -r -d '' file; do
     [ "$(head -c 4 "$file" | od -An -tx1 | tr -d ' ')" = 7f454c46 ] || continue
     echo "${file##*/}" >>"$D/read"
     LC_ALL=C readelf --dynamic --program-headers --wide "$file" >"$D/elf" 2>/dev/null || echo "${file#"$H/"}: not read" >>"$D/asked"
     sed -nE 's/.*\((NEEDED|RPATH|RUNPATH)\).*\[(.*)\]$/\1 \2/p; s/.*program interpreter: (.*)\]$/LOADER \1/p' "$D/elf" |
       while read -r kind what; do
         case "$kind $what" in
           'LOADER /lib64/ld-linux-x86-64.so.2') continue ;;
           'NEEDED '*)
             case $what in
               ld-linux-x86-64.so.2 | libc.so.6 | libm.so.6 | libmvec.so.1 | libdl.so.2 | libpthread.so.0 | librt.so.1 | libresolv.so.2 | libutil.so.1 | libanl.so.1) continue ;;
               libgcc_s.so.1) if [ "${file##*/}" = relate ]; then continue; fi ;;
             esac
             case $file in
               "$H/$SHARE/binaries/"*) own=${file#"$H/$SHARE/binaries/"}
                 if [ -n "$(find "$H/$SHARE/binaries/${own%%/*}" -type f -name "$what" -print -quit)" ]; then continue; fi ;;
             esac ;;
           'RPATH $ORIGIN'* | 'RUNPATH $ORIGIN'*) case $what in *:*) ;; *) continue ;; esac ;;
         esac
         echo "${file#"$H/"}: $kind $what"
       done >>"$D/asked"
   done <"$D/files"
   cat "$D/asked"
   is 'the VM was read, of both binaries' [ "$(grep -cx 'beam\.smp' "$D/read")" = 2 ]
   is 'the crypto library of Erlang was read, of both' [ "$(grep -cx 'crypto\.so' "$D/read")" = 2 ]
   is 'Relate was read' grep -qx relate "$D/read"
   is 'nothing else is asked of the machine' empty "$D/asked"
   END
   ```

6. Look in what each binary unpacks for the licenses of what it holds: whoever is given the binary has with it Relate's license and notices, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says, and, as the user story says, the license of Erlang/OTP, OpenSSL, the GNU C++ library, Elixir, and each library `service/mix.lock` names that the service holds. The block looks for a file in a folder with the name of the thing, and at its text; for the GNU C++ library, at the text alone; and it leaves out the licenses of what the Erlang VM's own source copies, which stand for no other thing. It prints each file it takes for a license: read them, and find that each is the license of the thing named. Where a library's file only names the license it is under, the Apache License 2.0, its whole text is among the others.

   ```bash
   "$S/check" <<'END'
   curl -s -m 2 http://127.0.0.1:4790/; is 'no other service is reached' [ "$?" = 7 ]
   new_library
   rdb >"$D/out" 2>"$D/err"
   mkdir "$D/home-service"; db_home=$H; H=$D/home-service
   start one
   ( H=$db_home; for ((i = 0; i < 120; i++)); do db proposals >/dev/null 2>&1 && exit 0; sleep 0.5; done; exit 1 )
   is 'the service answers at its place' [ "$?" = 0 ]
   is 'a stop ends it' stop
   licensed() {
     local file found=
     while IFS= read -r -d '' file; do
       if grep -qi 'licen[sc]e' "$file" && tr -s '[:space:]/*#;' ' ' <"$file" | grep -qiE -- "$3"; then found=$file; break; fi
     done < <(find . -type f -size +0 -regextype posix-extended -iregex "$2" -not -path '*/emulator/*' -print0 | sort -z)
     is "$one: the license of $1: ${found:-none}" [ -n "$found" ]
   }
   whole='TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION'
   for one in recs-db recs-service; do
     if [ "$one" = recs-db ]; then from=$db_home/$SHARE; else from=$H/$SHARE; fi
     cd "$from"
     licensed 'Erlang/OTP' '.*/(erlang|otp)[^/]*/licen[sc]e[^/]*' "$whole"
     licensed 'Elixir' '.*/elixir[^/]*/licen[sc]e[^/]*' "$whole"
     licensed 'OpenSSL, its copyright' '.*/openssl[^/]*/[^/]*' 'The OpenSSL Project Authors'
     licensed 'OpenSSL, its text' '.*/openssl[^/]*/[^/]*' "$whole"
     licensed 'the GNU C++ library, the GPL' '.*' 'GNU GENERAL PUBLIC LICENSE Version 3, 29 June 2007'
     licensed 'the GNU C++ library, its exception' '.*' 'Grant of Additional Permission'
     find . -path ./stores -prune -o -type d -path '*/lib/*-[0-9]*' -prune -printf '%f\n' | sed 's/-[0-9].*//' | sort -u >"$D/held"
     is "$one: what it holds was read" grep -qx stdlib "$D/held"
     sed -nE 's/^  "([a-z0-9_]+)":.*/\1/p' "$S/mix.lock" >"$D/locked"
     printf '%s\n' asn1 compiler crypto inets kernel public_key sasl ssl stdlib syntax_tools runtime_tools tools \
       eex elixir iex logger mix recs_db recs_service >"$D/known"
     while read -r library; do
       licensed "$library" ".*/$library(-[0-9][^/]*)?/(licen[sc]e|readme)[^/]*" 'Apache License,? Version 2\.0|Permission is hereby granted, free of charge'
     done < <(grep -xFf "$D/locked" "$D/held")
     grep -vxFf "$D/locked" "$D/held" | grep -vxFf "$D/known" >"$D/unknown"
     cat "$D/unknown"
     is "$one: it holds no library but Erlang's, Elixir's, its own and those named" empty "$D/unknown"
   done
   is 'the service holds libraries mix.lock names' [ -n "$(grep -xFf "$D/locked" "$D/held")" ]
   licensed 'Relate' '.*/relate[^/]*/licen[sc]e[^/]*' "$whole"
   is 'the notices of Relate are there' [ -n "$(find . -type f -size +0 -ipath '*relate*' -iname '*notice*' -print -quit)" ]
   END
   ```
