#!/bin/sh
# IO-198 §platform: The files of a release of the recs files
# ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
set -eu
[ $# = 2 ] || { echo "usage: sh packaging/build-exla.sh FILE ERLANG" >&2; exit 2; }
command -v podman >/dev/null || { echo "$0: needs podman" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
deps=$here/../service/deps
[ -d "$deps/exla/cache/xla_extension" ] || { echo "$0: $deps/exla holds no XLA: mix deps.compile, run in service/, puts it there" >&2; exit 1; }
container=recs-files-exla-$$
trap 'podman rm --force --ignore --time 0 "$container" >/dev/null || true' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

# docs/knowledge-base/f2llm-v2-1-7b-run-from-elixir-gives-the-vectors-pytorch-gives-and-embeds-267-records-in-7-minutes-on-a-processor.org: EXLA starts inside a release packed as the service's binary is
# docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
tar -cf - -C "$deps" exla/Makefile exla/c_src exla/cache/xla_extension fine/c_include -C "$(cd "$2" && pwd)" usr/include |
  podman run --rm -i --sig-proxy=false --cgroups=disabled --name "$container" "$(cat "$here/ubuntu-24.04.image")" sh -euc '
    exec 3>&1 >&2
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q
    apt-get install -yq --no-install-recommends g++ make
    mkdir /source
    tar -xf - -C /source --no-same-owner
    cd /source/exla
    make -j"$(nproc)" cache/libexla.so EXLA_CPU_ONLY=1 MIX_ENV=prod EXLA_VERSION=release MIX_APP_PATH=/source/app CWD_RELATIVE_TO_PRIV_PATH=. \
      ERTS_INCLUDE_DIR=/source/usr/include FINE_INCLUDE_DIR=/source/fine/c_include
    cat cache/libexla.so >&3
  ' >"$1"
[ -s "$1" ]
