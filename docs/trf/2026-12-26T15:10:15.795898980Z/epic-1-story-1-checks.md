# User story 1 of epic 1: a pushed tag has GitHub make its release once, with the prerelease setting its tag asks for

These checks are run beside those of `../2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md`, which hold here too, and look only at what `ADR-212: Have GitHub build and make each release when its tag is pushed` adds. Nothing is tagged on GitHub, pushed to it, released, started or uploaded by them: the workflow is followed here, with the stand-ins of that file. What only a pushed tag shows is in `epic-1-checks.md`.

## Set-up

Run this once with bash, from the root of a checkout of the revision checked. It runs the set-up of that file three times, each with a tag of its own, and needs what that file says it needs. Keep the three paths it prints: `Q` is made with a tag that has no "-", `P` and `N` each with one that has.

```bash
set_up() {
  awk '/^```bash$/ { on = 1; next } on && /^```$/ { exit } on' docs/trf/2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md |
    sed "1s/.*/TAG=$1/" | bash | tail -n 1
}
Q=$(set_up v0.0.0); P=$(set_up v1.1.0-beta); N=$(set_up v1.1.0-1)
for one in "$Q" "$P" "$N"; do
  cat >>"$one/functions.sh" <<'END'
setting() {
  awk '
    $1 == "api" { within = 0 }
    $1 == "release" { within = $2 == "create" || $2 == "edit"; if (within) asked = 1 }
    within { for (i = 1; i <= NF; i++)
      if ($i == "--prerelease" || $i ~ /^-d?pd?$/) on = 1
      else if ($i ~ /^(--prerelease|-p)=/) on = $i ~ /=(1|t|T|true|TRUE|True)$/ }
    END { print !asked ? "not asked for" : on ? "on" : "off" }' "$R/gh" 2>/dev/null
}
forget_the_run() { rm -f "$R/gh" "$R/built" "$R/ends" "$R/read" "$R/out"; }
files_now() { ( cd "$R/files" 2>/dev/null && sha256sum -- * ); }
run_failed() { grep -qE '^[^ ]+ failed ' "$R/ends" && not grep -q '^the run goes on' "$R/out"; }
says_already_there() { grep -vE '^(=|the step failed: )' "$R/out" | grep -iw release | grep -qiE 'already|exists'; }
END
done
printf '%s\n' "Q=$Q" "P=$P" "N=$N"
```

Set `Q`, `P` and `N` first in each shell the blocks are run in. What that file says of taking a block, of the lines "yes:" and "NO:", of the lines set in by four spaces, of what the stand-in answers and of an expression these checks do not read holds here too. Where the job holds a tag to a version written in the repository and refuses one of the three for it, the check could not be made: report it as failing, with what the job said.

Once every check is run, delete the three folders: `rm -rf "$Q" "$P" "$N"`.

## Checks

1. Run the job `release` as a pushed tag that has a "-" starts it, once with v1.1.0-beta and once with v1.1.0-1: the release of the tag is made, with its prerelease setting on, as `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` says.

   ```bash
   for one in "$P" "$N"; do
     "$one/check" <<'END'
   job one push "$TAG"
   is "$TAG: the job ends well" [ "$status" = 0 ]
   is "$TAG: its release is made" made
   echo "the prerelease setting: $(setting)"
   is "$TAG: the prerelease setting is on" [ "$(setting)" = on ]
   END
   done
   ```

2. Run the job `release` as a pushed tag that has no "-" starts it: the release of the tag is made, with its prerelease setting off, as `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` says.

   ```bash
   "$Q/check" <<'END'
   job one push "$TAG"
   is "$TAG: the job ends well" [ "$status" = 0 ]
   is "$TAG: its release is made" made
   echo "the prerelease setting: $(setting)"
   is "$TAG: the prerelease setting is off" [ "$(setting)" = off ]
   END
   ```

