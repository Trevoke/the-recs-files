---
carried-out: 512de3a
---
Start from the branch trf-2026-12-23-epic-2, in its worktree, with task 2 carried out at 605b90c. Every path below is under service/ but for docs/. No service you start listens at port 4790 or 4791, opens records/store of the main checkout, or has your own HOME. Never print the environment. Signal only process ids you started. Run the tests and each service from a session of its own, by `setsid -w`.

STORE, PLACE and ASIDE are as in epic-2-story-5-task-2.md; COPY is records/store of the worktree; CLONE is PLACE, ".copy-" and 32 characters drawn. Where STORE is there and COPY holds every record change it holds, and one it lacks, the start does, in this order:

| step | held by the start | killed after it, there is | the next start |
|---|---|---|---|
| 1. hold PLACE, look for an ASIDE, clone COPY to CLONE, hold CLONE, compare, let CLONE go, give it PLACE's mode | PLACE | PLACE, CLONE | compares anew |
| 2. rename PLACE to ASIDE | ASIDE, the lock going with the folder | ASIDE, CLONE | puts ASIDE back, then compares |
| 3. rename CLONE to PLACE | ASIDE | PLACE, new; ASIDE | removes ASIDE, as task 2 has it |
| 4. let ASIDE go; begin again, by mend and compare: PLACE is opened, shown to hold ASIDE's latest record change, and ASIDE is removed | PLACE, then ASIDE too | PLACE, and ASIDE or its .copy- name | the same |

The rename of 2 refused: PLACE stays, and the start is refused with the cause, or by inference 51's line where a disk is mounted. The rename of 3 refused: ASIDE is renamed back; where something was put at PLACE the start begins again, else it is refused with the cause. From inferences 53, 55, 56 and 61 to 63.

