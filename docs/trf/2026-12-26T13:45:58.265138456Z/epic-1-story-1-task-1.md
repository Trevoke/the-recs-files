---
carried-out: 57e4be947d5cdbe98d76167a95bb4420d9fa1bcb
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries-epic-2-story-3, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. Never start, stop or restart the live service on port 4790; no step needs it. No program changes in this task, only what is said, so it has no test of code, from `BR-242 §2: Code is written only after a failing test of it`. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb plan=docs/trf/2026-12-26T13:45:58.265138456Z/epic-1-story-1-task-1.md
       mkdir -p $P/machine
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

1. The fact, for `IO-194 §platform: The files of a release of the recs files`. Run it, with bubblewrap: a machine that holds Relate, the loader, libc.so.6 and libm.so.6 alone, then libgcc_s.so.1 as well. The first run says "libgcc_s.so.1: cannot open shared object file" and ends 127; the second prints "Relate v1.2.0" and "License: Apache 2.0 (binary)" and ends 0.

       R=$main/.relate/bin/relate M=$P/machine
       mkdir $M/lib64
       cp $R $M/relate
       cp -L /lib64/ld-linux-x86-64.so.2 /usr/lib/libc.so.6 /usr/lib/libm.so.6 $M/lib64
       run() { bwrap --unshare-all --clearenv --setenv RELATE_TELEMETRY 0 --setenv HOME / --setenv LD_LIBRARY_PATH /lib64 --bind $M / --proc /proc /relate --version; echo $?; }
       run
       cp -L /usr/lib/libgcc_s.so.1 $M/lib64
       run

