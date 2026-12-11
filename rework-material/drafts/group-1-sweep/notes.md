# The rest of group 1: draft notes

Drafted on the record keeper's ruling of 2026-12-11 (rework.org, "One proposal
for the rest of group 1"): one proposal holding the next-up title and
identifier grammar item, the small proposals owed, and each fix logged as
deferred to a record's next change; items that need a ruling come back as
questions, not drafts. Line numbers below are rework.org's at commit 2a7932d
(the brief's numbers, from the commit before, are one lower from line 509 on).

## What the draft proposes

35 successors and 99 moved edges of 41 standing records. Each successor is
the standing text word for word but for the fix named; the full line diff of
each against the store is under "Changed lines" at the end.

| Line(s) | Record(s) | Fix | Outcome |
|---|---|---|---|
| 539, 548 | IO-130, IO-151, IO-152, IO-153 | a proposal's identifier and title get grammar rules of their own (proposal-identifier in IO-130, proposal-title in IO-151); IO-151, IO-152, IO-153 use them where they wrote a proposal's with a record's rule | drafted |
| 510 | BR-182 | examples name the register's records (EX-42, EX-22; EX-78, EX-29, EX-28) | drafted |
| 511 | UC-185 §5b1 | which write rules Agree cites | question 1 |
| 513, 627 | UC-183 §1a1, BR-159 | a UI record for recs-db's refusal of a file | question 2 |
| 535 | IO-151 | move's grammar takes moved-edge (BELONGS_TO, CITES, USES, CALLS, IMPORTS), not IO-126's edge-name | drafted |
| 541 | SG-13 | does a proposal's title take the candidate mark | question 3 |
| 543 | UC-124 §1, §1a1 | the agent gives the record keeper recs-db's list/reply, as UI-93 gives (as UC-171 §4 does for UI-92) | drafted |
| 630 | (new) / IO-152 | the service's answer to a revision | question 4 |
| 631 | BR-162 | a proposal file with no proposal keyword but an IDENTIFIER | question 5 |
| 380 | (SG) | a record spoken of that no file holds yet | question 6 |
| 384 | IO-115, IO-118, IO-122 | each writer list gives its category's title form (sentence; goal; sentence), per the ruling of 2026-12-09 | drafted; PERF not ruled, left |
| 398 | BR-169 | the inflected-form rule | already held: BR-169 "A word cites a term only where its definition could replace it" (TRF-178) |
| 406 | UI-98 | condition 5: the reply stops at the layer the question is about (vision, words) | drafted |
| 417 | UL-6/UL-119, UL-99, UL-63, UL-66/UL-128, UL-15, UL-104, UL-105 | terms using other terms' words | UL-128: already fixed (TRF-171 cites Identifier); the rest question 8 to 10 |
| 517 | ADR-134, ADR-153 | §Context brackets on the plain idiom "as they stand/stood" go, with their uses edge where it was the only use | drafted |
| 518 | ADR-187 §Consequences | "the proposal it made" reads "the proposal the change made" | drafted |
| 520 | IO-115, IO-118, IO-122, IO-148, IO-149 | each writer list cites ADR-189 | drafted |
| 521 | BR-159 §5, IO-148 | ?retirement becomes ?renewal; "Proposed record"/ProposedRecord becomes "Loan id"/LoanId (EX-57) | drafted |
| 522 | BR-84, BR-111, BR-116, BR-149 | examples name the register's records by identifier and title, a drafted record by its handle | drafted |
| 523 | BR-142/BR-180; UI-70/UI-98; IO-102...IO-137 | UL-36: already gone from BR-180; UI-98's three examples quote a library vision; the forms are 520's (IO-102 not owed: 520's later ruling leaves it out, and a bounded context holds no example) | drafted / already fixed |
| 524 | UC-169 §1b, UI-98 §4 | "while answering what the system does in a situation" | drafted |
| 527 | UC-164 §2c1a, §2c1b | indented eight; 2c1a (abandoned: fails) dropped as BR-150 gives it, 2c1b becomes 2c1a | drafted |
| 530 | UC-149 | which version it keeps | question 7 |
| 531 | UL-99, ADR-155 | "truth" for "decision" | question 8 (with UL-99) |
| 532 | IO-146 | the verb example takes a noun term with a verb sense: EX-36 Loan, "loaned", superseded by EX-46 | drafted |
| 534 | UI-86 | condition 2 and an example: the words of a finding naming a move | drafted (words for the record keeper to agree) |
| 536 | BR-147 | uses edges from the examples that bracket them (UL-50 from 1, UL-130, UL-131 from 3, UL-134 from 6) | drafted |
| 537 | UC-170, UC-171 | the sectionless cites edge beside the step's (BR-76; BR-168) dropped | drafted |
| 540, 558 | ADR-193 | no successor can be proposed: ADR-193 is reached by no use case, so BR-183 refuses one | question 11 |
| 545 | UL-136 | the verb sense with a successor as subject | question 8 (count) |
| 547 | UL-63 | "citation" with no edge, and an edge would close a loop | question 8 to 10 |
| 550 | ADR-123 §Consequences | a reader follows a superseded record to its successor, and finds none for a retired one | drafted |
| 554 | UC-149 §2a2a, §4a2a | indented eight | drafted |
| 556 | UL-99, UL-111/UL-137, BR-89/BR-172, ADR-89/ADR-190 | "system" with no edge | BR-172 drafted; UL-137 already fixed (its verb sense cites UL-118, once per edge); UL-99 question 8; ADR-190 question 12 |
| 557 | UL-119 | "record changes" with no edge to UL-103 | question 8 (174 moves) |
| 564, 577 | IO-117, IO-98 (now IO-146) | the shown edges fit no rule | question 13 |
| 598, 696, 735 | UI-49/UI-96, UI-90 | sections of UI records | left: waits on the service reading UI sections (reification) |
| 601 | UI-49 to UI-52 (UI-96, UI-97, UI-91, UI-86) | "change" for record change | already fixed in each opening (TRF-156); the "change" left is in the agreed Say words ("The change is left as it was proposed.", ruled 2026-12-09) |
| 624 | IO-80/IO-150 | the source sentence | left: kept in IO-150 "for now" by the ruling of 2026-12-09 |
| 632 | IO-80/IO-150, BR-138 | order said twice | left: at IO-150's next change, which this proposal does not make |
| 655 | UC-132 §2a2/UC-183 | left a step of its own (BR-103 example 3) | nothing owed; the item records a ruling |
| 662 | UC-171 success guarantee | "each retirement with its reason" | drafted |
| 668 | UC-139 §1a1, UC-184 §3, UC-185 §2, UC-179 §3 | each cites BR-174 | drafted |
| 669 | BR-174 | example 5, a variation in a narrower place | drafted; question 14 on the rule's sentence |
| 732 | UI-86, UI-87, UI-96, UI-97, UI-99 | edges to SG-32, SG-33 | question 15 |

Left out as reification or "not now", as the brief asks: 512, 516, 528, 559,
560, and the reification remedies at 675 to 681.

## Interpretations made

- (a) The ruling of 2026-12-10 split Identifier and Title into a record's and
  a proposal's; the grammar now follows it. IO-130 holds the proposal's
  identifier, since item 548 puts the fix "at IO-130's next change" and
  IO-151, IO-152 and IO-153 all name IO-130 for identifiers; its prefix entry
  cites ADR-186 §Decision for TRF. The rule is `prefix "-" 1*DIGIT`, not
  "TRF-" fixed, so the examples' EXP-7 (ADR-189) stays in the form. The
  proposal's title rule sits in IO-151, where the keyword is, and IO-153 takes
  it from there. IO-150's "title" member for both titles stands, as ruled on
  2026-12-10 ("IO-129's rule item 'title' of both kinds stays"). The rule
  names proposal-identifier, proposal-title and moved-edge are grammar rule
  names, not terms (ruling on the I/O form draft, 2026-12-10).
- The entries of IO-151 stay keyed by keyword ("title", "proposal"), as they
  were; only the grammar and the header sentence change.
- 535: the grammar now refuses a move under SUPERSEDES when recs-db reads the
  file (BR-159), where the service refused it only at acceptance (BR-147).
  IO-151's text already forbade it; this makes the grammar say what the text
  says.
- 384: the title forms are the ruling of 2026-12-09 (option (b)): a sentence
  for a business rule and an architectural decision, a goal for a use case.
  The other form records already give theirs (IO-102, IO-143, IO-148, IO-149,
  IO-155, IO-156); no performance form exists.
- 520: a use case, a data description, a term and an architectural decision
  hold no examples of their own; each form's writer line says "in an example
  or a sample", ADR-189's own words, so the line holds wherever one appears.
  IO-122's own example now names `EX-2: Lending` and a drafted ?loan.
- 522: a record an example drafts is named by its handle, as IO-156 says for a
  UI record's examples and as BR-159 and BR-183 do; a record the register
  gives is named by identifier and title in backticks, as BR-174 and BR-183
  do. BR-116 example 4's "Loan period" (no register record) becomes
  `EX-23: Renewal`; BR-149's four titles no register record gives become
  handles (?move-loans, ?book-loan, ?film-loan, ?map-loan, ?renewal-refused);
  BR-84's old dated identifier becomes EX-99, the register's record not held.
- 534: UI-86's examples name write rules by identifier in plain text (no
  edge, so no move rewrites them). BR-84, BR-116 and BR-147 are superseded
  here, so the examples name the identifiers the service will draw: the
  service draws a category's numbers in the order the file holds its records
  (proposals.ex, draw), BR-183 is the last drawn and no proposal is open, and
  ?br-84, ?br-116, ?br-147 are the file's first three business rules, so
  BR-184, BR-185, BR-186. If the numbers drawn differ, a revision of ?ui-86
  puts them right. The words of condition 2 are new: for the record keeper to
  agree.
- 527: UC-164 §2c1a ("The proposal is abandoned: the use case fails.") says
  only what BR-150 gives (Agree to a proposal fails, so the caller fails);
  it goes and 2c1b becomes 2c1a, at eight spaces. No edge names a section of
  UC-164.
- 523: the library vision for UI-98's examples, "Every library knows which
  books it can lend today.", mirrors AGENTS.md's workshop example; no vision
  is a record, so ADR-189 gives none.
- 669: the example's Then is the logged ruling ("No override", rework.org
  line 306); the rule's first sentence does not yet say it (question 14).
