---
carried-out: 6d1f506dbe85112517c6b0f9d6c7e752d83f615f
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-kickstart-story-3, on the branch trf-2026-12-26-kickstart-story-3, in one shell, once the task before this one is carried out and reviewed. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. No tag is made in this repository, and nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. The commands are

       plan=docs/trf/2026-12-26T16:04:07.290241907Z/epic-2-story-3-task-5.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the workflow as it is, for `BR-268: The agent downloads the binaries of the release its skills are of` and `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 9 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       /usr/bin/python3 -I - "$P/step" >$P/place <<'PY'
       import sys, yaml
       steps = yaml.safe_load(open('.github/workflows/package.yml', encoding='utf-8'))['jobs']['release']['steps']
       names = [s.get('name') or s['uses'] for s in steps]
       mine = 'Validate that the skills name this tag'
       if mine in names:
           at = names.index(mine)
           open(sys.argv[1], 'w', encoding='utf-8').write(steps[at]['run'])
           print(names[at - 1].split('@')[0], '|', names[at + 1])
       PY
       say "$(cat $P/place)" 'actions/checkout | Build Erlang' 'the skills are looked at once they are there, and before anything is built'
       file=skills/recs-kickstart/references/the-binaries.md
       try() { # what stands after tag=, the tag pushed
         rm -rf $P/marked; mkdir -p $P/marked/${file%/*}
         sed "s/^\( *tag=\).*/\1$1/" $file >$P/marked/$file
         [ -e $P/step ] || { echo 'no such step'; return 9; }
         (cd $P/marked && TAG=$2 bash --noprofile --norc -eo pipefail $P/step 2>&1)
       }
       said=$(try v1.1.0-beta v1.1.0-beta); say "$? $said" '0 ' 'the tag the skills name goes on'
       said=$(try v1.0.0-beta v1.1.0-beta); say $? 1 'another tag is refused'
       say "$(echo "$said" | /usr/bin/grep -c '^::error::.*v1\.0\.0-beta.*v1\.1\.0-beta')" 1 'and both tags are said'
       said=$(try '' v1.1.0-beta); say $? 1 'no tag is refused'
       say "$(echo "$said" | /usr/bin/grep -c '^::error::.*no tag.*v1\.1\.0-beta')" 1 'and that is said'
       said=$(try v1.1.0-beta v1.1.0); say $? 1 'a tag that only begins as the other is refused'
       releasing=$(sed -n '/^## Releasing/,$p' CONTRIBUTING.md | tr '\n' ' ')
       say "$(echo "$releasing" | /usr/bin/grep -cF 'Before you make a tag, write it after `tag=` in `skills/recs-kickstart/references/the-binaries.md`')" 1 'Releasing says when the tag is written'
       say "$(echo "$releasing" | /usr/bin/grep -cF 'names another tag there, or none, the run fails before anything is built')" 1 'and what comes of another'

2. The step of the job `release`, after the checkout, which gives it the skills, and before the build; and CONTRIBUTING.md, under Releasing. For `BR-268: The agent downloads the binaries of the release its skills are of`, `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` and `ADR-135 §Decision: Write the skill text once, in words no harness owns`. From inferences 402 and 405. Run `block 2 | bash`; then `bash $P/checks.sh` says "so" 9 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       cat >$P/swap.py <<'PY'
       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       PY
       cat >$P/edit.py <<'PY'
       from swap import swap
       swap('.github/workflows/package.yml', [
           ("""          persist-credentials: false
             - name: Build Erlang
       """, """          persist-credentials: false
             # BR-268: The agent downloads the binaries of the release its skills are of
             - name: Validate that the skills name this tag
               run: |
                 file=skills/recs-kickstart/references/the-binaries.md
                 names=$(sed -n 's/^ *tag=//p' "$file")
                 [ "$names" = "$TAG" ] || {
                   echo "::error::$file names ${names:-no tag} after tag=, and the tag pushed is $TAG, so no release is made"
                   exit 1
                 }
             - name: Build Erlang
       """),
       ])
       swap('CONTRIBUTING.md', [
           ("""## Releasing

       """, """## Releasing

       Before you make a tag, write it after `tag=` in
       `skills/recs-kickstart/references/the-binaries.md`, as `tag=v1.1.0-beta`, and
       commit that: the agent downloads the binaries of the release named there, and
       each package carries the line as it is. The tag marks that commit, or a later
       one. It stays there until the next tag is written.

       Where what the tag marks names another tag there, or none, the run fails before
       anything is built, and no release is made: write the tag, commit it, and push the
       tag anew.

       """),
       ])
       PY
       python3 $P/edit.py

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       547cc909e4601f7b5e59a57b85b4cddf0566031fdc7b25e999449d567f03d85d  .github/workflows/package.yml
       eab51924c721fe64d6a545cd06245fda2badab22c2ec8bf941bf29863e3fd2d7  CONTRIBUTING.md

4. The checks of the workflow, those of epic-1-story-1-checks.md of docs/trf/2026-12-26T14:19:29.410978807Z/ and of docs/trf/2026-12-26T15:10:15.795898980Z/, as they stand, for `ADR-212: Have GitHub build and make each release when its tag is pushed` and `ADR-211 §Decision: Publish each harness's package only once its release is made`: `block 4 >$P/story.sh; bash $P/story.sh` prints one line for each of the 18, none of which counts a "NO:" or no "yes:"; then the number of times the new step was come to and not run there, since those checks run only the steps that ask GitHub or git something. It works in a copy in $P, with the stand-ins those files make, and no network.

       first=docs/trf/2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md
       second=docs/trf/2026-12-26T15:10:15.795898980Z/epic-1-story-1-checks.md
       git clone -q . $P/copy && cp .github/workflows/package.yml $P/copy/.github/workflows/ && cp CONTRIBUTING.md $P/copy/ && cd $P/copy || exit 1
       git -c user.name=Ola -c user.email=ola@example.org commit -qam try
       fence() { awk -v n="$2" '/^ *```bash$/ { on = ++k == n; next } /^ *```$/ { on = 0 } on' $1 | sed 's/^   //'; }
       plain() { awk -v n="$2" '/^```bash$/ { on = ++k == n; next } /^```$/ { on = 0 } on' $1; }
       count() { bash $1 >$1.out 2>&1; echo "$2: $(/usr/bin/grep -c '^yes:' $1.out) yes, $(/usr/bin/grep -c '^NO:' $1.out) NO"; }
       export Q P0=$P
       Q=$(plain $first 1 | bash | tail -n 1)
       one=$Q
       for n in $(seq 1 10); do fence $first $((n + 1)) >$P0/first-$n; count $P0/first-$n "first, $n"; done
       eval "$(plain $second 1 | bash | /usr/bin/grep -E '^[QPN]=')"; export Q P N
       M=$(plain $second 2 | bash | sed -n 's/^M=//p'); export M
       sed -n '/^## Checks/,$p' $second >$P0/second.md
       k=0
       for n in 1 2 3 4 5 skip 6 7 8; do k=$((k + 1)); [ $n = skip ] && continue; fence $P0/second.md $k >$P0/second-$n; count $P0/second-$n "second, $n"; done
       cat $P0/first-*.out $P0/second-*.out | /usr/bin/grep -c 'not run here: Validate that the skills name this tag'
       rm -rf "$one" "$Q" "$P" "$N" "$M"

5. Commit the two files together, for `BR-268: The agent downloads the binaries of the release its skills are of` and `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed`; the message cites them. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
