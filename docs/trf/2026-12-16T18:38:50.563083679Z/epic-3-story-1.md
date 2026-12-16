---
reviewed: false
---
1. recs-db's refusal of a proposal file's or a revision file's form ends with status 1, its reply on standard output, for `IO-147: Exit statuses and streams of recs-db` and `UI-101: The reply recs-db gives when it refuses a file`.
2. uses, cites and cited-by on a record not held end with status 1, the answer on standard output, for `IO-147: Exit statuses and streams of recs-db`.
3. A prefix that is no category's, given to projection, ends with status 2, on standard error, for `IO-147: Exit statuses and streams of recs-db`.
4. A service that answers an error, such as 500 or 503, ends the command with status 3, on standard error, for `IO-147: Exit statuses and streams of recs-db`.
5. Under --json, the line saying recs-db could not write the identifiers back into the file goes to standard output with the answer, status 1, for `IO-147: Exit statuses and streams of recs-db`.
