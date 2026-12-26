# Epic 1: the two binaries of a release are downloaded, validated and run, with no agent

The checks take one path as given: `F`, the folder of the files of a release made on this machine. Nothing is published or downloaded for them: a copy of a file of `F` stands for its download. Run them with bash on x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`, one after another, never two at once.

## Set-up

Run the set-up of `../2026-12-26T02:29:43.558049585Z/epic-1-checks.md` with the binaries of the release as `B` and `V`, and keep the path it prints, `S`. What that file says of `"$S/check"`, of the lines "yes:" and "NO:", and of clearing up holds here too. These checks also need binutils, for `readelf`.

```bash
F=/path/of/the/folder/of/the/release
B=$F/recs-db-linux-amd64
V=$F/recs-service-linux-amd64
```

Then, from the root of a checkout of the revision checked, copy what a block does not otherwise see:

```bash
cp -r "$F" "$S/release"
cp README.md "$S/README.md"
```

Set `F` and `S` first in each shell the blocks are run in.

Checks 15 to 17 look at what GitHub answers to anyone, with no sign-in, once the record keeper has pushed a release's tag; they only read, and nothing in them tags, pushes, releases, starts a run or uploads. Until then each is reported as failing, with what it needed: a tag whose release is made. They need curl and jq. Checks 14 to 17 run outside `"$S/check"`, which has no network. Set `TAG` to the tag, or leave it as it is while there is none, then, from the root of the checkout, write what these four share:

```bash
TAG=v0.0.0
cat >"$S/look.sh" <<'END'
D=$(mktemp -d "$S/look.XXXXXX")
. "$S/functions.sh"
trap 'rm -rf "$D"' EXIT
api() { curl -fsS --max-time 60 "https://api.github.com/repos/$1"; }
ask() { jq -er "($2) | select(. != null)" "$1" 2>/dev/null; }
END
git remote get-url origin | sed -E 's#^.*github\.com[:/]##; s#\.git$##' >"$S/repository"
```

## Checks

1. Look at the machine the checks run on: it is one the binaries are for, x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`, as `IO-195 §platform: The files of a release of the recs files` gives. Where this check is not found so, the checks that run a binary show nothing.

   ```bash
   "$S/check" <<'END'
   is 'the machine is x86-64 Linux' [ "$(uname -sm)" = 'Linux x86_64' ]
   glibc=$(getconf GNU_LIBC_VERSION)
   is 'its glibc is 2.39 or later' [ "$(printf '2.39\n%s\n' "${glibc#glibc }" | sort -V | head -n 1)" = 2.39 ]
   is 'it has libgcc_s.so.1' grep -q 'libgcc_s\.so\.1 (libc6,x86-64)' <(PATH=$PATH:/usr/sbin:/sbin ldconfig -p)
   END
   ```

2. List the files of the release: for the one platform it serves, linux-amd64, there is one binary of recs-db, one of the service, and one file of checksums, each under the name `IO-195 §program, §platform: The files of a release of the recs files` gives, and `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` says are shipped; there is nothing else.

   ```bash
   "$S/check" <<'END'
   is 'the files are the three' [ "$(ls -A "$S/release" | LC_ALL=C sort | tr '\n' ' ')" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]
   is 'each is a file' [ "$(find "$S/release" -mindepth 1 -type f | wc -l)" = 3 ]
   END
   ```

3. Read SHA256SUMS: each line is 64 lowercase hexadecimal digits, two spaces, the name of a binary and an LF, one line for each binary, as `IO-195 §checksum: The files of a release of the recs files` gives.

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

4. With no agent, download the three files to a folder, here by copying them, and validate the checksum of each binary by hand with `sha256sum --check`: it reads the file, and each binary is the one the release holds, as `UC-248 §var 3: Download the binaries of recs-db and the service` and `IO-195 §checksum: The files of a release of the recs files` say.

   ```bash
   "$S/check" <<'END'
   mkdir "$D/download"; cp "$S/release"/* "$D/download"; cd "$D/download"
   LC_ALL=C sha256sum --check --strict SHA256SUMS >"$D/out" 2>"$D/err"; status=$?
   is 'the exit status is 0' [ "$status" = 0 ]
   is 'recs-db is as the release holds it' holds "$D/out" 'recs-db-linux-amd64: OK'
   is 'the service is as the release holds it' holds "$D/out" 'recs-service-linux-amd64: OK'
   END
   ```

