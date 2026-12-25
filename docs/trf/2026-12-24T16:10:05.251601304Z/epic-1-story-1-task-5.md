---
carried-out: 88d0bf5d9fabf9fe1903d528225e17e2d7efec2e
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 4 is committed, but where a step says otherwise. Never print the environment.

1. In recs_db/test/recs_db/cli_test.exs, change the citation above the last check of the test "accept given a later --service whose address is not UTF-8 sends the request, and gives the answer, it does without it", for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`:

       perl -0pi -e 's/^    # UI-144: [^\n]*\n(    assert with_later == without, )/    # UC-194 §5: Agree to a proposal\n$1/m' recs_db/test/recs_db/cli_test.exs

   The two answers compared are those of an acceptance, "TRF-7: Define a quote accepted at V", which rests on `UC-194 §5: Agree to a proposal`, as the same line does in the test "accept sends the agreement of one proposal and prints its name and version". The service is reached and does not fail, so nothing there is of `UI-144: The reply recs-db gives when the service cannot be reached or fails`.
2. In service/test/recs_service/start_copy_test.exs, have the citation of BR-249 §4 above the test "where the copy is the records store itself, by its path or a link, or there is no copy, relate is not asked to clone" name the rule whole, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`:

       perl -0pi -e 's/^  # BR-249 §4(: [^\n]*\n(?:  #[^\n]*\n)*  test "where the copy is the records store itself, by its path or a link, or there is no copy)/  # BR-249$1/m' service/test/recs_service/start_copy_test.exs

   `BR-249 §4: Starting the records service loses no record change` is of a worktree that holds no copy, as the third start of the test has it; in the first two the worktree holds one, which is the records store itself, and the service starts on it, as it is, by the rule of `BR-249: Starting the records service loses no record change`, which holds for all three. `UC-239 §3a: Start the records service` stays for the third, and `BR-254 §1: RECS_STORE names another folder for the records store` as it is.
3. In service/test/recs_service/relate_process_test.exs, remove the citation above the test "a relate serve killed while it is held leaves the holding to end as it was asked to":

       perl -0pi -e 's/^  # UI-143: [^\n]*\n(  test "a relate serve killed while it is held )/$1/m' service/test/recs_service/relate_process_test.exs

   No start fails there and no reply is given, so nothing there is of `UI-143: The reply the service gives when a start fails`; no standing record and no heading of docs/knowledge-base/ was found that carries the claim, and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has such a comment removed.
4. Show that nothing but the three citations changed, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: `git diff --shortstat` gives 3 files, 2 insertions and 3 deletions, and `git diff` those three citations alone. With the comments put aside, the difference is empty:

       for f in $(git diff --name-only HEAD); do diff <(git show HEAD:$f | grep -vE '^ *# ') <(grep -vE '^ *# ' $f); done

5. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `mix deps.get`, which leaves mix.lock as it is, then `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 8 minutes: 803 tests, 0 failures, as after task 4; where the test of two starts at once that both find a records store set aside fails alone, the suite is run once more, whole, as the record keeper ruled in rework.org;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   Neither suite asks the service at 127.0.0.1:4790, as task 1's plan says. TMPDIR, where you set it, is outside any copy of the repository. No process and no recs-test-* folder of a test is left.
6. Commit the 3 files, `git status --short` empty after, with `UC-194 §5: Agree to a proposal` and `BR-249: Starting the records service loses no record change` in the message.
