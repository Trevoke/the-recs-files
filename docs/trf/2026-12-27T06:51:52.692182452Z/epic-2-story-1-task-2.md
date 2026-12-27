---
carried-out: 92d099001f0dd7014f6fba3e0ddfefa88d396b5a
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-lean-fetched in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Every run of tests is in a network, a HOME and a TMPDIR of its own, for `BR-247: Reification checks run on a records store of their own`. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

Podman is run outside env.sh, since its image is under the true HOME; the container has a HOME and no network of its own. The containers and images that were there before are left alone.
1. The tools, with the Lean 4.37.1 that is on this machine already. `block 1 >$P/env.sh` once; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; `(. $P/env.sh; $RECS_LEAN_BIN --version)` says "Lean (version 4.37.1"; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.

       main=/home/stag/src/workbench/recs-files-relatedb
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       lean=$(ls -d ~/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       export RECS_LEAN_BIN=$lean

2. The binaries, with the code of task 1, built with an Erlang of `packaging/build-erlang.sh`: `block 2 >$P/build.sh; (. $P/env.sh; bash $P/build.sh)` ends with the two files listed.

       main=/home/stag/src/workbench/recs-files-relatedb
       erlang=$(ls -d $main/.worktrees/*/.erlang 2>/dev/null | head -1)
       [ -n "$erlang" ] || { erlang=$P/erlang; HOME=$(getent passwd "$(id -u)" | cut -d: -f6) sh packaging/build-erlang.sh $erlang >$P/out/erlang 2>&1; }
       sh packaging/build-binary.sh $P/binaries $erlang >$P/out/build 2>&1 || tail -20 $P/out/build
       ls $P/binaries

3. See packaging/test-binary.sh fail as it is, for `BR-242: Code is written only after a failing test of it`: `sh packaging/test-binary.sh $P/binaries` says "NO: recs-db is answered by the service", since the first start in a container with no network cannot fetch Lean.

4. Have it see that first start refused, for `UC-274 §2g1a: Start the records service`, then put a stand-in for Lean in its place and go on as before; and have README.md say what the first start does, for `ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start`: `block 4 >$P/edit.py; python3 $P/edit.py`. `sh packaging/test-binary.sh $P/binaries` then ends with 0, and each of its six findings opens with "yes:", the first being "yes: a first start with no network says that it fetches Lean, and then why it did not start, with 1".

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('packaging/test-binary.sh', [
       ("""# ADR-214 §Consequences: Carry Relate inside the service's binary
       set -eu""", """# ADR-214 §Consequences: Carry Relate inside the service's binary
       # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
       set -eu"""),
       ('''    cd /root

           LD_DEBUG''', r'''    cd /root

           # UC-274 §2g, §2g1, §2g1a: Start the records service
           # UI-153: The reply the service gives when it fetches what its binary does not carry
           # UI-154 §14: The reply the service gives when a start fails
           recs-service >first.said 2>&1; ended=$?
           cat first.said
           version=$(sed -n "1s/^the service is fetching Lean \([0-9.]*\) before it starts: [0-9]* MB$/\1/p" first.said)
           is "a first start with no network says that it fetches Lean, and then why it did not start, with 1" \
             [ $ended = 1 -a -n "$version" -a "$(sed "1d; s/https:[^ ]*:/ADDRESS:/" first.said)" = "the service did not start: Lean $version could not be fetched from ADDRESS: no address for github.com" ]
           mkdir -p $ours/lean-$version/bin && : >$ours/lean-$version/bin/lean

           LD_DEBUG'''),
       ])

       swap('README.md', [
       ('''Ctrl-C stops it.
       ''', '''Ctrl-C stops it.

       The service compiles data descriptions with Lean 4.37.1, which its binary does
       not carry. The first start on a machine downloads it from its release on GitHub,
       says so, and answers once it has it: 661 MB to download, and 3.3 GB on disk, in
       `~/.local/share/the-recs-files/lean-4.37.1/`. While it unpacks it, it needs 4 GB
       of disk and half a gigabyte of memory. A start that cannot download it is
       refused, and says why. Later starts, and those of another system's service, find
       it there and need no network. `RECS_LEAN_BIN` names a `lean` program to use in
       its place, and nothing is then downloaded.
       '''),
       ('''`RECS_LEAN_BIN` names the `lean` program of Lean 4.37.1, which the service
       compiles data descriptions with. Without it, the service looks for
       `~/.local/share/the-recs-files/lean/bin/lean`; where Lean is not there, it applies
       no change that proposes a data description.
       ''', '''`RECS_LEAN_BIN` names the `lean` program of Lean 4.37.1. Without it, the tests look
       for the one the service downloads; they download none, and those that compile a
       data description fail where it is not there.
       '''),
       ])

5. The tests of a start, on the binary: `block 5 >$P/binary.sh; bash $P/binary.sh` gives "80 tests, 0 failures"; run it in the background, with its output in a file, by the tool that runs commands and not with `&`, which has a shell ignore a Ctrl-C the tests send. It takes some minutes.

       (. $P/env.sh; export RECS_SERVICE_BINARY=$P/binaries/recs-service-linux-amd64; cd service && own_network mix test test/recs_service/binary_test.exs test/recs_service/start_test.exs test/recs_service/fetch_test.exs) >$P/out/binary.txt 2>&1
       tail -1 $P/out/binary.txt; grep -A6 '^  [0-9]*) ' $P/out/binary.txt | cut -c1-250

6. The true first start, once, with this machine's network, for `UC-274 §2g, §2g1: Start the records service`: `block 6 >$P/first.sh; bash $P/first.sh` says "the service is fetching Lean 4.37.1 before it starts: 661 MB", then "[]" as the service answers, which took half a minute where this plan was tried, then "Lean (version 4.37.1" and what follows, "lean-4.37.1" beside "bin" and "binaries", and, of the second start, "[]" alone. It needs 5 GB in $P.

       first() {
         (cd $P/system && exec env -i PATH="$PATH" HOME=$P/first RECS_STORE=$P/system/store RECS_PLACE=http://127.0.0.1:14877 $P/binaries/recs-service-linux-amd64 >$P/out/first.out 2>$P/out/first.err) &
         service=$!
         until curl -s -m 2 http://127.0.0.1:14877/projections/ADR >$P/out/answer || ! kill -0 $service 2>/dev/null; do sleep 1; done
         cat $P/out/first.err $P/out/answer; echo
         kill $service; wait $service
       }
       mkdir -p $P/first $P/system $P/out
       first
       $P/first/.local/share/the-recs-files/lean-4.37.1/bin/lean --version
       ls $P/first/.local/share/the-recs-files
       first

7. Commit by name: `block 7 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git commit -q -m "packaging, README.md: the service's binary is seen to say that it fetches Lean, and the README says what a first start downloads (ADR-213)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- packaging/test-binary.sh README.md
