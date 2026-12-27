---
carried-out: 7f2d6c0b2df6d8e59556129c4cef27c5a0670925
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-model in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first; one P can serve every task of this user story, one after another. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `tools` prints that of task 2 that names the tools, and `suite` that which runs the whole suite. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. The model in ~/.cache/the-recs-files-model/ is read, and never changed. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-5.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       tools() { (plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-2.md; block 1); }
       suite() { tools; echo '(cd service && MIX_ENV=test mix compile >$P/out/compile 2>&1)'; (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block 5); }

podman keeps its images in the home folder of whoever runs it, so the two scripts that use it are given the real one; neither runs a binary there. `erl=/home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-26-binaries-epic-2-story-3/.erlang` names an Erlang that packaging/build-erlang.sh built.
1. The tools: `tools >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; and `(. $P/env.sh; cd service && mix deps.get --check-locked >$P/out/deps 2>&1; echo $?)`, which needs the network, gives 0.
2. The tests, for `IO-198 §platform: The files of a release of the recs files`, `ADR-218 §Decision, §Consequences: Read each text in pieces of up to 256 tokens to make its vector`, `BR-280: A search gives up to ten standing records nearest in meaning`, `BR-283: The service starts only where the memory its model takes is free` and `BR-284: No record change waits for a standing record's vector`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see that no binary can be built, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; export HOME=$real; unset XDG_CONFIG_HOME; sh packaging/build-binary.sh $P/built $erl) >$P/out/built 2>&1; echo $?` gives 1, as strip may not write to a library it is given, after a minute or two in which it compiles EXLA and downloads XLA, 162 MB.

       from pathlib import Path

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/test/support/test_binary.ex', [('''  # ADR-214 §Consequences: Carry Relate inside the service's binary
         def relate(home)''', '''  # ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start
         # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
         def put_model(home, from \\\\ RecsService.SmallModel.folder()) do
           put = model(home)

           with true <- String.starts_with?(home, "/") and not File.exists?(put), :ok <- File.mkdir_p(Path.dirname(put)), do: File.ln_s!(from, put)
         end

         def model(home), do: Path.join([home, ".local/share/the-recs-files", RecsService.Config.pinned_model().folder])

         # ADR-214 §Consequences: Carry Relate inside the service's binary
         def relate(home)''')])
       swap('service/test/support/relate_case.ex', [
       ('''    if env["HOME"], do: File.mkdir_p!(env["HOME"])
       ''', '''    if env["HOME"], do: File.mkdir_p!(env["HOME"])
           if binary && env["HOME"], do: RecsService.TestBinary.put_model(env["HOME"])
       '''),
       ('''      for put <- ["binaries", "bin"], do: File.rm_rf!(''', '''      for put <- ["binaries", "bin", RecsService.Config.pinned_model().folder], do: File.rm_rf!('''),
       ])
       swap('service/test/test_helper.exs', [('''ExUnit.start(exclude: if(RecsService.TestBinary.path(), do: [], else: [:binary]))''', '''ExUnit.start(exclude: if(RecsService.TestBinary.path(), do: [], else: [:binary]) ++ if(System.get_env("RECS_TEST_MODEL"), do: [], else: [:model]))''')])
       Path('service/test/recs_service/model_binary_test.exs').write_text('''# ADR-216: Embed the records' text with F2LLM-v2-1.7B
       defmodule RecsService.ModelBinaryTest do
         use ExUnit.Case, async: false

         import RecsService.RelateCase
         alias RecsService.TestBinary

         @moduletag :binary
         @moduletag :model
         @moduletag timeout: 300_000

         defp search(port, words), do: port |> http_get("/search?nearest=true&q=" <> URI.encode_www_form(words)) |> String.split("\\r\\n\\r\\n") |> List.last() |> JSON.decode!()

         defp change!(port, body) do
           {:ok, {{_, 200, _}, _, answer}} =
             :httpc.request(:post, {~c"http://127.0.0.1:#{port}/changes", [], ~c"application/json", JSON.encode!(body)}, [], body_format: :binary)

           JSON.decode!(answer)
         end

         defp stands!(port, rules) do
           records = Enum.concat(rules, use_case_leading_to(rules, "?all"))
           %{"proposal" => proposal} = change!(port, %{"op" => "propose", "title" => "Rules", "source" => "?all", "records" => records})
           change!(port, %{"op" => "agree", "proposal" => proposal})
         end

         defp rule(handle, title, text), do: draft("BR", handle, %{"title" => title, "text" => text})

         test "with the model itself, a search in other words finds the record that says it, waits for no more than a piece of a long one, and the service takes no more memory than its start asks for" do
           {home, store} = {make_folder!("recs-test-home"), Path.join(make_folder!("recs-test-store-parent"), "store")}
           TestBinary.put_model(home, System.fetch_env!("RECS_TEST_MODEL"))
           {:answering, %{service: {{os_pid, _}, _}, http_port: port}} = service = run_service(%{"HOME" => home, "RECS_STORE" => store})

           stands!(port, [
             rule("?twice", "A loan renews twice", "Rule: A borrower keeps a book for a second and a third period of three weeks, and no longer."),
             rule("?late", "A late book is fined", "Rule: Each day after the day a book is due costs its borrower ten cents."),
             rule("?shelf", "A book has one shelf mark", "Rule: The mark on its spine says where the book stands.")
           ])

           assert wait_until(fn -> search(port, "prolong")["without_vector"] == 0 end, 3_000)
           # BR-280 §1: A search gives up to ten standing records nearest in meaning
           assert %{"found" => [], "nearest" => [%{"title" => "A loan renews twice"} | _]} = search(port, "prolong")
           assert %{"nearest" => [%{"title" => "A late book is fined"} | _]} = search(port, "penalty for overdue returns")

           line = "The librarian writes in the ledger who holds the book, from which day and until which day.\\n"
           stands!(port, [rule("?long", "The ledger", String.duplicate(line, 200))])
           Process.sleep(1_000)
           {took, %{"nearest" => nearest, "without_vector" => without}} = :timer.tc(fn -> search(port, "prolong") end, :millisecond)
           # BR-284 §6: No record change waits for a standing record's vector
           assert nearest != [] and without > 0 and took < 5_000, "a search is answered while the vector of a record of some 15 pieces is made, in #{took} ms"
           assert wait_until(fn -> search(port, "prolong")["without_vector"] == 0 end, 12_000)

           [_, peak] = Regex.run(~r/VmHWM:\\s+(\\d+) kB/, File.read!("/proc/#{os_pid}/status"))
           # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
           # BR-283: The service starts only where the memory its model takes is free
           assert String.to_integer(peak) * 1024 < RecsService.Config.pinned_model().memory - 1_000_000_000, "it held #{peak} kB at most, and leaves room for the records store"

           stop_service(service)
           {:answering, %{http_port: port}} = again = run_service(%{"HOME" => home, "RECS_STORE" => store})
           # BR-284: No record change waits for a standing record's vector
           assert search(port, "prolong")["without_vector"] == 0, "a second start makes no vector again"
           stop_service(again)
         end
       end
       ''', encoding='utf-8')

3. The code, and what README and the release say, for `IO-198 §platform: The files of a release of the recs files`, `ADR-213 §Decision, §Consequences: Fetch what the service's binary does not carry at its first start`, `ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B` and `ADR-214 §Consequences: Carry Relate inside the service's binary`: `block 3 >$P/code.py; python3 $P/code.py; rm -r $P/built`, and the command of step 2 gives 0, in two to four minutes. `ls -l $P/built` gives a recs-service-linux-amd64 of some 129 MB.

       from pathlib import Path

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       Path('packaging/build-exla.sh').write_text(r'''#!/bin/sh
       # IO-198 §platform: The files of a release of the recs files
       # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
       set -eu
       [ $# = 2 ] || { echo "usage: sh packaging/build-exla.sh FILE ERLANG" >&2; exit 2; }
       command -v podman >/dev/null || { echo "$0: needs podman" >&2; exit 1; }
       here=$(cd "$(dirname "$0")" && pwd)
       deps=$here/../service/deps
       [ -d "$deps/exla/cache/xla_extension" ] || { echo "$0: $deps/exla holds no XLA: mix deps.compile, run in service/, puts it there" >&2; exit 1; }
       container=recs-files-exla-$$
       trap 'podman rm --force --ignore --time 0 "$container" >/dev/null || true' EXIT
       trap 'exit 129' HUP
       trap 'exit 130' INT
       trap 'exit 143' TERM

       # docs/knowledge-base/f2llm-v2-1-7b-run-from-elixir-gives-the-vectors-pytorch-gives-and-embeds-267-records-in-7-minutes-on-a-processor.org: EXLA starts inside a release packed as the service's binary is
       # docs/knowledge-base/podman-run-ends-where-systemd-gives-the-session-no-scope-and-runs-there-with-cgroups-disabled.org: podman run ends where systemd gives the session no scope, and runs there with --cgroups=disabled
       tar -cf - -C "$deps" exla/Makefile exla/c_src exla/cache/xla_extension fine/c_include -C "$(cd "$2" && pwd)" usr/include |
         podman run --rm -i --sig-proxy=false --cgroups=disabled --name "$container" "$(cat "$here/ubuntu-24.04.image")" sh -euc '
           exec 3>&1 >&2
           export DEBIAN_FRONTEND=noninteractive
           apt-get update -q
           apt-get install -yq --no-install-recommends g++ make
           mkdir /source
           tar -xf - -C /source --no-same-owner
           cd /source/exla
           make -j"$(nproc)" cache/libexla.so EXLA_CPU_ONLY=1 MIX_ENV=prod EXLA_VERSION=release MIX_APP_PATH=/source/app CWD_RELATIVE_TO_PRIV_PATH=. \
             ERTS_INCLUDE_DIR=/source/usr/include FINE_INCLUDE_DIR=/source/fine/c_include
           cat cache/libexla.so >&3
         ' >"$1"
       [ -s "$1" ]
       ''', encoding='utf-8')

       swap('packaging/build-binary.sh', [
       ('''  sed -n '/^UNICODE LICENSE V3$/''', '''  for name in fine xla; do [ ! -d "$2/deps/$name" ] || { mkdir "$1/licenses/$name" && cp "$2/deps/$name/LICENSE" "$1/licenses/$name/"; }; done
         sed -n '/^UNICODE LICENSE V3$/'''),
       ('''  find "$made/release" -type f \\(''', '''  # IO-198 §platform: The files of a release of the recs files
         [ "$program" = recs-db ] || [ -z "$erlang" ] || for library in "$made"/release/lib/exla-*/priv/libexla.so; do
           sh "$here/build-exla.sh" "$made/libexla.so" "$erlang"
           mv -f "$made/libexla.so" "$library"
         done
         find "$made/release" -name '*.so' -exec chmod u+w {} +
         find "$made/release" -type f \\('''),
       ])

       swap('packaging/test-binary.sh', [
       ("""tar -C "$1" -cf - recs-db-linux-amd64 recs-service-linux-amd64 |
       """, """tar -cf - -C "$1" recs-db-linux-amd64 recs-service-linux-amd64 -C "$here/../service/test/support" small_model |
       """),
       ("""    tar -xf - -C /usr/local/bin
       """, """    tar -xf - -C /usr/local/bin && mv /usr/local/bin/small_model /root/
       """),
       (""" libssl.so* libstdc++.so* libncurses""", """ libssl.so* libncurses"""),
       ("""    mkdir -p $ours/lean-$version/bin && : >$ours/lean-$version/bin/lean
       """, """    mkdir -p $ours/lean-$version/bin && : >$ours/lean-$version/bin/lean
           recs-service >second.said 2>&1; ended=$?
           cat second.said
           model=$(sed -n "2s|.*/\\([^/]*\\)/resolve/\\([0-9a-f]*\\)/config.json: .*|\\1-\\2|p" second.said)
           is "a start that finds Lean and no model says that it fetches it, and then why it did not start, with 1" \\
             [ $ended = 1 -a -n "$model" -a "$(sed "s/https:[^ ]*:/ADDRESS:/; s/${model%-*}/MODEL/; s/: [0-9]* MB$/: SIZE/" second.said)" = "the service is fetching MODEL before it starts: SIZE
       the service did not start: MODEL could not be fetched from ADDRESS: no address for huggingface.co" ]
           # docs/knowledge-base/exla-1-1-0-compiles-with-gcc-16-where-xla-0-12-0-takes-the-place-of-0-11-0-and-builds-for-cuda-where-nvcc-is-found-unless-told-not-to.org: A small Qwen3 stands in for a large one, with EXLA or without it
           mv small_model $ours/$model
       """),
       ("""    is "recs-db is answered by the service" recs-db proposals
       """, """    is "recs-db is answered by the service" recs-db proposals
           # BR-280: A search gives up to ten standing records nearest in meaning
           is "a search is compared, with the model" [ "$(recs-db --json search loan)" = "{\\"found\\":[],\\"nearest\\":[],\\"standing\\":0,\\"without_vector\\":0}" ]
       """),
       ("""      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org: relate 1.2.0 for x86-64 Linux does not start on a machine without libgcc_s.so.1
             grep -v "/relate/relate asks for libgcc_s.so.1$" >other
       """, """      # docs/knowledge-base/relate-1-2-0-for-x86-64-linux-does-not-start-on-a-machine-without-libgcc-s-so-1.org: relate 1.2.0 for x86-64 Linux does not start on a machine without libgcc_s.so.1
             grep -vE "/(relate/relate|priv/.*[.]so) asks for libgcc_s[.]so[.]1$" |
             grep -vE "/lib/(exla|tokenizers)-[^/]*/priv/.*[.]so asks for libstdc[+][+][.]so[.]6$" |
             grep -vE "/libexla[.]so asks for libxla_extension[.]so$" >other
           # IO-198 §platform: The files of a release of the recs files
           is "the libraries that run the model ask for a libstdc++ of GCC 13.2 or older" [ -z "$(grep -lE "GLIBCXX_3[.]4[.](3[3-9]|[4-9][0-9])|CXXABI_1[.]3[.](1[5-9]|[2-9][0-9])" $(find $ours/binaries/recs-service-*/lib/exla-* $ours/binaries/recs-service-*/lib/tokenizers-* -name "*.so"))" ]
       """),
       ("""glibc, and libgcc_s.so.1 for Relate" [""", """glibc, libgcc_s.so.1, and libstdc++.so.6 for the model" ["""),
       ("""    for name in "$@" plug/LICENSE-plug_multipart; do [ -n""", """    for name in "$@" fine xla plug/LICENSE-plug_multipart; do
             case $name in fine | xla | */*) ;; *) [ -d $ours/binaries/recs-service-*/lib/$name-[0-9]* ] || continue ;; esac
             [ -n"""),
       ])
       swap('packaging/release.md', [("""- `linux-amd64`: x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`
       """, """- `linux-amd64`: x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`, and
         `libstdc++.so.6` of GCC 13.2 or later

       The service needs 7,000 MB of memory free to start, and holds some 4 GB while it
       runs. Its first start on a machine downloads 4.1 GB, Lean 4.37.1 and the model
       F2LLM-v2-1.7B, and they take 6.7 GB of disk.
       """)])
       swap('README.md', [
       ('''Linux, `recs-db-linux-amd64` and `recs-service-linux-amd64`, which run with no
       Erlang installed: put them on the PATH as `recs-db` and `recs-service`. It needs
       the libraries `mix deps.get` puts in `service/deps`, and Relate 1.2.0,
       ''', '''Linux, `recs-db-linux-amd64` and `recs-service-linux-amd64`, which run with no
       Erlang installed: put them on the PATH as `recs-db` and `recs-service`. It needs
       a C++ compiler, the libraries `mix deps.get`, run in `service/`, puts in
       `service/deps`, the network the first time, for XLA (162 MB), and Relate 1.2.0,
       '''),
       ('''binaries that run on any x86-64 Linux with glibc 2.39 or later and
       `libgcc_s.so.1`:
       ''', '''binaries that run on any x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`,
       and `libstdc++.so.6` of GCC 13.2 or later:
       '''),
       ('''2. `sh packaging/build-binary.sh FOLDER .erlang` builds the binaries with it, and
          puts in each, in the folder `licenses/` it unpacks, the licenses of what it
          holds.
       3. `sh packaging/test-binary.sh FOLDER` runs both in a container of Ubuntu 24.04
          with no Erlang and no network, and says what it found.

       It is Relate, in the service's, that needs `libgcc_s.so.1`, which Debian and
       Ubuntu install with glibc.
       ''', '''2. `sh packaging/build-binary.sh FOLDER .erlang` builds the binaries with it, and
          the library that runs the model in a container, with podman and the network;
          it puts in each, in the folder `licenses/` it unpacks, the licenses of what it
          holds.
       3. `sh packaging/test-binary.sh FOLDER` runs both in a container of Ubuntu 24.04
          with no Erlang and no network, and says what it found. It needs 7,000 MB of
          memory free, as each start does.

       It is Relate and what runs the model, in the service's, that need
       `libgcc_s.so.1`, and the latter `libstdc++.so.6`. Debian and Ubuntu install
       `libgcc_s.so.1` with glibc, and `libstdc++.so.6` as `libstdc++6`.
       '''),
       ('''its place, and nothing is then downloaded.
       ''', '''its place, and no Lean is then downloaded.

       A search also gives the records nearest in meaning, which the service finds with
       the model F2LLM-v2-1.7B, on the machine's processor:

       - Its first start on a machine downloads the model too, from huggingface.co, says
         so, and answers once it has it: 3,450 MB to download, and as much on disk, in
         `~/.local/share/the-recs-files/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83/`.
       - A start needs 7,000 MB of memory free, and is refused, before it downloads
         anything, where less is. The service holds some 4 GB while it runs.
       - Each start takes some seconds more, to load it.
       - The first start on a records store with no vectors makes one for each standing
         record while it answers: a quarter of an hour for 278 records on 8 threads. Until
         then a search says how many cannot be compared yet. They are kept in the records
         store, and so in its copy.
       - The model takes as many threads as the machine gives it: `nice -n 19 taskset -c
         0-7 recs-service` holds the service to eight, and behind other programs.
       '''),
       ('''Start the service from `service/` with the command in `AGENTS.md`, which writes
       ''', '''To run the service from this repository, run `mix deps.get` in `service/` first, and
       again where `service/mix.lock` has changed. The first start after that compiles
       the libraries, which takes a minute or two and a C++ compiler, and downloads XLA,
       162 MB, into `~/.cache/xla`.

       Start the service from `service/` with the command in `AGENTS.md`, which writes
       '''),
       ('''data description fail where it is not there.
       ''', '''data description fail where it is not there.

       The tests of `service/` use a model of a few numbers in place of F2LLM-v2-1.7B,
       and compile no XLA. Those marked `:binary` run the service's binary, where
       `RECS_SERVICE_BINARY` names it by its absolute path; the one marked `:model` runs
       it with the model itself, where `RECS_TEST_MODEL` names its folder too, and takes
       some minutes:

       ```sh
       (cd service && RECS_SERVICE_BINARY=/path/to/recs-service-linux-amd64 RECS_TEST_MODEL=/path/to/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83 mix test --only model)
       ```
       '''),
       ])

