---
carried-out: 605b90c
---
Start from the branch trf-2026-12-23-epic-2, in its worktree, with task 1 carried out at 127b6c2. Every path below is under service/ but for docs/. No service you start listens at port 4790 or 4791, opens records/store of the main checkout, or has your own HOME. Never print the environment. Signal only process ids you started. The code kills a process group: run the tests and each service from a session of its own, by `setsid -w`.

STORE is the records store's path as the service was given it; PLACE its folder, Copy.folder_of, links followed. ASIDE is a folder, and no link, beside STORE's folder or beside PLACE, whose name is that folder's name, ".before-" and 32 characters of 0-9 and a-f. Nothing in the code makes one until task 3. What a start does where one is there, whatever copy it has, or none:

| at PLACE | the start |
|---|---|
| nothing, or an empty folder | ASIDE is put back at PLACE, and the start goes on as any does |
| a records store that holds ASIDE's latest record change, or beside an ASIDE that holds none | ASIDE is removed, and the start goes on |
| a records store that lacks it: older, empty, or a folder of a lock file alone | refused: line A |
| data files no manifest.json names | refused: "STORE holds data files that no manifest.json names" |
| a file, or a folder Relate does not open | refused, as today, with Relate's line for STORE |

| ASIDE | the start |
|---|---|
| Relate does not open it; whatever is at PLACE | refused with Relate's line, "ASIDE: storage error: …" |
| data files no manifest.json names, beside a records store | refused: "ASIDE holds data files that no manifest.json names" |
| another relate serve holds it | refused: "storage locked: ASIDE/.cypherlite.writer" |
| cannot be renamed to PLACE | refused: "PLACE: " and the system's words |
| cannot be renamed to be removed | the start goes on, and ASIDE stays |

Line A is "the records store an earlier start set aside, at ASIDE, holds a record change the records store it writes, at STORE, lacks; neither was changed". Each refusal is that one line after "the service did not start: ", status 1, nothing on standard output, with ASIDE and PLACE both there and holding what they held. With no ASIDE a start lists the folder PLACE is in, and does nothing else it did not.

