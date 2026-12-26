#!/bin/sh
# ADR-208 §Decision: Build each binary with mix release, started by a program of our own
# IO-193 §program, §platform: The files of a release of the recs files
set -eu
[ $# = 1 ] || { echo "usage: sh packaging/build-binary.sh FOLDER" >&2; exit 2; }
[ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
binary=$(cd "$1" && pwd)/recs-db-linux-amd64
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

(cd "$here/../recs_db" && MIX_ENV=prod mix release recs_db --quiet --path "$work/release")
rm "$work/release/releases/COOKIE"
read -r erts version <"$work/release/releases/start_erl.data" || [ -n "$version" ]
otp=$(cd "$here/../recs_db" && erl -noshell -eval 'io:put_chars(erlang:system_info(otp_release)), halt().')
find "$work/release" -type f \( -path '*/erts-*/bin/*' -o -name '*.so' \) -exec sh -c 'for f; do case $(head -c4 "$f" | tail -c3) in ELF) strip "$f" ;; esac; done' sh {} +
tar -C "$work/release" --sort=name --mode=u=rwX,go=rX --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | gzip -9n >"$work/packed"

checksum=$(sha256sum "$work/packed" | cut -d' ' -f1)
lines=$(($(wc -l <"$here/binary-start.sh") + 1))
sed -e "s/@checksum@/$checksum/" -e "s/@lines@/$lines/" -e "s/@erts@/$erts/" -e "s/@otp@/$otp/" -e "s/@version@/$version/" "$here/binary-start.sh" >"$work/binary"
cat "$work/packed" >>"$work/binary"
chmod 755 "$work/binary"
mv "$work/binary" "$binary"
