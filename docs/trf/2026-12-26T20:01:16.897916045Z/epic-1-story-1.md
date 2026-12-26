---
reviewed: 0aca7659ff45a6052e53f152e7e1f92c9565902a
---
The tasks of user story 1 of epic-1.md. Its reification checks are in epic-1-story-1-checks.md.

1. A start reads the copy only where the records store is missing, and the comparison, with what mended a replacement cut short, is gone; what `recs-db check copy` alone needs is in a file of its own, for `UC-261 §3, §3a, §3a1, §3b, §3b1, §3c, §3c1, §4, §4a, §4a1: Start the records service`, `BR-270: A start reads the copy only where the records store is missing`, `BR-271: The records store's folder is the service's own, and is replaced whole`, `BR-272: A first start with no copy makes an empty records store` and `UC-262 §8: Agree to a proposal`. From inferences 449 to 459. Files: service/lib/recs_service/copy.ex, check_copy.ex, start.ex, service.ex, config.ex and web.ex, the three tests start_copy_test.exs, copy_test.exs and check_copy_test.exs, README.md and one new entry of docs/knowledge-base/.
2. The way to end a relate serve by SIGKILL as its holding ends, which only the replacement of a records store that is held needed, goes, with its tests, for `BR-256: However the service ends, nothing it started still holds its records store`, which the plain ending keeps. Files: service/lib/recs_service/relate_process.ex and service/test/recs_service/relate_process_test.exs.
