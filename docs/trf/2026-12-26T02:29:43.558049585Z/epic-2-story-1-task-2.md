---
carried-out: 628ecd2d544854074f7ea56c2c2e62940cbf636f
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. podman alone runs with your own HOME, by with_podman, and touches no container or image but its own. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-2-story-1-task-2.md
       mkdir -p $P/home $P/config $P/tmp $P/out $P/own
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang) own_home=$HOME
       export HOME=$P/home XDG_CONFIG_HOME=$P/config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       with_podman() { env -u XDG_CONFIG_HOME HOME="$own_home" "$@"; }
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

.erlang is the folder task 1 built. Where it is not there, `with_podman sh packaging/build-erlang.sh .erlang` builds it.

1. The test, for `ADR-170 §Context: Write the records service in Elixir`, `IO-193 §platform: The files of a release of the recs files` and `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`, "A signal sent to a running binary reaches the VM"; from inferences 333, 354 and 355. `difference 1 | git apply` adds packaging/test-binary.sh, which runs both binaries in a container of Ubuntu 24.04 with no network and no Erlang, takes away the libraries inference 331 names, and says of each thing it looks at "yes: " or "NO: ". Of Relate's libgcc_s.so.1 it says nothing, from inference 357.

       diff --git a/packaging/test-binary.sh b/packaging/test-binary.sh
       new file mode 100644
       index 0000000..3bd3660
       --- /dev/null
       +++ b/packaging/test-binary.sh
       @@ -0,0 +1,42 @@
       +#!/bin/sh
       +# IO-193 §platform: The files of a release of the recs files
       +# ADR-170 §Context: Write the records service in Elixir
       +set -eu
       +[ $# = 1 ] || { echo "usage: sh packaging/test-binary.sh FOLDER" >&2; exit 2; }
       +here=$(cd "$(dirname "$0")" && pwd)
       +# docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
       +tar -C "$1" -cf - recs-db-linux-amd64 recs-service-linux-amd64 |
       +  podman run --rm -i --cgroups=disabled --network none --name "recs-files-binary-$$" "$(cat "$here/ubuntu-24.04.image")" sh -uc '
       +    failed=0
       +    is() { said=$1; shift; if "$@"; then echo "yes: $said"; else echo "NO: $said"; failed=1; fi; }
       +    tar -xf - -C /usr/local/bin
       +    cd /usr/local/bin && mv recs-db-linux-amd64 recs-db && mv recs-service-linux-amd64 recs-service
       +    cd /usr/lib/x86_64-linux-gnu && rm -r libcrypto.so* libssl.so* libstdc++.so* libncurses*.so* libtinfo.so* libz.so*
       +    export LC_ALL=C.UTF-8 RECS_STORE=/root/store
       +    ours=/root/.local/share/the-recs-files
       +    cd /root
       +
       +    LD_DEBUG=files LD_DEBUG_OUTPUT=/root/loaded recs-service >service.said 2>&1 &
       +    service=$!
       +    tries=0
       +    until recs-db proposals >said 2>&1 || [ $tries = 60 ] || ! kill -0 $service; do tries=$((tries + 1)); sleep 1; done
       +    is "recs-db is answered by the service" recs-db proposals
       +    is "the relate at bin/relate copies the records store" $ours/bin/relate clone $RECS_STORE copy
       +    kill -TERM $service
       +    wait $service
       +    is "a SIGTERM stops the service, with 0" [ $? = 0 ]
       +    cat said service.said
       +
       +    find $ours/binaries -type f >files
       +    while read -r file; do
       +      [ "$(head -c 4 "$file" | tail -c 3)" = ELF ] || continue
       +      LD_TRACE_LOADED_OBJECTS=1 /lib64/ld-linux-x86-64.so.2 "$file" 2>&1 | sed -n "s|^[[:space:]]*\([^ ]*\) .*|${file#$ours/binaries/} asks for \1|p"
       +    done <files >asked
       +    grep -vE " (linux-vdso|/lib64/ld-linux-x86-64|lib(c|m|dl|pthread|rt|resolv|util))\.so[.0-9]*$" asked |
       +      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-needs-glibc-2-39-and-does-not-start-on-an-older-one.org: relate 1.2.0 for x86-64 Linux needs glibc 2.39, and does not start on an older one
       +      grep -v "/relate/relate asks for libgcc_s.so.1$" >other
       +    sed -n "s|.*file=\([^ ]*\) .*dynamically loaded by $ours/binaries/\([^ ]*\) .*|\2 loads \1|p" loaded.* | grep -v " loads $ours/" >>other
       +    cat other
       +    is "what they unpack asks for no library but those of glibc" [ -s asked -a ! -s other ]
       +    exit $failed
       +  '

2. `sh packaging/build-binary.sh $P/own >$P/build.log 2>&1` builds both with the Erlang of the machine, as before, and `with_podman sh packaging/test-binary.sh $P/own; echo $?` gives 1: every line opens with "NO: ", but those that say why, among them that beam.smp finds no libncursesw.so.6.
3. The code, for `ADR-170 §Context: Write the records service in Elixir` and `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`; from inferences 351 and 355. `difference 3 | git apply`: packaging/build-binary.sh takes the folder of an Erlang as a second argument, and builds with it; packaging/binary-start.sh has OpenSSL look for its providers in the folder it unpacked; an entry of docs/knowledge-base/ says why; and README.md says how binaries for other machines are built.

       diff --git a/README.md b/README.md
       index 4de121a..4b63ea5 100644
       --- a/README.md
       +++ b/README.md
       @@ -95,8 +95,20 @@ the libraries `mix deps.get` puts in `service/deps`, and Relate 1.2.0,
        `relate-linux-amd64` of the v1.2.0 release at
        https://github.com/relatedb/relate, at `.relate/bin/relate`, or where
        `RECS_RELATE_BIN` names it. The first run of each unpacks it into a folder under
       -`~/.local/share/the-recs-files/binaries/`. For now they need the libraries of the
       -machine they were built on.
       +`~/.local/share/the-recs-files/binaries/`.
       +
       +Built so, they carry the Erlang of your machine, and need its libraries. For
       +binaries that run on any x86-64 Linux with glibc 2.39 or later:
       +
       +1. `sh packaging/build-erlang.sh .erlang` builds Erlang/OTP 28.3 in the folder
       +   `.erlang`, which git ignores. It needs podman and the network, takes a minute
       +   or two and 171 MB, and is run once: the folder may be of another worktree.
       +2. `sh packaging/build-binary.sh FOLDER .erlang` builds the binaries with it.
       +3. `sh packaging/test-binary.sh FOLDER` runs both in a container of Ubuntu 24.04
       +   with no Erlang and no network, and says what it found.
       +
       +Relate, in the service's, also asks for `libgcc_s.so.1`, which Debian and Ubuntu
       +install with glibc.
        
        `recs-service`, run in a git worktree of a system's repository, is that system's
        records service. It carries Relate, with its license and notices, which are in
       diff --git a/docs/knowledge-base/the-crypto-of-erlang-otp-28-3-asks-for-openssls-legacy-provider-as-it-loads-and-takes-the-machines-with-the-machines-libcrypto-unless-openssl-modules-names-another-folder.org b/docs/knowledge-base/the-crypto-of-erlang-otp-28-3-asks-for-openssls-legacy-provider-as-it-loads-and-takes-the-machines-with-the-machines-libcrypto-unless-openssl-modules-names-another-folder.org
       new file mode 100644
       index 0000000..462e276
       --- /dev/null
       +++ b/docs/knowledge-base/the-crypto-of-erlang-otp-28-3-asks-for-openssls-legacy-provider-as-it-loads-and-takes-the-machines-with-the-machines-libcrypto-unless-openssl-modules-names-another-folder.org
       @@ -0,0 +1,25 @@
       +#+TITLE: The crypto of Erlang/OTP 28.3 asks for OpenSSL's legacy provider as it loads, and takes the machine's, with the machine's libcrypto, unless OPENSSL_MODULES names another folder
       +
       +*What it establishes.* As =crypto.so= loads, =lib/crypto/c_src/crypto.c= asks OpenSSL for its legacy provider, and goes on without it where there is none. OpenSSL looks for =legacy.so= in the folder it was built for, which for Ubuntu's =libcrypto.a= is =/usr/lib/x86_64-linux-gnu/ossl-modules=, even where that =libcrypto.a= is linked into =crypto.so=. The image ubuntu:24.04 holds that file, and it brings the machine's =libcrypto.so.3= with it. =OPENSSL_MODULES= names the folder to look in instead. Without the legacy provider =crypto= has every algorithm but the old ones it holds, such as MD4.
       +
       +*From runs.* In the image ubuntu:24.04, with the Erlang VM of a binary =packaging/build-binary.sh= built with the Erlang of =packaging/build-erlang.sh=. =U= is the folder that binary unpacked, and =OPENSSL_MODULES= is unset in the first run and =/nonexist= in the second.
       +
       +#+begin_src sh
       +export ROOTDIR=$U BINDIR=$U/erts-16.2/bin EMU=beam PROGNAME=erl LD_DEBUG=files LD_DEBUG_OUTPUT=/root/ld
       +$BINDIR/erlexec -noshell -boot $U/releases/0.1.0/start_clean -boot_var RELEASE_LIB $U/lib \
       +  -eval 'io:format("~p~n", [byte_size(crypto:strong_rand_bytes(4))]), halt().'
       +grep -hE 'legacy.so .*dynamically loaded|libcrypto.so.3 .*needed' /root/ld.* | sed "s/.*file=//; s| by .*/| by |"
       +#+end_src
       +
       +#+begin_example
       +4
       +/usr/lib/x86_64-linux-gnu/ossl-modules/legacy.so [0];  dynamically loaded by crypto.so [0]
       +libcrypto.so.3 [0];  needed by legacy.so [0]
       +#+end_example
       +
       +#+begin_example
       +4
       +/nonexist/legacy.so [0];  dynamically loaded by crypto.so [0]
       +#+end_example
       +
       +*When and where.* Run on 2026-12-26 in the image ubuntu:24.04 that =packaging/ubuntu-24.04.image= names, with OpenSSL 3.0.13 linked in.
       diff --git a/packaging/binary-start.sh b/packaging/binary-start.sh
       index 63b1171..9751ada 100644
       --- a/packaging/binary-start.sh
       +++ b/packaging/binary-start.sh
       @@ -59,6 +59,8 @@ fi
        # docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org: A mix release names its node unless told not to, and the epmd it starts outlives it
        unset ERL_LIBS ERL_FLAGS ERL_AFLAGS ERL_ZFLAGS ERL_OTP@otp@_FLAGS
        export ROOTDIR="$unpacked" BINDIR="$unpacked/erts-@erts@/bin" EMU=beam PROGNAME=erl ERL_CRASH_DUMP_SECONDS=0
       +# docs/knowledge-base/the-crypto-of-erlang-otp-28-3-asks-for-openssls-legacy-provider-as-it-loads-and-takes-the-machines-with-the-machines-libcrypto-unless-openssl-modules-names-another-folder.org: The crypto of Erlang/OTP 28.3 asks for OpenSSL's legacy provider as it loads, and takes the machine's, with the machine's libcrypto, unless OPENSSL_MODULES names another folder
       +export OPENSSL_MODULES="$unpacked/lib"
        release="$unpacked/releases/@version@"
        trap - EXIT HUP INT TERM
        exec "$BINDIR/erlexec" +fnu +Bd -noshell -mode interactive \
       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       index 6244930..8112564 100644
       --- a/packaging/build-binary.sh
       +++ b/packaging/build-binary.sh
       @@ -2,9 +2,13 @@
        # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
        # IO-193 §program, §platform: The files of a release of the recs files
        set -eu
       -[ $# = 1 ] || { echo "usage: sh packaging/build-binary.sh FOLDER" >&2; exit 2; }
       +[ $# = 1 ] || [ $# = 2 ] || { echo "usage: sh packaging/build-binary.sh FOLDER [ERLANG]" >&2; exit 2; }
        [ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
        here=$(cd "$(dirname "$0")" && pwd)
       +if [ $# = 2 ]; then
       +  [ -x "$2/bin/erl" ] || { echo "$0: $2 holds no Erlang: sh packaging/build-erlang.sh $2 builds it" >&2; exit 1; }
       +  PATH=$(cd "$2" && pwd)/bin:$PATH
       +fi
        mkdir -p "$1"
        folder=$(cd "$1" && pwd)
        work=$(mktemp -d)

4. `sh packaging/build-binary.sh $P/out .erlang >$P/build.log 2>&1; echo $?` gives 0, and `sh packaging/build-binary.sh $P/none $P/none; echo $?` says that it holds no Erlang, and gives 1. For `BR-241: Work is reported done only on checks run after its last change`:
   - `with_podman sh packaging/test-binary.sh $P/out; echo $?` gives 0, with four lines that open with "yes: " and none with "NO: "
   - `(cd recs_db && RECS_DB_BINARY=$P/out/recs-db-linux-amd64 own_network mix test test/recs_db/binary_test.exs)` gives 11 tests, 0 failures
   - `(cd service && RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 own_network mix test test/recs_service/binary_test.exs test/recs_service/start_test.exs)` gives 72 tests, 0 failures, in two to three minutes
   - `sh packaging/build-binary.sh $P/own >$P/build.log 2>&1` builds with the Erlang of the machine as before, and the two runs of tests above, with $P/own for $P/out, give the same counts
5. `git status --short` names README.md, packaging/binary-start.sh, packaging/build-binary.sh, packaging/test-binary.sh and the entry of docs/knowledge-base/, and nothing else. Delete P, by its name, in a command of its own. Commit the five files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       packaging: the binaries are built with an Erlang that needs no library but glibc's, and are seen to run on a bare Ubuntu 24.04 (ADR-170, IO-193, ADR-208)
