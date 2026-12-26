---
carried-out: 2038a13a81e09f02be096008d3641df31452b918
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. podman alone runs with your own HOME, by with_podman, and touches no container or image but its own. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-2-story-1-task-3.md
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

1. The test, for `ADR-209 §Consequences: Carry Relate inside the service's binary`, "The binary carries Relate's license and notices with it, as that license asks", which inference 332 has of all else the binaries hold. `difference 1 | git apply` has packaging/test-binary.sh look, in the folder each binary unpacks, for the license of Erlang/OTP, OpenSSL, the C++ library, the Unicode data and Elixir, and in the service's for that of each library service/mix.lock names.

       diff --git a/packaging/test-binary.sh b/packaging/test-binary.sh
       index 3bd3660..5186bdd 100644
       --- a/packaging/test-binary.sh
       +++ b/packaging/test-binary.sh
       @@ -1,6 +1,7 @@
        #!/bin/sh
        # IO-193 §platform: The files of a release of the recs files
        # ADR-170 §Context: Write the records service in Elixir
       +# ADR-209 §Consequences: Carry Relate inside the service's binary
        set -eu
        [ $# = 1 ] || { echo "usage: sh packaging/test-binary.sh FOLDER" >&2; exit 2; }
        here=$(cd "$(dirname "$0")" && pwd)
       @@ -38,5 +39,12 @@ tar -C "$1" -cf - recs-db-linux-amd64 recs-service-linux-amd64 |
            sed -n "s|.*file=\([^ ]*\) .*dynamically loaded by $ours/binaries/\([^ ]*\) .*|\2 loads \1|p" loaded.* | grep -v " loads $ours/" >>other
            cat other
            is "what they unpack asks for no library but those of glibc" [ -s asked -a ! -s other ]
       +
       +    lacks=
       +    for name in erlang-otp openssl gcc unicode elixir; do
       +      for folder in $ours/binaries/*; do [ -n "$(ls $folder/licenses/$name)" ] || lacks="$lacks $name"; done
       +    done
       +    for name; do [ -n "$(ls $ours/binaries/recs-service-*/licenses/$name)" ] || lacks="$lacks $name"; done
       +    is "each carries the license of all it holds, and not the one of:$lacks" [ -z "$lacks" ]
            exit $failed
       -  '
       +  ' sh $(sed -n 's/^  "\([a-z_]*\)": .*/\1/p' "$here/../service/mix.lock")

