---
carried-out: 6e7c9cd4c28b78843807a6bbffb327a9476d03f3
---
Every command is run from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, but where a step says otherwise. Never print the environment.

1. Find the citations, for `UC-240 §1: Reify a change in the system's reification modalities`:

       git grep -hoE '^ *(#|//) UC-225 §[^:]*: Send a proposal$' -- service recs_db | sed -E 's/^ *(#|\/\/) //' | sort | uniq -c
       git grep -o 'UC-225' -- service recs_db | wc -l
       grep -noE 'UC-(88|93|101|102)\b' README.md

   The first gives §1 2, §1a1 45, §1b1 1, §2 7, "§2, §var 2" 1, "§2a1, §var 2" 5, §2b1 12, "§2b1, §var 2" 3, §2c1 3 and §var 2 29: 108, in 13 files, as the second does, so each is a whole comment line. The third gives 5.
2. Move them, for `UC-236 §1, §2, §1a1, §1b1, §2a1, §2b1, §2c1, §var 2: Send a proposal`, `UC-188: Change the standing records`, `UC-193: Create a proposal` and `UC-194: Agree to a proposal`:

       git grep -lz 'UC-225' -- service recs_db | xargs -0 sed -i -E 's/^( *(#|\/\/) )UC-225( §[^:]*: Send a proposal)$/\1UC-236\3/'
       sed -i -E 's/\bUC-88\b/UC-188/; s/\bUC-93\b/UC-193/; s/\bUC-101\b/UC-236/; s/\bUC-102\b/UC-194/' README.md

   Each section keeps its key. The successor says in each what `UC-225: Send a proposal` said, but in two: §1 rests on two more business rules, on where recs-db asks the service, and its 2 citations, in recs_db/lib/recs_db/cli.ex and recs_db/test/recs_db/cli_test.exs, are of the file sent, which §1 gives as before; §2c1 gives the reply by `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails` in place of `UI-122 §1: The reply recs-db gives when the service cannot be reached or fails`, and its 3, in recs_db/test/recs_db/main_test.exs, are of a service that cannot be reached and one that fails, whose words are the same in both.
3. Show that nothing but citations changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. The first two commands of step 1, with UC-236 in place of UC-225, give the same counts, and `git grep 'UC-225' -- service recs_db` and the third command give nothing. `git diff --shortstat` gives 14 files, 111 insertions and 111 deletions. With the identifiers of those citations put aside, the difference is empty:

       aside() { sed -E 's/^( *(#|\/\/) )UC-(225|236)( §[^:]*: Send a proposal)$/\1UC-\4/; s/`UC-(88|188|93|193|101|236|102|194): /`UC-: /g; s/(recs-db show )UC-1?88$/\1UC-/'; }
       for f in $(git diff --name-only HEAD); do diff <(git show HEAD:$f | aside) <(aside < $f); done

4. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change` and `BR-238: A test is removed or loosened only where a record it cites was withdrawn`:
   - from service/, `mix deps.get`, which leaves mix.lock as it is, then `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 8 minutes: 801 tests, 0 failures;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   These are the counts at 56a0fd8, since when no file of service/ or recs_db/ has changed. A service a test starts takes a free port, a records store and a HOME of its own from run_service in service/test/support/relate_case.ex, and the tests of recs_db give recs-db the address of a server of their own, or one where nothing answers; so neither suite asks the service at 127.0.0.1:4790. TMPDIR, where you set it, is outside any copy of the repository. No process and no recs-test-* folder of a test is left.
5. Commit twice, `git status --short` empty after: service/ and recs_db/, with `UC-236: Send a proposal` in the message; then README.md, with `UC-188: Change the standing records` in it.