5. Do the same where the download of the service's binary was cut short: the checksum shows that this one did not arrive as the release holds it, and that recs-db did, so whoever downloads can tell which, as `UC-248 §3a: Download the binaries of recs-db and the service` and `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` say.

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

6. Put the downloaded binaries in a folder on the `PATH`, by their programs alone, `recs-db` and `recs-service`, as `IO-195 §program: The files of a release of the recs files` says of the machine a binary is downloaded to, and run each by that name, with no Erlang, no Relate and no network: the service starts, as `UC-251 §4, §1b1: Start the records service` says once both are downloaded; recs-db sends it a proposal, and the term accepted stands; and no more than the one download was needed to bring Relate, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says.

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

7. Read, in each binary and in each program and library they unpack, the version of glibc it asks for: none asks for one later than 2.39, so the binaries run on each machine `IO-195 §platform: The files of a release of the recs files` names, and not only on one whose glibc is as new as this machine's. The block prints each file that asks for a later one.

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

8. Run both binaries with the loader saying which libraries it loads: each library that a program or a library they unpack asks for is glibc's own, `libgcc_s.so.1`, or one they unpack themselves, as they run with nothing else installed, as `ADR-170 §Context: Write the records service in Elixir` says, on each machine `IO-195 §platform: The files of a release of the recs files` names, which has a glibc and `libgcc_s.so.1`. The block prints each other library asked for, and what asks for it.

   ```bash
   "$S/check" <<'END'
   new_library
   db_env=(LD_DEBUG=files LD_DEBUG_OUTPUT="$D/ld-db")
   start one LD_DEBUG=files LD_DEBUG_OUTPUT="$D/ld-service"
   is 'the service answers at its place' up
   is 'the proposal is made and accepted' accept_loan
   is 'a stop ends the service' stop
   # the loader names a program as it was started, some with no path: those are the binaries' own where they hold one of that name
   find "$H/$SHARE" -path "$H/$SHARE/stores" -prune -o -type f -printf '%f\n' | sort -u >"$D/unpacked"
   for one in db service; do
     cat "$D/ld-$one".* >"$D/all-$one"
     sed -nE 's/.*file=([^ ]+) \[[0-9]+\]; +(needed|dynamically loaded) by ([^ ]+) \[[0-9]+\].*/\1 \3/p' "$D/all-$one" |
       awk -v s="$S/" 'NR == FNR { own[$0]; next } index($2, s) == 1 || (index($2, "/") == 0 && $2 in own)' "$D/unpacked" - |
       sort -u >"$D/asked-$one"
     is "$one: what the VM asks for was read" grep -q '/beam\.smp$' "$D/asked-$one"
     is "$one: what a program named with no path asks for was read" grep -q ' erl_child_setup$' "$D/asked-$one"
     while read -r lib by; do
       case ${lib##*/} in
         ld-linux-x86-64.so.2 | libc.so.6 | libm.so.6 | libdl.so.2 | libpthread.so.0 | librt.so.1 | libresolv.so.2 | libutil.so.1 | libnss_*.so.2) continue ;;
         libgcc_s.so.1) continue ;;
       esac
       case $lib in "$S"/*) continue ;; esac
       if grep -F "calling init: $S/" "$D/all-$one" | grep -qF "/${lib##*/}"; then continue; fi
       echo "$one: $lib, by ${by#"$H/"}"
     done <"$D/asked-$one" >"$D/other-$one"
     cat "$D/other-$one"
     is "$one: it asks for no other library of the machine" empty "$D/other-$one"
   done
   END
   ```