2. `sh packaging/build-binary.sh $P/out .erlang >$P/build.log 2>&1`, then `with_podman sh packaging/test-binary.sh $P/out; echo $?` gives 1, with four lines that open with "yes: " and one with "NO: ", which names each license.
3. The code, for `ADR-209 §Consequences: Carry Relate inside the service's binary`; from inferences 351 and 356. `difference 3 | git apply`: where packaging/build-binary.sh is given an Erlang, each binary carries, in licenses/, the texts that came with that Erlang, Elixir's, the Unicode License, and those of the libraries it holds; and README.md says so.

       diff --git a/README.md b/README.md
       index 4b63ea5..7fd8da6 100644
       --- a/README.md
       +++ b/README.md
       @@ -103,7 +103,9 @@ binaries that run on any x86-64 Linux with glibc 2.39 or later:
        1. `sh packaging/build-erlang.sh .erlang` builds Erlang/OTP 28.3 in the folder
           `.erlang`, which git ignores. It needs podman and the network, takes a minute
           or two and 171 MB, and is run once: the folder may be of another worktree.
       -2. `sh packaging/build-binary.sh FOLDER .erlang` builds the binaries with it.
       +2. `sh packaging/build-binary.sh FOLDER .erlang` builds the binaries with it, and
       +   puts in each, in the folder `licenses/` it unpacks, the licenses of what it
       +   holds.
        3. `sh packaging/test-binary.sh FOLDER` runs both in a container of Ubuntu 24.04
           with no Erlang and no network, and says what it found.
        
       diff --git a/packaging/build-binary.sh b/packaging/build-binary.sh
       index 8112564..18e790a 100644
       --- a/packaging/build-binary.sh
       +++ b/packaging/build-binary.sh
       @@ -5,9 +5,11 @@ set -eu
        [ $# = 1 ] || [ $# = 2 ] || { echo "usage: sh packaging/build-binary.sh FOLDER [ERLANG]" >&2; exit 2; }
        [ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
        here=$(cd "$(dirname "$0")" && pwd)
       +erlang=
        if [ $# = 2 ]; then
          [ -x "$2/bin/erl" ] || { echo "$0: $2 holds no Erlang: sh packaging/build-erlang.sh $2 builds it" >&2; exit 1; }
       -  PATH=$(cd "$2" && pwd)/bin:$PATH
       +  erlang=$(cd "$2" && pwd)
       +  PATH=$erlang/bin:$PATH
        fi
        mkdir -p "$1"
        folder=$(cd "$1" && pwd)
       @@ -24,6 +26,21 @@ carry_relate() {
          cp "$here/relate/LICENSE" "$here/relate/THIRDPARTY-NOTICES.md" "$1/"
        }
        
       +# ADR-209 §Consequences: Carry Relate inside the service's binary
       +carry_licenses() {
       +  cp -r "$erlang/licenses" "$1/licenses"
       +  mkdir "$1/licenses/elixir" "$1/licenses/unicode"
       +  cp "$(elixir -e 'IO.write(:code.lib_dir(:elixir))')/../../LICENSE" "$1/licenses/elixir/"
       +  sed -n '/^UNICODE LICENSE V3$/,/^```$/{/^```$/!p}' "$here/relate/THIRDPARTY-NOTICES.md" >"$1/licenses/unicode/LICENSE"
       +  for library in "$1"/lib/*; do
       +    name=${library##*/} name=${name%-*}
       +    [ -d "$2/deps/$name" ] || continue
       +    mkdir "$1/licenses/$name"
       +    find "$2/deps/$name" -maxdepth 1 \( -name 'LICENSE*' -o -name 'NOTICE*' \) -exec cp {} "$1/licenses/$name/" \;
       +    [ -n "$(command ls "$1/licenses/$name")" ] || cp "$2/deps/$name/README.md" "$1/licenses/$name/"
       +  done
       +}
       +
        build() {
          program=$1 source=$here/../$2 made=$work/$1
          # docs/knowledge-base/boltx-0-0-6s-packer-any-holds-a-number-elixir-draws-as-it-compiles-so-its-bytes-differ-from-one-compile-to-the-next-unless-the-vm-has-one-scheduler.org: boltx 0.0.6's Packer.Any holds a number Elixir draws as it compiles, so its bytes differ from one compile to the next unless the VM has one scheduler
       @@ -33,6 +50,7 @@ build() {
          otp=$(cd "$source" && erl -noshell -eval 'io:put_chars(erlang:system_info(otp_release)), halt().')
          find "$made/release" -type f \( -path '*/erts-*/bin/*' -o -name '*.so' \) -exec sh -c 'for f; do case $(head -c4 "$f" | tail -c3) in ELF) strip "$f" ;; esac; done' sh {} +
          [ "$program" = recs-db ] || carry_relate "$made/release/relate"
       +  [ -z "$erlang" ] || carry_licenses "$made/release" "$source"
          tar -C "$made/release" --sort=name --mode=u=rwX,go=rX --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | gzip -9n >"$made/packed"
          checksum=$(sha256sum "$made/packed" | cut -d' ' -f1)
          lines=$(($(wc -l <"$here/binary-start.sh") + 1))

4. `sh packaging/build-binary.sh $P/out .erlang >$P/build.log 2>&1; echo $?` gives 0. For `BR-241: Work is reported done only on checks run after its last change`:
   - `with_podman sh packaging/test-binary.sh $P/out; echo $?` gives 0, with five lines that open with "yes: " and none with "NO: "
   - `sh packaging/build-binary.sh $P/again .erlang >$P/build.log 2>&1` gives the same bytes: `cmp` of each of the two files of $P/again with its like in $P/out says nothing
   - `(cd recs_db && RECS_DB_BINARY=$P/out/recs-db-linux-amd64 own_network mix test test/recs_db/binary_test.exs)` gives 11 tests, 0 failures
   - `(cd service && RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 own_network mix test test/recs_service/binary_test.exs)` gives 6 tests, 0 failures
   - `sh packaging/build-binary.sh $P/own >$P/build.log 2>&1; echo $?` gives 0: a binary built with the Erlang of the machine carries no licenses/, as it is for that machine alone
5. `git status --short` names README.md, packaging/build-binary.sh and packaging/test-binary.sh, and nothing else. Delete P, by its name, in a command of its own. Commit the three files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       packaging: each binary carries the licenses of all it holds (ADR-209)
