# Parked: relate serve outlives a killed service

When the BEAM is killed with SIGKILL, the `relate serve` it started keeps
running, reparented to pid 1, and holds the store's lock.

- `relate-serve-outlives-a-killed-service.patch`: a red test showing it, and
  `RelateProcess.command/3` split out so a wrapper can be put in front.
- `relate-wrapper.sh`: the wrapper from Elixir's `Port` docs, "Orphan operating
  system processes". Not yet wired in or tested. With it, the test's `pgrep -f`
  pattern matches both bash and relate, so it must be narrowed to relate.

Parked 2026-11-28 as off the path to the reshape.
