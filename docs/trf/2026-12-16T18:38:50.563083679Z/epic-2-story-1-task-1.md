---
carried-out: false
---
1. Write failing tests in recs_db/test/recs_db/record_text_test.exs, one to each part of the form of `IO-143: The text of an I/O record`: a text whose first sentence is followed by no "Format: " line is refused at that line; a list of entries opened by a word other than "rule", "member", "section", "field" and "exit status" is refused; an entry that is not "- ", its keys and ": " is refused; two entries of one key are refused; a text with no example last is refused; a line inside a block is read by none of these, as `IO-107: A block in a record's text` gives.
2. Write a failing test in recs_db/test/recs_db/cli_test.exs that check form on a proposal file holding such an I/O record replies with the file's path and the line's number and what is wrong there, and sends nothing, for `BR-229: A file or object not wholly in its form is refused whole` and `UI-101: The reply recs-db gives when it refuses a file`.
3. Write form/3 for the kind IO in recs_db/lib/recs_db/record_text.ex, beside the forms for UC, BR, ADR and DD, until each test passes, for `IO-143: The text of an I/O record`.
4. Run check form on the text of each standing I/O record, written into a scratch proposal file as a successor, and see each one in the form pass; list each one refused, for `BR-241: Work is reported done only on checks run after its last change`.
