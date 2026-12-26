#!/bin/sh
# IO-195 §program, §platform, §checksum: The files of a release of the recs files
# ADR-207 §Decision: Ship the binaries as files of a release on GitHub
set -eu
[ $# = 2 ] || { echo "usage: sh packaging/build-release.sh FOLDER ERLANG" >&2; exit 2; }
[ ! -e "$1" ] || { echo "$0: $1 is there already" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$(dirname "$1")"
work=$(mktemp -d "${1%/}.partial.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

[ -e "$2" ] || sh "$here/build-erlang.sh" "$2"
sh "$here/build-binary.sh" "$work" "$2"
sh "$here/test-binary.sh" "$work"
(cd "$work" && sha256sum recs-db-linux-amd64 recs-service-linux-amd64 >SHA256SUMS)
chmod 755 "$work"
mv -T "$work" "$1"