2. What is said, for `IO-194 §platform: The files of a release of the recs files`; from inferences 359 and 360. `difference 2 | git apply`: a new entry of docs/knowledge-base/ holds the fact, beside the one on glibc 2.39, whose title `ADR-209 §Consequences: Carry Relate inside the service's binary` quotes; packaging/test-binary.sh cites it where it passes over Relate's libgcc_s.so.1, and says so in its line; README.md names the library among what a machine has; and the three citations of IO-193 are of IO-194. Where step 1 printed anything else than the entry holds, put what it printed there, with the versions `pacman -Q glibc libgcc bubblewrap` gives.

       diff --git a/README.md b/README.md
       index 7fd8da6..9435828 100644
       --- a/README.md
       +++ b/README.md
       @@ -98,7 +98,8 @@ https://github.com/relatedb/relate, at `.relate/bin/relate`, or where
        `~/.local/share/the-recs-files/binaries/`.
        
        Built so, they carry the Erlang of your machine, and need its libraries. For
       -binaries that run on any x86-64 Linux with glibc 2.39 or later:
       +binaries that run on any x86-64 Linux with glibc 2.39 or later and
       +`libgcc_s.so.1`:
        
        1. `sh packaging/build-erlang.sh .erlang` builds Erlang/OTP 28.3 in the folder
           `.erlang`, which git ignores. It needs podman and the network, takes a minute
       @@ -109,8 +110,8 @@ binaries that run on any x86-64 Linux with glibc 2.39 or later:
        3. `sh packaging/test-binary.sh FOLDER` runs both in a container of Ubuntu 24.04
           with no Erlang and no network, and says what it found.
        
       -Relate, in the service's, also asks for `libgcc_s.so.1`, which Debian and Ubuntu
       -install with glibc.
       +It is Relate, in the service's, that needs `libgcc_s.so.1`, which Debian and
       +Ubuntu install with glibc.
        
        `recs-service`, run in a git worktree of a system's repository, is that system's
        records service. It carries Relate, with its license and notices, which are in
       diff --git a/docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org b/docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org
       new file mode 100644
       index 0000000..2a6d19b
       --- /dev/null
       +++ b/docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org
       @@ -0,0 +1,26 @@
       +#+TITLE: relate 1.2.0 for x86-64 Linux does not start on a machine without libgcc_s.so.1
       +
       +*What it establishes.* The =relate-linux-amd64= of Relate v1.2.0 asks the dynamic loader for libgcc_s.so.1, which is GCC's and not glibc's. On a machine that has glibc's libraries and not that one, the loader refuses to start it, and it ends 127.
       +
       +*From runs.* =R= names the binary, and =M= an empty folder, which bubblewrap makes the whole of the machine: it holds the binary, the loader, libc.so.6 and libm.so.6, and in the second run libgcc_s.so.1 as well.
       +
       +#+begin_src sh
       +mkdir $M/lib64
       +cp $R $M/relate
       +cp -L /lib64/ld-linux-x86-64.so.2 /usr/lib/libc.so.6 /usr/lib/libm.so.6 $M/lib64
       +run() { bwrap --unshare-all --clearenv --setenv RELATE_TELEMETRY 0 --setenv HOME / --setenv LD_LIBRARY_PATH /lib64 \
       +  --bind $M / --proc /proc /relate --version; echo $?; }
       +run
       +cp -L /usr/lib/libgcc_s.so.1 $M/lib64
       +run
       +#+end_src
       +
       +#+begin_example
       +/relate: error while loading shared libraries: libgcc_s.so.1: cannot open shared object file: No such file or directory
       +127
       +Relate v1.2.0
       +License: Apache 2.0 (binary)
       +0
       +#+end_example
       +
       +*When and where.* Run on 2026-12-26, on Arch Linux x86-64 with glibc 2.44, libgcc 16.2.1 and bubblewrap 0.13.1.
       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       index 3f84a85..39c3d4e 100644
       --- a/packaging/build-binary.sh
       +++ b/packaging/build-binary.sh
       @@ -1,6 +1,6 @@
        #!/bin/sh
        # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       -# IO-193 §program, §platform: The files of a release of the recs files
       +# IO-194 §program, §platform: The files of a release of the recs files
        set -eu
        [ $# = 1 ] || [ $# = 2 ] || { echo "usage: sh packaging/build-binary.sh FOLDER [ERLANG]" >&2; exit 2; }
        [ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
       diff --git a/packaging/build-erlang.sh b/packaging/build-erlang.sh
       index ba4c433..f700f7a 100644
       --- a/packaging/build-erlang.sh
       +++ b/packaging/build-erlang.sh
       @@ -1,5 +1,5 @@
        #!/bin/sh
       -# IO-193 §platform: The files of a release of the recs files
       +# IO-194 §platform: The files of a release of the recs files
        # ADR-170 §Context: Write the records service in Elixir
        set -eu
        [ $# = 1 ] || { echo "usage: sh packaging/build-erlang.sh FOLDER" >&2; exit 2; }
       diff --git a/packaging/test-binary.sh b/packaging/test-binary.sh
       index 83358a7..5728c2c 100644
       --- a/packaging/test-binary.sh
       +++ b/packaging/test-binary.sh
       @@ -1,5 +1,5 @@
        #!/bin/sh
       -# IO-193 §platform: The files of a release of the recs files
       +# IO-194 §platform: The files of a release of the recs files
        # ADR-170 §Context: Write the records service in Elixir
        # ADR-209 §Consequences: Carry Relate inside the service's binary
        set -eu
       @@ -34,11 +34,11 @@ tar -C "$1" -cf - recs-db-linux-amd64 recs-service-linux-amd64 |
              LD_TRACE_LOADED_OBJECTS=1 /lib64/ld-linux-x86-64.so.2 "$file" 2>&1 | sed -n "s|^[[:space:]]*\([^ ]*\) .*|${file#$ours/binaries/} asks for \1|p"
            done <files >asked
            grep -vE " (linux-vdso|/lib64/ld-linux-x86-64|lib(c|m|dl|pthread|rt|resolv|util))\.so[.0-9]*$" asked |
       -      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-needs-glibc-2-39-and-does-not-start-on-an-older-one.org: relate 1.2.0 for x86-64 Linux needs glibc 2.39, and does not start on an older one
       +      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org: relate 1.2.0 for x86-64 Linux does not start on a machine without libgcc_s.so.1
              grep -v "/relate/relate asks for libgcc_s.so.1$" >other
            sed -n "s|.*file=\([^ ]*\) .*dynamically loaded by $ours/binaries/\([^ ]*\) .*|\2 loads \1|p" loaded.* | grep -v " loads $ours/" >>other
            cat other
       -    is "what they unpack asks for no library but those of glibc" [ "$(cut -d- -f1,2 asked | uniq | wc -l)" = 2 -a ! -s other ]
       +    is "what they unpack asks for no library but those of glibc, and libgcc_s.so.1 for Relate" [ "$(cut -d- -f1,2 asked | uniq | wc -l)" = 2 -a ! -s other ]
        
            lacks=
            for name in erlang-otp openssl gcc unicode elixir the-recs-files; do

3. For `BR-241: Work is reported done only on checks run after its last change`: `git grep -n 'IO-193' -- packaging README.md CONTRIBUTING.md docs/knowledge-base service recs_db` prints nothing; `for f in packaging/*.sh; do sh -n $f || echo $f; done` prints nothing; and `command ls $(sed -n 's/^ *# \(docs[^:]*\): relate .*/\1/p' packaging/test-binary.sh)` prints the new entry's path. Task 2 runs the test itself.
4. `git status --short` names README.md, the three files of packaging/ and the entry of docs/knowledge-base/, and nothing else. Delete P, by its name, in a command of its own. Commit the five files, each staged by its name, with this message above the attribution lines your session gives you:

       README.md, packaging, docs/knowledge-base: a machine the binaries run on has libgcc_s.so.1, which Relate needs (IO-194)