3. Follow a run started by a pushed tag, which makes its release, then move the tag to a later commit and follow the run it starts when it is pushed again, once with a tag that has no "-" and once with one that has: the second run fails and says that the release is already there, before anything is built; the release and its files stay as they were made; and no harness's package is published, as `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` says. Where the line on what the run says opens "NO:", read what the run printed: it may say so in other words.

   ```bash
   for one in "$Q" "$P"; do
     "$one/check" <<'END'
   trap 'git -C "$Q/origin.git" tag -f "$TAG" "$MARKED" >/dev/null' EXIT
   whole_run one push "$TAG"
   is "$TAG: the first push makes the release" made
   is "$TAG: its files are the three" the_three
   files_now >"$D/before"
   forget_the_run
   git -C "$Q/origin.git" tag -f "$TAG" main >/dev/null
   is "$TAG: the tag marks another commit now" [ "$(git -C "$Q/origin.git" rev-parse "$TAG^{commit}")" != "$MARKED" ]
   echo 'pushed again:'
   whole_run one push "$TAG"
   files_now >"$D/after"
   is "$TAG, again: the run fails" run_failed
   is "$TAG, again: it says that the release is already there" says_already_there
   is "$TAG, again: the command that makes the files is not run" [ -s "$R/read" -a ! -e "$R/built" ]
   is "$TAG, again: the files of the release are as they were" [ -s "$D/before" -a "$(cat "$D/before")" = "$(cat "$D/after")" ]
   is "$TAG, again: nothing asks to change the release or take it away" [ -s "$R/gh" -a -z "$(grep -E '^release (upload|edit|delete)|^api .*(-X|--method|-f|-F|--field|--raw-field|--input)' "$R/gh" | grep -vE '(-X|--method)[ =]?GET')" ]
   is "$TAG, again: no package is published" none_published
   END
   done
   ```

4. Follow a run started by a pushed tag whose build fails, then the run the same tag starts when it is pushed again and the build does not fail: the first makes no release, so the second makes it, and publishes every harness's package, as `ADR-212 §Consequences: Have GitHub build and make each release when its tag is pushed` says of a run that fails before it makes the release.

   ```bash
   "$Q/check" <<'END'
   export FAILS=build
   whole_run one push "$TAG"
   is 'the first run fails' run_failed
   is 'it makes no release' [ -s "$R/built" -a ! -e "$R/made" ]
   forget_the_run
   export FAILS=
   echo 'pushed again:'
   whole_run one push "$TAG"
   is 'pushed again: the release is made' made
   is 'pushed again: its files are the three' the_three
   is 'pushed again: the packages are published' packages_published
   END
   ```

5. Read CONTRIBUTING.md, under Releasing, as the record keeper about to release: it tells them that a tag with a "-", such as v1.1.0-beta, has its release made with GitHub's prerelease setting on, and so never shown as the latest; and that pushing a tag again once it has its release fails and changes and publishes nothing, so that a fix goes out under a new tag, as `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` says. The block prints that part, or says that there is none; reading it is the check, and the lines "yes:" show only that the words are there.

   ```bash
   "$Q/check" <<'END'
   awk '/^ *```/ { fence = !fence } !fence && /^#+ / { match($0, /^#+/); if (on && RLENGTH <= deep) on = 0; if (!on && /Releasing/) { on = 1; deep = RLENGTH } } on' "$Q/source/CONTRIBUTING.md" >"$D/part"
   cat "$D/part"
   tr -s '[:space:]' ' ' <"$D/part" >"$D/text"
   is 'there is a part on releasing' [ "$(wc -l <"$D/part")" -gt 1 ]
   is 'it speaks of the prerelease setting' grep -qiE 'pre-?release' "$D/text"
   is 'it speaks of a tag with a "-"' grep -qE '[`"'"'"']-[`"'"'"']|v[0-9]+\.[0-9]+\.[0-9]+-[0-9a-z]|hyphen|dash' "$D/text"
   is 'it speaks of a tag whose release is there' grep -qiE 'already|again|exists' "$D/text"
   is 'it speaks of a new tag' grep -qiE '(new|another|next) (tag|version)' "$D/text"
   END
   ```

## Set-up of checks 6 to 8

Run this once with bash after the set-up above, with `Q` set, from the root of the same checkout, and keep the path it prints. `M` is one more folder, made by the set-up of that file with the tag of `Q`, where the stand-in of the build can move the tag once the files are made, the stand-in for `gh` can leave the question whether a tag has its release unanswered, and the jobs that follow the release can be run again with the event of the first run.

```bash
M=$(awk '/^```bash$/ { on = 1; next } on && /^```$/ { exit } on' docs/trf/2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md |
  sed -e "1s/.*/TAG=$(cat "$Q/tag")/" \
    -e '/^sha256sum recs-db-linux-amd64 /a if [ -s "$STAND_IN/while-building" ]; then . "$STAND_IN/while-building"; fi' |
  bash | tail -n 1)
