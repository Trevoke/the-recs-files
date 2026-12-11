# The rest of group 1: draft notes

Drafted on the record keeper's ruling of 2026-12-11 (rework.org, "One proposal
for the rest of group 1"): one proposal holding the next-up title and
identifier grammar item, the small proposals owed, and each fix logged as
deferred to a record's next change; items that need a ruling come back as
questions, not drafts. Line numbers below are rework.org's at commit 2a7932d
(the brief's numbers, from the commit before, are one lower from line 509 on).

Revised on the record keeper's rulings of 2026-12-11 (rework.org, "On the
group 1 sweep draft"): (2) to (7), (12) to (14), (16) and (18) applied, (17)
kept as drafted; (1), (8) to (11) and (15) change nothing in the draft. See
"Rulings applied" below; the questions are settled.

## What the draft proposes

One new record, 40 successors and 95 moved edges of 45 standing records.
Each successor is the standing text word for word but for the fix named; the
full line diff of each against the store is under "Changed lines" at the end.

| Line(s) | Record(s) | Fix | Outcome |
|---|---|---|---|
| 539, 548 | IO-130, IO-151, IO-152, IO-153 | a proposal's identifier and title get grammar rules of their own (proposal-identifier in IO-130, proposal-title in IO-151); IO-151, IO-152, IO-153 use them where they wrote a proposal's with a record's rule | drafted |
| 510 | BR-182 | examples name the register's records (EX-42, EX-22; EX-78, EX-29, EX-28) | drafted |
| 511 | UC-185 §5b1 | which write rules Agree cites | closed by ruling (1): nothing owed |
| 513, 627 | UC-183 §1a1, BR-159 | a UI record for recs-db's refusal of a file | drafted (ruling 2): new ?ui-file-refused, cited by BR-159 and UC-183 §1a1 |
| 535 | IO-151 | move's grammar takes moved-edge (BELONGS_TO, CITES, USES, CALLS, IMPORTS), not IO-126's edge-name | drafted |
| 541 | SG-13 | does a proposal's title take the candidate mark | drafted (ruling 3) |
| 543 | UC-124 §1, §1a1 | the agent gives the record keeper recs-db's list/reply, as UI-93 gives (as UC-171 §4 does for UI-92) | drafted |
| 630 | IO-152 | the service's answer to a revision | drafted (ruling 4), with the abandoned member |
| 631 | BR-162 | a proposal file with no proposal keyword but an IDENTIFIER | drafted (ruling 5): refused, example 4 |
| 380 | SG-30 | a record spoken of that no file holds yet | drafted (ruling 6) |
| 384 | IO-115, IO-118, IO-122 | each writer list gives its category's title form (sentence; goal; sentence), per the ruling of 2026-12-09 | drafted; PERF not ruled, left |
| 398 | BR-169 | the inflected-form rule | already held: BR-169 "A word cites a term only where its definition could replace it" (TRF-178) |
| 406 | UI-98 | condition 5: the reply stops at the layer the question is about (vision, words) | drafted |
| 417 | UL-6/UL-119, UL-99, UL-63, UL-66/UL-128, UL-15, UL-104, UL-105 | terms using other terms' words | UL-128: already fixed (TRF-171 cites Identifier); the rest a proposal of their own (ruling 8); UL-15, UL-104 closed (ruling 9) |
| 517 | ADR-134, ADR-153 | §Context brackets on the plain idiom "as they stand/stood" go, with their uses edge where it was the only use | drafted |
| 518 | ADR-187 §Consequences | "the proposal it made" reads "the proposal the change made" | drafted |
| 520 | IO-115, IO-118, IO-122, IO-148, IO-149 | each writer list cites ADR-189 | drafted |
| 521 | BR-159 §5, IO-148 | ?retirement becomes ?renewal; "Proposed record"/ProposedRecord becomes "Loan id"/LoanId (EX-57) | drafted |
| 522 | BR-84, BR-111, BR-116, BR-149 | examples name the register's records by identifier and title, a drafted record by its handle | drafted |
| 523 | BR-142/BR-180; UI-70/UI-98; IO-102...IO-137 | UL-36: already gone from BR-180; UI-98's three examples quote a library vision; the forms are 520's (IO-102 not owed: 520's later ruling leaves it out, and a bounded context holds no example) | drafted / already fixed |
| 524 | UC-169 §1b, UI-98 §4 | "while answering what the system does in a situation" | drafted |
| 527 | UC-164 §2b, §2c1a, §2c1b | indented eight; 2c1a (abandoned: fails) dropped as BR-150 gives it, 2c1b becomes 2c1a; §2b, the same restatement, dropped (ruling 18), so 2c, 2c1, 2c1a become 2b, 2b1, 2b1a | drafted |
| 530 | UC-149 §7 | which version it keeps | drafted (ruling 7): the version before the first record change of 6 |
| 531 | UL-99, ADR-155 | "truth" for "decision" | the proposal of its own (ruling 8) |
| 532 | IO-146 | the verb example takes a noun term with a verb sense: EX-36 Loan, "loaned", superseded by EX-46 | drafted |
| 534 | UI-86 | condition 2 and an example: the words of a finding naming a move | drafted; words agreed (ruling 17); examples name no guessed identifier (ruling 16) |
| 536 | BR-147 | uses edges from the examples that bracket them (UL-50 from 1, UL-130, UL-131 from 3, UL-134 from 6) | drafted |
| 537 | UC-170, UC-171 | the sectionless cites edge beside the step's (BR-76; BR-168) dropped | drafted |
| 540, 558 | ADR-193 | no successor can be proposed: ADR-193 is reached by no use case, so BR-183 refuses one | with its retirement (ruling 11) |
| 545 | UL-136 | the verb sense with a successor as subject | closed (ruling 10) |
| 547 | UL-63 | "citation" with no edge, and an edge would close a loop | the proposal of its own (ruling 8) |
| 550 | ADR-123 §Consequences | a reader follows a superseded record to its successor, and finds none for a retired one | drafted |
| 554 | UC-149 §2a2a, §4a2a; UC-171 §4a1a, UC-184 §3a2a, UC-185 §4a2a | indented eight (the last three by ruling 18) | drafted |
| 556 | UL-99, UL-111/UL-137, BR-89/BR-172, ADR-89/ADR-190 | "system" with no edge | BR-172 drafted; UL-137 already fixed (its verb sense cites UL-118, once per edge); UL-99 the proposal of its own (ruling 8); ADR-190 drafted (ruling 12) |
| 557 | UL-119 | "record changes" with no edge to UL-103 | the proposal of its own (ruling 8) |
| 564, 577 | IO-117, IO-98 (now IO-146) | the shown edges fit no rule | drafted (ruling 13): a sentence after the grammar |
| 598, 696, 735 | UI-49/UI-96, UI-90 | sections of UI records | left: waits on the service reading UI sections (reification) |
| 601 | UI-49 to UI-52 (UI-96, UI-97, UI-91, UI-86) | "change" for record change | already fixed in each opening (TRF-156); the "change" left is in the agreed Say words ("The change is left as it was proposed.", ruled 2026-12-09) |
| 624 | IO-80/IO-150 | the source sentence | left: kept in IO-150 "for now" by the ruling of 2026-12-09 |
| 632 | IO-80/IO-150, BR-138 | order said twice | left: at IO-150's next change, which this proposal does not make |
| 655 | UC-132 §2a2/UC-183 | left a step of its own (BR-103 example 3) | nothing owed; the item records a ruling |
| 662 | UC-171 success guarantee | "each retirement with its reason" | drafted |
| 668 | UC-139 §1a1, UC-184 §3, UC-185 §2, UC-179 §3 | each cites BR-174 | drafted |
| 669 | BR-174 | example 5, a variation in a narrower place | drafted; the rule's sentence (ruling 14) |
| 732 | UI-86, UI-87, UI-96, UI-97, UI-99 | edges to SG-32, SG-33 | closed (ruling 15) |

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
  edge, so no move rewrites them). The drafter's guessed identifiers
  (BR-184, BR-185, BR-186, for the successors of BR-84, BR-116, BR-147) went
  with ruling (16): the first two examples are the standing text again, BR-84
  and BR-116, and the new one names BR-147 the same way; its finding names
  only the register's records (EX-5, EX-3, EX-13). The register holds no
  business rule a write rule could be, so the rule line could not take a
  made-up record without a new register entry (see "Left open").
- 527: UC-164 §2c1a ("The proposal is abandoned: the use case fails.") says
  only what BR-150 gives (Agree to a proposal fails, so the caller fails);
  it goes and 2c1b becomes 2c1a, at eight spaces. No edge names a section of
  UC-164.
- 523: the library vision for UI-98's examples, "Every library knows which
  books it can lend today.", mirrors AGENTS.md's workshop example; no vision
  is a record, so ADR-189 gives none.
- 669: the example's Then is the logged ruling ("No override", rework.org
  line 306); the rule now says it too (ruling 14).
