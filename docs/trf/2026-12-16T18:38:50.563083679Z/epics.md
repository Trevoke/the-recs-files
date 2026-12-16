The reification in service/ and recs_db/ is brought up to the records standing at 2026-12-16T18:38:50.563083679Z: faults found after the merge, each fixed by a task of its own.

Order: epics 1, 2 and 3 are carried out at once, each in a worktree of its own; epic 4 after epic 1 is merged; epic 5 last, after the other four are merged, as it touches every file.

1. The service refuses a proposal no use case would lead to, and recs-db refuses a proposal file out of its form, for `BR-222 §1, §2, §3: A use case leads to each record a proposal adds or would cut off`, `UC-200 §2b1, §1a1: Send a proposal`, `UC-194 §5b1: Agree to a proposal`, `BR-229: A file or object not wholly in its form is refused whole`, `IO-164: An edge in a record's text`, `ADR-152 §Decision: Write each edge in a record's text with no record name` and `BR-230 §4: recs-db does not send a file twice`.
   Files: service/priv/rules/ (one new rule file), service/test/rules/ (its test); recs_db/lib/recs_db/record_in_file.ex or record_text.ex (the edge with words), recs_db/lib/recs_db/proposal_file.ex (read/1), recs_db/test/recs_db/.
2. recs-db reads an I/O record's text in its form, each entry key a section, for `IO-143: The text of an I/O record`, `BR-229: A file or object not wholly in its form is refused whole` and `UC-200 §1a1: Send a proposal`.
   Files: recs_db/lib/recs_db/record_text.ex (form/3 for IO), recs_db/test/recs_db/record_text_test.exs, recs_db/test/recs_db/cli_test.exs; service/test/ (a proposed I/O record's sections stored and shown), no service code expected.
   Conflict: record_text.ex with epic 1, only where epic 1's edge check lands in record_text.ex (another function).
3. recs-db ends each command with the exit status and stream of its outcome, and says an empty projection in its UI record's words, for `IO-147: Exit statuses and streams of recs-db`, `UI-101: The reply recs-db gives when it refuses a file` and `UI-90: The reply that lists a projection's records`.
   Files: recs_db/lib/recs_db/cli.ex, recs_db/lib/recs_db/main.ex, recs_db/test/recs_db/cli_test.exs.
   Conflict: none with epics 1 and 2 in lib; cli_test.exs with epics 1 and 2, each adding tests of its own.
4. The service gives every version it returns in one spelling, and starts only once relate serve answers, for `UI-110: The reply that names each record standing at one version and not the other`, `IO-171: A version file`, `ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond` and `ADR-138 §Decision: Run relate serve as the one writer of the records store`.
   Files: service/lib/recs_service/stamp.ex, service/lib/recs_service/reads.ex (since/3), service/lib/recs_service/store_check.ex or relate_process.ex, service/test/.
5. Each comment in service/ and recs_db/ is a citation and nothing else, and each citation names the record that stands, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`.
   Files: every file under service/ and recs_db/ that holds a comment, about 115 files, 396 citing lines naming 55 records no longer standing, and 4 lines the rule refuses.
