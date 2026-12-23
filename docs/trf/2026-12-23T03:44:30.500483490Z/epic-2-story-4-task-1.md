---
carried-out: 3a337fe
---
Start from the branch trf-2026-12-23-epic-2, in its worktree, with user story 3 reviewed at fc3e450. Every path below is under service/ but for docs/. No service you start listens at port 4790 or 4791, opens records/store of the main checkout, or has your own HOME. Never print the environment. Signal only process ids you started.

STORE is the records store's path as the service was given it; COPY is records/store of the worktree. A data file is an entry of STORE/nodes or STORE/relationships; it is named where STORE/manifest.json holds its path from STORE in double quotes, as "nodes/0-262144-7d70f138d827912bba2a277320b83020.parquet". Where a copy is there, STORE is another folder that is not empty, and a data file is not named:

| STORE/manifest.json | a read-only open gives of the clock node | the start |
|---|---|---|
| any, or none | a version after 1970 | goes on as today |
| not there | 1970 | goes on as today |
| not there | no clock node, or is refused | the service did not start: STORE holds data files that no manifest.json names |
| there | 1970, or no clock node | the same line |
| there | is refused | the service did not start: STORE: and Relate's first line without "Failed to open Relate: " |

A refusal is that one line on standard error, status 1 and nothing on standard output, with STORE as it was given and every file of its folder as it was.

1. Write the tests in test/recs_service/start_copy_test.exs, each with its citations above it, one to a line, and see each fail first, as `BR-242: Code is written only after a failing test of it` has it. The ones marked (holds) pass from the start. BASE is store_with! of one rule; NONE is a store of write_rules!(store, []), which holds no record change. Every STORE is a copy of BASE by store_as_copied!, but in the last test.
   - Refused, whole line, `snapshot(store)` as before, and the parent of STORE's folder holding "store" alone; each with a worktree! of BASE and one of NONE:
     - manifest.json and .relate/ removed; given as STORE <> "/.";
     - those and wal/*.log removed; given as a link to STORE;
     - the first two removed, then opened and closed by RelateProcess.with_store(store, fn _ -> :ok end), which writes a manifest.json that names nothing.
     Today, with BASE's worktree each says "the copy, at COPY, holds a record change the records store it writes, at STORE, lacks; neither was changed", and a manifest.json is written into the first two; with NONE's the service answers with "[]". Cites `BR-249: Starting the records service loses no record change`, `UC-232 §4a, §4a1: Start the records service`, `UI-137: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`.
   - (holds) Refused with "STORE: storage error: expected value at line 1 column 1": manifest.json holding "<<<", with BASE's worktree. Cites as above.
   - (holds) Goes on: BASE copied, with a file nodes/0-262144-left.parquet holding "left" added: the service answers with BASE's rule. Cites `BR-249 §2: Starting the records service loses no record change`.
   - (holds) Goes on: a first start cut short. Under Process.flag(:trap_exit, true), start RelateProcess with start_link on a store not there, name: nil; start a RecsService.Relate on it, as RelateProcess.with_connection does; run Schema.ensure; end relate serve by `kill -KILL` of RelateProcess.os_pid, and wait for relate_serves_gone?(store). It then has no manifest.json; assert that. Add nodes/ with a file 0-262144-cut.parquet holding "cut". In a worktree! of NONE the service answers with "[]". An on_exit kills that os_pid too, as inference 42 has it. Cites `BR-256 §2: However the service ends, nothing it started still holds its records store` and `UC-232 §4: Start the records service`.
2. In lib/recs_service/copy.ex, in settle, call a private refuse_unnamed_files!(store) in the branch where the folder is not empty, before RelateProcess.while_held. It takes no lock and writes nothing:
   - File.read of STORE/manifest.json; any error is a text of "", and only {:error, :enoent} is "not there" in the table. File.ls of STORE/nodes and of STORE/relationships; any error is no data file, as Relate then refuses the folder itself and writes nothing. Compare each with String.contains?, no regex.
   - Where every data file is named, or there is none, it does nothing more, so that such a start costs no more than today.
   - Else RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given()), then System.cmd of the binary with ["-d", folder_of(store), "--read-only", "--json", "MATCH (k:Clock {id: 'recs'}) RETURN toString(k.last) AS last"], stderr_to_stdout: true, in a function of its own that takes the folder, as task 2 asks the copy the same. Status 0 gives what ~r/"last":"([^"]+)"/ finds, or no clock node; 1970 is "1970-01-01T00:00:00Z". Another status is a refusal.
   - A refusal that says nothing goes on: RelateProcess then says that the relate binary cannot be run.
   - The lines are raised as ArgumentError; Start says the first line of a message.
   - Cite `BR-249: Starting the records service loses no record change` and `UI-137: The reply the service gives when a start fails` above it, and at the clause for 1970 docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org, and at the read-only open docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org, each path, colon and title whole.
3. From service/, run `RECS_RELATE_BIN=RELATE mix test`, RELATE being the absolute path of .relate/bin/relate of the main checkout, with no warning of service/ as it compiles, as `BR-241: Work is reported done only on checks run after its last change` has it. TMPDIR, where you set it, is outside any copy of the repository. No existing assertion changes, as `BR-238: A test is removed or loosened only where a record it cites was withdrawn` has it. No relate serve and no recs-test-* folder of a test is left.
