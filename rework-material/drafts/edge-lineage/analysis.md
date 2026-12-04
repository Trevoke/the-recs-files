# Analysis: edges point at a record's lineage (rework.org, e585988)

Read-only analysis, 2026-12-04, of the standing store (4790), the service and the plan. Not a draft.

## Facts
- Lineages split (F-v2mt → BR-8qcq + UC-zh3z; F-pbwk → 6), merge (UC-zh3z, UC-gbqx, UC-4wsa) and change category (F→UC, F→BR, UW→UC, UL→BC).
- Text and edges already disagree: UC-j5a3's Business rules text names BR-m1r8 and BR-qbmq; its edges name BR-425a and BR-69jk.
- No write rule enforces "every citer takes a successor"; it lives only in UC-zh3z §7 and UC-14yg §2a.
- Two open proposals may act on one accepted record; the first agreed wins (ADR-15qf §Consequences, BR-8rrx §3).

## Made untrue
- ADR-m6dh §Consequences: "a citation of one reads as it did when it was written"; "a citation the sweep repoints … is replaced by a successor of that record".
- UC-zh3z §7 ("updating that edge at the least").
- UI-jcbd: the "changes only its edge to" line and its example line; gains the list of records examined and left unchanged.
- UI-2fg0, second paragraph, for a supersession (still holds for a retirement and a moved section).

## Narrower
BR-8qcq example 3; BR-5x6q §3–§6 and UC-hq4t §5c, i2; ADR-15qf §Consequences; UL-40yg Edge (fine if the ADR carries the reading); UL-3m08 Identifier; BR-5ybq and BR-6c5x (whose category, which chains); BR-fkvg (section in the standing record); ADR-engp §Context; ADR-19gr (edit list categories). "Version" must not be used for one record of a lineage.

## Realization
- reads.ex: cites/show resolve to the standing record of the lineage as of P; citing (cited-by, uses) follows lineages; stale_edges (check citations) becomes "no standing record (retired or split) or section missing"; context.
- writer.ex cite/2 unchanged if edges keep naming the record written against.
- Rules: cited_section_exists checks the standing record; supersedes_standing stays bound to one record.
- Plan: Tasks 19, 21, 23, 24, 25, 37, 38; verification lines expecting 5 stale lines.

## Proposed split
1. P1 term "Lineage" (candidate: "A record and each successor that replaces it, and theirs in turn"; forward only; `recs-db lineage` walks both ways).
2. P2 ADR: an edge reads the standing record of its lineage at the version read; supersedes ADR-m6dh.
3. P3 use-case consequences: UC-zh3z, UI-jcbd, UI-2fg0 (maybe BR-8qcq).
4. P4 only if the agreement-time refusal is relaxed: BR-5x6q, UC-hq4t §5c.

## Situations for the record keeper (ranked)
1. Under which rule are P2 and P3 drafted (the old one still stands in UC-zh3z §7)? Rec: the agreed rule, at the record keeper's direction; or merge P2 and P3.
2. Which edges read through a lineage? Rec: cites, uses, calls, imports, belongs-to; supersede, proposes and retires stay bound to one record.
3. A lineage that splits, or whose standing record is of a category the citer may not point to. Rec: counts as "no longer carries it as it did"; the citer takes a successor (BR-8qcq §2, or ask at UC-zh3z 7a).
4. What a record's text says once its lineage moves on. Rec: text stays as written; show, the review file and the agent give each edge with the record name that stands.
5. A proposal's edge whose lineage moves on before agreement. Rec: keep refusing (BR-5x6q §3–§5, UC-hq4t §5c, i2).
6. How a withdrawn record's edges read. Rec: as of the version that withdrew it.
