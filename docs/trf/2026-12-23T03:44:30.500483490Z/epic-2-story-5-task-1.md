---
carried-out: 127b6c2
---
Start from the branch trf-2026-12-23-epic-2, in its worktree, with user story 4 reviewed at 9265de4. Every path below is under service/ but for docs/. No service you start listens at port 4790 or 4791, opens records/store of the main checkout, or has your own HOME. Never print the environment. Signal only process ids you started.

A relate serve that shuts down writes manifest.json by the path it was given, whatever is there by then. So the one that holds the records store is to be ended by SIGKILL, by a shell that also does it when the service is killed. Nothing renames a records store yet: what a start says and does stays as it is.

1. In lib/recs_service/relate_process.ex, give `while_held` a third argument, `opts \\ []`, put after the options it gives start_link, and read by nothing yet. Commit it alone, its tests passing.
2. Write the tests, each with its citations above it, one to a line, and see the first two fail, as `BR-242: Code is written only after a failing test of it` has it.
   - test/recs_service/relate_process_test.exs, both citing `BR-249: Starting the records service loses no record change` and docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: its title. In a folder of make_folder!, "store" is made by RelateProcess.with_store(store, fn _ -> :ok end); "other" by relate clone of it, then with_store of it with rows!(conn, "MERGE (k:Clock {id: 'recs'}) SET k.last = datetime('2027-01-01T00:00:00Z')").
     - while_held(store, fun, ends_by_kill: true), fun renaming "store" to "aside", then "other" to "store": manifest.json at "store" is byte for byte what it was in "other", and with_store of "aside" still opens it. Today it holds an earlier "checkpoint_lsn".
     - Under Process.flag(:trap_exit, true), start_link of RelateProcess with bin, store, name: nil and ends_by_kill: true; "store" renamed to "aside"; Process.exit(relate, :kill); then relate_serves_gone?(store), and nothing is at "store". An on_exit kills its os_pid, as inference 42 has it. Cites `BR-256: However the service ends, nothing it started still holds its records store` too. Today a folder with a manifest.json is made there.
   - (holds) test/recs_service/start_copy_test.exs: the six relate binaries of the test "a relate binary … is said as given, with nothing made beside the records store", with a STORE of store_as_copied!(base) that is there: the same six lines, bytes(STORE) as before, "store" alone beside itself, and no lock file in COPY for any. Cites as that test. It passes from the start; it fails where the shell of step 3 is what finds that the binary does not run, as a shell runs a file that is no program as its own text.
3. In lib/recs_service/relate_process.ex:
   - A module attribute, above init, citing `BR-256: However the service ends, nothing it started still holds its records store`, docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org and docs/knowledge-base/a-shell-that-waits-for-its-standard-input-to-close-ends-the-relate-serve-beside-it-by-sigkill-however-the-vm-that-holds-the-input-ends.org, each path, colon and title whole:

         @killed_as_input_closes """
         exec 3<&0
         "$@" 3<&- &
         pid=$!
         { while read -r _; do :; done; kill -KILL $pid; } <&3 >/dev/null 2>&1 &
         watch=$!
         exec 3<&-
         wait $pid
         status=$?
         kill $watch
         exit $status
         """

   - A public `runs?(bin)`, false where System.cmd(bin, ["--version"], stderr_to_stdout: true) gives {"", status} with a status other than 0; it cites docs/knowledge-base/system-cmd-raises-for-a-program-that-is-missing-or-not-executable-and-gives-only-an-exit-status-for-one-the-system-cannot-run.org.
   - In init, with ends_by_kill: true, after check_bin!: where runs?(bin) is false, raise ArgumentError "relate binary cannot be run: #{named}"; then Port.open of "/bin/sh" with args ["-c", @killed_as_input_closes, "sh", bin | serve], serve being today's args without "--mcp", "stdio". Without it, bin and args as today. The rest of init, terminate and stop_os_process stay: the shell's process id is the one they wait for, and it ends once relate has.
4. In lib/recs_service/copy.ex: `settle` calls RelateProcess.while_held(store, fun, ends_by_kill: true); the while_held of the clone stays. clone_failed asks `not RelateProcess.runs?(bin)` in place of its own System.cmd, whose citation leaves with it.
5. From service/, run `RECS_RELATE_BIN=RELATE mix test`, RELATE being the absolute path of .relate/bin/relate of the main checkout, with no warning of service/ as it compiles, as `BR-241: Work is reported done only on checks run after its last change` has it. TMPDIR, where you set it, is outside any copy of the repository. No existing assertion changes, as `BR-238: A test is removed or loosened only where a record it cites was withdrawn` has it. No relate serve, no shell of one and no recs-test-* folder of a test is left.
6. Then `git clone --no-hardlinks` this worktree to a scratch folder, copy service/deps into it, and start it from its service/ by `mix run --no-halt`, HOME a scratch folder, RECS_RELATE_BIN set and a free RECS_PORT: with `RECS_STORE=$PWD/../records/store`, the start command of today, GET /projections/ADR gives the records. Stop only what you started, by its process id, and remove each folder by its name.
