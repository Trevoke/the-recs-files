# Epic 2, story 1: reification checks

The checks run on a records store of their own, as `BR-247 §1, §2: Reification checks run on a records store of their own` gives:
- §1: a check that sends a proposal file runs on a records store made for the checks, and the records store that holds the system's records gains no proposal
- §2: a check run on the records store that holds the system's records breaks the rule

The proposal file the checks send, `loan-slip.org`, its line numbers on the left, not part of the file:

```
 1  #+TITLE: Print a loan slip
 2  #+SOURCE_RECORD: ?print-slip
 3
 4  * ?print-slip Print a loan slip
 5  :PROPERTIES:
 6  :KIND: UC
 7  :CITES: ?slip from 1
 8  :END:
 9  ** Primary actor
10  Record keeper
11
12  ** Scope
13  The recs files
14
15  ** Level
16  User goal
17
18  ** Main success scenario
19  1. The system prints the loan slip, as [[?slip]] gives.
20
21  * ?slip A loan slip
22  :PROPERTIES:
23  :KIND: IO
24  :USES: UL-129; UL-143; UL-128
25  :END:
26  Each loan slip is one line: the book's ISBN, a space, and its shelf mark.
27
28  Format: ABNF (RFC 5234), for the slip printed when a book is lent.
29
30      slip     = isbn SP shelf-mark LF
31
32  Each rule:
33  - ISBN: the book's ISBN. It has no default.
34  - Shelf mark: where the book is shelved. It has no default.
35  - Due   date: the day the book is due back. It has no default.
36  - [[UL-129][Citation]]: the citation printed on the slip. It has no default.
37  - first [[UL-143][section]]: the first section printed. It has no default.
38  - [[UL-128][record name]]: the record name printed. It has no default.
39  - from, to: the first and the last day of the loan. It has no default.
40
41  Example:
42
43      9780441013593 A7
44
45  The book 9780441013593 is shelved at A7.
```

1. Make the checks' records store: copy `records/store` of the merged revision into a scratch folder of its own, start a records service on that copy, on 127.0.0.1:4791, with the start command `AGENTS.md` gives and `RECS_STORE` set to the copy, and run every recs-db command of checks 2 to 11 from `recs_db/` with `--service http://127.0.0.1:4791`. Leave the service on 127.0.0.1:4790 running, and start and stop no other.
2. Write `loan-slip.org` as above into the scratch folder, and run `./recs-db --service http://127.0.0.1:4791 proposals`: note the open proposals it lists.
3. Run `./recs-db --service http://127.0.0.1:4791 propose loan-slip.org`: it ends with exit status 0, and the file now holds a `#+PROPOSAL:` line and an `:IDENTIFIER:` line under each of `?print-slip` and `?slip`, as `UC-221 §2: Send a proposal` gives.
   - §2: the system makes the proposal, and writes the identifiers it drew, the proposal's identifier and each record's identifier, into the file
4. Run `./recs-db show` with the identifier the file now holds under `?slip`: the reply gives the record's name, `Proposed since [version]`, and `Proposed by` the proposal of check 3, as `UI-114: The reply that shows a record` gives, and then its sections, one to a line, in this order and no others: `Section isbn`, `Section shelf-mark`, `Section due-date`, `Section citation`, `Section first-section`, `Section record-name`, `Section from`, `Section to`, as `IO-180 §section: The text of an I/O record` gives.
   - §section: each entry-key of each entry is a section, its key the entry-key in lowercase, with each uses edge in it read as the words it says and each run of spaces one hyphen; its text the entry's text after the first ": "; an entry of two entry-keys is two sections, each with that text
5. In the reply of check 4, the line of `Section isbn` reads `Section isbn: the book's ISBN. It has no default.`, the line of `Section due-date` reads `Section due-date: the day the book is due back. It has no default.`, and the lines of `Section from` and `Section to` each end `: the first and the last day of the loan. It has no default.`, as `The text of an I/O record §section` gives.
6. In the reply of check 4, no line opens `Example`: an example of an I/O record is no section, as `The text of an I/O record` says under its sections.
7. Copy `loan-slip.org` as written above, without the lines check 3 wrote, to `cites-key.org`, its line 35 replaced by `- due [[UL-143]]: the day the book is due back. It has no default.`, and run `./recs-db --service http://127.0.0.1:4791 propose cites-key.org`: it ends with exit status 1, writes to standard output one line that opens `cites-key.org:35: ` and goes on in one sentence, writes nothing to standard error, leaves the file unchanged, and `./recs-db --service http://127.0.0.1:4791 proposals` lists the open proposals check 3 left and no other, as `BR-229 §2: A file or object not wholly in its form is refused whole`, `UI-113: The reply recs-db gives when it refuses a file` and `IO-178 §1: Exit statuses and streams of recs-db` give; an entry-key holding a cites edge is out of the form, as `The text of an I/O record` gives in its example of one, refused.
   - §2 (`BR-229`): a file one of whose lines is out of its form is refused whole, nothing sent, pointing at that line
   - §1 (`IO-178`): the answer is no, a proposal refused by recs-db for its file's form among them; the answer is written to standard output
8. As check 7, with line 34 replaced by `- Shelf mark : where the book is shelved. It has no default.` in `space-before-colon.org`: the reply opens `space-before-colon.org:34: `, and the rest is as check 7 gives; an entry-key ends in no space, as `The text of an I/O record` gives in its grammar's rule entry-key.
9. As check 7, with line 33 replaced by `-  ISBN: the book's ISBN. It has no default.` in `space-before-key.org`: the reply opens `space-before-key.org:33: `, and the rest is as check 7 gives; an entry-key opens with no space, as `The text of an I/O record` gives in its grammar's rules entry and entry-key.
10. As check 7, with line 38 replaced by `- [[UL-128][record, name]]: the record name printed. It has no default.` in `comma-in-edge.org`, and again with it replaced by `- [[UL-128][record: name]]: the record name printed. It has no default.` in `colon-in-edge.org`: each reply opens with its file's path and `:38: `, and the rest is as check 7 gives; a key-edge's words hold no "," and no ":", as `The text of an I/O record` gives in its format.
11. As check 7, with line 39 replaced by `- shelf  Mark: the shelf the book was first put on. It has no default.` in `two-keys.org`: the reply opens `two-keys.org:39: `, the second entry to give the key shelf-mark, and the rest is as check 7 gives; the writer gives no two sections of the record one key, as `The text of an I/O record` gives in its example of two entries of one key, refused.
12. Run `./recs-db proposals` with no `--service`, on the service on 127.0.0.1:4790: it lists no proposal titled Print a loan slip, as `Reification checks run on a records store of their own §1` gives. Then stop the service check 1 started, by its process id, and only it.