9. Look in what the release's binary of the service unpacks for Relate's license and notices: both are there, so that whoever downloads the binary has them with it, as `ADR-209 §Consequences: Carry Relate inside the service's binary` says. The block prints the path and the opening of each license or notice that names Relate: read them, and find among them Relate's license, and its notices.

   ```bash
   "$S/check" <<'END'
   new_library
   start one
   is 'the service answers at its place' up
   is 'a stop ends it' stop
   find "$H/$SHARE" -path "$H/$SHARE/stores" -prune -o -type f \( -iname '*licen[sc]e*' -o -iname '*notice*' -o -ipath '*licen[sc]e*/*' \) -print0 |
     xargs -0 -r grep -liw relate >"$D/found"
   is 'a license or a notice names Relate' [ -s "$D/found" ]
   while read -r file; do echo "== ${file#"$H/"}"; head -n 25 "$file"; done <"$D/found"
   END
   ```

10. Look for the release's binaries among the files of this repository, in a checkout of the revision checked: neither is committed in it, by name or by content, since a harness's package holds the skills and no binary, as `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` says. This one runs outside `"$S/check"`, from the root of the checkout, and starts nothing; it is found so where both commands print nothing.

    ```bash
    git ls-files | grep -E '(^|/)(recs-db|recs-service)-linux-amd64$'
    git ls-tree -r HEAD | grep -F -e "$(git hash-object "$F/recs-db-linux-amd64")" -e "$(git hash-object "$F/recs-service-linux-amd64")"
    ```