1. Tests. In test/recs_service/start_copy_test.exs but for the last; each with its citations above it, one to a line; see each fail first, as `BR-242: Code is written only after a failing test of it` has it. BASE is store_with! of one rule; {AHEAD, added} is ahead_of!(BASE). A copy is by worktree!, a STORE by store_as_copied! where nothing else is said. "Alone" is File.ls! of STORE's parent being ["store"].
   - Changed, as inference 9 of docs/trf/2026-12-23T00:02:55.446023098Z/inferences.md, which it rests on, held until this user story and is against `BR-249 §1: Starting the records service loses no record change`; `BR-238: A test is removed or loosened only where a record it cites was withdrawn` keeps the rest: "a copy with one more rule is refused for a records store as it was copied, and taken for …". The one as it was copied joins the not there and the empty one in the loop: added is given, COPY as it was, alone. Its name says "replaces a records store as it was copied". It cites §1 and §5, and `UC-232 §3b, §3b1: Start the records service`. The helper copy_ahead goes. No other test there is changes.
   - Replaced, with a copy of AHEAD and STORE of BASE with mode 0750: named as it is, with a last "/.", and through a folder not there and "..": added is given twice, the mode is 0750, snapshot(COPY) as before, alone but for the folder not there. Then STORE a link to "real" in another folder, given with a last "/.", with a clone of BASE beside the link under the link's name, ".copy-" and @chars: added is given, the link is as it was, and each of the two folders holds one name. Cites `BR-249 §1: Starting the records service loses no record change`, `UC-232 §3b, §3b1: Start the records service` and `BR-254 §1: RECS_STORE names another folder for the records store`.
   - By a proposal alone: MADE is BASE with an open proposal (Writer in RelateProcess.with_store, propose of a draft and use_case_leading_to of it), REVISED is MADE with that proposal revised by revise(writer, id, %{"title" => "Said anew"}). GET /proposals gives, for {copy, STORE}: {MADE, BASE} "A proposal"; {REVISED, MADE} "Said anew"; and, as today, {BASE, MADE} "A proposal"; {MADE, REVISED} "Said anew". Cites `BR-249 §1, §6, §7: Starting the records service loses no record change`.
   - No record change: STORE of store_with!([]), and a folder of ".cypherlite.lock" with "CYPHERLITE-LOCK-v1 root\n" alone, with a copy of BASE: its rule is given, alone. A STORE at 1970 with nodes/0-262144-cut.parquet holding "cut" and no manifest.json, made as the test "a first start cut short, …" makes it, with a copy of BASE: refused with unnamed_line(STORE), the file as it was, alone. Cites `BR-249: Starting the records service loses no record change` and, for the last, `UI-137: The reply the service gives when a start fails`.
   - A copy that cannot be taken, for STORE of BASE and one not there: a copy of BASE with one more rule and a node labelled Part, refused with earlier_shape(COPY); and a copy of BASE after take_names! and then RelateProcess.with_store(copy, fn _ -> :ok end), refused with unnamed_line(COPY). snapshot(STORE) as before, and nothing beside it. Cites `UC-232 §3e, §3e1: Start the records service` and `UI-137: The reply the service gives when a start fails`.
   - Cut short at each step, from a copy of AHEAD, a copy of BASE and none. After 1: STORE of BASE and a CLONE, by cloned! of AHEAD; after 2: ASIDE of BASE, by aside!, and that CLONE; after 3: place! of AHEAD and ASIDE of BASE. The start gives added, but BASE's rule after 1 and 2 from a copy of BASE or none; alone, but that CLONE stays where there is no copy. Cites `BR-249 §1, §4: Starting the records service loses no record change` and `BR-256 §2: However the service ends, nothing it started still holds its records store`.
   - Killed by kill -KILL of the service 200, 400, … 1600 ms after begin_service, STORE of BASE anew each time, a copy of AHEAD: relate_serves_gone?(STORE), then the next start gives added, alone. Cites as the one before.
   - Two starts with a copy of AHEAD: the first with relate_cloning of a script that sleeps 3 seconds after relate clone; after await_clone!(STORE), run_service is refused with "storage locked: "; the first gives added, alone. Cites `ADR-206 §Decision: Run relate serve as the one writer of the records store`.
   - The look once PLACE is held: relate_moving(SPARE, ASIDE), SPARE cloned! of a store_with! of another title, STORE place! of BASE, a copy of AHEAD: aside_ahead(STORE, ASIDE), snapshot(STORE) as before, and beside it ASIDE alone. The look before a first start's rename: STORE not there, a copy of BASE, SPARE of AHEAD, a script for relate_cloning that renames SPARE to ASIDE once relate clone has ended: added is given, alone. Cites `BR-249: Starting the records service loses no record change`.
   - A link to a folder whose name is not UTF-8, made by `sh -c` with printf 'bad\377', the folder a place! of BASE, then an empty one: with a copy of AHEAD and STORE given with a last "/.", refused with "LINK: invalid argument", LINK without the "/.", and :file.list_dir_all of the parent as before. With no copy, the first gives BASE's rule. Cites `BR-249: Starting the records service loses no record change` and `UI-137: The reply the service gives when a start fails`.
   - relate_cloning of a script that writes "\nthread main panicked at env.rs\nnote: run\n" to standard error and ends 101: refused with "COPY: thread main panicked at env.rs". Cites `UI-137: The reply the service gives when a start fails`.
   - test/recs_service/relate_process_test.exs: while_held(store, fun) and with ends_by_kill: true, fun killing relate_serves(store) by kill -KILL, waiting for relate_serves_gone?(store) and 200 ms more, then giving :done: {:ok, :done}. Cites `UI-137: The reply the service gives when a start fails`.
2. In lib/recs_service/relate_process.ex, with_connection ends with stop(relate) for GenServer.stop(relate), and refuse! takes its words from refusal/2:

         defp stop(relate) do
           GenServer.stop(relate)
         catch
           :exit, _ -> :ok
         end

         def refuse!(path, cause), do: raise(ArgumentError, refusal(path, cause))

         def refusal(path, cause), do: path <> ": " <> to_string(:file.format_error(cause))

