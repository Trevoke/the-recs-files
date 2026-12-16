---
reviewed: b3986f6
---
1. Under --json, each answer of the service that ends a command with status 1, a record or a proposal not held, a refusal and a change found malformed included, is written as the value the service answered with, on one line, for `IO-179: recs-db's answer under --json` and `IO-178 §1: Exit statuses and streams of recs-db`.
2. Under --json, where the service did what it was asked and recs-db cannot write the file back, recs-db writes the value the service answered with on one line, then the words it gives without --json, both on standard output, status 1, for `IO-179: recs-db's answer under --json` and `IO-178 §1: Exit statuses and streams of recs-db`.