11. Read the text that stands where the release offers the files: it says which machines linux-amd64 names, x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`, as `IO-195: The files of a release of the recs files` asks of the writer, and as its §platform gives them. While no release is published, read the text it is to be published with; where there is none, the check is not found so. Set `T` to a file that holds the text, run the block, and read the text too: the block sees that each word is there, not that the sentence is right.

    ```bash
    T=/path/of/the/text
    cp "$T" "$S/offer"
    "$S/check" <<'END'
    tr -d '`' <"$S/offer" | tr -s '[:space:]' ' ' >"$D/text"
    is 'it names the platform' holds "$D/text" 'linux-amd64'
    is 'it says x86-64 Linux' holds "$D/text" 'x86-64 Linux'
    is 'it says glibc 2.39 or later' holds "$D/text" 'glibc 2.39 or later'
    is 'it says libgcc_s.so.1' holds "$D/text" 'libgcc_s.so.1'
    END
    ```

12. Read README.md as a person with no agent who has none of this: it tells them where to download the files, how to validate the checksum of each binary, and how to put both in place by their programs alone, so that they can do by hand what `UC-248 §var 3: Download the binaries of recs-db and the service` says, with the files and names `IO-195 §program, §platform: The files of a release of the recs files` gives, from the release on GitHub `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` says. The block looks only in the parts of README.md, each under a heading of the second level, that name SHA256SUMS; where a line opens "NO:", read whether README.md says it in other words.

    ```bash
    "$S/check" <<'END'
    awk '/^## / { if (part ~ /SHA256SUMS/) printf "%s", part; part = "" } { part = part $0 "\n" } END { if (part ~ /SHA256SUMS/) printf "%s", part }' "$S/README.md" >"$D/part"
    is 'a part of it names the file of checksums' [ -s "$D/part" ]
    is 'it says where the release is' grep -qE 'github\.com/[^ ]+/releases' "$D/part"
    is 'it names the binary of recs-db' holds "$D/part" 'recs-db-linux-amd64'
    is 'it names the binary of the service' holds "$D/part" 'recs-service-linux-amd64'
    is 'it says how to validate the checksums' grep -qE 'sha256sum .*(--check|-c)' "$D/part"
    is 'it gives recs-db its name in place' grep -qP 'recs-db(?!-linux|[\w-])' "$D/part"
    is 'it gives the service its name in place' grep -qP 'recs-service(?!-linux|[\w-])' "$D/part"
    END
    ```

13. Do what README.md tells that person, and nothing it does not tell: in the block, write its commands in place of the marked line, leaving out those that download, for which the copies in `~/download` stand, and set `bin` to the folder it puts the binaries in. A download brings no permission to execute, so the copies have none. The checksums are validated, and both binaries then run by their programs alone, as `UC-248 §var 3: Download the binaries of recs-db and the service` and `IO-195 §program: The files of a release of the recs files` say. Where check 12 is not found so, there is nothing to do here, and this check is not found so either.

    ```bash
    "$S/check" <<'END'
    new_library
    export HOME=$H LC_ALL=C
    mkdir "$H/download"; install -m 644 "$S/release"/* "$H/download"; cd "$H/download"
    bin=$H/the/folder/README.md/names
    {
      : the commands of README.md, in place of this line
    } >"$D/out" 2>&1
    is 'recs-db was validated' holds "$D/out" 'recs-db-linux-amd64: OK'
    is 'the service was validated' holds "$D/out" 'recs-service-linux-amd64: OK'
    run_path=$bin:/usr/bin:/bin; db_file=recs-db; service_file=recs-service
    start one
    is 'the service answers at its place' up
    is 'the proposal is made and accepted' accept_loan
    is 'the term stands' loan_stands
    is 'a stop ends the service' stop
    END
    ```

14. Look at each address of a release that README.md and the skills give: it is the address of a release of this repository, the one whose pushed tag has GitHub make the release, as `ADR-210 §Decision: Have GitHub build and make each release when its tag is pushed` says, so that what is offered is what the release holds, as `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` and `ADR-211 §Consequences: Publish each harness's package only once its release is made` say. Run it from the root of the checkout. The block prints each address that is another's.

    ```bash
    S="$S" bash <<'END'
    . "$S/look.sh"
    repository=$(cat "$S/repository")
    is 'this repository is on GitHub' grep -qxE '[^/ ]+/[^/ ]+' "$S/repository"
    grep -oE 'github\.com/[^/ ]+/[^/ ]+/releases' README.md >"$D/readme"
    is 'README.md gives the address of a release' [ -s "$D/readme" ]
    is 'the skills are there to read' [ -d skills ]
    grep -rohE 'github\.com/[^/ ]+/[^/ ]+/releases' README.md skills | sort -u >"$D/all"
    grep -vxF "github.com/$repository/releases" "$D/all" >"$D/other"
    cat "$D/other"
    is 'each address is of this repository' [ -s "$D/all" -a ! -s "$D/other" ]
    END
    ```

15. Once the record keeper has pushed a tag, download the files of its release from GitHub as anyone can, with no sign-in: the release is there, with the three files `IO-195 §program, §platform, §checksum: The files of a release of the recs files` gives and no other, and each binary has its checksum, as `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` and `ADR-210 §Decision: Have GitHub build and make each release when its tag is pushed` say. Then set `F` to the folder the block prints, make the set-up again with it, and run checks 2 to 9 and 13 on what was downloaded, and check 11 with `T` as the text of the release, which the block prints too.

    ```bash
    S="$S" TAG="$TAG" bash <<'END'
    . "$S/look.sh"
    api "$(cat "$S/repository")/releases/tags/$TAG" >"$D/release"
    is "the release of $TAG is made" [ "$(ask "$D/release" .tag_name)" = "$TAG" ]
    ask "$D/release" '.assets[].name' | LC_ALL=C sort >"$D/names"
    is 'its files are the three' [ "$(tr '\n' ' ' <"$D/names")" = 'SHA256SUMS recs-db-linux-amd64 recs-service-linux-amd64 ' ]
    down=$(mktemp -d /tmp/release.XXXXXX)
    ask "$D/release" '.assets[].browser_download_url' >"$D/urls"
    while read -r url; do
      ( cd "$down" && curl -fsSL --max-time 600 -O "$url" )
    done <"$D/urls"
    is 'three files were downloaded' [ "$(ls -A "$down" | wc -l)" = 3 ]
    ( cd "$down" && LC_ALL=C sha256sum --check --strict SHA256SUMS ) >"$D/out" 2>"$D/err"; status=$?
    is 'the checksums are read, and hold' [ "$status" = 0 ]
    is 'recs-db is as the release holds it' holds "$D/out" 'recs-db-linux-amd64: OK'
    is 'the service is as the release holds it' holds "$D/out" 'recs-service-linux-amd64: OK'
    ask "$D/release" .body >"$S/release-text"
    echo "F=$down"
    echo "T=$S/release-text"
    END
    ```

    The set-up made again has a new `S`: keep the old one until check 11 has read `T`, and delete the folder `F` names once these checks are run.

16. Once the record keeper has pushed a tag, look at how its release was made: GitHub's run for the pushed tag ran on the commit the tag marks and made the release, and every file was put there by that run and none by hand, as `ADR-210 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` says.

    ```bash
    S="$S" TAG="$TAG" bash <<'END'
    . "$S/look.sh"
    repository=$(cat "$S/repository")
    api "$repository/releases/tags/$TAG" >"$D/release"
    api "$repository/commits/$TAG" >"$D/commit"
    api "$repository/actions/workflows/package.yml/runs?event=push&branch=$TAG&per_page=1" >"$D/runs"
    marked=$(ask "$D/commit" .sha)
    made=$(ask "$D/release" .published_at)
    began=$(ask "$D/runs" '.workflow_runs[0].created_at')
    closed=$(ask "$D/runs" '.workflow_runs[0].updated_at')
    is 'the tag marks a commit' [ -n "$marked" ]
    is 'the pushed tag had GitHub run' [ -n "$began" ]
    is 'the run was on the commit the tag marks' [ -n "$marked" -a "$(ask "$D/runs" '.workflow_runs[0].head_sha')" = "$marked" ]
    is 'the release was made while it ran' [ -n "$made" -a -n "$began" -a ! "$made" \< "$began" -a ! "$made" \> "$closed" ]
    is 'the release was made by the run' [ "$(ask "$D/release" .author.login)" = 'github-actions[bot]' ]
    is 'each file was put there by the run' [ "$(ask "$D/release" '[.assets[].uploader.login] | unique | join(" ")')" = 'github-actions[bot]' ]
    END
    ```

17. Once the record keeper has pushed a tag, look at each harness's package: nothing that publishes one began before the release was made, so skills that offer the download are not out before the binaries, as `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made` says; and each package holds the skills and no binary, as `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub` says. Set `PACKAGES` to the repository of every harness's package, each as owner/name, with a space between: the record keeper gives them, as no record does. Read the name of the job the block prints: it is the one that made the release, and publishes no package.

    ```bash
    PACKAGES=
    S="$S" TAG="$TAG" PACKAGES="$PACKAGES" bash <<'END'
    . "$S/look.sh"
    repository=$(cat "$S/repository")
    api "$repository/releases/tags/$TAG" >"$D/release"
    api "$repository/actions/workflows/package.yml/runs?event=push&branch=$TAG&per_page=1" >"$D/runs"
    run=$(ask "$D/runs" '.workflow_runs[0].id')
    made=$(ask "$D/release" .published_at)
    is "the release of $TAG is made" [ -n "$made" ]
    api "$repository/actions/runs/${run:-none}/jobs?per_page=100" >"$D/jobs"
    ask "$D/jobs" '.jobs[] | select(.conclusion != "skipped" and .started_at != null) | "\(.started_at) \(.name)"' >"$D/began"
    is 'more than the job that made the release ran' [ "$(wc -l <"$D/began")" -gt 1 ]
    early=0
    while read -r at name; do
      if [ -z "$made" ] || [ "$at" \< "$made" ]; then echo "began before the release was made: $name, at $at"; early=$((early + 1)); fi
    done <"$D/began"
    is 'one job alone began before the release was made, the one that made it' [ "$early" = 1 ]
    is 'the packages to look at are given' [ -n "$PACKAGES" ]
    for package in $PACKAGES; do
      api "$package/git/trees/HEAD?recursive=1" >"$D/tree"
      ask "$D/tree" '.tree[] | select(.type == "blob") | .path' >"$D/paths"
      is "$package: every file was listed" [ "$(jq -r .truncated "$D/tree" 2>/dev/null)" = false ]
      is "$package: it holds the skills" grep -qE '(^|/)skills/.*SKILL\.md$' "$D/paths"
      is "$package: it holds no binary" [ -s "$D/paths" -a -z "$(grep -E '(^|/)recs-(db|service)(-linux-amd64)?$' "$D/paths")" ]
    done
    END
    ```