- 518: "it" in ADR-187 §Consequences is read as the change; "the change"
  spells it out.

## Checks

- check-moves.py (`timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/group-1-sweep/proposal.org`):
  needed 95, held 95, missing 0, extra 0. (99 before the revision, less the
  11 moves of UC-183 and BR-162, now successors whose edges name the
  proposal's records by handle, and 7 more: SG-18 and UI-99 to ?sg-13,
  SG-32 and SG-33 to ?sg-30, ADR-183 to ?adr-190, UC-176 and UC-177 to
  ?uc-183.)
- `./recs-db check form ../rework-material/drafts/group-1-sweep/proposal.org`:
  "The change would be applied; nothing was written." (exit 0)
- Reachability, walking every edge but supersedes from each use case of level
  User goal or Summary over the standing records with this proposal applied
  (edges to a superseded record moved to its successor): 194 records, 190
  reached; unreached ADR-135, ADR-177, ADR-193, UL-114, the four held before
  (rework.org, TRF-190). Every record of the proposal is reached, and no
  record a superseded record had an edge to is cut off.

## Rulings applied

The questions this draft brought are settled (rework.org, "On the group 1
sweep draft", 2026-12-11). What each ruling changed:

- (2) New UI record ?ui-file-refused, "The reply recs-db gives when it
  refuses a file": '[path of the file]:[number of the line]: [what is wrong
  there]', exit status and stream as IO-147 gives. BR-159 points at the line
  "as ?ui-file-refused gives" in place of "by the file's path, a colon and the
  line's number, counted from 1". UC-183 takes a successor: §1a1 "The agent
  gives the record keeper recs-db's reply, as ?ui-file-refused gives; the use
  case fails." It is reached through UC-183, called by UC-184 §7 and UC-171
  §4. UC-183's Move entry gives way to the successor; UC-171 and UC-184 call
  it by handle; UC-176 and UC-177 §5 move to it.
