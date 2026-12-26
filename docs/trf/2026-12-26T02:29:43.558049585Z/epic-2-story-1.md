---
reviewed: 0d940682ca88bd422aafd95c7c115fa9feb63e1e
---
The tasks of user story 1 of epic-2.md, in order: each rests on the one before.

1. One command builds, once, an Erlang/OTP 28.3 that asks for no library but glibc's, in a folder git ignores, with the texts of the licenses of what is in it, for `ADR-170 §Context: Write the records service in Elixir`, `IO-193 §platform: The files of a release of the recs files` and `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own`, "each platform's binaries are built on that platform". From inferences 351 to 353. Files: packaging/build-erlang.sh, packaging/ubuntu-24.04.image, .gitignore and two entries of docs/knowledge-base/.
2. The command that builds both binaries builds them with that Erlang where it is given its folder, and another runs them in a container of Ubuntu 24.04 that has no Erlang and none of the libraries inference 331 names, for `ADR-170 §Context: Write the records service in Elixir`, `IO-193 §platform: The files of a release of the recs files` and `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`. From inferences 351, 354 and 355. Files: packaging/build-binary.sh, packaging/binary-start.sh, packaging/test-binary.sh, README.md and one entry of docs/knowledge-base/.
3. Each binary built with that Erlang carries the license of all it holds, for `ADR-209 §Consequences: Carry Relate inside the service's binary`. From inference 356. Files: packaging/build-binary.sh, packaging/test-binary.sh and README.md.