3. In lib/recs_service/copy.ex. What is not named stays, its citations too.
   - compare, its rounds in place of settle's:

         @rounds 3

         defp compare(store, copy, rounds \\ @rounds) do
           RelateProcess.make_folder!(Path.dirname(folder_of(store)))

           with :ok <- mend(store),
                {:again, rounds} <- if(copy == nil or same_folder?(store, copy), do: :ignore, else: settle(store, copy, rounds)),
                do: compare(store, copy, rounds)
         end

   - The names beside STORE and beside PLACE, for both kinds:

         defp set_aside(store), do: beside(store, ".before-")

         defp beside(store, kind), do: [folder_of(store), place(store)] |> Enum.uniq() |> Enum.flat_map(&drawn(&1, kind))

         defp remove_left_over(store), do: Enum.each(beside(store, ".copy-"), &File.rm_rf/1)

   - settle(store, copy, rounds), no default, calls refuse_unreadable_link!(store) first; the function given to while_held is:

         fn held ->
           with :ok <- release(held, store) do
             remove_left_over(store)
             clone_and_ask(held, store, copy, rounds)
           end
         end,

   - In place of refuse_unnamed_files!, and of the last clause of unnamed_refusal, which calls raise_unnamed(store):

         # UI-137: The reply the service gives when a start fails
         # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
         defp refuse_unreadable_link!(store) do
           place = place(store)
           unread? = match?({:ok, %File.Stat{type: :symlink}}, File.lstat(place)) and match?({:error, _}, :file.read_link(place))
           if unread? or not String.valid?(place), do: RelateProcess.refuse!(folder_of(store), :einval)
         end

         # BR-249: Starting the records service loses no record change
         # UI-137: The reply the service gives when a start fails
         defp refuse_unnamed_files!(store) do
           folder = folder_of(store)

           if unnamed_files(folder) != [] do
             RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
             unnamed_refusal(store, File.read(Path.join(folder, "manifest.json")) != {:error, :enoent}, read_only_clock(folder))
           end

           :ok
         end

         defp unnamed_files(folder) do
           text = with {:ok, text} <- File.read(Path.join(folder, "manifest.json")), do: text, else: (_ -> "")

           for kind <- ["nodes", "relationships"],
               {:ok, names} <- [File.ls(Path.join(folder, kind))],
               name <- names,
               not String.contains?(text, "\"" <> kind <> "/" <> name <> "\""),
               do: name
         end

         defp raise_unnamed(store), do: raise(ArgumentError, store <> " holds data files that no manifest.json names")

   - clone_and_ask from its clone on, with draw in place of draw_clone:

           clone = draw(store, ".copy-")

           try do
             with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
             with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)

             # ADR-203 §Decision: Copy the records store with relate clone while the service runs
             {output, status} = System.cmd(Config.relate_bin(), ["clone", copy, clone], stderr_to_stdout: true)
             if status != 0, do: raise(clone_failed(copy, output, status))
             refuse_unnamed_files!(copy)

             unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy))) |> take(held, clone, store, rounds)
           after
             File.rm_rf(clone)
           end
         end

         defp draw(store, kind),
           do: place(store) <> kind <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)

         defp clone_failed(copy, output, status) do
           said = output |> String.split("\n") |> Enum.find(&(String.trim(&1) != ""))

           cond do
             said != nil ->
               copy <> ": " <> said

             not RelateProcess.runs?(Config.relate_bin()) ->
               "relate binary cannot be run: " <> Config.relate_bin_as_given()

             true ->
               copy <> ": relate clone ended with exit status " <> Integer.to_string(status)
           end
         end

   - The first outcome calls take_whole, which is taken with another name; the second is:

         defp outcome(held, cloned, store, copy) do
           copy_latest = latest(cloned)
           store_latest = latest(held)

           cond do
             copy_latest == nil -> :ignore
             holds?(held, copy_latest) -> :ignore
             store_latest == nil and unnamed_files(folder_of(store)) != [] -> raise_unnamed(store)
             store_latest == nil or holds?(cloned, store_latest) -> take_whole(cloned, copy, copy_latest)
             true -> {:error, {:each_lacks, store, copy}}
           end
         end

   - In place of both clauses of take and of refusal:

         defp take(:take, held, clone, store, rounds) do
           place = place(store)

           with {:ok, %File.Stat{mode: mode}} <- File.stat(place),
                {:error, cause} <- File.chmod(clone, Bitwise.band(mode, 0o7777)),
                do: RelateProcess.refuse!(clone, cause)

           if held, do: replace(clone, place, store, rounds), else: put_first(clone, place, store, rounds)
         end

         defp take(outcome, _held, _clone, _store, _rounds), do: outcome

         # BR-249 §5: Starting the records service loses no record change
         # UC-232 §3b, §3b1: Start the records service
         # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
         # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
         defp put_first(clone, place, store, rounds) do
           if set_aside(store) != [] do
             {:again, rounds}
           else
             case File.rename(clone, place) do
               :ok -> :ignore
               {:error, cause} -> again_or_refuse(cause, place, store, rounds)
             end
           end
         end

         # BR-249 §1: Starting the records service loses no record change
         # ADR-206 §Decision: Run relate serve as the one writer of the records store
         # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
         defp replace(clone, place, store, rounds) do
           aside = draw(store, ".before-")
           with {:error, cause} <- File.rename(place, aside), do: raise(ArgumentError, refusal(cause, store, place))

           case File.rename(clone, place) do
             :ok ->
               if rounds > 1, do: {:again, rounds - 1}, else: :ignore

             {:error, cause} ->
               File.rename(aside, place)
               again_or_refuse(cause, place, store, rounds)
           end
         end

         defp again_or_refuse(cause, _place, _store, rounds) when cause in [:eexist, :enotempty] and rounds > 1, do: {:again, rounds - 1}
         defp again_or_refuse(cause, place, store, _rounds), do: raise(ArgumentError, refusal(cause, store, place))

         # UI-137: The reply the service gives when a start fails
         def refusal(:ebusy, store, _place),
           do: store <> " is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"

         def refusal(cause, _store, place), do: RelateProcess.refusal(place, cause)

   Remove nothing by any other line than File.rm_rf of a name of ".copy-" and 32 characters drawn.
