# Downloading recs-db and the service

The records are read and changed with two programs, `recs-db` and `recs-service`, the service. They come apart from the skills, as files of a release of the recs files, for x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`, and `libstdc++.so.6` of GCC 13.2 or later. Where either is missing, both are downloaded, from the release these skills are of: its tag stands after `tag=` in the command below. Take no other release, not even a newer one, and do not ask which to take. Where no tag stands there, these skills are of no release: tell the record keeper so, and stop.

1. See that this machine is one they run on:

       uname -sm; getconf GNU_LIBC_VERSION; PATH=$PATH:/usr/sbin:/sbin ldconfig -p | grep -F -e libgcc_s.so.1 -e libstdc++.so.6

   It says "Linux x86_64", then "glibc" and 2.39 or a later version, then where `libgcc_s.so.1` is and where `libstdc++.so.6` is. Where it does not, tell the record keeper which machines the programs are for, and stop.
2. Show the record keeper the command, say that it puts both programs in `~/.local/bin`, in place of any there by those names, and ask whether to run it. Wait. Where they do not agree, run nothing, and stop.

       (
       tag=v1.0.0-beta.2
       folder=$(mktemp -d) &&
       trap 'rm -rf "$folder"' EXIT &&
       cd "$folder" &&
       for file in recs-db-linux-amd64 recs-service-linux-amd64 SHA256SUMS; do
         curl -fsSLO "https://github.com/the-recs-files/the-recs-files/releases/download/$tag/$file" || { echo "$file was not downloaded"; exit 1; }
       done &&
       sha256sum --check --strict SHA256SUMS &&
       mkdir -p ~/.local/bin &&
       install -m 755 recs-db-linux-amd64 ~/.local/bin/recs-db &&
       install -m 755 recs-service-linux-amd64 ~/.local/bin/recs-service
       )

3. Run it. It stops at the first line that fails. Where it says that a file was not downloaded, or that a checksum failed, neither program is put in place: tell the record keeper which, and show them the command again. Where anything else failed, tell them what it said, and stop; where that is `install`, on `recs-service`, say that `recs-db` is in place and `recs-service` is not.
4. `command -v recs-db && command -v recs-service` then names both. Where it does not, `~/.local/bin` is not on the `PATH` your session began with. Tell the record keeper to have it on their `PATH`, which on some machines logging in again does, now that the folder is there; then to start their agent again, and to ask it for the same. Stop.