cp "$Q/functions.sh" "$M/functions.sh"
cat >>"$M/functions.sh" <<'END'
mark_with() {
  if [ "$1" = -a ]; then
    git -C "$Q/origin.git" -c user.name=Ola -c user.email=ola@example.org tag -f -a -m "$TAG" "$TAG" "$2" >/dev/null
  else
    git -C "$Q/origin.git" tag -f "$TAG" "$2" >/dev/null
  fi
}
moves_while_building() {
  mkdir -p "$D/$1"
  { declare -f mark_with; printf 'Q=%q TAG=%q\nmark_with "%s" main\n' "$Q" "$TAG" "$2"; } >"$D/$1/while-building"
}
marks_now() { git -C "$Q/origin.git" rev-parse "$TAG^{commit}"; }
own_words() { grep -vE '^(=|the step failed: |the stand-in |stand-in: |gh: |error connecting |check your internet )' "$R/out" | tr -s '[:space:]' ' '; }
says_moved() { own_words | grep -iw tag | grep -qiE "moved|no longer|(an)?other commit|different commit|changed|not the commit|now (marks|points)"; }
says_it_could_not_tell() { own_words | grep -iw release | grep -qiE "could ?n[o']t|can ?not|can't|unable|whether|did ?n[o']t|not known|unknown|no answer"; }
asked_for_no_release() { [ -s "$R/gh" ] && [ -z "$(grep -E '^release (create|upload|edit)|^api .*(-X|--method|-f|-F|--field|--raw-field|--input)' "$R/gh" | grep -vE '(-X|--method)[ =]?GET')" ]; }
run_again() {
  R=$D/$1; mkdir -p "$R"
  STAND_IN=$R FIRST=$2 /usr/bin/python3 -I "$Q/again.py" again push "$TAG" >"$R/out" 2>&1
  sed 's/^/    /' "$R/out"
  is 'the job was followed, and the stand-in knew what it was asked' [ -s "$R/read" -a -z "$(grep 'the stand-in for gh does not know' "$R/out")" ]
}
END

mv "$M/stand-in/gh" "$M/gh-that-answers"
cat >"$M/stand-in/gh" <<'END'
#!/usr/bin/bash
case "$FAILS $1 $2" in
  "unanswered "*" api "* | "unanswered "*" release view" | "unanswered "*" release list")
    echo "$*" >>"$STAND_IN/gh"
    case "$FAILS" in
      *503) echo 'gh: HTTP 503' >&2 ;;
      *403) echo '{"message": "API rate limit exceeded", "status": "403"}'; echo 'gh: API rate limit exceeded (HTTP 403)' >&2 ;;
      *) printf '%s\n' 'error connecting to api.github.com' 'check your internet connection or https://githubstatus.com' >&2 ;;
    esac
    exit 1 ;;
esac
exec "$(dirname "$0")/../gh-that-answers" "$@"
END
chmod 755 "$M/stand-in/gh"

sed 's/"sha": git(/"sha": os.environ.get("FIRST") or git(/' "$M/workflow.py" >"$M/again.py"
cat >>"$M/again.py" <<'END'
if command == "again":
    for name in after(rest[0], "success"):
        if name == "release":
            continue
        if re.search(r"\bneeds\s*(\.|\[)[^}]*\boutputs\b", yaml.safe_dump(jobs[name], width=10 ** 6)):
            raise SystemExit("an expression these checks do not read: what a job before it hands on to " + name)
        for matrix in matrices(jobs[name]):
            print("= the job %s starts again %s" % (name, " ".join(map(text, matrix.values()))), flush=True)
            c = contexts(*rest)
            c["needs"] = {n: {"result": "success", "outputs": {}} for n in needs(name)}
            c["matrix"] = matrix
            well, published = steps(name, c, rest[1])
            with open(os.environ["STAND_IN"] + "/ends", "a") as told:
                told.write("%s %s %s\n" % (name, "well" if well else "failed", "published" if published else "nothing"))
    with open(os.environ["STAND_IN"] + "/read", "w") as told:
        told.write("the jobs were followed to their end\n")
END
grep -q 'get("FIRST") or git(' "$M/again.py" &&
  git -C "$M/origin.git" show main:packaging/build-release.sh | grep -q while-building ||
  echo 'NO: the set-up of checks 6 to 8 could not be made'