1. Write the tests in test/recs_service/start_copy_test.exs, each with its citations above it, one to a line, and see each fail first but the ones marked (holds), as `BR-242: Code is written only after a failing test of it` has it. BASE is store_with! of one rule; AHEAD is BASE copied by store_as_copied! with one more by write_rules!; NONE is store_with!([]). A helper aside!(store, from, characters) makes an ASIDE as a start does: `relate clone` of from to a folder "clone" beside store, `RelateProcess.with_store(clone, fn _ -> :ok end)`, then File.rename! to store <> ".before-" <> characters, which it gives back. PLACE is made by the same clone, renamed to "store". CHARS is String.duplicate("0a1b2c3d", 4). "Alone" is File.ls! of the parent. Where a test says "each start", it is once in a worktree!() with no copy and once in a worktree! of BASE; answers! asserts the answer.
   - Put back, ASIDE of AHEAD, each start: nothing at PLACE; an empty folder there; STORE given with a last "/."; STORE through a folder not there and "..": AHEAD's added rule is given, and "store" is alone but for the folder not there. Then, with no copy: STORE a link "real" to nothing, with ASIDE named for real beside it, the link still one; and STORE a link put there since, to an empty folder "real", with ASIDE named for store. And RECS_STORE naming records/store of the worktree itself, which is not there, ASIDE beside it. Cites `BR-249: Starting the records service loses no record change`, `UC-232 §4: Start the records service` and `BR-254 §1: RECS_STORE names another folder for the records store`. Today the start answers with no rule, or with BASE's.
   - Removed, each start: PLACE of AHEAD, ASIDE of BASE; PLACE of BASE, ASIDE of BASE; PLACE of BASE, ASIDE of NONE: PLACE's rules are given and "store" is alone. Cites `BR-249: Starting the records service loses no record change`. Today ASIDE stays.
   - Refused with line A, each start: PLACE of BASE; of NONE; a folder holding ".cypherlite.lock" with "CYPHERLITE-LOCK-v1 root\n" alone; each with ASIDE of AHEAD; and PLACE of BASE with ASIDE of a store_with! of another title, as one moved here from another records store. STORE is given with a last "/." once, and said so. bytes(ASIDE) without the lock and writer files is as before, and so is snapshot(PLACE) but for the folder of a lock file. Cites `BR-249: Starting the records service loses no record change`, `UC-232 §4a, §4a1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`.
   - Refused with the other lines, with no copy, ASIDE of BASE: PLACE of BASE after take_names!; ASIDE after take_names!, PLACE of BASE; ASIDE with "<<<" for its manifest.json ("ASIDE: storage error: expected value at line 1 column 1"), nothing at PLACE and PLACE of BASE. Whole lines, snapshots as before. (holds) PLACE a file ("STORE: io error: Not a directory (os error 20)"), ASIDE still there. Cites as the one before.
   - Held: within RelateProcess.with_store(ASIDE, …), nothing at PLACE and PLACE of BASE: "storage locked: " starts the line, ASIDE is there, and PLACE as it was. Cites `ADR-206 §Decision: Run relate serve as the one writer of the records store`.
   - Closed: the parent closed! before a start with no copy: nothing at PLACE says PLACE <> ": permission denied"; PLACE and ASIDE of BASE answer with the rule, ASIDE there. Cites `UI-137: The reply the service gives when a start fails`.
   - More than one, no copy, nothing at PLACE: AHEAD under CHARS and BASE under 32 "f": AHEAD's added rule, "store" alone. BASE under CHARS and AHEAD under 32 "f": line A for the second, both records stores there. Cites `BR-249: Starting the records service loses no record change`.
   - (holds) No ASIDE: beside a STORE that is not there, clones of BASE named store.before, store.before-20261223, store.before- and CHARS less its first character, with one more, and in upper case, other.before- and CHARS; a file store.before- and 32 "a"; a link store.before- and 32 "b" to store.before. With no copy the service answers with no rule, and every one is as it was. Cites `BR-249: Starting the records service loses no record change`.
   - The second look, with no copy: a relate script that, where "$1" is serve and a folder SPARE is there, renames SPARE to ASIDE, then runs relate with exec, so that ASIDE is there only as the service's own relate serve opens the records store. SPARE of AHEAD: nothing at PLACE and PLACE of BASE are refused with line A, and ASIDE is there. SPARE of BASE, PLACE of AHEAD: AHEAD's rule, "store" alone. Cites `BR-249: Starting the records service loses no record change` and `ADR-206 §Decision: Run relate serve as the one writer of the records store`.
   - Two starts at once, no copy, nothing at PLACE, ASIDE of BASE: begin_service twice, then await_started of both: one answers with the rule, the other's line starts with "storage locked: ". Ten times. Once both are stopped "store" is alone, or one more start leaves it so. Cites `BR-256 §4: However the service ends, nothing it started still holds its records store`.