4. In lib/recs_service/start.ex, the clause of :copy_ahead and its citation go.
5. Run `RECS_RELATE_BIN=RELATE setsid -w mix test` from service/, RELATE being the absolute path of .relate/bin/relate of the main checkout, with no warning of service/ as it compiles, as `BR-241: Work is reported done only on checks run after its last change` has it. TMPDIR, where you set it, is outside any copy of the repository. No assertion but the one named in 1 changes. No relate serve, no shell of one and no recs-test-* folder of a test is left.
6. Then the user story by hand, in a scratch folder. `git clone --bare --no-hardlinks` this worktree to hub.git, and clone that to ola; copy service/deps into it, write docs/records-store.name holding "lending-library-7k3m9x2q" and a line end, `git rm -rq records/store`, commit, push. Each service is started from service/ of its clone by `setsid -w mix run --no-halt`, RECS_STORE not set, RECS_RELATE_BIN set, a free RECS_PORT, HOME a folder of its own for each clone. Accept a record by POST /changes, op "propose" with a rule and a use case whose step cites it, then op "agree". Make a copy, as inference 19 of docs/trf/2026-12-22T21:22:54.967010146Z/inferences.md has it: `relate clone` of the records store to records/store.new, then, once it ended 0, records/store removed and records/store.new renamed to it; commit and push. Show GET /projections/BR, `git status --short` and what is beside the records store, after each:
   - ola's service starts, on none; a record is accepted; a copy is made while it runs, and pushed.
   - mara, cloned from hub.git, starts its service: ola's record. One more is accepted at ola's, copied, pushed; mara pulls and starts its service again: both.
   - One is accepted at mara's, copied, pushed; ola pulls and starts its service again: all three, and nothing named .before- or .copy-.
   - One is accepted at ola's and another at mara's, mara's copied, pushed and pulled by ola: ola's service is refused with the two lines of `UI-133: The reply the service gives when it refuses to start`.
   - `RECS_STORE=$PWD/../records/store`, in a clone of this worktree as it is: the records, and nothing beside records/store.
   - In that clone, RECS_STORE a link to a folder under /dev/shm, on another filesystem by `df`, of mode 0700, that holds a clone of its records/store as it was before one more record was accepted there: that record is given, the link is still one, the folder's mode is 0700 and it is alone.
   Stop only what you started, by its process id, and remove each folder by its name.