- 518: "it" in ADR-187 §Consequences is read as the change; "the change"
  spells it out.

## Checks

- check-moves.py (`timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/group-1-sweep/proposal.org`):
  needed 99, held 99, missing 0, extra 0.
- `./recs-db check form ../rework-material/drafts/group-1-sweep/proposal.org`:
  "The change would be applied; nothing was written." (exit 0)
- Reachability, walking every edge but supersedes from each use case of level
  User goal or Summary over the standing records with this proposal applied
  (edges to a superseded record moved to its successor): 193 records, 189
  reached; unreached ADR-135, ADR-177, ADR-193, UL-114, the four held before
  (rework.org, TRF-190). Every record of the proposal is reached, and no
  record a superseded record had an edge to is cut off.

## Questions for the record keeper

Each is framed briefly; the reply frames each in full when it is brought.

1. Agree to a proposal §5b1 (line 511). UC-185 §5b1 cites BR-152, BR-76,
   BR-127, BR-147, BR-173, BR-183; UC-183 §2b1 also cites BR-84, BR-133,
   BR-165, BR-111, BR-182, BR-116, BR-115, BR-128, BR-176. The service runs
   every write rule on every record change (writer.ex). Options: (a) cite at
   §5b1 every rule §2b1 cites; (b) cite only rules whose finding can change
   between sending and agreeing; (c) leave §5b1 as it is and close the item.
   Recommendation: (c): the absent rules read only the proposal's own records
   and edges, which only a revision changes, and a revision is sent and
   checked again (UC-171 §4); a loop through the proposal's records needs an
   edge to a record that has since stopped standing, which §5c refuses
   (BR-179).
2. recs-db's refusal of a file (lines 513, 627). Options: (a) one UI record,
   "The reply recs-db gives when it refuses a file" (candidate), giving
   '[path of the file]:[number of the line]: [what is wrong there]' as
   recs-db prints it, cited by BR-159 in place of "by the file's path, a
   colon and the line's number, counted from 1", and by UC-183 §1a1, which
   then says the agent gives the record keeper recs-db's reply, as UC-171 §4
   does; (b) that record, and a second for the agent's own reply at §1a1,
   which keeps its ruled words; (c) (a), with §1a1 keeping its ruled words
   and citing the record. Recommendation: (a).
