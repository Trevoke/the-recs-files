---
carried-out: 8ed7aa3bc423fb96002826759eb8071bf8940b77
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-cannot-come-back-epic-1, task 1 being carried out, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service; the one call of it here reads a record. Signal nothing but by the exact process id of what you started. The commands are

       mkdir -p $P/home $P/tmp
       [ -d service/deps ] || cp -r /home/stag/src/workbench/recs-files-relatedb/.worktrees/trf-2026-12-25-edge-sections-epic-1/service/deps service/
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       cited() { git grep -hE "$1" -- service recs_db | wc -l; }
       files='service/lib/recs_service/config.ex service/lib/recs_service/copy.ex service/lib/recs_service/service.ex service/lib/recs_service/start.ex service/test/recs_service/config_test.exs service/test/recs_service/copy_test.exs service/test/recs_service/relate_process_test.exs service/test/recs_service/start_copy_test.exs service/test/recs_service/start_test.exs service/test/recs_service/store_check_test.exs'
       same_code() { for file in $files; do git show HEAD:$file >$P/before; elixir -e '[a, b] = for f <- System.argv(), do: Code.string_to_quoted!(File.read!(f)); System.halt(if a == b, do: 0, else: 1)' $P/before $file && echo "same code: $file" || echo "OTHER CODE: $file"; done; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. See what is to change, for `UC-242: Start the records service`, which supersedes UC-239, and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`; from inference 236. No test is written first, as comments alone change, from `BR-242 §2: Code is written only after a failing test of it`. `git status --short` shows nothing, and

       cited 'UC-239'
       cited '^ *# UC-239 (§[0-9a-z]+(, )?)+: Start the records service$'
       cited 'UC-242'
       [ "$(git grep -l 'UC-239' -- service recs_db | sort)" = "$(printf '%s\n' $files | sort)" ] && echo "the ten files"

   gives 90, 90, 0 and "the ten files": every place is a whole citation alone on its line, and none is in the name of a test, a message or a string. By file: config.ex 2, copy.ex 5, service.ex 3, start.ex 1, config_test.exs 1, copy_test.exs 1, relate_process_test.exs 2, start_copy_test.exs 51, start_test.exs 22, store_check_test.exs 2. Where a count differs, change nothing and report it.
2. Each section cited is one UC-242 has, for `UC-242: Start the records service`:

       git grep -hoE 'UC-239 §[^:]*' -- service | grep -oE '§[0-9a-z]+' | sort -u >$P/cited
       (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db show UC-242) | sed -nE 's/^(Step|Extension) ([0-9a-z]+): .*/§\2/p' | sort -u >$P/has
       wc -l <$P/cited; wc -l <$P/has; comm -23 $P/cited $P/has

   gives 29 and 29, and no section after them.
3. Move them, each with its sections as they are, for `UC-242: Start the records service` and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`; from inference 236:

       sed -i -E 's/^( *# )UC-239( (§[0-9a-z]+(, )?)+: Start the records service)$/\1UC-242\2/' $files

4. See that the citations alone changed, and that comments alone did:

       cited 'UC-239'
       cited '^ *# UC-242 (§[0-9a-z]+(, )?)+: Start the records service$'
       git diff --shortstat
       diff <(git diff -U0 | grep '^-[^-]' | sed 's/^-//; s/UC-239/UC-242/') <(git diff -U0 | grep '^+[^+]' | sed 's/^+//') && echo "nothing else on a changed line"
       same_code

   gives 0; 90; 10 files changed, 90 insertions(+), 90 deletions(-); "nothing else on a changed line"; and "same code:" for each of the ten files, by which what Elixir reads of each file, its comments left out and its tests' names, messages and strings included, is what it was. That same_code tells other code apart is seen by a change that is undone at once:

       cp service/lib/recs_service/start.ex $P/start.ex && sed -i 's/the service ended: /the service has ended: /' service/lib/recs_service/start.ex
       same_code | grep OTHER
       cp $P/start.ex service/lib/recs_service/start.ex; same_code | grep -c '^same code'

   gives "OTHER CODE: service/lib/recs_service/start.ex", then 10.
5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)`, 416 tests, 0 failures, and `(cd service && own_network mix test)`, about 11 minutes, 843 tests, 0 failures, as many as before; give it 20 minutes, or run it in the background and wait for its end. Then delete P, by its name, in a command of its own.
6. `git status --short` names the ten files alone. Commit them from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: each citation of UC-239 is one of UC-242, which supersedes it, its sections the same
