#!/bin/sh
# ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own
case "${HOME:-}" in
  /*) ;;
  *) echo "recs-db: HOME names no folder to unpack into" >&2; exit 1 ;;
esac
binaries="$HOME/.local/share/the-recs-files/binaries"
unpacked="$binaries/recs-db-@checksum@"
if [ ! -d "$unpacked" ]; then
  mkdir -p "$binaries" && partial=$(mktemp -d "$binaries/partial.XXXXXX") || exit 1
  trap 'rm -rf "$partial"' EXIT
  trap 'exit 129' HUP
  trap 'exit 130' INT
  trap 'exit 143' TERM
  tail -n +@lines@ "$0" | tar -xzf - -C "$partial" || { echo "recs-db: $0 could not be unpacked into $binaries" >&2; exit 1; }
  mv -T "$partial" "$unpacked" 2>/dev/null || [ -d "$unpacked" ] || { echo "recs-db: $0 could not be put at $unpacked" >&2; exit 1; }
  rm -rf "$partial"
  trap - EXIT HUP INT TERM
fi
# docs/knowledge-base/a-mix-release-names-its-node-unless-told-not-to-and-the-epmd-it-starts-outlives-it.org: A mix release names its node unless told not to, and the epmd it starts outlives it
unset ERL_LIBS ERL_FLAGS ERL_AFLAGS ERL_ZFLAGS
export ROOTDIR="$unpacked" BINDIR="$unpacked/erts-@erts@/bin" EMU=beam PROGNAME=erl ERL_CRASH_DUMP_SECONDS=0
release="$unpacked/releases/@version@"
exec "$BINDIR/erlexec" +fnu +Bd -noshell -mode interactive \
  -boot "$release/start_clean" -boot_var RELEASE_LIB "$unpacked/lib" -config "$release/sys" -pa "$release/consolidated" \
  -s Elixir.RecsDb.Main binary -extra "$@"
