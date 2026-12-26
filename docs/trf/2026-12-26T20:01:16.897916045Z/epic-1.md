---
reviewed: 0aca7659ff45a6052e53f152e7e1f92c9565902a
---
The user stories of epic 1 of epics.md.

1. The record keeper starts the service, and it starts on its own records store as it is, whatever the copy at records/store holds, and leaves the copy as it was; where that records store is missing they get their records back from the copy, or an empty records store where there is none, or are told why the copy cannot be read, for `UC-261 §i2, §i3, §3, §3a, §3a1, §3b, §3b1, §3c, §3c1, §4, §4a, §4a1: Start the records service`, `BR-270: A start reads the copy only where the records store is missing`, `BR-271: The records store's folder is the service's own, and is replaced whole` and `BR-272: A first start with no copy makes an empty records store`.
2. The record keeper who follows a citation of starting the service or of agreeing to a proposal, in README.md, service/, recs_db/, packaging/ or docs/knowledge-base/, comes to the record that stands: the 70 lines user story 1 leaves move to `UC-261: Start the records service`, `UC-262: Agree to a proposal` and `BR-270: A start reads the copy only where the records store is missing`, each with its sections, and the two entries of docs/knowledge-base/ that say what a start does with a copy say what it does now.
