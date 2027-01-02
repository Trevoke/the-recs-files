#!/bin/sh
# IO-198 §platform: The files of a release of the recs files
# ADR-170 §Context: Write the records service in Elixir
set -eu
[ $# = 1 ] || { echo "usage: sh packaging/build-erlang.sh FOLDER" >&2; exit 2; }
[ ! -e "$1" ] || { echo "$0: $1 is there already" >&2; exit 1; }
for tool in podman curl; do command -v $tool >/dev/null || { echo "$0: needs $tool" >&2; exit 1; }; done
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$(dirname "$1")"
work=$(mktemp -d "$1.partial.XXXXXX")
container=recs-files-erlang-$$
trap 'podman rm --force --ignore --time 0 "$container" >/dev/null || true; rm -rf "$work"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

source=otp_src_28.5.0.11.tar.gz
curl -fsSL -o "$work/$source" "https://github.com/erlang/otp/releases/download/OTP-28.5.0.11/$source"
echo "8a16d1cc815be6c3ae327cfafb56bc84b309334867df2cf477e6778dd215d717  $work/$source" | sha256sum --check --quiet >&2

# docs/knowledge-base/an-erlang-otp-28-3-built-on-ubuntu-24-04-with-its-libcrypto-and-c-libraries-linked-in-asks-for-no-library-but-glibcs-at-2-38-and-runs-from-any-folder.org: An Erlang/OTP 28.3 built on Ubuntu 24.04 with its libcrypto and C++ libraries linked in asks for no library but glibc's, at 2.38, and runs from any folder
# docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
podman run --rm -i --sig-proxy=false --cgroups=disabled --name "$container" "$(cat "$here/ubuntu-24.04.image")" sh -euc '
  exec 3>&1 >&2
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -q
  apt-get install -yq --no-install-recommends gcc g++ make perl libssl-dev
  mkdir /source
  tar -xzf - -C /source --strip-components=1
  cd /source
  ./configure --prefix=/erlang --without-termcap --without-javac --without-odbc --without-wx --enable-builtin-zlib \
    --disable-dynamic-ssl-lib LIBS="-static-libgcc -static-libstdc++"
  make -j"$(nproc)"
  make install
  licenses=/erlang/lib/erlang/licenses
  mkdir -p $licenses/erlang-otp $licenses/openssl $licenses/gcc
  cp --parents LICENSE.txt LICENSES/* erts/emulator/*/LICEN[CS]E* erts/emulator/*/vendor.info erts/emulator/zlib/zlib.h \
    erts/emulator/beam/erl_posix_str.c lib/public_key/asn1/*.asn1 lib/stdlib/uc_spec/vendor.info $licenses/erlang-otp
  cp /usr/share/doc/libssl-dev/copyright /usr/share/common-licenses/Apache-2.0 $licenses/openssl
  cp /usr/share/doc/libstdc++-13-dev/copyright /usr/share/common-licenses/GPL-3 $licenses/gcc
  tar -C /erlang/lib/erlang -cf - . >&3
' <"$work/$source" >"$work/erlang.tar"
mkdir "$work/erlang"
tar -xf "$work/erlang.tar" -C "$work/erlang"
mv -T "$work/erlang" "$1"
