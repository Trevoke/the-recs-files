---
carried-out: 9a9eef6
---
Carried out in the worktree of epic 1, on its branch. The service running on 127.0.0.1:4790 is neither stopped nor restarted for it, nor written to. recs-db is run with none of its standard streams closed or open for reading alone. Only comments and test names change: no code and no assertion.

1. List the record identifiers each comment and test name in recs_db/lib and recs_db/test cites, bare ones and ones in a test's name among them, and ask 127.0.0.1:4790 for the status and the sections of each, as step 1 of epic-1-story-6-task-1.md gives, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`, from inference 4.
2. Move each to the record that stands and its section that carries the claim, both records opened and read, as step 2 of epic-1-story-6-task-1.md gives. An exit status or a stream cited of IO-147 or IO-178 is cited as `IO-182 §0: Exit statuses and streams of recs-db`, or §1, §2 or §3, by the status the code gives or the test asserts, and whole where it rests on none of them alone. An entry's key cited of IO-177 or IO-180 is cited as `IO-181 §section: The text of an I/O record`, and the rest of the form, its blocks, its examples and its grammar, as `IO-181: The text of an I/O record`. The entries, the retirements and the moves of a review file are cited as `IO-183 §entry, §retired, §moved: A review file`, each by the one the place rests on. A UI record, or an I/O record, whose sections the store does not hold is cited whole, from inference 5.
3. Where a comment or a test name cites a section the store does not hold of a record that stands, UI-112, UI-117 and UI-118 among them, cite the record whole, from inference 5.
4. Where a citation, once moved, is the same as another on the same code, keep one.
5. Run the list of step 1 again and see that no record it names is withdrawn, that each cited section is one the store holds, and that each title is the record's own, word for word.
6. Run the whole test suites of recs-db and of the service and see them pass, with as many tests as before, for `BR-241: Work is reported done only on checks run after its last change`.
