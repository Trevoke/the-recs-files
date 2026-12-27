#!/bin/sh
# IO-195 §platform: The files of a release of the recs files
# ADR-170 §Context: Write the records service in Elixir
# ADR-214 §Consequences: Carry Relate inside the service's binary
# ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
set -eu
[ $# = 1 ] || { echo "usage: sh packaging/test-binary.sh FOLDER" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
# docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
tar -C "$1" -cf - recs-db-linux-amd64 recs-service-linux-amd64 |
  podman run --rm -i --cgroups=disabled --network none --name "recs-files-binary-$$" "$(cat "$here/ubuntu-24.04.image")" sh -uc '
    failed=0
    is() { said=$1; shift; if "$@"; then echo "yes: $said"; else echo "NO: $said"; failed=1; fi; }
    tar -xf - -C /usr/local/bin
    cd /usr/local/bin && mv recs-db-linux-amd64 recs-db && mv recs-service-linux-amd64 recs-service
    cd /usr/lib/x86_64-linux-gnu && rm -r libcrypto.so* libssl.so* libstdc++.so* libncurses*.so* libtinfo.so* libz.so*
    export LC_ALL=C.UTF-8 RECS_STORE=/root/store
    ours=/root/.local/share/the-recs-files
    cd /root

    # UC-280 §2g, §2g1, §2g1a: Start the records service
    # UI-153: The reply the service gives when it fetches what its binary does not carry
    # UI-154 §14: The reply the service gives when a start fails
    recs-service >first.said 2>&1; ended=$?
    cat first.said
    version=$(sed -n "1s/^the service is fetching Lean \([0-9.]*\) before it starts: [0-9]* MB$/\1/p" first.said)
    is "a first start with no network says that it fetches Lean, and then why it did not start, with 1" \
      [ $ended = 1 -a -n "$version" -a "$(sed "1d; s/https:[^ ]*:/ADDRESS:/" first.said)" = "the service did not start: Lean $version could not be fetched from ADDRESS: no address for github.com" ]
    mkdir -p $ours/lean-$version/bin && : >$ours/lean-$version/bin/lean

    LD_DEBUG=files LD_DEBUG_OUTPUT=/root/loaded recs-service >service.said 2>&1 &
    service=$!
    tries=0
    until recs-db proposals >said 2>&1 || [ $tries = 60 ] || ! kill -0 $service; do tries=$((tries + 1)); sleep 1; done
    is "recs-db is answered by the service" recs-db proposals
    is "the relate at bin/relate copies the records store" $ours/bin/relate clone $RECS_STORE copy
    kill -TERM $service; sent=$?
    wait $service
    is "a SIGTERM stops the service, with 0" [ $sent$? = 00 ]
    cat said service.said

    find $ours/binaries -type f >files
    while read -r file; do
      [ "$(head -c 4 "$file" | tail -c 3)" = ELF ] || continue
      LD_TRACE_LOADED_OBJECTS=1 /lib64/ld-linux-x86-64.so.2 "$file" 2>&1 | sed -n "s|^[[:space:]]*\([^ ]*\) .*|${file#$ours/binaries/} asks for \1|p"
    done <files >asked
    grep -vE " (linux-vdso|/lib64/ld-linux-x86-64|lib(c|m|dl|pthread|rt|resolv|util))\.so[.0-9]*$" asked |
      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org: relate 1.2.0 for x86-64 Linux does not start on a machine without libgcc_s.so.1
      grep -v "/relate/relate asks for libgcc_s.so.1$" >other
    sed -n "s|.*file=\([^ ]*\) .*dynamically loaded by $ours/binaries/\([^ ]*\) .*|\2 loads \1|p" loaded.* | grep -v " loads $ours/" >>other
    cat other
    is "what they unpack asks for no library but those of glibc, and libgcc_s.so.1 for Relate" [ "$(cut -d- -f1,2 asked | uniq | wc -l)" = 2 -a ! -s other ]

    lacks=
    for name in erlang-otp openssl gcc unicode elixir the-recs-files; do
      for folder in $ours/binaries/*; do [ -n "$(ls $folder/licenses/$name)" ] || lacks="$lacks $name"; done
    done
    for name in "$@" plug/LICENSE-plug_multipart; do [ -n "$(ls $ours/binaries/recs-service-*/licenses/$name)" ] || lacks="$lacks $name"; done
    for name in LICENSE THIRDPARTY-NOTICES.md; do [ -s $ours/binaries/recs-service-*/relate/$name ] || lacks="$lacks relate/$name"; done
    is "each carries the license of all it holds, and not the one of:$lacks" [ -z "$lacks" ]
    exit $failed
  ' sh $(sed -n 's/^  "\([a-z_]*\)": .*/\1/p' "$here/../service/mix.lock")