- (3) SG-13's successor marks "a title of a record, a title of a proposal or
  a word not yet agreed" (uses UL-138). SG-18 and UI-99 move to it; UI-98
  cites it by handle.
- (4) IO-152's successor answers a proposal and a revision of one: the 200
  object holds "abandoned", [{"id", "title"}, ...], as the service answers
  both (service/lib/recs_service/proposals.ex, write/3 for :propose and
  :revise; empty for a proposal); proposal, title and ids say what each holds
  for a revision; two examples of a revision. Title kept.
- (5) BR-162's successor refuses "a proposal file or a revision file" with a
  handle-headed record that carries an IDENTIFIER; example 4, a proposal file
  sent again without its proposal keyword. Its Move entry gives way to the
  successor; UC-183 cites it by handle.
- (6) SG-30's successor (the record the drafter named): "and refer to a
  record no file holds yet by its title, marked by the candidate mark, as
  SG-13 gives", one sample recommended and two not. SG-32 and SG-33 move to
  it; UI-86 cites it by handle. Title kept (see "Left open").
- (7) UC-149 §7 names "the version of the records before the first record
  change of 6 as the one the reification last followed"; the success
  guarantee adds "the version the reification last followed".
- (12) ADR-190's successor cites UL-118 at each "system" (Context, Decision,
  Consequences). ADR-183 moves to it; UC-169 cites it by handle.
- (13) IO-146: "An edge as recs-db shows it, with the citation of the record
  it names as its description, is no part of this grammar; the text holds the
  edge as cited gives." (recs-db shows it so: recs_db/lib/recs_db/record_text.ex.)
- (14) BR-174's rule adds "A sentence that cites a record to vary it in a
  narrower place does not say otherwise of it." Title kept.
