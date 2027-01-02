#!/bin/sh
# IO-198 §platform: The files of a release of the recs files
# ADR-170 §Context: Write the records service in Elixir
# ADR-214 §Consequences: Carry Relate inside the service's binary
# ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
set -eu
[ $# = 1 ] || { echo "usage: sh packaging/test-binary.sh FOLDER" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
# docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
tar -cf - -C "$1" recs-db-linux-amd64 recs-service-linux-amd64 -C "$here/../service/test/support" small_model |
  podman run --rm -i --cgroups=disabled --network none --name "recs-files-binary-$$" "$(cat "$here/ubuntu-24.04.image")" sh -uc '
    failed=0
    is() { said=$1; shift; if "$@"; then echo "yes: $said"; else echo "NO: $said"; failed=1; fi; }
    tar -xf - -C /usr/local/bin && mv /usr/local/bin/small_model /root/
    cd /usr/local/bin && mv recs-db-linux-amd64 recs-db && mv recs-service-linux-amd64 recs-service
    cd /usr/lib/x86_64-linux-gnu && rm -r libcrypto.so* libssl.so* libncurses*.so* libtinfo.so* libz.so*
    export LC_ALL=C.UTF-8 RECS_STORE=/root/store
    ours=/root/.local/share/the-recs-files
    cd /root

    # UC-313 §2g, §2g1, §2g1a: Start the records service
    # UI-186 §1: The reply the service gives as it starts
    # UI-158 §14: The reply the service gives when a start fails
    recs-service >first.said 2>&1; ended=$?
    cat first.said
    version=$(sed -n "1s/^the service is fetching Lean \([0-9.]*\) before it starts: [0-9]* MB$/\1/p" first.said)
    is "a first start with no network says that it fetches Lean, and then why it did not start, with 1" \
      [ $ended = 1 -a -n "$version" -a "$(sed "1d; s/https:[^ ]*:/ADDRESS:/" first.said)" = "the service did not start: Lean $version could not be fetched from ADDRESS: no address for github.com" ]
    mkdir -p $ours/lean-$version/bin && : >$ours/lean-$version/bin/lean
    recs-service >second.said 2>&1; ended=$?
    cat second.said
    model=$(sed -n "2s|.*/\([^/]*\)/resolve/\([0-9a-f]*\)/config.json: .*|\1-\2|p" second.said)
    is "a start that finds Lean and no model says that it fetches it, and then why it did not start, with 1" \
      [ $ended = 1 -a -n "$model" -a "$(sed "s/https:[^ ]*:/ADDRESS:/; s/${model%-*}/MODEL/; s/: [0-9]* MB$/: SIZE/" second.said)" = "the service is fetching MODEL before it starts: SIZE
the service did not start: MODEL could not be fetched from ADDRESS: no address for huggingface.co" ]
    # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
    mv small_model $ours/$model

    LD_DEBUG=files LD_DEBUG_OUTPUT=/root/loaded recs-service >service.said 2>&1 &
    service=$!
    tries=0
    until recs-db proposals >said 2>&1 || [ $tries = 60 ] || ! kill -0 $service; do tries=$((tries + 1)); sleep 1; done
    is "recs-db is answered by the service" recs-db proposals
    # BR-280: A search gives up to ten standing records nearest in meaning
    is "a search is compared, with the model" [ "$(recs-db --json search loan)" = "{\"found\":[],\"nearest\":[],\"standing\":0,\"without_vector\":0}" ]
    is "the relate at bin/relate copies the records store" $ours/bin/relate clone $RECS_STORE copy
    kill -TERM $service; sent=$?
    wait $service
    is "a SIGTERM stops the service, with 0" [ $sent$? = 00 ]
    cat said service.said
    # UI-186 §3: The reply the service gives as it starts
    is "the service says that it loads the model and then where it answers, and no more" \
      [ "$(grep -E "^the service |Running" service.said)" = "the service is loading ${model%-*} before it starts
the service answers at http://127.0.0.1:4790" ]

    find $ours/binaries -type f >files
    while read -r file; do
      [ "$(head -c 4 "$file" | tail -c 3)" = ELF ] || continue
      LD_TRACE_LOADED_OBJECTS=1 /lib64/ld-linux-x86-64.so.2 "$file" 2>&1 | sed -n "s|^[[:space:]]*\([^ ]*\) .*|${file#$ours/binaries/} asks for \1|p"
    done <files >asked
    grep -vE " (linux-vdso|/lib64/ld-linux-x86-64|lib(c|m|dl|pthread|rt|resolv|util))\.so[.0-9]*$" asked |
      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org: relate 1.2.0 for x86-64 Linux does not start on a machine without libgcc_s.so.1
      grep -vE "/(relate/relate|priv/.*[.]so) asks for libgcc_s[.]so[.]1$" |
      grep -vE "/lib/(exla|tokenizers)-[^/]*/priv/.*[.]so asks for libstdc[+][+][.]so[.]6$" |
      grep -vE "/libexla[.]so asks for libxla_extension[.]so$" >other
    # IO-198 §platform: The files of a release of the recs files
    is "the libraries that run the model ask for a libstdc++ of GCC 13.2 or older" [ -z "$(grep -lE "GLIBCXX_3[.]4[.](3[3-9]|[4-9][0-9])|CXXABI_1[.]3[.](1[5-9]|[2-9][0-9])" $(find $ours/binaries/recs-service-*/lib/exla-* $ours/binaries/recs-service-*/lib/tokenizers-* -name "*.so"))" ]
    sed -n "s|.*file=\([^ ]*\) .*dynamically loaded by $ours/binaries/\([^ ]*\) .*|\2 loads \1|p" loaded.* | grep -v " loads $ours/" >>other
    cat other
    is "what they unpack asks for no library but those of glibc, libgcc_s.so.1, and libstdc++.so.6 for the model" [ "$(cut -d- -f1,2 asked | uniq | wc -l)" = 2 -a ! -s other ]

    lacks=
    for name in erlang-otp openssl gcc unicode elixir the-recs-files; do
      for folder in $ours/binaries/*; do [ -n "$(ls $folder/licenses/$name)" ] || lacks="$lacks $name"; done
    done
    for name in "$@" fine xla xla/THIRDPARTY-NOTICES tokenizers/THIRDPARTY-NOTICES castore/NOTICE-cacerts plug/LICENSE-plug_multipart; do
      case $name in fine | xla | */*) ;; *) [ -d $ours/binaries/recs-service-*/lib/$name-[0-9]* ] || continue ;; esac
      [ -n "$(ls $ours/binaries/recs-service-*/licenses/$name)" ] || lacks="$lacks $name"; done
    for name in LICENSE THIRDPARTY-NOTICES.md; do [ -s $ours/binaries/recs-service-*/relate/$name ] || lacks="$lacks relate/$name"; done
    is "each carries the license of all it holds, and not the one of:$lacks" [ -z "$lacks" ]
    exit $failed
  ' sh $(sed -n 's/^  "\([a-z_]*\)": .*/\1/p' "$here/../service/mix.lock")
