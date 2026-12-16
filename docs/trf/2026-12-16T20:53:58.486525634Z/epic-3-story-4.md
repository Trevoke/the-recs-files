---
reviewed: 31ae4b3
---
1. The service's search finds each record holding any one of its words, whole and whatever its case, each word read as a word and not as the index's query syntax, and gives the keys of the sections it found them in, in the record's order, for `BR-246 §1, §2, §3: A search finds each record holding any one of its words, whole`, `UI-118: The reply that lists the records a search finds` and inference 7.
2. recs-db lists each record a search finds as the service ranks them, and where it finds none says 'No standing record holds [each word, joined by "or"].', or with --all 'No record holds …', status 0, for `UI-118 §1, §2, §3: The reply that lists the records a search finds` and `IO-178 §0: Exit statuses and streams of recs-db`.