- (16) UI-86: see the interpretation of 534.
- (17) UI-86 §2's words as drafted.
- (18) UC-171 §4a1a, UC-184 §3a2a, UC-185 §4a2a at eight spaces; UC-164 §2b
  dropped, 2c renumbered 2b.

## Left open

- UI-86's new example names BR-147, this system's rule, by its standing
  identifier: no register record is a write rule. Recommendation: keep it, as
  the other two examples name BR-84 and BR-116; else the register takes a
  made-up write rule (a new identifier and title, to agree) first.
- SG-30's title, "A proposed record's section", covered less than its text:
  settled (rework.org, "On the revised group 1 sweep draft"): ?sg-30 is
  titled "A proposed record in a reply".
- IO-152's title, "The service's answer to a proposal", holds a revision as
  "the answer to a proposal" revised. Recommendation: keep it.
- No I/O record gives a revision as sent (op "revise"), nor an agreement or
  an abandonment; IO-150 gives only "propose", and IO-152 says "to IO-150 and
  to a revision". BR-180 cites IO-152 only for the proposal half.
  Recommendation: an I/O record of its own, in a later proposal.

## Other faults found (listed, not fixed)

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
- UI-86's examples name this system's business rules (BR-84, BR-116, BR-147),
  where IO-156's writer names only made-up records in an example (ADR-189).
- Reification: recs-db exits 2 when it refuses a file's form
  (recs_db/lib/recs_db/cli.ex, propose and revise), where IO-147 gives 1 for
  a proposal refused by recs-db for its file's form.

## Changed lines

The new record, in full:

