#!/bin/sh
# ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
case "${HOME:-}" in
  /*) ;;
  *) echo "recs-db: HOME names no folder to unpack into" >&2; exit 1 ;;
esac
binaries="$HOME/.local/share/the-recs-files/binaries"
unpacked="$binaries/recs-db-@checksum@"
newline='
'
not_unpacked() {
  why=${1#"$newline"}
  echo "recs-db: $0 could not be unpacked into $binaries: ${why%%"$newline"*}" >&2
  exit 1
}
if [ ! -d "$unpacked" ]; then
  partial=$(exec 2>&1; mkdir -p "$binaries" && mktemp -d "$binaries/partial.XXXXXX") || not_unpacked "$partial"
  # docs/knowledge-base/bash-runs-a-scripts-exit-trap-when-a-signal-ends-it-and-zsh-run-as-sh-does-not-on-a-sigint-or-a-sigterm-so-a-script-that-must-clean-up-traps-each-signal-too.org: bash runs a script's EXIT trap when a signal ends it, and zsh run as sh does not on a SIGINT or a SIGTERM, so a script that must clean up traps each signal too
  trap 'rm -rf "$partial"' EXIT
  trap 'exit 129' HUP
  trap 'exit 130' INT
  trap 'exit 143' TERM
  said=$(exec 2>&1; tail -n +@lines@ "$0" | tar -xzf - -C "$partial") || not_unpacked "$said"
  mv -T "$partial" "$unpacked" 2>/dev/null || [ -d "$unpacked" ] || { echo "recs-db: $0 could not be put at $unpacked" >&2; exit 1; }
  rm -rf "$partial"
  trap - EXIT HUP INT TERM
fi
# docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org: A mix release names its node unless told not to, and the epmd it starts outlives it
unset ERL_LIBS ERL_FLAGS ERL_AFLAGS ERL_ZFLAGS ERL_OTP@otp@_FLAGS
export ROOTDIR="$unpacked" BINDIR="$unpacked/erts-@erts@/bin" EMU=beam PROGNAME=erl ERL_CRASH_DUMP_SECONDS=0
release="$unpacked/releases/@version@"
exec "$BINDIR/erlexec" +fnu +Bd -noshell -mode interactive \
  -boot "$release/start_clean" -boot_var RELEASE_LIB "$unpacked/lib" -config "$release/sys" -pa "$release/consolidated" \
  -s Elixir.RecsDb.Main binary -extra "$@"
