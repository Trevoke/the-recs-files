---
carried-out: 3d1581dbb2a9f66e4d3e5aa9a413c57875a21e7f
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries-epic-2-story-3, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. Never start, stop or restart the live service on port 4790; no step needs it. Publish nothing: no tag, no push, no release and no upload. The command under test runs podman, so it runs with your own HOME, and touches no container but its own; no binary runs outside one. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb plan=docs/trf/2026-12-26T13:45:58.265138456Z/epic-1-story-1-task-2.md
       mkdir -p $P/tmp
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The check, for `IO-194: The files of a release of the recs files`; from inference 361. It says what is in the folder of a release F:

       made() { command ls -A $F; grep -cE '^[0-9a-f]{64}  recs-(db|service)-linux-amd64$' $F/SHA256SUMS; wc -l <$F/SHA256SUMS; (cd $F && LC_ALL=C sha256sum --check --strict SHA256SUMS); command ls $F.partial.* 2>&1; }

   `F=$P/release; sh packaging/build-release.sh $F .erlang; echo $?` gives 127, or 2 where sh is another shell, as there is no such command yet, and `made` finds no file.
2. The command, for `IO-194: The files of a release of the recs files` and `ADR-207 §Decision: Ship the binaries as files of a release on GitHub`; from inferences 361 to 364. `difference 2 | git apply` adds packaging/build-release.sh; packaging/release.md, the text that says which machines the files are for; and to CONTRIBUTING.md, under Releasing, how both are used.

       diff --git a/CONTRIBUTING.md b/CONTRIBUTING.md
       index 7d07512..d23128e 100644
       --- a/CONTRIBUTING.md
       +++ b/CONTRIBUTING.md
       @@ -77,3 +77,18 @@ package can be built and inspected locally:
        ```sh
        node packaging/build.mjs claude /tmp/recs-claude v1.0.0-beta
        ```
       +
       +A release also offers the binaries of recs-db and the service. On x86-64 Linux,
       +in a checkout of what is released, one command makes the three files it holds,
       +`recs-db-linux-amd64`, `recs-service-linux-amd64` and `SHA256SUMS`, in a new
       +folder:
       +
       +```sh
       +sh packaging/build-release.sh FOLDER .erlang
       +```
       +
       +It builds the Erlang in `.erlang` where it is not there, builds both binaries
       +with it and runs them, as `README.md` says of each command, and needs what they
       +need; where one fails, it makes no folder. It publishes nothing.
       +`packaging/release.md` says which machines the files are for: its text goes
       +where the release offers them.
       diff --git a/packaging/build-release.sh b/packaging/build-release.sh
       new file mode 100644
       index 0000000..33bf853
       --- /dev/null
       +++ b/packaging/build-release.sh
       @@ -0,0 +1,20 @@
       +#!/bin/sh
       +# IO-194 §program, §platform, §checksum: The files of a release of the recs files
       +# ADR-207 §Decision: Ship the binaries as files of a release on GitHub
       +set -eu
       +[ $# = 2 ] || { echo "usage: sh packaging/build-release.sh FOLDER ERLANG" >&2; exit 2; }
       +[ ! -e "$1" ] || { echo "$0: $1 is there already" >&2; exit 1; }
       +here=$(cd "$(dirname "$0")" && pwd)
       +mkdir -p "$(dirname "$1")"
       +work=$(mktemp -d "${1%/}.partial.XXXXXX")
       +trap 'rm -rf "$work"' EXIT
       +trap 'exit 129' HUP
       +trap 'exit 130' INT
       +trap 'exit 143' TERM
       +
       +[ -e "$2" ] || sh "$here/build-erlang.sh" "$2"
       +sh "$here/build-binary.sh" "$work" "$2"
       +sh "$here/test-binary.sh" "$work"
       +(cd "$work" && sha256sum recs-db-linux-amd64 recs-service-linux-amd64 >SHA256SUMS)
       +chmod 755 "$work"
       +mv -T "$work" "$1"
       diff --git a/packaging/release.md b/packaging/release.md
       new file mode 100644
       index 0000000..d60bfb6
       --- /dev/null
       +++ b/packaging/release.md
       @@ -0,0 +1,6 @@
       +The binaries of recs-db and the service serve one platform:
       +
       +- `linux-amd64`: x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`
       +
       +`SHA256SUMS` gives the SHA-256 checksum of each. On your machine they go by
       +`recs-db` and `recs-service`.

3. For `BR-241: Work is reported done only on checks run after its last change`:
   - `sh packaging/build-release.sh $F .erlang >$P/release.log 2>&1; echo $?` gives 0 within a few minutes, having built the Erlang in .erlang, for which it downloads what packaging/build-erlang.sh names and nothing else; `grep -E '^(yes|NO): ' $P/release.log` prints five lines, each "yes: "
   - `made` prints SHA256SUMS, recs-db-linux-amd64 and recs-service-linux-amd64, then 2, 2, "OK" for each binary, and that there is no $F.partial.*
   - `sh packaging/build-release.sh $F .erlang; echo $?` says that $F is there already, and gives 1; `sh packaging/build-release.sh $F; echo $?` gives the usage, and 2
   - where a step fails, there is no folder: `RECS_RELATE_BIN=/dev/null sh packaging/build-release.sh $P/failed .erlang >$P/failed.log 2>&1; echo $?` gives 1, and `command ls -d $P/failed*` prints $P/failed.log alone
   - `podman ps --all --filter name=recs-files- --quiet` prints nothing
4. `git status --short` names CONTRIBUTING.md, packaging/build-release.sh and packaging/release.md, and nothing else. Leave .erlang, which git ignores, for the reviews. Delete P, by its name, in a command of its own. Commit the three files, each staged by its name, with this message above the attribution lines your session gives you:

       packaging: one command makes the three files of a release, and a text says which machines they are for (IO-194, ADR-207)
