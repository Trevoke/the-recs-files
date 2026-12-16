---
reviewed: 2c47e04
---
1. recs-db reads each entry of each "Each" list of an I/O record's text, outside a block and outside an example, as a section of what it is, Section, its key the entry key normalized and its text the entry's text after the first ": ", an entry of two entry keys two sections, and sends them with the record, for `IO-177: The text of an I/O record` and `IO-167: A proposal as sent to the service`.
2. The service stores a proposed I/O record's sections and gives them with the record, and recs-db shows them, each on a line of its own, for `IO-177: The text of an I/O record` and `UI-114: The reply that shows a record`.
