#!/bin/sh
# ADR-230 §Decision: Build each binary with mix release, started by a program of our own
# IO-198 §program, §platform: The files of a release of the recs files
set -eu
[ $# = 1 ] || [ $# = 2 ] || { echo "usage: sh packaging/build-binary.sh FOLDER [ERLANG]" >&2; exit 2; }
[ "$(uname -sm)" = "Linux x86_64" ] || { echo "$0: builds for linux-amd64 alone, on x86-64 Linux" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
erlang=
if [ $# = 2 ]; then
  [ -x "$2/bin/erl" ] || { echo "$0: $2 holds no Erlang: sh packaging/build-erlang.sh $2 builds it" >&2; exit 1; }
  erlang=$(cd "$2" && pwd)
  PATH=$erlang/bin:$PATH
fi
mkdir -p "$1"
folder=$(cd "$1" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# ADR-214 §Decision, §Consequences: Carry Relate inside the service's binary
carry_relate() {
  mkdir "$1"
  cp "${RECS_RELATE_BIN:-$here/../.relate/bin/relate}" "$1/relate-linux-amd64"
  (cd "$1" && sha256sum --check --quiet --ignore-missing "$here/relate/SHA256SUMS") >&2
  mv "$1/relate-linux-amd64" "$1/relate"
  chmod 755 "$1/relate"
  cp "$here/relate/LICENSE" "$here/relate/THIRDPARTY-NOTICES.md" "$1/"
}

# ADR-214 §Consequences: Carry Relate inside the service's binary
carry_licenses() {
  cp -r "$erlang/licenses" "$1/licenses"
  mkdir "$1/licenses/elixir" "$1/licenses/unicode" "$1/licenses/the-recs-files"
  cp "$(cd "$2" && elixir -e 'IO.write(:code.lib_dir(:elixir))')/../../LICENSE" "$1/licenses/elixir/"
  cp "$here/../LICENSE" "$1/licenses/the-recs-files/"
  for name in fine xla; do [ ! -d "$2/deps/$name" ] || { mkdir "$1/licenses/$name" && cp "$2/deps/$name/LICENSE" "$1/licenses/$name/"; }; done
  sed -n '/^UNICODE LICENSE V3$/,/^```$/{/^```$/!p}' "$here/relate/THIRDPARTY-NOTICES.md" >"$1/licenses/unicode/LICENSE"
  for library in "$1"/lib/*; do
    name=${library##*/} name=${name%-*}
    [ -d "$2/deps/$name" ] || continue
    mkdir "$1/licenses/$name"
    find "$2/deps/$name" -maxdepth 1 \( -name 'LICENSE*' -o -name 'NOTICE*' \) -exec cp {} "$1/licenses/$name/" \;
    [ -n "$(command ls "$1/licenses/$name")" ] || cp "$2/deps/$name/README.md" "$1/licenses/$name/"
  done
  # docs/knowledge-base/the-libraries-of-xla-0-12-0-and-tokenizers-0-5-2-hold-code-of-others-and-neither-ships-their-notices.org: The libraries of xla 0.12.0 and tokenizers 0.5.2 hold code of others, and neither ships their notices
  for name in xla tokenizers; do
    [ -d "$1/licenses/$name" ] || continue
    given=$(sed -n "s/^  \"$name\": {:hex, :$name, \"\([^\"]*\)\".*/\1/p" "$2/mix.lock")
    head -n 1 "$here/$name/THIRDPARTY-NOTICES" | grep -qxF "Third-party notices of $name $given" || {
      echo "$0: packaging/$name/THIRDPARTY-NOTICES is not of $name $given, which the service has: gather its notices anew" >&2
      exit 1
    }
    cp "$here/$name/THIRDPARTY-NOTICES" "$1/licenses/$name/"
  done
  [ ! -d "$1/licenses/castore" ] || cp "$here/castore/NOTICE-cacerts" "$1/licenses/castore/"
  [ ! -d "$1/licenses/plug" ] || sed -n '/^%%/!q;p' "$2/deps/plug/src/plug_multipart.erl" >"$1/licenses/plug/LICENSE-plug_multipart"
}

build() {
  program=$1 source=$here/../$2 made=$work/$1
  # docs/knowledge-base/boltx-0-0-6s-packer-any-holds-a-number-elixir-draws-as-it-compiles-so-its-bytes-differ-from-one-compile-to-the-next-unless-the-vm-has-one-scheduler.org: boltx 0.0.6's Packer.Any holds a number Elixir draws as it compiles, so its bytes differ from one compile to the next unless the VM has one scheduler
  (cd "$source" && MIX_ENV=prod MIX_BUILD_PATH="$made/build" ERL_FLAGS='+S 1:1' mix release --quiet --path "$made/release")
  rm "$made/release/releases/COOKIE"
  read -r erts version <"$made/release/releases/start_erl.data" || [ -n "$version" ]
  otp=$(cd "$source" && erl -noshell -eval 'io:put_chars(erlang:system_info(otp_release)), halt().')
  # IO-198 §platform: The files of a release of the recs files
  [ "$program" = recs-db ] || [ -z "$erlang" ] || for library in "$made"/release/lib/exla-*/priv/libexla.so; do
    sh "$here/build-exla.sh" "$made/libexla.so" "$erlang"
    mv -f "$made/libexla.so" "$library"
  done
  find "$made/release" -name '*.so' -exec chmod u+w {} +
  find "$made/release" -type f \( -path '*/erts-*/bin/*' -o -name '*.so' \) -exec sh -c 'for f; do case $(head -c4 "$f" | tail -c3) in ELF) strip "$f" ;; esac; done' sh {} +
  [ "$program" = recs-db ] || carry_relate "$made/release/relate"
  [ -z "$erlang" ] || carry_licenses "$made/release" "$source"
  tar -C "$made/release" --sort=name --mode=u=rwX,go=rX --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - . | gzip -9n >"$made/packed"
  checksum=$(sha256sum "$made/packed" | cut -d' ' -f1)
  lines=$(($(wc -l <"$here/binary-start.sh") + 1))
  sed -e "s/@program@/$program/" -e "s/@checksum@/$checksum/" -e "s/@lines@/$lines/" -e "s/@erts@/$erts/" -e "s/@otp@/$otp/" -e "s/@version@/$version/" "$here/binary-start.sh" >"$made/binary"
  cat "$made/packed" >>"$made/binary"
  chmod 755 "$made/binary"
  mv "$made/binary" "$folder/$program-linux-amd64"
}

build recs-db recs_db
build recs-service service
