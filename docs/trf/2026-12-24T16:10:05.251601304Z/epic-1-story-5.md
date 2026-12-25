---
reviewed: e22b07c52eac357517af9c21ff689fe9099542fa
---
After the task both test suites pass, and the service starts by the command of AGENTS.md, at the usual place and on the folder it starts on today: this repository's docs/records-store.name holds a name and one LF. A test is made to assert less only where it cites IO-184 or UI-137, which are withdrawn, from `BR-238: A test is removed or loosened only where a record it cites was withdrawn`.

What a start does today with each docs/records-store.name, N being a name in the form and RECS_STORE not set, as runs on 2026-12-24 at 7227074 showed, by the command of AGENTS.md; and what it does after task 1, as a scratch copy of the code with that task's change showed. Each refusal is the one line "the service did not start: [path of the file] does not name a folder: " and why, with status 1:

| The file holds | Why, today | After task 1 |
|---|---|---|
| N and one LF | it starts on the folder N names | the same |
| N with no line end | N | it starts on the folder N names |
| N and several LF | N | it starts on the folder N names |
| N and CR LF | N and a CR | it starts on the folder N names |
| N, then a line that holds text or spaces | N | it holds more than one line |
| a line out of the form, then one that holds text | the first line | it holds more than one line |
| an empty line, then N | nothing after the colon | it holds more than one line |
| nothing | nothing after the colon | it is empty |
| only empty lines, LF or CR LF | nothing, or a CR, after the colon | it is empty |
| a line of spaces alone | the spaces | the same |
| one line out of the form | the line | the same |

What a start does in a worktree whose path holds a letter outside ASCII, under LC_ALL=C, is put off, from inference 147.

The 6 citations epic-1-story-1.md leaves to this user story:
- in service/lib/recs_service/config.ex, the IO-184 above named_store names `IO-186 §readable-name, §drawn: The file that names the records store's folder`, and the UI-137 §1 in it `UI-143 §1: The reply the service gives when a start fails`;
- in service/test/recs_service/config_test.exs, the IO-184 above "the file names the folder the records store is kept in, whatever the checkout" and the one above "a file out of its form is refused with its path and the line it holds" name IO-186 with the same sections, and the UI-137 §1 above the second `UI-143 §1: The reply the service gives when a start fails`;
- in service/test/recs_service/start_test.exs, the UI-137 §1 above "a start with a file out of its form is refused with its path and the line it holds" names `UI-143 §1, §3, §10: The reply the service gives when a start fails`, as the test comes to show the three.
After task 1 no citation of UC-225, UC-232, IO-184, UI-122 or UI-137 is left in service/ or recs_db/.

1. A docs/records-store.name that holds a name in the form names its folder whether it ends in no line end, in one or in several, LF or CR LF; one with a line after the first that is not empty, a line of spaces included, is refused as holding more than one line, whatever its first line holds; one that is empty, or holds only empty lines, is refused as empty; and any other is refused with the line it holds, as today. A CR with no LF after it is a character of its line. With RECS_STORE set the file is not read, as today. The tests are written first and seen to fail: in config_test.exs, one of a name with each line end the test of docs/records-service.place tries, one of more than one line, one of an empty file, and the test of a file out of its form, which keeps the lines out of the form, with LF, CR LF and no line end, and gives up those now in the form or refused in other words, from inference 142; in start_test.exs, the test of a refused start gives the line, "it holds more than one line" and "it is empty", each with status 1 and the empty standard output, HOME left with nothing, and a start on a file with no line end, and one on a file in CR LF, each answer, with their records store in the folder the name gives. In the code, held_line of config.ex, which reads docs/records-service.place, is given the words "a place" or "a folder", and named_store calls it; what is said of docs/records-service.place does not change. For `IO-186 §readable-name, §drawn: The file that names the records store's folder`, `UC-239 §2b, §2b1: Start the records service`, `UI-143 §1, §3, §10: The reply the service gives when a start fails` and `IO-185 §1: Exit status and stream of a start that fails`; from inferences 93, 94, 103, 104 and 142. Files: config.ex, config_test.exs and start_test.exs.

The code comes after a failing test, from `BR-242: Code is written only after a failing test of it`. Whoever carries out or reviews the task runs the tests, and each start, in a network of its own, as in user story 2.

recs_db/ does not change: it does not read docs/records-store.name.

What stays true elsewhere, and is not changed:
- README.md: it says that docs/records-store.name names the folder and nothing of its line ends;
- docs/reification-skills-map.csv: no row names a record of this user story;
- every other entry of docs/knowledge-base/: none reads docs/records-store.name;
- AGENTS.md: its command that copies the records store reads the name by $(cat docs/records-store.name), from which the shell takes each LF at the end and no CR. With a file in CR LF, relate clone finds no records store, says so and ends 1, and records/store stays as it was, from inference 146.