3. The candidate mark on a proposal's title (line 541). SG-13 marks "a title
   or a word not yet agreed", citing UL-102, a record's title. Options:
   (a) SG-13's successor covers a proposal's title too (UL-138); (b) a
   proposal's title takes no mark. Recommendation: (a): the record keeper
   agrees a proposal's title with its draft, as they do a record's.
4. The service's answer to a revision (line 630). The service answers a
   revision with version, proposal, title, ids and abandoned (proposals.ex).
   Options: (a) a new I/O record, "The service's answer to a revision"
   (candidate), which BR-180 cites for the revision half; (b) IO-152's
   successor gives the answer to a proposal and to a revision, with the
   abandoned member. Recommendation: (b): one form, the members the same
   but one. Also open: no I/O record gives the revision as sent (op
   "revise"), nor an agreement or an abandonment; IO-150 gives only
   "propose".
5. A proposal file with no proposal keyword but an IDENTIFIER on a record
   headed by a handle (line 631). BR-162 refuses a proposal file with a
   proposal keyword, or a revision file with such an IDENTIFIER. Options:
   (a) refused, as a file sent once already (BR-162's successor);
   (b) sent, the IDENTIFIER dropped; (c) sent as it is. Recommendation: (a).
6. A record spoken of that no file holds yet (line 380). SG-30 covers a
   proposed record by its handle. Options: (a) by its title in words, marked
   "(candidate)" as SG-13 gives, until a file gives it a handle; (b) by a
   handle the agent gives it in the reply; (c) by a description only.
   Recommendation: (a), a style guide record of its own.
7. The version UC-149 keeps (line 530). Options: (a) step 7 writes into
   AGENTS.md the version of the records before step 6's first record change,
   as the reification follows none of them yet, so Bring the reification up
   to the standing records takes up each; (b) the version after step 8, step
   9's list standing in for the catch-up; (c) none, and UC-172 §3a asks, as
   now. Recommendation: (a).
8. The terms with over 40 incoming edges (lines 417, 531, 545, 547, 556,
   557). A successor of each moves every edge to it: UL-99 Record 280 edges
   of 156 records; UL-119 Record keeper 174 of 63; UL-105 Edge 72 of 56;
   UL-136 Superseded 61 of 44; UL-15 Term 58 of 44; UL-63 Section 52 of 43;
   all six together 693 edges of 170 records. The fixes: UL-99 "one truth"
   to "one decision" (with ADR-155's "truth", 4 edges), its uncited
   "identifier" and "title" reworded (an edge would close a loop: UL-126
   uses UL-99), "system" cited; UL-119 cites UL-103 for "record changes";
   UL-105's second sentence, a restatement of DD-61 and IO-146, goes; UL-63
   rewords "a citation can refer to" (UL-129 Citation uses UL-63, so no
   edge); UL-15's "ubiquitous language" and "bounded context" (question 9);
   UL-136's verb sense (question 10). Options: (a) one proposal of its own
   for the six, 693 moves; (b) each at a change of substance, as logged;
   (c) the bracket-only fixes (UL-119) left, the rest in (a).
   Recommendation: (a), drafted after the wording of questions 9 and 10 and
   of UL-99 and UL-63 is agreed.
9. "ubiquitous language", "bounded context" (UL-15) and "data description"
   (UL-104, 4 edges): no term defines them. Options: (a) plain words, the
   names of categories, as "use case" and "business rule" are; (b) terms of
   their own (new terms, to agree). Recommendation: (a), and close the item.
10. Superseded's verb sense (line 545): "withdraw, and replace with one or
    more other records" reads oddly with a successor as subject (ADR-176).
    Options: (a) keep it: a proposal or the record keeper supersedes, and
    ADR-176's sentence takes that subject at its next change; (b) reword
    the sense (wording to agree). Recommendation: (a).
11. ADR-193 (lines 540, 558): its stray UL-105 edge and its naming of the
    retired UL-31. ADR-193 is reached by no use case, so BR-183 refuses a
    successor of it. Options: (a) both go with ADR-193's retirement, ruled
    for when old identifiers outside the records are brought in line;
    (b) a use case governs it first. Recommendation: (a), closing both items.
12. ADR-190 (ADR-89's successor, line 556): "the system" in §Context,
    §Decision and §Consequences reads as the record keeper's system or as
    the recs files. Options: (a) the record keeper's system: each cites
    UL-118; (b) the recs files: "the recs files" in words. Recommendation:
    (a): the agent gives names in the system it works on.
13. IO-146's shown edges (lines 564, 577): [[EX-3 §2][EX-3 §2: Renew a loan]]
    fits no rule of its grammar. Options: (a) a rule for an edge as shown;
    (b) a sentence saying the shown form is how recs-db shows the edge, outside
    the grammar; (c) no shown examples. Recommendation: (b).
14. BR-174's rule and its new example 5 (line 669). The rule invalidates a
    sentence where a change "applies where it applies and says otherwise of
    it"; a reminder is a message to a borrower, so by the rule alone ?due-date
    would invalidate EX-20. Options: (a) the rule's sentence adds that a
    record citing another to vary it in a narrower place does not say
    otherwise of it, in this proposal; (b) the example alone. Recommendation:
    (a).
15. Edges from UI-86, UI-87, UI-96, UI-97 and UI-99 to SG-32 and SG-33
    (line 732). Options: (a) a sweep adding them; (b) none. Recommendation:
    (b): both say in their first sentence where they apply, every reply the
    agent gives the record keeper, so each holds there without an edge, as
    BR-174 gives.

## Other faults found (listed, not fixed)

- UC-171 §4a1a, UC-184 §3a2a and UC-185 §4a2a are indented four spaces where
  IO-118 gives eight, the fault of lines 527 and 554; all three are
  successors in this proposal, and could take the fix in a revision.
- UC-164 §2b ("The proposal is abandoned: the use case fails.") says only
  what BR-150 gives, as §2c1a did.
- IO-154 writes the proposal's name in its keywords with a rule "name" it
  does not define, where IO-130's "name" is a record's handle or identifier.
- SG-35's text holds a described cited edge, [[SG-28][SG-15: Citation]]: a
  description IO-146 says a cited edge does not carry, naming a superseded
  record; UC-171 §4 likewise holds [[UI-92][UI-92: The reply recs-db gives
  when a proposal is revised]].
- BR-147, BR-172 (and BR-182 before this draft) name made-up records by
  title alone or titles the register does not give ("Lend a reference
  book", "A date is written day, month, year", "Never draw a loan number
  twice"), as line 522 logs for four others; BR-147 and BR-172 are
  successors here, changed only for their logged fixes.
- Most business rules hold their uses edges from no section though their
  examples bracket terms (BR-159, BR-183 among them), as line 536 logs for
  BR-147 alone.
- IO-122's example rule, "Each term belongs to exactly one bounded context.",
  is this system's own rule (BR-128) in other words.

## Changed lines

Each successor against the standing text (unified diff, no context; the
successor's handles read back as identifiers), then its edges added (+) and
dropped (-).

```
===== IO-130
@@ -1 +1 @@
-A [[UL-99][record]] is named in a file by its [[UL-76][handle]] or its [[UL-126][identifier]].
+A [[UL-99][record]] is named in a file by its [[UL-76][handle]] or its [[UL-126][identifier]], and a [[UL-73][proposal]] by its [[UL-127][identifier]].
@@ -3 +3 @@
-Format: ABNF (RFC 5234), for the name of a [[UL-99][record]] in a file written in org mode.
+Format: ABNF (RFC 5234), for the name of a [[UL-99][record]], and the identifier of a proposal, in a file written in org mode.
@@ -7,0 +8 @@
+    proposal-identifier = prefix "-" 1*DIGIT
@@ -13 +14,2 @@
-- prefix: the prefix of the record's [[UL-107][category]].
+- proposal-identifier: names a proposal the records store holds.
+- prefix: the prefix of the record's [[UL-107][category]], or the proposals' prefix, as [[ADR-186 §Decision]] gives.
@@ -20,0 +23 @@
+    EXP-7
@@ -22 +25 @@
-=?due-date= is a handle, of a record the file proposes; =EX-36= is an identifier, its prefix EX.
+=?due-date= is a handle, of a record the file proposes; =EX-36= is an identifier, its prefix EX; =EXP-7= is a proposal-identifier, its prefix EXP.
  edge + ('CITES', 'ADR-186 §Decision')
  edge + ('USES', 'UL-127')
  edge + ('USES', 'UL-73')
===== IO-151
@@ -3 +3 @@
-Format: ABNF (RFC 5234), for a proposal file. [[UL-99][record]] and h1 are as [[IO-126]] gives them, [[UL-126][identifier]] and name as [[IO-130]] gives them.
+Format: ABNF (RFC 5234), for a proposal file. [[UL-99][record]] and h1 are as [[IO-126]] gives them, [[UL-126][identifier]], proposal-identifier and name as [[IO-130]] gives them, and VCHAR as [[IO-107]] gives it.
@@ -8 +8,2 @@
-    move          = h1 "Move" SP identifier SP title LF ":PROPERTIES:" LF 1*(":" edge-name ":" SP moved *("; " moved) LF) ":END:" LF
+    move          = h1 "Move" SP identifier SP title LF ":PROPERTIES:" LF 1*(":" moved-edge ":" SP moved *("; " moved) LF) ":END:" LF
+    moved-edge    = "BELONGS_TO" / "CITES" / "USES" / "CALLS" / "IMPORTS"
@@ -10 +11,2 @@
-    keywords      = "#+TITLE: " title LF "#+SOURCE_RECORD: " name LF ["#+PROPOSAL: " identifier LF]
+    keywords      = "#+TITLE: " proposal-title LF "#+SOURCE_RECORD: " name LF ["#+PROPOSAL: " proposal-identifier LF]
+    proposal-title = 1*(VCHAR / SP)
@@ -18 +20 @@
-- move: each [[UL-133][standing record]] whose [[UL-105][edges]] the proposal moves: its identifier and title, then, under each edge's name, BELONGS_TO, [[UL-129][CITES]], USES, CALLS or IMPORTS, each edge as it stands, a citation naming the record the proposal [[UL-136][supersedes]], then "to" and the record of the file and the [[UL-63][sections]] it moves to. edge-name, citation, section and name are as [[IO-126]] gives them. None has a default.
+- move: each [[UL-133][standing record]] whose [[UL-105][edges]] the proposal moves: its identifier and title, then, under each edge's name, BELONGS_TO, [[UL-129][CITES]], USES, CALLS or IMPORTS, each edge as it stands, a citation naming the record the proposal [[UL-136][supersedes]], then "to" and the record of the file and the [[UL-63][sections]] it moves to. citation, section and name are as [[IO-126]] gives them. None has a default.
  edge + ('CITES', 'IO-107')
===== IO-152
@@ -5 +5 @@
-    200  {"version": version, "proposal": identifier, "title": string, "ids": {handle: identifier, ...}}
+    200  {"version": version, "proposal": proposal-identifier, "title": string, "ids": {handle: identifier, ...}}
@@ -9,0 +10,2 @@
+
+proposal-identifier and identifier are as [[IO-130]] gives them.
  edge + ('CITES', 'IO-130')
===== IO-153
@@ -3 +3 @@
-Format: ABNF (RFC 5234), for a revision file. [[UL-99][record]] and h1 are as [[IO-126]] gives them, [[UL-126][identifier]] as [[IO-130]] gives it, [[UL-75][retirement]] as [[IO-151]] gives it, move as [[IO-151]] gives it.
+Format: ABNF (RFC 5234), for a revision file. [[UL-99][record]] and h1 are as [[IO-126]] gives them, [[UL-126][identifier]] and proposal-identifier as [[IO-130]] gives them, [[UL-75][retirement]], move and proposal-title as [[IO-151]] gives them.
@@ -7 +7 @@
-    keywords      = "#+REVISES: " identifier LF ["#+TITLE: " title LF]
+    keywords      = "#+REVISES: " proposal-identifier LF ["#+TITLE: " proposal-title LF]
===== BR-84
@@ -4 +4 @@
-Given the architectural decision "Serve the catalogue over HTTP" has the sections Context, Decision and Consequences
+Given the architectural decision `EX-29: Serve the catalogue over HTTP` has the sections Context, Decision and Consequences
@@ -9 +9 @@
-Given the architectural decision "Serve the catalogue over HTTP" has the sections Context, Decision and Consequences
+Given the architectural decision `EX-29: Serve the catalogue over HTTP` has the sections Context, Decision and Consequences
@@ -14,3 +14,3 @@
-Given no record BR-20261202-zz9q exists
-When Ola proposes a use case that cites BR-20261202-zz9q
-Then the system refuses the proposal, naming BR-20261202-zz9q, as [[UI-86]] gives
+Given no record EX-99 exists
+When Ola proposes a use case that cites EX-99
+Then the system refuses the proposal, naming EX-99, as [[UI-86]] gives
===== BR-116
@@ -4,2 +4,2 @@
-Given the term "Loan" [[UL-133][stands]]
-When Ola proposes the term "Due date", whose text cites "Loan" in double brackets with the word loan, and which uses "Loan"
+Given the term `EX-36: Loan` [[UL-133][stands]]
+When Ola proposes the term `EX-37: Due date`, whose text cites `EX-36: Loan` in double brackets with the word loan, and which uses `EX-36: Loan`
@@ -9,3 +9,3 @@
-Given the term "Loan" stands
-When Ola proposes the term "Due date", whose text cites "Loan" in double brackets with the word loan, and which holds no edge to "Loan"
-Then the system refuses the proposal, naming "Due date" and "Loan", as [[UI-86]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the term drafted as ?due-date, whose text cites `EX-36: Loan` in double brackets with the word loan, and which holds no edge to `EX-36: Loan`
+Then the system refuses the proposal, naming ?due-date and `EX-36: Loan`, as [[UI-86]] gives
@@ -14,3 +14,3 @@
-Given no term "Loan" stands
-When Ola proposes the terms "Loan" and "Due date", whose text cites "Loan" by its [[UL-76][handle]] in double brackets, and which holds no edge to it
-Then the system refuses the proposal, naming "Due date" and "Loan" by their handles, as [[UI-86]] gives
+Given no term of `EX-2: Lending` is titled Loan
+When Ola proposes the terms drafted as ?loan and ?due-date, whose text cites ?loan by its [[UL-76][handle]] in double brackets, and which holds no edge to it
+Then the system refuses the proposal, naming ?due-date and ?loan by their handles, as [[UI-86]] gives
@@ -19,3 +19,3 @@
-Given Ola's open proposal holds the term "Due date", which uses "Loan"
-When Ola revises "Due date" so that its text also cites the term "Loan period" in double brackets, and holds no edge to "Loan period"
-Then the system refuses the revision, naming "Due date" and "Loan period", as [[UI-86]] gives
+Given Ola's open proposal holds the term `EX-37: Due date`, which uses `EX-36: Loan`
+When Ola revises `EX-37: Due date` so that its text also cites the term `EX-23: Renewal` in double brackets, and holds no edge to `EX-23: Renewal`
+Then the system refuses the revision, naming `EX-37: Due date` and `EX-23: Renewal`, as [[UI-86]] gives
@@ -24,2 +24,2 @@
-Given the term "Loan" stands
-When Ola proposes the UI record "The loan screen", whose text shows a citation of "Loan" in double brackets inside a block, and which holds no edge to "Loan"
+Given the term `EX-36: Loan` stands
+When Ola proposes the UI record `EX-53: The loan screen`, whose text shows a citation of `EX-36: Loan` in double brackets inside a block, and which holds no edge to `EX-36: Loan`
@@ -29,2 +29,2 @@
-Given the standing use case "Return a book" cites "Renew a loan" in double brackets in its text, and holds no edge to it
-When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
+Given the standing use case `EX-5: Return a book` cites `EX-3: Renew a loan` in double brackets in its text, and holds no edge to it
+When Ola proposes the use case `EX-71: Pay a fine`, whose text cites `EX-5: Return a book` in double brackets, and which has an edge to it
===== BR-147
  edge - ('USES', 'UL-130')
  edge - ('USES', 'UL-131')
  edge - ('USES', 'UL-50')
  edge + ('USES', 'UL-130 from 3')
  edge + ('USES', 'UL-131 from 3')
  edge + ('USES', 'UL-134 from 6')
  edge + ('USES', 'UL-50 from 1')
===== BR-182
@@ -4,3 +4,3 @@
-Given the I/O format "The loan export" cites the I/O format "The date format", and both [[UL-133][stand]]
-When Ola [[UL-130][proposes]] a [[UL-50][successor]] of "The date format" that cites "The loan export"
-Then the citation breaks the rule, as "The date format" would lead back to itself
+Given the I/O format `EX-42: A loan slip` cites the I/O format `EX-22: Exit statuses and streams of the loans command`, and both [[UL-133][stand]]
+When Ola [[UL-130][proposes]] a [[UL-50][successor]] of `EX-22: Exit statuses and streams of the loans command` that cites `EX-42: A loan slip`
+Then the citation breaks the rule, as `EX-22: Exit statuses and streams of the loans command` would lead back to itself
@@ -9,3 +9,3 @@
-Given the architectural decision "Retry from one queue" cites "Queue jobs in Postgres", which cites "Run one database", and all three stand
-When Ola proposes a successor of "Run one database" whose context cites "Retry from one queue"
-Then the citation breaks the rule, as "Run one database" would lead back to itself through the other two
+Given the architectural decision `EX-78: Serve the catalogue over gRPC` cites `EX-29: Serve the catalogue over HTTP`, which cites `EX-28: Speak the library's language`, and all three stand
+When Ola proposes a successor of `EX-28: Speak the library's language` whose context cites `EX-78: Serve the catalogue over gRPC`
+Then the citation breaks the rule, as `EX-28: Speak the library's language` would lead back to itself through the other two
@@ -14,2 +14,2 @@
-Given the architectural decisions "Retry from one queue" and "Queue jobs in Postgres" each cite "Run one database", and all three stand
-When Ola proposes a decision that cites both "Retry from one queue" and "Queue jobs in Postgres"
+Given the architectural decisions `EX-78: Serve the catalogue over gRPC` and `EX-29: Serve the catalogue over HTTP` each cite `EX-28: Speak the library's language`, and all three stand
+When Ola proposes a decision that cites both `EX-78: Serve the catalogue over gRPC` and `EX-29: Serve the catalogue over HTTP`
===== BR-111
@@ -4,3 +4,3 @@
-Given the use case "Renew a loan" and the user interface "The renewal screen" [[UL-133][stand]]
-When Ola [[UL-130][proposes]] a [[UL-50][successor]] of "Renew a loan" whose step 3 cites "The renewal screen"
-Then step 3 cites "The renewal screen", as a use case points to user interfaces
+Given the use case `EX-3: Renew a loan` and the user interface `EX-45: The renewal screen` [[UL-133][stand]]
+When Ola [[UL-130][proposes]] a [[UL-50][successor]] of `EX-3: Renew a loan` whose step 3 cites `EX-45: The renewal screen`
+Then step 3 cites `EX-45: The renewal screen`, as a use case points to user interfaces
@@ -9,3 +9,3 @@
-Given the use case "Renew a loan" and the user interface "The renewal screen" stand
-When Ola proposes a successor of "The renewal screen" that cites step 3 of "Renew a loan"
-Then the citation breaks the rule, as a user interface points to no use case; step 3 of "Renew a loan" cites "The renewal screen" instead
+Given the use case `EX-3: Renew a loan` and the user interface `EX-45: The renewal screen` stand
+When Ola proposes a successor of `EX-45: The renewal screen` that cites step 3 of `EX-3: Renew a loan`
+Then the citation breaks the rule, as a user interface points to no use case; step 3 of `EX-3: Renew a loan` cites `EX-45: The renewal screen` instead
@@ -14,2 +14,2 @@
-Given the architectural decision "Serve the catalogue over HTTP" stands
-When Ola proposes an architectural decision whose context cites "Serve the catalogue over HTTP"
+Given the architectural decision `EX-29: Serve the catalogue over HTTP` stands
+When Ola proposes an architectural decision whose context cites `EX-29: Serve the catalogue over HTTP`
===== BR-149
@@ -4 +4 @@
-Given Ola drafts the architectural decision "Move the catalogue once, in place"
+Given Ola drafts the architectural decision ?move-loans
@@ -10 +10 @@
-Given Ola drafts the architectural decision "Serve the catalogue over HTTP"
+Given Ola drafts the architectural decision `EX-29: Serve the catalogue over HTTP`
@@ -16 +16 @@
-Given Ola drafts the architectural decision "Serve the catalogue over HTTP"
+Given Ola drafts the architectural decision `EX-29: Serve the catalogue over HTTP`
@@ -22 +22 @@
-Given Ola drafts the use case "Renew a loan"
+Given Ola drafts the use case `EX-3: Renew a loan`
@@ -28 +28 @@
-Given Ola drafts the business rule "A loan is renewed at most twice"
+Given Ola drafts the business rule `EX-12: A loan renews twice`
@@ -34 +34 @@
-Given Ola drafts the style guide record "Due date"
+Given Ola drafts the style guide record `EX-20: Due date`
@@ -40 +40 @@
-Given Ola drafts the business rules "A loan of a book is renewed at most twice", "A loan of a film is renewed at most twice" and "A loan of a map is renewed at most twice"
+Given Ola drafts the business rules ?book-loan, ?film-loan and ?map-loan, which say that a loan of a book, of a film and of a map each renews twice
@@ -42 +42 @@
-Then the drafts break the rule, as the three are one decision, held three times; the one business rule "A loan is renewed at most twice" holds it, and a change to the number of renewals supersedes one record
+Then the drafts break the rule, as the three are one decision, held three times; the one business rule `EX-12: A loan renews twice` holds it, and a change to the number of renewals supersedes one record
@@ -45 +45 @@
-Given Ola drafts the business rule "A renewal is refused on any of three conditions"
+Given Ola drafts the business rule ?renewal-refused
===== BR-159
@@ -27 +27 @@
-Given line 12 of Ola's proposal file proposals/retirement.org, in the block of the data description drafted as ?retirement, defines its second invariant as v3
+Given line 12 of Ola's proposal file proposals/renewal.org, in the block of the data description drafted as ?renewal, defines its second invariant as v3
@@ -29 +29 @@
-Then recs-db refuses the whole file and sends nothing, pointing at proposals/retirement.org:12
+Then recs-db refuses the whole file and sends nothing, pointing at proposals/renewal.org:12
===== BR-172
@@ -1 +1 @@
-Rule: A [[UL-99][record's]] text does not restate what another record says, and [[UL-129][cites]] that record where it rests on it, since the [[UL-110][agent]] performs best with only what the work needs in its context, as [[ADR-183 §Context]] gives, and a change to the system is made in one record and what it affects found by following [[UL-105][edges]], as [[ADR-155 §Decision]] gives.
+Rule: A [[UL-99][record's]] text does not restate what another record says, and [[UL-129][cites]] that record where it rests on it, since the [[UL-110][agent]] performs best with only what the work needs in its context, as [[ADR-183 §Context]] gives, and a change to the [[UL-118][system]] is made in one record and what it affects found by following [[UL-105][edges]], as [[ADR-155 §Decision]] gives.
  edge + ('USES', 'UL-118')
===== BR-174
@@ -28,0 +29,6 @@
+
+5. The one where a record varies another in a narrower place
+Given `EX-20: Due date` opens "In a message to a borrower" and writes each due date as the day, the month's name and the year
+  And Ola's proposal adds the style guide record drafted as ?due-date, which opens "In a reminder to a borrower", writes each due date with its weekday before it, and cites `EX-20: Due date` in its rule where it varies it
+When the agent finds what Ola's proposal changes
+Then it finds no sentence of `EX-20: Due date` invalidated, as ?due-date varies `EX-20: Due date` in a narrower place, a reminder, and cites the record it varies
===== UC-124
@@ -11 +11 @@
-1. The [[UL-110][agent]] lists the open [[UL-73][proposals]], as [[UI-93]] gives.
+1. The [[UL-110][agent]] gives the [[UL-119][record keeper]] recs-db's list of the open [[UL-73][proposals]], as [[UI-93]] gives.
@@ -16 +16 @@
-    1a1. The [[UL-110][agent]] says so, as [[UI-93]] gives; the use case fails.
+    1a1. The [[UL-110][agent]] gives the [[UL-119][record keeper]] recs-db's reply, as [[UI-93]] gives; the use case fails.
  edge + ('USES', 'UL-119 from 1')
  edge + ('USES', 'UL-119 from 1a1')
===== UC-139
@@ -27 +27 @@
-- 1a1: [[BR-151]]
+- 1a1: [[BR-151]]; [[BR-174]]
  edge + ('CITES', 'BR-174 from 1a1')
===== UC-164
@@ -30,2 +30 @@
-    2c1a. The [[UL-73][proposal]] is [[UL-140][abandoned]]: the use case fails.
-    2c1b. The [[UL-73][proposal]] is deferred again: back to 2c1.
+        2c1a. The [[UL-73][proposal]] is deferred again: back to 2c1.
  edge - ('USES', 'UL-140 from 2c1a')
  edge - ('USES', 'UL-73 from 2c1b')
===== UC-169
@@ -24 +24 @@
-1b. The [[UL-110][agent]] came to the situation while answering a question of the [[UL-119][record keeper's]] that is about no situation, and the work does not stop on it:
+1b. The [[UL-110][agent]] came to the situation while answering what the [[UL-118][system]] does in a situation, and the work does not stop on it:
  edge - ('USES', 'UL-119 from 1b')
  edge + ('USES', 'UL-118 from 1b')
===== UC-170
  edge - ('CITES', 'BR-76')
===== UC-171
@@ -17 +17 @@
-The proposal holds the revised records, with a successor proposed for each record they change, and each edge they move.
+The proposal holds the revised records, with a successor proposed for each record they change, each retirement with its reason, and each edge they move.
  edge - ('CITES', 'BR-168')
  edge + ('USES', 'UL-75')
===== UC-179
@@ -37 +37 @@
-- 3: [[BR-177]]
+- 3: [[BR-177]]; [[BR-174]]
  edge + ('CITES', 'BR-174 from 3')
===== UC-184
@@ -44 +44 @@
-- 3: [[BR-151]]
+- 3: [[BR-151]]; [[BR-174]]
  edge + ('CITES', 'BR-174 from 3')
===== UC-185
@@ -55,0 +56 @@
+- 2: [[BR-174]]
  edge + ('CITES', 'BR-174 from 2')
===== UC-149
@@ -39 +39 @@
-    2a2a. The [[UL-119][record keeper]] does not confirm them: continue at 3.
+        2a2a. The [[UL-119][record keeper]] does not confirm them: continue at 3.
@@ -43 +43 @@
-    4a2a. The [[UL-119][record keeper]] cannot change the vision: the use case fails.
+        4a2a. The [[UL-119][record keeper]] cannot change the vision: the use case fails.
===== UI-86
@@ -3,0 +4 @@
+2. Where a finding names a move of an [[UL-105][edge]], it names the edge by its name, the section that holds it, by its citation, and what the edge names and where it would move, each by its citation. Say '- the move of the [name of the edge] edge of [citation of the section that holds it] from [citation of what it names] to [citation of where it would move]'.
@@ -11 +12 @@
-    `BR-84: No citation joins a missing record or section` refuses this change:
+    `BR-184: No citation joins a missing record or section` refuses this change:
@@ -18 +19 @@
-    `BR-116: A proposed record's text cites only records it has an edge to` refuses this change:
+    `BR-185: A proposed record's text cites only records it has an edge to` refuses this change:
@@ -21,0 +23,7 @@
+
+Example, where a finding names a move:
+
+    `BR-186: A proposal moves each standing record's edge to what it supersedes` refuses this change:
+    - the move of the CITES edge of `EX-5 §2: Return a book` from `EX-3 §4: Renew a loan` to `EX-13 §5: Renew a loan`
+
+    The change is left as it was proposed. Back to `EX-3 §4: Renew a loan`.
  edge + ('USES', 'UL-105')
===== UI-98
@@ -14 +14,2 @@
-4. Where the agent answers a question of the record keeper's that is about no situation, the reply gives what was asked for, then lists each situation found as open, as the list's last item gives, and brings none of them.
+4. Where the agent answers what the [[UL-118][system]] does in a situation, the reply gives what was asked for, then lists each situation found as open, as the list's last item gives, and brings none of them.
+5. Where the question is about the vision, or about what a [[UL-15][term]] means, or the [[UL-99][records]] have no word for the situation, the reply stops at the layer the question is about, the vision or the words, and asks the question there, with no question card.
@@ -20 +21 @@
-    The vision: "Every record keeper holds the whole truth of their system in records that never contradict one another."
+    The vision: "Every library knows which books it can lend today."
@@ -47 +48 @@
-    The vision: "Every record keeper holds the whole truth of their system in records that never contradict one another."
+    The vision: "Every library knows which books it can lend today."
@@ -74 +75 @@
-    The vision: "Every record keeper holds the whole truth of their system in records that never contradict one another."
+    The vision: "Every library knows which books it can lend today."
  edge + ('USES', 'UL-118')
===== IO-115
@@ -12 +12,4 @@
-The writer writes the three sections in this order, each once.
+The writer:
+- titles the record with a sentence that states its decision, as "Serve the catalogue over HTTP";
+- writes the three sections in this order, each once;
+- names only made-up records in an example or a sample, as [[ADR-189]] gives.
  edge + ('CITES', 'ADR-189')
===== IO-118
@@ -40 +40,4 @@
-The writer writes the sections in the order of section-name, and a step or extension under the one it belongs to, indented four spaces to each level.
+The writer:
+- titles the record with the goal of its primary actor, as "Renew a loan";
+- writes the sections in the order of section-name, and a step or extension under the one it belongs to, indented four spaces to each level;
+- names only made-up records in an example or a sample, as [[ADR-189]] gives.
  edge + ('CITES', 'ADR-189')
===== IO-122
@@ -15 +15,4 @@
-The writer numbers the examples from 1, in order, and writes a blank line between two.
+The writer:
+- titles the record with a sentence that states its rule, as "A loan renews twice";
+- numbers the examples from 1, in order, and writes a blank line between two;
+- names only made-up records in an example, as [[ADR-189]] gives, and a record a proposal [[UL-130][proposes]] by its [[UL-76][handle]].
@@ -22,3 +25,3 @@
-    Given the bounded context "Lending" stands
-    When Ola proposes the term "Loan" in no bounded context
-    Then the system refuses the proposal, naming "Loan"
+    Given the bounded context `EX-2: Lending` stands
+    When Ola proposes the term ?loan in no bounded context
+    Then the system refuses the proposal, naming ?loan
@@ -33,3 +36,3 @@
-    Given the bounded context "Lending" stands
-    When Ola proposes the term "Loan" in no bounded context
-    Then the system refuses the proposal, naming "Loan"
+    Given the bounded context `EX-2: Lending` stands
+    When Ola proposes the term ?loan in no bounded context
+    Then the system refuses the proposal, naming ?loan
  edge + ('CITES', 'ADR-189')
  edge + ('USES', 'UL-130')
  edge + ('USES', 'UL-76')
===== IO-146
@@ -49 +49 @@
-    The library [[EX-76][lent]] the book to Ola on 1 October.
+    The library [[EX-36][loaned]] the book to Ola on 1 October.
@@ -52 +52 @@
-The edge names EX-76, with the word the sentence says for the term, lent.
+The edge names EX-36, a noun term whose second sense carries the verb loan, with the word the sentence says for the term, loaned.
@@ -57 +57 @@
-    The library [[EX-77][lent]] the book to Ola on 1 October.
+    The library [[EX-46][loaned]] the book to Ola on 1 October.
@@ -60 +60 @@
-`EX-76: Lend` is superseded by `EX-77: Lend`, and the edge is moved. The description stays lent. Had the [[UL-50][successor]] renamed the term, the sentence would be an [[UL-68][invalidated sentence]], and the record that holds it would take a successor in that proposal.
+`EX-36: Loan` is superseded by `EX-46: Loan`, and the edge is moved. The description stays loaned. Had the [[UL-50][successor]] renamed the term, the sentence would be an [[UL-68][invalidated sentence]], and the record that holds it would take a successor in that proposal.
===== IO-148
@@ -19 +19 @@
-- titles the record with the name of the type its block defines, its words those of the type's identifier split before each capital letter, the first opening with a capital and each other in lowercase, as "Proposed record" for ProposedRecord, and says what the type is in the type's docstring, not in its [[UL-102][title]];
+- titles the record with the name of the type its block defines, its words those of the type's identifier split before each capital letter, the first opening with a capital and each other in lowercase, as "Loan id" for LoanId, and says what the type is in the type's docstring, not in its [[UL-102][title]];
@@ -26 +26,2 @@
-- writes no comment but a docstring.
+- writes no comment but a docstring;
+- names only made-up records in an example or a sample, as [[ADR-189]] gives.
@@ -69 +70 @@
-A data description in a file: its title, Renewal, is the name of the type its block defines, structure Renewal; what a renewal is, the type's docstring says, in the text. A record whose block defines structure ProposedRecord is titled Proposed record.
+A data description in a file: its title, Renewal, is the name of the type its block defines, structure Renewal; what a renewal is, the type's docstring says, in the text. A record whose block defines structure LoanId is titled Loan id.
  edge + ('CITES', 'ADR-189')
===== IO-149
@@ -20 +20,2 @@
-- writes nothing on where or how the thing is written or shown, and nothing on what it does or what is done with it, which holds of the definition only, not of a second sense.
+- writes nothing on where or how the thing is written or shown, and nothing on what it does or what is done with it, which holds of the definition only, not of a second sense;
+- names only made-up records in an example or a sample, as [[ADR-189]] gives.
@@ -28 +29 @@
-The text of the record titled Reservation: one sentence, the definition, which opens on what a reservation is in general, a claim, and then sets it apart from other claims. It reads in place of the term: "Ola places a reservation" reads "Ola places a borrower's claim on the next copy of a book to come back". It cites EX-19, with the word borrower's, its one USES edge.
+The text of EX-27, Reservation: one sentence, the definition, which opens on what a reservation is in general, a claim, and then sets it apart from other claims. It reads in place of the term: "Ola places a reservation" reads "Ola places a borrower's claim on the next copy of a book to come back". It cites EX-19, with the word borrower's, its one USES edge.
@@ -36 +37 @@
-The text of the record titled Overdue: a participle phrase, which reads in place of the term: "an overdue book" reads "a book still out after the last day of its loan". It cites EX-36, with the word loan, its one USES edge.
+The text of EX-14, Overdue: a participle phrase, which reads in place of the term: "an overdue book" reads "a book still out after the last day of its loan". It cites EX-36, with the word loan, its one USES edge.
@@ -46 +47 @@
-The text of the record titled Reserved: the definition, a participle phrase, then a blank line and a second sense for the verb reserve, which carries the term's meaning. The second sense is a verb phrase in the base form, which reads in place of the verb: "the library reserved the book" reads "the library held the book for the borrower who asked for it, and kept it from every other". Both senses cite EX-19, with the word borrower, its one USES edge.
+The text of EX-21, Reserved: the definition, a participle phrase, then a blank line and a second sense for the verb reserve, which carries the term's meaning. The second sense is a verb phrase in the base form, which reads in place of the verb: "the library reserved the book" reads "the library held the book for the borrower who asked for it, and kept it from every other". Both senses cite EX-19, with the word borrower, its one USES edge.
@@ -54 +55 @@
-The text of a record titled Overdue, not in this form: its definition is a list of what an overdue loan may be, and a noun phrase that does not read in place of the adjective ("an overdue book" would read "a book a loan that is late, lost or damaged"); its second sentence says how the thing is shown and what is done with it.
+The text of a record EX-14, Overdue, not in this form: its definition is a list of what an overdue loan may be, and a noun phrase that does not read in place of the adjective ("an overdue book" would read "a book a loan that is late, lost or damaged"); its second sentence says how the thing is shown and what is done with it.
  edge + ('CITES', 'ADR-189')
===== ADR-123
@@ -12 +12 @@
-its reader follows the withdrawn record's status to its [[UL-50][successor]]. Bringing
+its reader follows the withdrawn record's status to its [[UL-50][successor]] where it was [[UL-136][superseded]], and finds none where it was [[UL-135][retired]]. Bringing
  edge + ('USES', 'UL-135 from Consequences')
  edge + ('USES', 'UL-136 from Consequences')
===== ADR-134
@@ -8 +8 @@
-one of its edges, written where the text cites it, as [[ADR-152 §Decision]] gives. The records are read as they [[UL-133][stand]] far more often
+one of its edges, written where the text cites it, as [[ADR-152 §Decision]] gives. The records are read as they stand far more often
  edge - ('USES', 'UL-133 from Context')
===== ADR-153
@@ -13 +13 @@
-checking a [[UL-137][reification]] needs the records as they [[UL-133][stood]] at a point, and
+checking a [[UL-137][reification]] needs the records as they stood at a point, and
  edge - ('USES', 'UL-133')
===== ADR-187
@@ -32 +32 @@
-of its own. People name a change by the proposal it made, revised, agreed to
+of its own. People name a change by the proposal the change made, revised, agreed to
```