2. In lib/recs_service/copy.ex, in place of both clauses of compare and of remove_left_over:

         defp compare(store, copy) do
           RelateProcess.make_folder!(Path.dirname(folder_of(store)))

           with :ok <- mend(store) do
             if copy == nil or same_folder?(store, copy), do: :ignore, else: settle(store, copy)
           end
         end

         def look_again(store, conn) do
           with :ok <- release(conn, store), do: :ignore
         rescue
           error -> {:error, {error, __STACKTRACE__}}
         end

         defp mend(store) do
           case set_aside(store) do
             [] ->
               :ok

             [aside | _] ->
               if nothing_at?(place(store)) do
                 with :ok <- unwrap(RelateProcess.while_held(aside, fn _ -> put_back(aside, place(store)) end, ends_by_kill: true)), do: mend(store)
               else
                 refuse_unnamed_files!(store)
                 unwrap(RelateProcess.while_held(store, &release(&1, store), ends_by_kill: true))
               end
           end
         end

         defp nothing_at?(place), do: File.lstat(place) == {:error, :enoent} or File.ls(place) == {:ok, []}

         defp put_back(aside, place) do
           with {:error, cause} <- File.rename(aside, place), true <- nothing_at?(place), do: RelateProcess.refuse!(place, cause)
           :ok
         end

         defp release(held, store) do
           Enum.reduce_while(set_aside(store), :ok, fn aside, :ok ->
             refuse_unnamed_files!(aside)

             case unwrap(RelateProcess.while_held(aside, &remove_if_held(&1, held, store, aside), ends_by_kill: true)) do
               :ok -> {:cont, :ok}
               refused -> {:halt, refused}
             end
           end)
         end

         defp remove_if_held(conn, held, store, aside) do
           latest = latest(conn)
           if latest == nil or holds?(held, latest), do: remove(aside), else: {:error, {:set_aside_ahead, store, aside}}
         end

         defp remove(aside) do
           left = String.replace(aside, ~r/\.before-([0-9a-f]{32})\z/, ".copy-\\1")
           if File.rename(aside, left) == :ok, do: File.rm_rf(left)
           :ok
         end

         defp set_aside(store) do
           for folder <- Enum.uniq([folder_of(store), place(store)]), aside <- drawn(folder, ".before-"), do: aside
         end

         defp drawn(folder, kind) do
           parent = Path.dirname(folder)
           prefix = Path.basename(folder) <> kind

           with {:ok, names} <- File.ls(parent) do
             for name <- Enum.sort(names),
                 String.starts_with?(name, prefix),
                 String.replace_prefix(name, prefix, "") =~ ~r/\A[0-9a-f]{32}\z/,
                 path = Path.join(parent, name),
                 match?({:ok, %File.Stat{type: :directory}}, File.lstat(path)),
                 do: path
           else
             _ -> []
           end
         end

         defp remove_left_over(store), do: Enum.each(drawn(place(store), ".copy-"), &File.rm_rf/1)

   Cite, one to a line: above mend and release, `BR-249: Starting the records service loses no record change`; above look_again, that and `ADR-206 §Decision: Run relate serve as the one writer of the records store`; above put_back, `UI-137: The reply the service gives when a start fails`; above put_back and above remove, docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org, path, colon and title whole; above remove_left_over, what it has today. Never remove PLACE, nor anything in it, and remove nothing under a name that is not of ".copy-" and 32 characters.
3. In lib/recs_service/service.ex, between Relate and StoreCheck, so that it runs before anything is written, and again where the supervisor starts relate serve again: `%{id: :look_again, start: {RecsService.Copy, :look_again, [store, RecsService.Relate]}}`.
4. In lib/recs_service/start.ex, beside :copy_ahead and cited as it is, `reason({:set_aside_ahead, store, aside})` gives line A.
5. Run `RECS_RELATE_BIN=RELATE setsid -w mix test` from service/, RELATE being the absolute path of .relate/bin/relate of the main checkout, with no warning of service/ as it compiles, as `BR-241: Work is reported done only on checks run after its last change` has it. TMPDIR, where you set it, is outside any copy of the repository. No existing assertion changes, as `BR-238: A test is removed or loosened only where a record it cites was withdrawn` has it. No relate serve, no shell of one and no recs-test-* folder of a test is left.
6. Then `git clone --no-hardlinks` this worktree to a scratch folder, copy service/deps into it, and start it from its service/ by `setsid -w mix run --no-halt`, HOME a scratch folder, RECS_RELATE_BIN set and a free RECS_PORT each time. Show what GET /projections/ADR gives, and what is beside the records store:
   - `RECS_STORE=$PWD/../records/store`, the start command of today: the records, and nothing named .before- or .copy-.
   - RECS_STORE a link to a folder "real" under /dev/shm that is not there, where `df` shows that as another filesystem than the link's, with an ASIDE of a clone of records/store named for real beside where it leads: the records; the link is still one, and real is alone.
   - RECS_STORE a link to an empty folder under /dev/shm, with that ASIDE beside the link and named for it: refused with "PLACE: cross-device link", ASIDE there.
   Stop only what you started, by its process id, and remove each folder by its name.
