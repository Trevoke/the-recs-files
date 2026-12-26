# Epic 1: the release of a pushed tag has the prerelease setting its tag asks for, and the latest is never one with a "-"

These checks are run beside those of `../2026-12-26T14:19:29.410978807Z/epic-1-checks.md`, which hold here too, and look only at what `ADR-212: Have GitHub build and make each release when its tag is pushed` adds and only a pushed tag shows. They look at what GitHub answers to anyone, with no sign-in; they only read, and nothing in them tags, pushes, releases, starts a run or uploads. What the workflow does with a tag, pushed once or again, is in `epic-1-story-1-checks.md`.

## Set-up

Run the set-up of that file, and keep its `S`: these checks use its `look.sh` and `repository`. They need curl and jq. What it says of the lines "yes:" and "NO:" and of clearing up holds here too. Then set `S`, and the two tags, in each shell the blocks are run in: `BETA`, a tag with a "-" that the record keeper pushed and whose release is made, and `PLAIN`, one with no "-". Leave one as it is while there is none: until then each check that needs it prints "NO:", and is reported as failing, with what it needed, a tag of that kind whose release is made.

```bash
BETA=v0.0.0-none
PLAIN=v0.0.0
```

## Checks

1. Once the record keeper has pushed a tag that has a "-", look at its release on GitHub: its prerelease setting is on, as `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` says.

   ```bash
   S="$S" BETA="$BETA" bash <<'END'
   . "$S/look.sh"
   is "$BETA has a \"-\"" grep -q -- - <<<"$BETA"
   api "$(cat "$S/repository")/releases/tags/$BETA" >"$D/release"
   is "the release of $BETA is made" [ "$(ask "$D/release" .tag_name)" = "$BETA" ]
   is 'its prerelease setting is on' [ "$(ask "$D/release" .prerelease)" = true ]
   END
   ```

2. Once the record keeper has pushed a tag that has no "-", look at its release on GitHub: its prerelease setting is off, as `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` says.

   ```bash
   S="$S" PLAIN="$PLAIN" bash <<'END'
   . "$S/look.sh"
   is "$PLAIN has no \"-\"" [ -n "$PLAIN" -a -z "$(grep -- - <<<"$PLAIN")" ]
   api "$(cat "$S/repository")/releases/tags/$PLAIN" >"$D/release"
   is "the release of $PLAIN is made" [ "$(ask "$D/release" .tag_name)" = "$PLAIN" ]
   is 'its prerelease setting is off' [ "$(ask "$D/release" .prerelease)" = false ]
   END
   ```

3. Once the release of a tag that has a "-" is made, ask GitHub for the latest release, and open the address that leads to it: neither gives that release, nor any whose tag has a "-"; and where no release is made whose tag has none, GitHub has no latest release to show, as `ADR-212 §Consequences: Have GitHub build and make each release when its tag is pushed` says. The block prints what GitHub gives as the latest.

   ```bash
   S="$S" BETA="$BETA" bash <<'END'
   . "$S/look.sh"
   repository=$(cat "$S/repository")
   api "$repository/releases/tags/$BETA" >"$D/release"
   there=$(ask "$D/release" .tag_name)
   is "the release of $BETA is made" [ -n "$there" -a "$there" = "$BETA" ]
   code=$(curl -sS --max-time 60 -o "$D/latest" -w '%{http_code}' "https://api.github.com/repos/$repository/releases/latest")
   latest=$(ask "$D/latest" .tag_name)
   leads=$(curl -sS --max-time 60 -o "$D/page" -w '%{http_code} %{redirect_url}' "https://github.com/$repository/releases/latest")
   echo "the latest: ${latest:-none}, answer $code; the address leads to: $leads"
   without() { [ -n "$1" ] && [ -z "$(grep -- - <<<"$1")" ]; }
   if [ "$code" = 404 ]; then
     api "$repository/releases?per_page=100" >"$D/all"
     is 'GitHub has no latest release, and none is made whose tag has no "-"' [ -n "$there" -a "$(ask "$D/all" '[.[] | select(.draft | not) | .tag_name | select(contains("-") | not)] | length')" = 0 ]
     is 'the address leads to no one release' [ -n "$there" -a "$leads" = "302 https://github.com/$repository/releases" ]
   else
     is 'the latest is a release whose tag has no "-"' [ -n "$there" -a "$code" = 200 -a -n "$(without "$latest" && echo so)" ]
     is 'the address leads to that release, whose tag has no "-"' [ -n "$there" -a -n "$(without "$latest" && echo so)" -a "$leads" = "302 https://github.com/$repository/releases/tag/$latest" ]
   fi
   END
   ```