```
* ?ui-file-refused The reply recs-db gives when it refuses a file
:PROPERTIES:
:KIND: UI
:CITES: IO-147
:END:
The reply recs-db gives when it refuses a file, and sends nothing, points at the line it refuses by the file's path and the line's number, counted from 1, and says what is wrong there. Say '[path of the file]:[number of the line]: [what is wrong there]'.

The reply's exit status and stream are as [[IO-147]] gives.

Example:

    proposals/loan.org:14: USE is no edge name recs-db reads
```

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
@@ -1 +1 @@
-The service answers a [[UL-73][proposal]] with its [[UL-71][version]], its [[UL-127][identifier]] and [[UL-138][title]], and the [[UL-126][identifier]] it drew for each [[UL-76][handle]].
+The service answers a [[UL-73][proposal]], and a revision of one, with its [[UL-71][version]], its [[UL-127][identifier]] and [[UL-138][title]], the [[UL-126][identifier]] it drew for each [[UL-76][handle]], and each [[UL-99][record]] the revision [[UL-139][abandoned]].
@@ -3 +3 @@
-Format: JSON (RFC 8259), for the body of the service's answer to [[IO-150]], one object of content type application/json. The HTTP status tells which object it is:
+Format: JSON (RFC 8259), for the body of the service's answer to [[IO-150]] and to a revision, one object of content type application/json. The HTTP status tells which object it is:
@@ -5 +5,2 @@
-    200  {"version": version, "proposal": identifier, "title": string, "ids": {handle: identifier, ...}}
+    200  {"version": version, "proposal": proposal-identifier, "title": string, "ids": {handle: identifier, ...},
+          "abandoned": [{"id": identifier, "title": string}, ...]}
@@ -10,0 +12,2 @@
+proposal-identifier and identifier are as [[IO-130]] gives them.
+
@@ -13,3 +16,4 @@
-- [[UL-73][proposal]]: the [[UL-127][identifier]] the service drew for the proposal, TRF, "-" and a number, as [[ADR-186 §Decision]] gives, e.g. "TRF-7".
-- [[UL-138][title]]: the proposal's title, as it was sent.
-- ids: each [[UL-76][handle]] of the proposal, with the identifier the service drew for its [[UL-99][record]].
+- [[UL-73][proposal]]: the [[UL-127][identifier]] the service drew for the proposal, or of the proposal revised, TRF, "-" and a number, as [[ADR-186 §Decision]] gives, e.g. "TRF-7".
+- [[UL-138][title]]: the proposal's title, as it was sent, or as the revision leaves it.
+- ids: each [[UL-76][handle]] of the proposal, or of the records the revision adds, with the identifier the service drew for its [[UL-99][record]].
+- abandoned: each record the revision removed from the proposal, which the service marked [[UL-139][abandoned]]: id, its identifier; title, its title. Empty for a proposal.
@@ -20 +24 @@
-Only a 200 without dry_run makes a proposal; every other answer writes nothing.
+Only a 200 without dry_run makes a proposal or revises one; every other answer writes nothing.
@@ -24 +28 @@
-    {"version": "2026-12-03T14:24:27.171941374Z", "proposal": "EXP-7", "title": "Define a loan", "ids": {"?loan": "EX-36"}}
+    {"version": "2026-12-03T14:24:27.171941374Z", "proposal": "EXP-7", "title": "Define a loan", "ids": {"?loan": "EX-36"}, "abandoned": []}
@@ -26,0 +31,12 @@
+
+Example, revised:
+
+    {"version": "2026-12-06T09:58:01.204117350Z", "proposal": "EXP-7", "title": "Define a loan", "ids": {"?due-date": "EX-37"}, "abandoned": []}
+
+The service revised EXP-7, Define a loan, under that version, and drew EX-37 for the record the revision adds, drafted as ?due-date.
+
+Example, revised, where the revision removes a record:
+
+    {"version": "2026-12-06T09:58:01.204117350Z", "proposal": "EXP-7", "title": "Define a loan", "ids": {}, "abandoned": [{"id": "EX-36", "title": "Loan"}]}
+
+The service revised EXP-7 under that version, and marked EX-36, Loan, which the revision removed, abandoned.
  edge + ('CITES', 'IO-130')
  edge + ('USES', 'UL-139')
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
@@ -1 +1 @@
-Rule: recs-db sends a file only where each line of it is in the form its I/O [[UL-99][record]] gives, by its grammar, its entries and what its writer does, as [[IO-130]], [[IO-107]], [[IO-122]], [[IO-115]], [[IO-118]], [[IO-143]], [[IO-156]], [[IO-153]], [[IO-151]], [[IO-146]], [[IO-148]] and [[IO-126]] give it, case and order read as [[BR-166]] gives; where a line is not, recs-db refuses the whole file and sends nothing, pointing at that line by the file's path, a colon and the line's number, counted from 1. The service makes a [[UL-73][proposal]] only where each member of the object it is sent is one [[IO-150]] gives, of the type it gives, and each value keeps every [[UL-104][invariant]] of [[DD-62]], [[DD-60]], [[DD-56]], [[DD-61]], [[DD-55]], [[DD-57]] and [[DD-58]]; where one is not, the service refuses the whole object and writes nothing, answering as [[IO-152]] gives.
+Rule: recs-db sends a file only where each line of it is in the form its I/O [[UL-99][record]] gives, by its grammar, its entries and what its writer does, as [[IO-130]], [[IO-107]], [[IO-122]], [[IO-115]], [[IO-118]], [[IO-143]], [[IO-156]], [[IO-153]], [[IO-151]], [[IO-146]], [[IO-148]] and [[IO-126]] give it, case and order read as [[BR-166]] gives; where a line is not, recs-db refuses the whole file and sends nothing, pointing at that line, as [[?ui-file-refused]] gives. The service makes a [[UL-73][proposal]] only where each member of the object it is sent is one [[IO-150]] gives, of the type it gives, and each value keeps every [[UL-104][invariant]] of [[DD-62]], [[DD-60]], [[DD-56]], [[DD-61]], [[DD-55]], [[DD-57]] and [[DD-58]]; where one is not, the service refuses the whole object and writes nothing, answering as [[IO-152]] gives.
@@ -27 +27 @@
-Given line 12 of Ola's proposal file proposals/retirement.org, in the block of the data description drafted as ?retirement, defines its second invariant as v3
+Given line 12 of Ola's proposal file proposals/renewal.org, in the block of the data description drafted as ?renewal, defines its second invariant as v3
@@ -29 +29 @@
-Then recs-db refuses the whole file and sends nothing, pointing at proposals/retirement.org:12
+Then recs-db refuses the whole file and sends nothing, pointing at proposals/renewal.org:12
  edge + ('CITES', '?ui-file-refused')
