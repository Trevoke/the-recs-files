---
carried-out: 30fd4d431dfdf5f87f7579c3895a6ab8c9342125
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 2 is committed, but where a step says otherwise. Never print the environment.

1. Find the citations, for `UC-240 §1: Reify a change in the system's reification modalities`:

       git grep -hoE '^ *# UI-(137|122)( §[^:]*)?: The reply .* (when a start fails|cannot be reached or fails)$' -- service recs_db | sed -E 's/^ *# //' | sort | uniq -c
       git grep -oE 'UI-(137|122)' -- service recs_db | wc -l
       grep -n '^UI-139,' docs/reification-skills-map.csv

   The first gives UI-122 42, UI-137 77, UI-137 §1 3 and UI-137 §2 3: 125, as the second does, so each is a whole comment line. The third gives lines 78 and 152.
2. Move 72 of UI-137 and 37 of UI-122, and the 2 rows, for `UI-143 §2: The reply the service gives when a start fails`, `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails` and `IO-170: A reification map`; each of the first two commands leaves a citation by the line of code its comment lines stand above:

       git grep -lz 'UI-137' -- service | xargs -0 perl -0pi -e 's/^( *# )UI-137(?=( §2)?: The reply the service gives when a start fails\n( *#.*\n)*+(?! *(test "an HTTP (port|host) |def start_bandit)))/$1UI-143/mg'
       git grep -lz 'UI-122' -- service recs_db | xargs -0 perl -0pi -e 's/^( *# )UI-122(?=: The reply recs-db gives when the service cannot be reached or fails\n( *#.*\n)*+(?! *(refute_received \{:request, \^(other|recs_service)\}|assert ended == \{"3\\n", "", (line\}|warned <> "cannot))))/$1UI-144/mg'
       sed -i 's/^UI-139,/UI-144,/' docs/reification-skills-map.csv

   What the successors say of these is what the withdrawn records said:
   - The opening paragraph of UI-143 gives the same words, for a start that does not start where `UI-137: The reply the service gives when a start fails` had one that cannot; §2 is the same word for word. Its 69 without a section are of what failed saying why, in a case none of §1 and §3 to §11 gives words for, or of code that every such reply goes through.
   - Three of those 69, in start_test.exs, name a port in use and move, as none is a reply on the service's own place, which is what §8 and §9 are of: "a bolt port in use…" is Relate's port, and "the reason of anything else…" and "the reason of a supervisor…" give Start.reason `:eaddrinuse` as a term to put into words, which start_bandit never hands it.
   - The opening paragraph and §1 of UI-144 are those of `UI-122: The reply recs-db gives when the service cannot be reached or fails` word for word; §2 to §4 are of a file recs-db does not read yet. The one in service/1 of recs_db/lib/recs_db/main.ex, which reads --service and RECS_SERVICE, moves: it is of the address §1 has the reply say.
3. Leave 16 as they are, from inference 85. `git grep -nE 'UI-(137|122)' -- service recs_db` gives these and no other:
   - for user story 2, 8 of UI-137: the 2 of service/test/recs_service/config_test.exs above "an HTTP port that is no whole number…" and "an HTTP host that is empty…"; the 5 of service/test/recs_service/start_test.exs above the tests that begin "an HTTP port" or "an HTTP host"; and the 1 of service/lib/recs_service/service.ex above start_bandit, which epic-1-story-1.md counts among those that move. That function says "cannot bind [address]:[port]: address already in use" where the place is taken, for which `UI-143 §8, §9: The reply the service gives when a start fails` give other words;
   - for user story 3, 5 of UI-122 in recs_db/test/recs_db/main_test.exs: the 2 of "--service=URL, before the command or after it, ends 3…", the 1 of each of the two tests under LC_ALL=C of an address "given by --service or RECS_SERVICE", and the 1 above `refute_received {:request, ^other}` in assert_reaches, which epic-1-story-1.md counts among those that move. One of the two services that check says are sent nothing is the one RECS_SERVICE names, so where the user story takes it out the check asserts less, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`;
   - for user story 5, the 3 of UI-137 §1: in service/lib/recs_service/config.ex, config_test.exs and start_test.exs.
4. Show that nothing but citations changed, the 2 rows apart, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. The first command of step 1, with 143|144 in place of 137|122, gives UI-143 69, UI-143 §2 3 and UI-144 37: 109. `git diff --shortstat` gives 17 files, 111 insertions and 111 deletions: 9 files of service/ for UI-143, 7 of service/ and recs_db/ for UI-144, and the map. With the identifiers of those citations put aside, the difference in service/ and recs_db/ is empty:

       aside() { sed -E 's/^( *# )UI-1(37|43)(( §2)?: The reply the service gives when a start fails)$/\1UI-\3/; s/^( *# )UI-1(22|44)(: The reply recs-db gives when the service cannot be reached or fails)$/\1UI-\3/'; }
       for f in $(git diff --name-only HEAD -- service recs_db); do diff <(git show HEAD:$f | aside) <(aside < $f); done

   `git diff -U0 docs/reification-skills-map.csv` gives lines 78 and 152 alone, UI-139 become UI-144, the rest of each row as it was, for `IO-170 §record: A reification map`.
5. Check that each of those 2 rows names a standing record, for `UC-240 §1: Reify a change in the system's reification modalities`. `grep -n '^UI-1[34][94],' docs/reification-skills-map.csv` gives UI-144 at lines 78 and 152 and no UI-139; and, from /home/stag/src/workbench/recs-files-relatedb/recs_db/, `./recs-db show UI-144 | sed -n 2p`, which only reads, gives a line that begins "Accepted since".
6. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change` and `BR-238: A test is removed or loosened only where a record it cites was withdrawn`:
   - from service/, `mix deps.get`, which leaves mix.lock as it is, then `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 8 minutes: 801 tests, 0 failures;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   Neither suite asks the service at 127.0.0.1:4790, as task 1's plan says. TMPDIR, where you set it, is outside any copy of the repository. No process and no recs-test-* folder of a test is left.
7. Commit twice, `git status --short` empty after: service/ and recs_db/, with `UI-143: The reply the service gives when a start fails` and `UI-144: The reply recs-db gives when the service cannot be reached or fails` in the message; then docs/reification-skills-map.csv, with `UI-144: The reply recs-db gives when the service cannot be reached or fails` in it.