echo "M=$M"
```

Set `M` too in each shell the blocks below are run in, and delete that folder with the others once every check is run: `rm -rf "$M"`. Where it prints a line that opens "NO:", report checks 6 to 8 as failing.

6. Follow a run started by a pushed tag that does not move: its release is made. Then follow one whose tag is moved to a later commit, and pushed again, while its files are made: it fails and says that the tag moved, asks for no release and publishes no package, since its files are of a commit the tag no longer marks. Then follow the run of the second push: it makes the release from what the tag marks now, and publishes the packages. This is what `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` and `ADR-211 §Decision: Publish each harness's package only once its release is made` say. The block does it with a tag made with `git tag`, then with one made with `git tag -a`. Where the line on what the run says opens "NO:", read what the run printed: it may say so in other words.

   ```bash
   "$M/check" <<'END'
   trap 'mark_with "" "$FIRST"' EXIT
   FIRST=$MARKED
   for how in '' -a; do
     made_with="git tag${how:+ $how}"
     MARKED=$FIRST
     mark_with "$how" "$FIRST"
     whole_run "still$how" push "$TAG"
     is "$made_with, not moved: the release is made" made
     is "$made_with, not moved: the binaries are built from what the tag marks" from_the_tag
     is "$made_with, not moved: the packages are published" packages_published
     moves_while_building "moved$how" "$how"
     whole_run "moved$how" push "$TAG"
     is "$made_with, moved: the files were begun" [ -s "$R/built" ]
     is "$made_with, moved: the tag marks another commit now" [ -n "$(marks_now)" -a "$(marks_now)" != "$FIRST" ]
     is "$made_with, moved: the run fails" run_failed
     is "$made_with, moved: it says that the tag moved" says_moved
     is "$made_with, moved: it asks for no release" asked_for_no_release
     is "$made_with, moved: no release is made" [ -s "$R/read" -a ! -e "$R/made" -a ! -e "$R/files" ]
     is "$made_with, moved: no package is published" none_published
     MARKED=$(marks_now)
     echo 'the run of the second push:'
     whole_run "again$how" push "$TAG"
     is "$made_with, pushed again: the release is made" made
     is "$made_with, pushed again: its files are the three" the_three
     is "$made_with, pushed again: the binaries are built from what the tag marks now" [ "$MARKED" != "$FIRST" -a -n "$(from_the_tag && echo so)" ]
     is "$made_with, pushed again: the packages are published" packages_published
   done
   END
   ```

7. Follow a run started by a pushed tag where GitHub does not answer whether the tag has its release, once for each of three ways it fails to: it answers HTTP 503, it answers HTTP 403, and there is no connection. Its job `release`, and so the run, fails before anything is built, says that it could not tell, makes no release and publishes no package, as `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` says: where any of it fails, the run fails and says what failed, and a tag that has its release is refused, which cannot be known here. Only that question goes unanswered: a release asked for all the same would be made. Where the line on what the run says opens "NO:", read what the run printed: it may say so in other words.

   ```bash
   "$M/check" <<'END'
   for why in 503 403 connection; do
     export FAILS="unanswered $why"
     whole_run "$why" push "$TAG"
     is "$why: the run asked whether the tag has its release" grep -qE '^(api .*releases|release (view|list))' "$R/gh"
     is "$why: the job release fails" grep -q "^release failed" "$R/ends"
     is "$why: it says that it could not tell" says_it_could_not_tell
     is "$why: the command that makes the files is not run" [ -s "$R/read" -a ! -e "$R/built" ]
     is "$why: it asks for no release" asked_for_no_release
     is "$why: no release is made" [ -s "$R/read" -a ! -e "$R/made" -a ! -e "$R/files" ]
     is "$why: no package is published" none_published
   done
   END
   ```

8. Follow a run started by a pushed tag, which makes its release, then move the tag to a later commit and run its job `package` again, as is done where that job failed. GitHub runs it with the event of the first run, so `github.sha` is still the commit the release was made from. The job takes the skills, in its folder `source`, from that commit and not from what the tag marks now, since the release stays as it was made, as `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` says, and the packages of a tag are published with its release, as `ADR-211 §Decision: Publish each harness's package only once its release is made` says. The block prints the commit in that folder, once for each time the job runs. Then read the job's steps: the skills are taken from that folder. This looks at no run started by hand.

   ```bash
   "$M/check" <<'END'
   trap 'mark_with "" "$MARKED"' EXIT
   whole_run one push "$TAG"
   is 'the release is made' made
   is 'it is made from what the tag marked' from_the_tag
   mark_with "" main
   is 'the tag marks another commit now' [ -n "$(marks_now)" -a "$(marks_now)" != "$MARKED" ]
   has_release two
   echo 'the job package, run again:'
   run_again two "$MARKED"
   for folder in "$R"/package-*/work/source; do
     git -C "$folder" rev-parse HEAD
   done >"$D/from" 2>/dev/null
   cat "$D/from"
   is 'the job took the skills again' [ -s "$D/from" ]
   is 'each time from the commit the release was made from' [ -s "$D/from" -a -z "$(grep -vxF "$MARKED" "$D/from")" ]
   END
   ```
