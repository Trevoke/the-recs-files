#!/bin/sh
# ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
program=@program@
case $program in
  recs-db) says=recs-db main=Elixir.RecsDb.Main ;;
  # UI-143: The reply the service gives when a start fails
  recs-service) says='the service did not start' main=Elixir.RecsService.Start ;;
esac
newline='
'
partial=
not_started() {
  why=${2#"$newline"}
  echo "$says: $1${why%%"$newline"*}" >&2
  exit 1
}
stopped() {
  # UC-251 §1a, §1a1: Start the records service
  # UI-143 §4: The reply the service gives when a start fails
  # IO-185 §1: Exit status and stream of a start that fails
  [ $program = recs-db ] || not_started 'it was stopped first'
  exit "$1"
}
# docs/knowledge-base/bash-runs-a-scripts-exit-trap-when-a-signal-ends-it-and-zsh-run-as-sh-does-not-on-a-sigint-or-a-sigterm-so-a-script-that-must-clean-up-traps-each-signal-too.org: bash runs a script's EXIT trap when a signal ends it, and zsh run as sh does not on a SIGINT or a SIGTERM, so a script that must clean up traps each signal too
trap 'case $partial in /*) rm -rf "$partial" ;; esac' EXIT
trap 'stopped 129' HUP
trap 'stopped 130' INT
trap 'stopped 143' TERM

case "${HOME:-}" in
  /*) ;;
  *) not_started 'HOME names no folder to unpack into' ;;
esac
ours="$HOME/.local/share/the-recs-files"
binaries="$ours/binaries"
unpacked="$binaries/$program-@checksum@"
if [ ! -d "$unpacked" ]; then
  not_unpacked="$0 could not be unpacked into $binaries: "
  partial=$(exec 2>&1; mkdir -p "$binaries" && mktemp -d "$binaries/partial.XXXXXX") || not_started "$not_unpacked" "$partial"
  said=$(exec 2>&1; tail -n +@lines@ "$0" | tar -xzf - -C "$partial") || not_started "$not_unpacked" "$said"
  mv -T "$partial" "$unpacked" 2>/dev/null || [ -d "$unpacked" ] || not_started "$0 could not be put at $unpacked"
  rm -rf "$partial"
  partial=
fi

if [ $program = recs-service ]; then
  # ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary
  carried="$unpacked/relate/relate"
  relate="$ours/bin/relate"
  export RECS_RELATE_BIN="${RECS_RELATE_BIN:-$carried}"
  if ! cmp -s "$carried" "$relate" 2>/dev/null; then
    not_put="Relate could not be put at $relate: "
    partial=$(exec 2>&1; mkdir -p "$ours/bin" && mktemp "$ours/bin/partial.XXXXXX") || not_started "$not_put" "$partial"
    said=$(exec 2>&1; cp "$carried" "$partial" && chmod 755 "$partial" && mv -fT "$partial" "$relate") || not_started "$not_put" "$said"
    partial=
  fi
fi

# docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org: A mix release names its node unless told not to, and the epmd it starts outlives it
unset ERL_LIBS ERL_FLAGS ERL_AFLAGS ERL_ZFLAGS ERL_OTP@otp@_FLAGS
export ROOTDIR="$unpacked" BINDIR="$unpacked/erts-@erts@/bin" EMU=beam PROGNAME=erl ERL_CRASH_DUMP_SECONDS=0
# docs/knowledge-base/the-crypto-of-erlang-otp-28-3-asks-for-openssls-legacy-provider-as-it-loads-and-takes-the-machines-with-the-machines-libcrypto-unless-openssl-modules-names-another-folder.org: The crypto of Erlang/OTP 28.3 asks for OpenSSL's legacy provider as it loads, and takes the machine's, with the machine's libcrypto, unless OPENSSL_MODULES names another folder
export OPENSSL_MODULES="$unpacked/lib"
release="$unpacked/releases/@version@"
trap - EXIT HUP INT TERM
exec "$BINDIR/erlexec" +fnu +Bd -noshell -mode interactive \
  -boot "$release/start_clean" -boot_var RELEASE_LIB "$unpacked/lib" -config "$release/sys" -pa "$release/consolidated" \
  -s "$main" binary -extra "$@"
