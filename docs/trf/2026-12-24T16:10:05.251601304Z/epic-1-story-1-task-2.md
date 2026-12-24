---
carried-out: 55bc96d9fed9fc732278a1bfbaa7a31896845540
---
Every command is run from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, but where a step says otherwise. Never print the environment.

1. Find the citations, for `UC-240 §1: Reify a change in the system's reification modalities`:

       git grep -hoE '^ *# UC-232 §[^:]*: Start the records service$' -- service | sed -E 's/^ *# //' | sort | uniq -c
       git grep -o 'UC-232' -- service | wc -l

   The first gives §1, §3a 1; §2 1; §2, §2a 1; §2a, §2a1 1; §2b, §2b1 1; §2c, §2c1 1; §3, §3a, §3b, §3c, §3d 1; the same with §3e 1; §3, §4 5; §3a 2; §3b, §3b1 6; §3b1 1; §3c, §3c1 1; §3d, §3d1 2; §3e, §3e1 6; §4 15; §4, §4a, §4a1 1 and §4a, §4a1 19: 66, in 7 files, as the second does, so each is a whole comment line.
2. Move 63 of them, for `UC-239 §1, §2, §2a, §2a1, §2b, §2b1, §2c, §2c1, §3, §3a, §3b, §3b1, §3c, §3c1, §3d, §3d1, §3e, §3e1, §4, §4a, §4a1: Start the records service`; the command leaves a citation that stands right above one of the three tests it names:

       git grep -lz 'UC-232' -- service | xargs -0 sed -i -E '/^ *# UC-232 §/{N;/\n *test "(an HTTP (port|host) that reads well|the service started on an HTTP port)/!s/^( *# )UC-232( §[^:]*: Start the records service\n)/\1UC-239\2/}'

   Each section keeps its key: what the successor adds, §1a, §1a1 and §2d to §2f1, comes beside them. It says in each what `UC-232: Start the records service` said, but in these:
   - §2 finds the place the service answers at too, and rests on two more business rules, on that place. Its 2 citations, in config_test.exs and start_test.exs, are of the folder of the records store, which §2 gives as before.
   - §3b1 rests on `BR-257: The records store's folder is the service's own, and is replaced whole` too. Its 7, in copy.ex and start_copy_test.exs, are of the copy taking the records store's place, as before.
   - §2b1, §2c1, §3e1 and §4a1 give the reply by `UI-143: The reply the service gives when a start fails` in place of `UI-137: The reply the service gives when a start fails`. Their 28 are of the start being refused, as before; the reply's words rest on the citations of UI-137 beside them, which are task 3's and user story 5's.
3. Leave 3 as they are, for user story 2, from inference 85. Each is a citation of §4 above a test of RECS_PORT or RECS_HOST, which `BR-261: RECS_PLACE names the service's place for one start of it` takes the place of: the 2 of service/test/recs_service/config_test.exs, above "an HTTP port that reads well…" and "an HTTP host that reads well…", and the 1 of service/test/recs_service/start_test.exs above "the service started on an HTTP port the test gives is asked on that port", which epic-1-story-1.md counts among those that move. `git grep -n -A1 'UC-232' -- service` gives these 3 and no other.
4. Show that nothing but citations changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. The two commands of step 1, with UC-239 in place of UC-232, give the same counts but for §4, which gives 12: 63. `git diff --shortstat` gives 7 files, 63 insertions and 63 deletions. With the identifiers of those citations put aside, the difference is empty:

       aside() { sed -E 's/^( *# )UC-2(32|39)( §[^:]*: Start the records service)$/\1UC-\3/'; }
       for f in $(git diff --name-only HEAD); do diff <(git show HEAD:$f | aside) <(aside < $f); done

5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change` and `BR-238: A test is removed or loosened only where a record it cites was withdrawn`; no record lets the suite of recs_db/ be left out where nothing in it changes:
   - from service/, `mix deps.get`, which leaves mix.lock as it is, then `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 8 minutes: 801 tests, 0 failures;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   Neither suite asks the service at 127.0.0.1:4790, as task 1's plan says. TMPDIR, where you set it, is outside any copy of the repository. No process and no recs-test-* folder of a test is left.
6. Commit the 7 files, `git status --short` empty after, with `UC-239: Start the records service` in the message.