4. The binaries on a machine with no network, for `IO-198 §platform: The files of a release of the recs files`: `sh packaging/test-binary.sh $P/built` says "yes:" nine times and "NO:" never. It needs 7,000 MB of memory free.
5. The binary's own tests, for `BR-241: Work is reported done only on checks run after its last change`, with the small model: `(. $P/env.sh; export RECS_SERVICE_BINARY=$P/built/recs-service-linux-amd64; cd service && own_network nice taskset -c 0-7 mix test test/recs_service/binary_test.exs test/recs_service/start_test.exs)` gives 72 tests, 0 failures, in some eight minutes. The caution of step 7 on a test that depends on timing holds here too: each start unpacks 420 MB.
6. The binary with the model itself, for `ADR-216 §Decision, §Consequences: Embed the records' text with F2LLM-v2-1.7B`, `ADR-218 §Decision, §Consequences: Read each text in pieces of up to 256 tokens to make its vector` and `BR-284: No record change waits for a standing record's vector`: `(. $P/env.sh; export RECS_SERVICE_BINARY=$P/built/recs-service-linux-amd64 RECS_TEST_MODEL=$real/.cache/the-recs-files-model/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83; cd service && own_network nice taskset -c 0-7 mix test --only model)` gives 1 test, 0 failures, in under a minute.
7. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `suite >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "856 tests, 0 failures (7 excluded)", in some five to ten minutes; where a merge brought more tests, more. Run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
8. Commit by name: `block 8 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- packaging/build-exla.sh service/test/recs_service/model_binary_test.exs
       git diff HEAD --name-only -z -- service packaging README.md | xargs -0 git commit -q -m "packaging: the service's binary carries what runs its model, and README and the release say what it takes (IO-198, ADR-216, ADR-218)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
