---
carried-out: 9f74b208f4a0d8a40b5ff6477e6b1cbb29d10df9
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 3 is committed, but where a step says otherwise. Never print the environment.

1. Write two tests in service/test/recs_service/start_copy_test.exs, right above `defp proposal_made!`, for `BR-257 §1, §2, §3, §4: The records store's folder is the service's own, and is replaced whole`. They use the setup the file has, store_with!, ahead_of!, store_as_copied!, worktree!, answers! and rule_id, and add none, for `BR-239: A test uses the tests' own fixtures and setup before adding its own`. The first shows §1, §2 and §4 in one start, as the three have one copy, ahead of the records store; the second shows §3, where the copy is not ahead, in a start of its own:

         # BR-257 §1, §2, §4: The records store's folder is the service's own, and is replaced whole
         # UC-239 §3b1: Start the records service
         test "a file a person put in the folder of a records store goes with it where the copy replaces it, and one beside the folder stays" do
           base = store_with!([Enum.at(@titles, 0)])
           {ahead, added} = ahead_of!(base)
           store = store_as_copied!(base)
           inside = Path.join(store, "notes.txt")
           beside = Path.join(Path.dirname(store), "notes.txt")
           for file <- [inside, beside], do: File.write!(file, "a note")
           {folder, _} = worktree!(ahead)

           answers!(run_service(%{"RECS_STORE" => store}, folder), added, "the start is not refused for the file, and the copy's added rule is given")

           refute File.exists?(inside), "the file in the folder is gone with it"
           assert File.read(beside) == {:ok, "a note"}, "the file beside the folder is as it was"
         end

         # BR-257 §3: The records store's folder is the service's own, and is replaced whole
         # UC-239 §3, §4: Start the records service
         test "a file a person put in the folder of a records store stays where the copy replaces nothing" do
           base = store_with!([Enum.at(@titles, 0)])
           store = store_as_copied!(base)
           inside = Path.join(store, "notes.txt")
           File.write!(inside, "a note")
           {folder, _} = worktree!(base)

           answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the records store's rule is given")

           assert File.read(inside) == {:ok, "a note"}, "the file in the folder is as it was"
         end

2. In service/lib/recs_service/copy.ex, add one line above `defp replace(clone, place, store, rounds) do`, between its citations of BR-249 §1 and UC-239 §3b1, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`:

         # BR-257: The records store's folder is the service's own, and is replaced whole

   No code changes: the service already does what the tests assert, so `BR-242 §3: Code is written only after a failing test of it` has none written.
3. See each assertion able to fail, on a scratch clone and never in the worktree. Make a folder of its own outside any copy of the repository, SCRATCH below, with tmp/ in it; `git clone --no-hardlinks . SCRATCH/clone`, and copy the two changed files over the clone's. From SCRATCH/clone/service, with TMPDIR=SCRATCH/tmp, run `mix deps.get`, then the two tests alone, which pass:

       RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test test/recs_service/start_copy_test.exs:$(grep -n 'test "a file a person put in' test/recs_service/start_copy_test.exs | cut -d: -f1 | paste -sd:)

   Then make each of these changes to the clone's lib/recs_service/copy.ex, alone, run the two again, and copy the worktree's copy.ex back over it before the next:
   - `BR-257 §1: The records store's folder is the service's own, and is replaced whole`, the file is kept: the first test alone fails, with "the file in the folder is gone with it".

         sed -i '/^  defp replace(clone, place, store, rounds) do$/a\    File.cp(Path.join(place, "notes.txt"), Path.join(clone, "notes.txt"))' lib/recs_service/copy.ex

   - `BR-257 §2: The records store's folder is the service's own, and is replaced whole`, the start is refused for the file: both tests fail, each with "the start is not refused for the file, …".

         sed -i '/^            refuse_unnamed_files!(store)$/i\            if File.exists?(Path.join(store, "notes.txt")), do: raise(ArgumentError, store <> " holds notes.txt")' lib/recs_service/copy.ex

   - `BR-257 §3: The records store's folder is the service's own, and is replaced whole`, a copy that is not ahead replaces the records store: the second test alone fails, with "the file in the folder is as it was".

         sed -i 's/^      holds?(held, copy_latest) -> :ignore$/      copy_latest != store_latest and holds?(held, copy_latest) -> :ignore/' lib/recs_service/copy.ex

   - `BR-257 §4: The records store's folder is the service's own, and is replaced whole`, the file beside the folder is removed: the first test alone fails, with "the file beside the folder is as it was".

         sed -i '/^  defp replace(clone, place, store, rounds) do$/a\    File.rm(Path.join(Path.dirname(place), "notes.txt"))' lib/recs_service/copy.ex

   `diff` against the worktree's copy.ex shows one line changed or added each time; a sed that changes none shows nothing. Remove SCRATCH by its name after.
4. Show that the worktree holds the two tests and the citation alone, for `BR-238: A test is removed or loosened only where a record it cites was withdrawn`: `git diff --shortstat` gives 2 files, 32 insertions and no deletion, and `git diff service/lib` the one line of step 2.
5. Commit the 2 files, `git status --short` empty after, with `BR-257: The records store's folder is the service's own, and is replaced whole` in the message.
6. Then, as a commit of its own, change the citations above the test "a records store and a copy apart are compared by relate clone, which is asked" in start_copy_test.exs, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`:

       perl -0pi -e 's/^  # BR-249 §4(: [^\n]*\n  # UC-239) §3a(: [^\n]*\n  # BR-254 §1: [^\n]*\n  test "a records store and a copy apart )/  # BR-249$1 §3, §3e, §3e1$2/m' service/test/recs_service/start_copy_test.exs

   `UC-239 §3a: Start the records service` and `BR-249 §4: Starting the records service loses no record change` are of a worktree that holds no copy, and this one holds one. That relate clone is asked rests on `UC-239 §3: Start the records service` and on the rule of `BR-249: Starting the records service loses no record change`, by which the two are compared, and on none of its examples; that the start is refused with the copy's path, as relate clone fails, on `UC-239 §3e, §3e1: Start the records service`. The words after the path rest on the citation of UI-143 above the second assertion, which stays, as does the one of `BR-254 §1: RECS_STORE names another folder for the records store`, by which the records store is apart from the copy. In the same commit, the citation of BR-249 §4 above the test "where the copy is the records store itself, spelled through a folder that is not there and .., relate is not asked to clone" names the rule whole, as its worktree holds a copy too:

       perl -0pi -e 's/^  # BR-249 §4(: [^\n]*\n(?:  #[^\n]*\n)*  test "where the copy is the records store itself, spelled through a folder that is not there)/  # BR-249$1/m' service/test/recs_service/start_copy_test.exs

   `git diff --shortstat` gives 1 file, 3 insertions and 3 deletions, and `git diff` those three lines alone. Commit it, `git status --short` empty after, with `UC-239 §3, §3e, §3e1: Start the records service` in the message.
7. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`:
   - from service/, `mix deps.get`, which leaves mix.lock as it is, then `RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate setsid -w mix test`, about 8 minutes: 803 tests, 0 failures, the 801 of task 3 and these 2;
   - from recs_db/, `mix test`: 395 tests, 0 failures.
   Neither suite asks the service at 127.0.0.1:4790, as task 1's plan says. TMPDIR, where you set it, is outside any copy of the repository. No process and no recs-test-* folder of a test is left.
