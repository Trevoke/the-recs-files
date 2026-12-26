# Epic 1, user story 1: the files of a release are made with one command, and the text says which machines they are for

The checks publish nothing. That the binaries run on each machine `IO-194 §platform: The files of a release of the recs files` names is not checked here. Run them with bash on x86-64 Linux with glibc 2.39 or later and libgcc_s.so.1, in one shell, one after another.

## Set-up

Set `R`, the root of a checkout of the revision checked, and `RECS_RELATE_BIN`, the path of Relate. The command needs what `CONTRIBUTING.md` says under Releasing; where `.erlang` is not in the checkout, it builds it first, which needs the network. Nobody pushes to `origin` while the set-up runs. It makes the files in `$S/release`, with a `gh` in front of the machine's that only writes down what it is asked, and notes the checkout and its `origin` before and after. It prints the command's exit status and `S`, the folder the checks are made in; `$S/log` holds what the command printed.

```bash
R=/path/of/the/checkout
export RECS_RELATE_BIN=/path/of/relate
S=$(mktemp -d "${TMPDIR:-/tmp}/checks.XXXXXX")
mkdir "$S/first"
printf '#!/bin/sh\necho "$*" >>"%s/gh-asked"\nexit 1\n' "$S" >"$S/first/gh"
chmod 755 "$S/first/gh"
state() { ( cd "$R" && git ls-remote origin && git for-each-ref && git status --porcelain ); }
is() { local what=$1; shift; if "$@"; then echo "yes: $what"; else echo "NO: $what"; fi; }
not() { ! "$@"; }
state >"$S/before"; noted=$?
status=0
( cd "$R" && PATH="$S/first:$PATH" sh packaging/build-release.sh "$S/release" .erlang ) >"$S/log" 2>&1 </dev/null || status=$?
state >"$S/after"
echo "$status $S"
```

A check is found so where each line its block prints begins with "yes:"; a line that begins with "NO:" says what was not so. When all are done, remove the folder `S` names.

## Checks

1. Make the files of a release with the one command, as the set-up does, and list them: for the one platform it serves, linux-amd64, there is one binary of recs-db, one of the service, and one file of checksums, each under the name `IO-194 §program, §platform: The files of a release of the recs files` gives, as `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` says are shipped; there is nothing else.

   ```bash
   is 'the command succeeded' [ "$status" = 0 ]
   is 'the files are the three' [ "$(ls -A "$S/release" | LC_ALL=C sort | tr '\n' ' ')" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]
   is 'each is a file, and no link' [ "$(find "$S/release" -mindepth 1 -type f | wc -l)" = 3 ]
   ```

2. Read SHA256SUMS, and validate the checksums with it: it holds one line for each binary, each of 64 lowercase hexadecimal digits, two spaces, the binary's name and an LF, and `sha256sum --check` reads it and finds each binary's bytes to be those summed, as `IO-194 §checksum: The files of a release of the recs files` says.

   ```bash
   sums=$S/release/SHA256SUMS
   is 'every line is in the form' not grep -qvE '^[0-9a-f]{64}  recs-(db|service)-linux-amd64$' "$sums"
   is 'there are two lines, each ended by an LF' [ "$(wc -l <"$sums") $(tail -c 1 "$sums" | od -An -tx1 | tr -d ' ')" = '2 0a' ]
   (cd "$S/release" && LC_ALL=C sha256sum --check --strict SHA256SUMS) >"$S/summed" 2>&1
   is 'recs-db is as summed' grep -qx 'recs-db-linux-amd64: OK' "$S/summed"
   is 'the service is as summed' grep -qx 'recs-service-linux-amd64: OK' "$S/summed"
   ```

3. Run a copy of each binary once, with no arguments, in an empty home folder and with no network: each is whole, and is the program it is named for, as `IO-194 §program: The files of a release of the recs files` says. recs-db prints its usage. The service, in a folder that names no records store, says that it did not start, and has Relate inside it, which it puts in the home folder.

   ```bash
   alone() {
     local home=$S/home-$1
     rm -rf "$home"; mkdir "$home"; cp "$S/release/$1-linux-amd64" "$S/$1"; chmod 755 "$S/$1"
     ( cd "$home" && timeout 60 unshare --user --map-current-user --net --pid --fork --kill-child \
         env -i PATH=/usr/bin:/bin HOME="$home" "$S/$1" ) >"$S/$1.said" 2>&1 </dev/null
   }
   alone recs-db
   is 'recs-db prints its usage' grep -q '^usage: recs-db ' "$S/recs-db.said"
   alone recs-service
   is 'the service says that it did not start' grep -q '^the service did not start: ' "$S/recs-service.said"
   is 'Relate was inside it' [ -x "$S/home-recs-service/.local/share/the-recs-files/bin/relate" ]
   ```

4. See what the command left beside the files: a release on GitHub is what ships them, as `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` says, and the command only makes the files and publishes nothing. `origin` has the branches and tags it had, the checkout too, with no file changed or added that git does not ignore, and `gh` was asked nothing.

   ```bash
   is 'the checkout and origin were noted' [ "$noted" = 0 ]
   is 'both are as they were' cmp "$S/before" "$S/after"
   is 'gh was asked nothing' [ ! -e "$S/gh-asked" ]
   ```

5. Read the text for the release, `packaging/release.md`, which goes where the release offers the files: it says that linux-amd64 names x86-64 Linux with glibc 2.39 or later and libgcc_s.so.1, as `IO-194 §platform: The files of a release of the recs files` says the writer does, and it names no other platform. The block prints the text first; read there that nothing in it says otherwise.

   ```bash
   text=$R/packaging/release.md
   sed 's/^/    /' "$text"
   line=$(tr '\n' ' ' <"$text" | tr -s ' ')
   is 'it says which machines linux-amd64 names' grep -qE 'linux-amd64.*x86-64 Linux with glibc 2\.39 or later and `?libgcc_s\.so\.1' <<<"$line"
   is 'it names no other platform' [ "$(grep -oE '\b(linux|darwin|macos|windows|freebsd)-[a-z0-9_]+' "$text" | sort -u)" = linux-amd64 ]
   ```
