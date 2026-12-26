---
carried-out: afc28e1719d3c35d2d1afc06dea39ae5fabf3d60
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. podman alone runs with your own HOME, by with_podman, and touches no container or image but its own. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-2-story-1-task-1.md
       mkdir -p $P/home $P/config $P/tmp $P/out $P/own
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang) own_home=$HOME
       export HOME=$P/home XDG_CONFIG_HOME=$P/config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       with_podman() { env -u XDG_CONFIG_HOME HOME="$own_home" "$@"; }
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

1. The check, for `ADR-170 §Context: Write the records service in Elixir`, "nothing else installed to run it", and `IO-193 §platform: The files of a release of the recs files`; from inferences 333 and 352. It says which libraries, and which newest version of glibc, the programs and libraries of an Erlang in .erlang ask for:

       asked() { for f in $(find .erlang -type f); do [ "$(head -c 4 "$f" | tail -c 3)" = ELF ] && readelf --dynamic --version-info --wide "$f"; done >$P/asked; grep -o 'Shared library: .*' $P/asked | sort -u; grep -oE 'GLIBC_2[.0-9]*' $P/asked | sort -uV | tail -n 1; }

   `with_podman sh packaging/build-erlang.sh .erlang; echo $?` gives 127, or 2 where sh is another shell, as there is no such command yet, and `asked` prints nothing but that .erlang is not there.
