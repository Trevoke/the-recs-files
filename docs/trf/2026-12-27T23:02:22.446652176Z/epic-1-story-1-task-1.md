---
carried-out: aed03a9866f8446c1e32b96945863013ba719e3c
---
Every command is run in bash from the root of the worktree .worktrees/release-1.0.0-beta.2, on the branch release-1.0.0-beta.2, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. service/deps is in place, or is made with `(cd service && mix deps.get)`; RECS_RELATE_BIN, exported, names the relate of the main checkout, by its absolute path; and .erlang holds the Erlang `sh packaging/build-erlang.sh .erlang` builds, or a copy of one another worktree holds. It needs podman, the network and 7,000 MB of memory free. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, tagged or merged. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T23:02:22.446652176Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Have the build carry the three texts and the test look for them, for `ADR-214 §Consequences: Carry Relate inside the service's binary`: `grep -c THIRDPARTY-NOTICES packaging/build-binary.sh` says 2, both of Relate's; then `block 1 >$P/wire.diff; git apply $P/wire.diff` says nothing.

       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       index 779fe95f..7c080f23 100644
       --- a/packaging/build-binary.sh
       +++ b/packaging/build-binary.sh
       @@ -41,6 +41,17 @@ carry_licenses() {
            find "$2/deps/$name" -maxdepth 1 \( -name 'LICENSE*' -o -name 'NOTICE*' \) -exec cp {} "$1/licenses/$name/" \;
            [ -n "$(command ls "$1/licenses/$name")" ] || cp "$2/deps/$name/README.md" "$1/licenses/$name/"
          done
       +  # docs/knowledge-base/the-libraries-of-xla-0-12-0-and-tokenizers-0-5-2-hold-code-of-others-and-neither-ships-their-notices.org: The libraries of xla 0.12.0 and tokenizers 0.5.2 hold code of others, and neither ships their notices
       +  for name in xla tokenizers; do
       +    [ -d "$1/licenses/$name" ] || continue
       +    given=$(sed -n "s/^  \"$name\": {:hex, :$name, \"\([^\"]*\)\".*/\1/p" "$2/mix.lock")
       +    head -n 1 "$here/$name/THIRDPARTY-NOTICES" | grep -qxF "Third-party notices of $name $given" || {
       +      echo "$0: packaging/$name/THIRDPARTY-NOTICES is not of $name $given, which the service has: gather its notices anew" >&2
       +      exit 1
       +    }
       +    cp "$here/$name/THIRDPARTY-NOTICES" "$1/licenses/$name/"
       +  done
       +  [ ! -d "$1/licenses/castore" ] || cp "$here/castore/NOTICE-cacerts" "$1/licenses/castore/"
          [ ! -d "$1/licenses/plug" ] || sed -n '/^%%/!q;p' "$2/deps/plug/src/plug_multipart.erl" >"$1/licenses/plug/LICENSE-plug_multipart"
        }
        
       diff --git a/packaging/test-binary.sh b/packaging/test-binary.sh
       index 6cce6e84..df4ba396 100644
       --- a/packaging/test-binary.sh
       +++ b/packaging/test-binary.sh
       @@ -69,7 +69,7 @@ the service did not start: MODEL could not be fetched from ADDRESS: no address f
            for name in erlang-otp openssl gcc unicode elixir the-recs-files; do
              for folder in $ours/binaries/*; do [ -n "$(ls $folder/licenses/$name)" ] || lacks="$lacks $name"; done
            done
       -    for name in "$@" fine xla plug/LICENSE-plug_multipart; do
       +    for name in "$@" fine xla xla/THIRDPARTY-NOTICES tokenizers/THIRDPARTY-NOTICES castore/NOTICE-cacerts plug/LICENSE-plug_multipart; do
              case $name in fine | xla | */*) ;; *) [ -d $ours/binaries/recs-service-*/lib/$name-[0-9]* ] || continue ;; esac
              [ -n "$(ls $ours/binaries/recs-service-*/licenses/$name)" ] || lacks="$lacks $name"; done
            for name in LICENSE THIRDPARTY-NOTICES.md; do [ -s $ours/binaries/recs-service-*/relate/$name ] || lacks="$lacks relate/$name"; done

2. Build and test the three files, some half an hour: `TMPDIR=$P sh packaging/build-release.sh $P/release .erlang` ends 0; each line of its test opens "yes:", the last of them "yes: each carries the license of all it holds, and not the one of:"; and `ls $P/release` gives the two binaries and SHA256SUMS alone.

3. See the build stop on notices of another version: `sed -i '1s/0.12.0/0.13.0/' packaging/xla/THIRDPARTY-NOTICES; TMPDIR=$P sh packaging/build-binary.sh $P/other .erlang; echo $?; git checkout packaging/xla/THIRDPARTY-NOTICES` says, before 1, "packaging/xla/THIRDPARTY-NOTICES is not of xla 0.12.0, which the service has: gather its notices anew".

4. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 4 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add packaging/build-binary.sh packaging/test-binary.sh
       git commit -q -m "packaging: the service's binary carries the notices of what XLA's and the tokenizers' libraries hold (ADR-214)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: the notices of the service's binary, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
