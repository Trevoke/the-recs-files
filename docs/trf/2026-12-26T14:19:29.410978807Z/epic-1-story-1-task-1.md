---
carried-out: eb2a8d565305e7bf1bb5c17bf6c53ea6ce44d8d8
---
Every command is run in bash from the root of the worktree, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. Never start, stop or restart the live service on port 4790. Publish nothing: no tag, no push, no release, no upload, and no workflow started on GitHub. The commands are

       plan=docs/trf/2026-12-26T14:19:29.410978807Z/epic-1-story-1-task-1.md
       mkdir -p $P
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

The task changes citations alone, so it writes no test, from `BR-242 §2: Code is written only after a failing test of it`.

1. The citations, for `IO-195 §program, §platform, §checksum: The files of a release of the recs files`, which says at each what IO-194 said. `difference 1 | git apply`.

       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       index 39c3d4e2b90eb8bb14a641f252887f723fda8ee7..0607f41a4137b5663f9d7612f4834c6c3fc7790c 100644
       --- a/packaging/build-binary.sh
       +++ b/packaging/build-binary.sh
       @@ -1,6 +1,6 @@
        #!/bin/sh
        # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       -# IO-194 §program, §platform: The files of a release of the recs files
       +# IO-195 §program, §platform: The files of a release of the recs files
        set -eu
        [ $# = 1 ] || [ $# = 2 ] || { echo "usage: sh packaging/build-binary.sh FOLDER [ERLANG]" >&2; exit 2; }
        [ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
       diff --git a/packaging/build-erlang.sh b/packaging/build-erlang.sh
       index f700f7a03d8fe4e26517e1d97ef5db9dd91e17ee..633be1f7d420345844c3133dccfdcf7d3fb4d3f5 100644
       --- a/packaging/build-erlang.sh
       +++ b/packaging/build-erlang.sh
       @@ -1,5 +1,5 @@
        #!/bin/sh
       -# IO-194 §platform: The files of a release of the recs files
       +# IO-195 §platform: The files of a release of the recs files
        # ADR-170 §Context: Write the records service in Elixir
        set -eu
        [ $# = 1 ] || { echo "usage: sh packaging/build-erlang.sh FOLDER" >&2; exit 2; }
       diff --git a/packaging/build-release.sh b/packaging/build-release.sh
       index 33bf85318ee27ed7825d38ccb28b39fdf3bdc5e7..f3e479269d678ab1002037c45294c2128ac36ab4 100644
       --- a/packaging/build-release.sh
       +++ b/packaging/build-release.sh
       @@ -1,5 +1,5 @@
        #!/bin/sh
       -# IO-194 §program, §platform, §checksum: The files of a release of the recs files
       +# IO-195 §program, §platform, §checksum: The files of a release of the recs files
        # ADR-207 §Decision: Ship the binaries as files of a release on GitHub
        set -eu
        [ $# = 2 ] || { echo "usage: sh packaging/build-release.sh FOLDER ERLANG" >&2; exit 2; }
       diff --git a/packaging/test-binary.sh b/packaging/test-binary.sh
       index 5728c2c790f4156c78fb97ebe80659578c7ce26d..32abcbe7d30cf497aaf3327083c7fbe3e6a753ab 100644
       --- a/packaging/test-binary.sh
       +++ b/packaging/test-binary.sh
       @@ -1,5 +1,5 @@
        #!/bin/sh
       -# IO-194 §platform: The files of a release of the recs files
       +# IO-195 §platform: The files of a release of the recs files
        # ADR-170 §Context: Write the records service in Elixir
        # ADR-209 §Consequences: Carry Relate inside the service's binary
        set -eu

2. For `BR-241: Work is reported done only on checks run after its last change`: `git grep -n IO-194 -- packaging README.md CONTRIBUTING.md docs/knowledge-base .github` prints nothing, `for f in packaging/*.sh; do sh -n $f; done` prints nothing, and `git diff --stat` counts one line changed in each of the four files.
3. `git status --short` names the four files, and nothing else. Delete P, by its name, in a command of its own. Commit them with this message above the attribution lines your session gives you:

       packaging: the files of a release are those of IO-195