===== BR-162
@@ -1 +1 @@
-Rule: recs-db refuses the whole file, and sends nothing, where the file holds what recs-db writes into a file the service has made or revised a [[UL-73][proposal]] from, as [[BR-180]] gives: a proposal file that holds a proposal keyword, as [[IO-151]] gives it, or a revision file, as [[IO-153]] gives it, with a [[UL-99][record]] headed by a [[UL-76][handle]] that carries an IDENTIFIER, as [[IO-126]] gives it; pointing at that line, as [[BR-159]] gives.
+Rule: recs-db refuses the whole file, and sends nothing, where the file holds what recs-db writes into a file the service has made or revised a [[UL-73][proposal]] from, as [[BR-180]] gives: a proposal file that holds a proposal keyword, as [[IO-151]] gives it, or a proposal file or a revision file, as [[IO-151]] and [[IO-153]] give them, with a [[UL-99][record]] headed by a [[UL-76][handle]] that carries an IDENTIFIER, as [[IO-126]] gives it; pointing at that line, as [[BR-159]] gives.
@@ -17,0 +18,7 @@
+
+4. The one where Ola sends a proposal file a second time without its proposal keyword
+Given the service made EXP-9 from Ola's proposal file proposals/renew.org, drawing EX-13 for the use case drafted as ?renew
+  And Ola removed the line "#+PROPOSAL: EXP-9" from the file
+  And line 7, in the edges of ?renew, reads ":IDENTIFIER: EX-13", which recs-db wrote when the service made EXP-9
+When Ola sends the file again
+Then recs-db refuses the whole file and sends nothing, pointing at proposals/renew.org:7, and EXP-9 is as it was; a change to EXP-9 goes in a revision file
===== BR-172
@@ -1 +1 @@
-Rule: A [[UL-99][record's]] text does not restate what another record says, and [[UL-129][cites]] that record where it rests on it, since the [[UL-110][agent]] performs best with only what the work needs in its context, as [[ADR-183 §Context]] gives, and a change to the system is made in one record and what it affects found by following [[UL-105][edges]], as [[ADR-155 §Decision]] gives.
+Rule: A [[UL-99][record's]] text does not restate what another record says, and [[UL-129][cites]] that record where it rests on it, since the [[UL-110][agent]] performs best with only what the work needs in its context, as [[ADR-183 §Context]] gives, and a change to the [[UL-118][system]] is made in one record and what it affects found by following [[UL-105][edges]], as [[ADR-155 §Decision]] gives.
  edge + ('USES', 'UL-118')
===== BR-174
@@ -1 +1 @@
-Rule: A sentence is [[UL-68][invalidated]] by a [[UL-103][record change]] only where a sentence of the change applies where it applies and says otherwise of it, and a [[UL-99][record]] bears on a [[UL-73][proposal]] only where a sentence of it applies where a sentence of the proposal applies. A sentence applies where its record says it applies, in its first sentence or its [[UL-102][title]]; where the record says neither, it applies where each record with an [[UL-105][edge]] to it applies, up to each use case step or extension that reaches it. Neither a [[UL-15][term]] two sentences use, nor a step or a record that reaches both, puts one where the other applies, since one step can reach a record for a reply and another for a file.
+Rule: A sentence is [[UL-68][invalidated]] by a [[UL-103][record change]] only where a sentence of the change applies where it applies and says otherwise of it, and a [[UL-99][record]] bears on a [[UL-73][proposal]] only where a sentence of it applies where a sentence of the proposal applies. A sentence applies where its record says it applies, in its first sentence or its [[UL-102][title]]; where the record says neither, it applies where each record with an [[UL-105][edge]] to it applies, up to each use case step or extension that reaches it. Neither a [[UL-15][term]] two sentences use, nor a step or a record that reaches both, puts one where the other applies, since one step can reach a record for a reply and another for a file. A sentence that [[UL-129][cites]] a record to vary it in a narrower place does not say otherwise of it.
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
@@ -27,5 +27,3 @@
-2b. The [[UL-73][proposal]] is [[UL-140][abandoned]]: the use case fails.
-2c. The [[UL-73][proposal]] is deferred:
-    2c1. The [[UL-119][record keeper]] [[UC-185][agrees to the proposal]] in a sitting of its own.
-    2c1a. The [[UL-73][proposal]] is [[UL-140][abandoned]]: the use case fails.
-    2c1b. The [[UL-73][proposal]] is deferred again: back to 2c1.
+2b. The [[UL-73][proposal]] is deferred:
+    2b1. The [[UL-119][record keeper]] [[UC-185][agrees to the proposal]] in a sitting of its own.
+        2b1a. The [[UL-73][proposal]] is deferred again: back to 2b1.
  edge - ('CALLS', 'UC-185 from 2c1')
  edge - ('USES', 'UL-119 from 2c1')
  edge - ('USES', 'UL-140 from 2b')
  edge - ('USES', 'UL-140 from 2c1a')
  edge - ('USES', 'UL-73 from 2c')
  edge - ('USES', 'UL-73 from 2c1')
  edge - ('USES', 'UL-73 from 2c1a')
  edge - ('USES', 'UL-73 from 2c1b')
  edge + ('CALLS', 'UC-185 from 2b1')
  edge + ('USES', 'UL-119 from 2b1')
  edge + ('USES', 'UL-73 from 2b1')
  edge + ('USES', 'UL-73 from 2b1a')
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
@@ -33 +33 @@
-    4a1a. The [[UL-73][proposal]] does not hold against the [[UL-133][standing records]]: back to 1.
+        4a1a. The [[UL-73][proposal]] does not hold against the [[UL-133][standing records]]: back to 1.
  edge - ('CITES', 'BR-168')
  edge + ('USES', 'UL-75')
===== UC-179
@@ -37 +37 @@
-- 3: [[BR-177]]
+- 3: [[BR-177]]; [[BR-174]]
  edge + ('CITES', 'BR-174 from 3')
===== UC-184
@@ -36 +36 @@
-    3a2a. The [[UL-119][record keeper]] leaves that [[UL-99][record]] as it is: the use case fails.
+        3a2a. The [[UL-119][record keeper]] leaves that [[UL-99][record]] as it is: the use case fails.
@@ -44 +44 @@
-- 3: [[BR-151]]
+- 3: [[BR-151]]; [[BR-174]]
  edge + ('CITES', 'BR-174 from 3')
===== UC-185
@@ -43 +43 @@
-    4a2a. The [[UL-119][record keeper]] agrees to [[UL-132][accept]] the [[UL-73][proposal]]; continue at 5.
+        4a2a. The [[UL-119][record keeper]] agrees to [[UL-132][accept]] the [[UL-73][proposal]]; continue at 5.
@@ -55,0 +56 @@
+- 2: [[BR-174]]
  edge + ('CITES', 'BR-174 from 2')
===== UC-183
@@ -16 +16 @@
-    1a1. The [[UL-110][agent]] tells the [[UL-119][record keeper]] the line recs-db points at and what is wrong there; the use case fails.
+    1a1. The [[UL-110][agent]] gives the [[UL-119][record keeper]] recs-db's reply, as [[?ui-file-refused]] gives; the use case fails.
  edge + ('CITES', '?ui-file-refused from 1a1')
===== UC-149
@@ -17 +17 @@
-The system's vision is written; the use case at the heart of its core domain, the use cases in active development and the records they touch stand; and its AGENTS.md names where its service is and its reification modalities.
+The system's vision is written; the use case at the heart of its core domain, the use cases in active development and the records they touch stand; and its AGENTS.md names where its service is, its reification modalities and the version the reification last followed.
@@ -31 +31 @@
-7. The [[UL-110][agent]] drafts the [[UL-118][system's]] AGENTS.md, naming where its service is and its [[UL-120][reification modalities]], as [[ADR-171 §Decision]] gives, and shows the [[UL-119][record keeper]] each line it adds, changes or removes.
+7. The [[UL-110][agent]] drafts the [[UL-118][system's]] AGENTS.md, naming where its service is, its [[UL-120][reification modalities]], and the [[UL-71][version]] of the [[UL-99][records]] before the first [[UL-103][record change]] of 6 as the one the [[UL-137][reification]] last followed, as [[ADR-171 §Decision]] gives, and shows the [[UL-119][record keeper]] each line it adds, changes or removes.
@@ -39 +39 @@
-    2a2a. The [[UL-119][record keeper]] does not confirm them: continue at 3.
+        2a2a. The [[UL-119][record keeper]] does not confirm them: continue at 3.
@@ -43 +43 @@
-    4a2a. The [[UL-119][record keeper]] cannot change the vision: the use case fails.
+        4a2a. The [[UL-119][record keeper]] cannot change the vision: the use case fails.
  edge + ('USES', 'UL-103 from 7')
  edge + ('USES', 'UL-137 from 7')
  edge + ('USES', 'UL-71')
  edge + ('USES', 'UL-71 from 7')
  edge + ('USES', 'UL-99 from 7')
===== UI-86
@@ -3,0 +4 @@
+2. Where a finding names a move of an [[UL-105][edge]], it names the edge by its name, the section that holds it, by its citation, and what the edge names and where it would move, each by its citation. Say '- the move of the [name of the edge] edge of [citation of the section that holds it] from [citation of what it names] to [citation of where it would move]'.
@@ -21,0 +23,7 @@
+
+Example, where a finding names a move:
+
+    `BR-147: A proposal moves each standing record's edge to what it supersedes` refuses this change:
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
@@ -10 +10 @@
-VCHAR is as [[IO-107]] gives it.
+VCHAR is as [[IO-107]] gives it. An edge as recs-db shows it, with the [[UL-129][citation]] of the record it names as its description, is no part of this grammar; the text holds the edge as cited gives.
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
===== ADR-190
@@ -2 +2 @@
-The [[UL-119][record keeper]] and the system meet through the [[UL-110][agent]]. A word the agent
+The [[UL-119][record keeper]] and the [[UL-118][system]] meet through the [[UL-110][agent]]. A word the agent
@@ -8 +8 @@
-[[UL-99][records]], and in the names it gives in the system.
+[[UL-99][records]], and in the names it gives in the [[UL-118][system]].
@@ -11 +11 @@
-the [[UL-119][record keeper]] and the system, through the [[UL-110][agent]]. A word the agent
+the [[UL-119][record keeper]] and the [[UL-118][system]], through the [[UL-110][agent]]. A word the agent
  edge + ('USES', 'UL-118 from Consequences')
  edge + ('USES', 'UL-118 from Context')
  edge + ('USES', 'UL-118 from Decision')
===== SG-13
@@ -1 +1 @@
-In a reply the [[UL-110][agent]] gives the [[UL-119][record keeper]], mark a rule the agent gives in its own words where no [[UL-99][record]] holds it, and a [[UL-102][title]] or a word not yet agreed, by the [[UL-116][candidate mark]], "(candidate)", after it.
+In a reply the [[UL-110][agent]] gives the [[UL-119][record keeper]], mark a rule the agent gives in its own words where no [[UL-99][record]] holds it, and a [[UL-102][title]] of a record, a [[UL-138][title]] of a proposal or a word not yet agreed, by the [[UL-116][candidate mark]], "(candidate)", after it.
  edge + ('USES', 'UL-138')
===== SG-30
title: A proposed record's section -> A proposed record in a reply
@@ -1 +1 @@
-In a reply the [[UL-110][agent]] gives the [[UL-119][record keeper]], refer to a [[UL-63][section]] of a [[UL-99][record]] a [[UL-73][proposal]] [[UL-130][proposes]] by the record's [[UL-76][handle]], the section and the record's [[UL-102][title]], written as [[SG-28]] gives a [[UL-129][citation]], with the handle in place of the [[UL-126][identifier]].
+In a reply the [[UL-110][agent]] gives the [[UL-119][record keeper]], refer to a [[UL-63][section]] of a [[UL-99][record]] a [[UL-73][proposal]] [[UL-130][proposes]] by the record's [[UL-76][handle]], the section and the record's [[UL-102][title]], written as [[SG-28]] gives a [[UL-129][citation]], with the handle in place of the [[UL-126][identifier]]; and refer to a record no file holds yet by its [[UL-102][title]], marked by the [[UL-116][candidate mark]], as [[SG-13]] gives.
@@ -5,0 +6 @@
+    `A loan is renewed at most a set number of times` (candidate) would hold how often a loan renews.
@@ -10,0 +12,2 @@
+    ?renew-limit would hold how often a loan renews, by a handle no file holds
+    A rule on how often a loan renews would hold it, by a description, without its title or the mark
  edge + ('CITES', 'SG-13')
  edge + ('USES', 'UL-116')
```
