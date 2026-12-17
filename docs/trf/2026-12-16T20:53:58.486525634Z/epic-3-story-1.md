---
reviewed: 03f7754
---
1. A proposal file or a revision file recs-db refuses for its form ends with status 1, the reply on standard output, and a file recs-db cannot read with status 2, on standard error, for `IO-178: Exit statuses and streams of recs-db` and `UI-113: The reply recs-db gives when it refuses a file`.
2. A prefix that is no category's, given to projection, ends with status 2, on standard error, for `IO-178: Exit statuses and streams of recs-db`.
3. A service that answers a failure, such as 500 or 503, ends the command with status 3, on standard error, saying how it failed, for `IO-178: Exit statuses and streams of recs-db`.
4. uses, cites, cited-by and lineage on a record not held end with status 1, saying 'no record [identifier]' on standard output, for `IO-178: Exit statuses and streams of recs-db`, `UI-114: The reply that shows a record`, `UI-115: The reply that lists a record's edges`, `UI-116: The reply that lists the records with an edge to a record` and `UI-117: The reply that lists the records a record supersedes and its successors`.