2. The command. `difference 2 | git apply` adds packaging/build-erlang.sh, which builds Erlang/OTP 28.3 in a container of the image packaging/ubuntu-24.04.image names, by its digest, and puts it, with the texts of the licenses of what it holds, in the folder it is given; .gitignore, which holds `/.erlang/`; and the two entries of docs/knowledge-base/ it cites. From inferences 351 to 353 and 356. It downloads otp_src_28.3.tar.gz of the release OTP-28.3 at https://github.com/erlang/otp, 105 MB, the image, 30 MB, and packages of Ubuntu's archive, inside the container; download nothing else.

       diff --git a/.gitignore b/.gitignore
       index 3a2dfe9..952fb09 100644
       --- a/.gitignore
       +++ b/.gitignore
       @@ -17,3 +17,6 @@ __pycache__/
        .cypherlite.lock
        .cypherlite.writer
        *.auth-token
       +
       +# The Erlang the binaries are built with
       +/.erlang/
       diff --git a/docs/knowledge-base/an-erlang-otp-28-3-built-on-ubuntu-24-04-with-its-libcrypto-and-c-libraries-linked-in-asks-for-no-library-but-glibcs-at-2-38-and-runs-from-any-folder.org b/docs/knowledge-base/an-erlang-otp-28-3-built-on-ubuntu-24-04-with-its-libcrypto-and-c-libraries-linked-in-asks-for-no-library-but-glibcs-at-2-38-and-runs-from-any-folder.org
       new file mode 100644
       index 0000000..9475c19
       --- /dev/null
       +++ b/docs/knowledge-base/an-erlang-otp-28-3-built-on-ubuntu-24-04-with-its-libcrypto-and-c-libraries-linked-in-asks-for-no-library-but-glibcs-at-2-38-and-runs-from-any-folder.org
       @@ -0,0 +1,31 @@
       +#+TITLE: An Erlang/OTP 28.3 built on Ubuntu 24.04 with its libcrypto and C++ libraries linked in asks for no library but glibc's, at 2.38, and runs from any folder
       +
       +*What it establishes.* The source of Erlang/OTP 28.3, built on Ubuntu 24.04 (glibc 2.39) as =packaging/build-erlang.sh= builds it, gives programs and libraries that ask the machine for libc.so.6, libm.so.6 and ld-linux-x86-64.so.2 alone, and for no version of glibc later than 2.38:
       +- =--without-termcap= leaves out libtinfo, and =--enable-builtin-zlib= links in the zlib of the source
       +- =--disable-dynamic-ssl-lib= links the =libcrypto.a= of Ubuntu's libssl-dev, OpenSSL 3.0.13, into =crypto.so=
       +- =LIBS='-static-libgcc -static-libstdc++'= links the C++ library and libgcc into =beam.smp=
       +
       +Its folder =lib/erlang= runs from wherever it is put, as =bin/erl= finds its root from its own path. Elixir 1.19.5 compiled for Erlang/OTP 28 runs on it, and =mix release= puts it in the release.
       +
       +*From runs.* =E= is the folder =packaging/build-erlang.sh= made.
       +
       +#+begin_src sh
       +for f in $(find $E -type f); do
       +  [ "$(head -c 4 "$f" | tail -c 3)" = ELF ] && readelf --dynamic --version-info --wide "$f"
       +done >asked
       +grep -o 'Shared library: .*' asked | sort -u
       +grep -oE 'GLIBC_2[.0-9]*' asked | sort -uV | tail -n 1
       +$E/bin/erl -noshell -eval 'io:format("~p~n", [crypto:info_lib()]), halt().'
       +#+end_src
       +
       +#+begin_example
       +Shared library: [ld-linux-x86-64.so.2]
       +Shared library: [libc.so.6]
       +Shared library: [libm.so.6]
       +GLIBC_2.38
       +[{<<"OpenSSL">>,805306576,<<"OpenSSL 3.0.13 30 Jan 2024">>}]
       +#+end_example
       +
       +The build took 59 to 100 seconds on 16 threads, and the folder is 171 MB.
       +
       +*When and where.* Run on 2026-12-26 with podman 6.2.1, the image ubuntu:24.04 that =packaging/ubuntu-24.04.image= names, gcc 13.3.0 and libssl-dev 3.0.13-0ubuntu3.18, on Linux x86-64 with glibc 2.44.
       diff --git a/docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org b/docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org
       new file mode 100644
       index 0000000..8728209
       --- /dev/null
       +++ b/docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org
       @@ -0,0 +1,17 @@
       +#+TITLE: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
       +
       +*What it establishes.* Rootless podman whose cgroup manager is systemd asks systemd for a scope for each container. Where systemd refuses it, as it did in a shell an agent runs in, =podman run= ends before the container starts. With =--cgroups=disabled= it asks for none, and the container runs, with no limit on its memory or processors.
       +
       +*From runs.*
       +
       +#+begin_src sh
       +podman run --rm docker.io/library/ubuntu:24.04 true
       +podman run --rm --cgroups=disabled docker.io/library/ubuntu:24.04 true; echo $?
       +#+end_src
       +
       +#+begin_example
       +Error: crun: sd-bus call: Access denied as the requested operation requires interactive authentication. However, interactive authentication has not been enabled by the calling program.: Permission denied: OCI permission denied
       +0
       +#+end_example
       +
       +*When and where.* Run on 2026-12-26 with podman 6.2.1 and crun, on Linux x86-64.
       diff --git a/packaging/build-erlang.sh b/packaging/build-erlang.sh
       new file mode 100644
       index 0000000..875b085
       --- /dev/null
       +++ b/packaging/build-erlang.sh
       @@ -0,0 +1,44 @@
       +#!/bin/sh
       +# IO-193 §platform: The files of a release of the recs files
       +# ADR-170 §Context: Write the records service in Elixir
       +set -eu
       +[ $# = 1 ] || { echo "usage: sh packaging/build-erlang.sh FOLDER" >&2; exit 2; }
       +[ ! -e "$1" ] || { echo "$0: $1 is there already" >&2; exit 1; }
       +here=$(cd "$(dirname "$0")" && pwd)
       +mkdir -p "$(dirname "$1")"
       +work=$(mktemp -d "$1.partial.XXXXXX")
       +container=recs-files-erlang-$$
       +trap 'podman rm --force --ignore --time 0 "$container" >/dev/null; rm -rf "$work"' EXIT
       +trap 'exit 129' HUP
       +trap 'exit 130' INT
       +trap 'exit 143' TERM
       +
       +source=otp_src_28.3.tar.gz
       +curl -fsSL -o "$work/$source" "https://github.com/erlang/otp/releases/download/OTP-28.3/$source"
       +echo "1956ad6584678b631ab4f9b8aebe2dac037cd7401abb44564a01134ff0ac5bed  $work/$source" | sha256sum --check --quiet >&2
       +
       +# docs/knowledge-base/an-erlang-otp-28-3-built-on-ubuntu-24-04-with-its-libcrypto-and-c-libraries-linked-in-asks-for-no-library-but-glibcs-at-2-38-and-runs-from-any-folder.org: An Erlang/OTP 28.3 built on Ubuntu 24.04 with its libcrypto and C++ libraries linked in asks for no library but glibc's, at 2.38, and runs from any folder
       +# docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
       +podman run --rm -i --sig-proxy=false --cgroups=disabled --name "$container" "$(cat "$here/ubuntu-24.04.image")" sh -euc '
       +  exec 3>&1 >&2
       +  export DEBIAN_FRONTEND=noninteractive
       +  apt-get update -q
       +  apt-get install -yq --no-install-recommends gcc g++ make perl libssl-dev
       +  mkdir /source
       +  tar -xzf - -C /source --strip-components=1
       +  cd /source
       +  ./configure --prefix=/erlang --without-termcap --without-javac --without-odbc --without-wx --enable-builtin-zlib \
       +    --disable-dynamic-ssl-lib LIBS="-static-libgcc -static-libstdc++"
       +  make -j"$(nproc)"
       +  make install
       +  licenses=/erlang/lib/erlang/licenses
       +  mkdir -p $licenses/erlang-otp $licenses/openssl $licenses/gcc
       +  cp --parents LICENSE.txt LICENSES/* erts/emulator/*/LICEN[CS]E* erts/emulator/*/vendor.info erts/emulator/zlib/zlib.h \
       +    erts/emulator/beam/erl_posix_str.c lib/public_key/asn1/*.asn1 lib/stdlib/uc_spec/vendor.info $licenses/erlang-otp
       +  cp /usr/share/doc/libssl-dev/copyright /usr/share/common-licenses/Apache-2.0 $licenses/openssl
       +  cp /usr/share/doc/libstdc++-13-dev/copyright /usr/share/common-licenses/GPL-3 $licenses/gcc
       +  tar -C /erlang/lib/erlang -cf - . >&3
       +' <"$work/$source" >"$work/erlang.tar"
       +mkdir "$work/erlang"
       +tar -xf "$work/erlang.tar" -C "$work/erlang"
       +mv -T "$work/erlang" "$1"
       diff --git a/packaging/ubuntu-24.04.image b/packaging/ubuntu-24.04.image
       new file mode 100644
       index 0000000..b25aa2c
       --- /dev/null
       +++ b/packaging/ubuntu-24.04.image
       @@ -0,0 +1 @@
       +docker.io/library/ubuntu:24.04@sha256:2cdbdced2e493da98397988c0b9d4da21e8d4e4294a9bda51ee17d2df95e246a

3. `with_podman sh packaging/build-erlang.sh .erlang >$P/build.log 2>&1; echo $?` gives 0 within a few minutes. For `BR-241: Work is reported done only on checks run after its last change`, then:
   - `asked` prints ld-linux-x86-64.so.2, libc.so.6, libm.so.6 and GLIBC_2.38, and nothing else
   - `.erlang/bin/erl -noshell -eval 'io:format("~s ~s~n", [erlang:system_info(otp_release), code:root_dir()]), halt().'` prints 28 and the path of .erlang
   - `command ls .erlang/licenses` prints erlang-otp, gcc and openssl
   - `with_podman sh packaging/build-erlang.sh .erlang; echo $?` says that .erlang is there already, and gives 1
   - `with_podman podman ps --all --filter name=recs-files- --quiet` prints nothing, and `command ls -d .erlang*` prints .erlang alone
4. `git status --short` names .gitignore, the two files of packaging/ and the two of docs/knowledge-base/, and nothing else. Leave .erlang where it is: tasks 2 and 3 build with it. Delete P, by its name, in a command of its own. Commit the five files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       packaging: one command builds the Erlang the binaries carry, which asks for no library but glibc's (ADR-170, IO-193)
