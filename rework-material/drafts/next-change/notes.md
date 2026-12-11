# The fixes held for each record's next change: draft notes

Drafted on the record keeper's ruling of 2026-12-11 (rework.org, "The items
held for a record's next change go in one proposal"): every fix logged as held
for a record's next change goes in one proposal now, as TRF-191 did once
(`rework-material/drafts/group-1-sweep/`). Collected: every open item of
rework.org that holds a fix for a record's next change, and the faults the
drafts group-1-sweep, stale-text, bare-citations, six-terms, reaching and
placement listed and did not fix. Each record was read from the store as it
stands after TRF-194 (194 standing records). rework.org line numbers are as at
commit 6ae90ae.

## What the draft proposes

44 successors, nothing new, nothing retired, no new term; 58 moved edges of 22
standing records (after the rulings below). Each successor is the standing text word for word but for
the fixes below (full diff against `/records/ID` at the end).

- `?adr-189` (ADR-189): says how an example names this system's own record
  where no made-up record can fill the role, and the cost that follows.
- `?io-154` (IO-154 A review file): the grammar's undefined `name` becomes
  IO-157's proposal-identifier and IO-158's proposal-title; the header says
  where title, text and reason come from (also undefined).
- `?io-163` (IO-163 The text of a business rule): its two examples are a
  library rule (`EX-12: A loan renews twice`'s wording, the one its writer
  line already quotes), not this system's BR-128 in other words.
- `?br-186` and `?br-192`: examples name the register's made-up records.
- 38 business rules: each uses edge is held from the example that brackets the
  term; a uses edge from no section stays only where the rule's own sentence
  brackets the term. BR-175's one cites edge to IO-162 likewise (held from
  example 1).

## On the record keeper's rulings (rework.org, "On the next-change draft", 2026-12-11)

- (1) `?br-186`'s rule ends "a proposal that holds a move of one is refused
  when it is made, revised or agreed to, naming the move." (was "is refused,
  naming the move."), with example 10, "The one where the edge of a withdrawn
  use case is moved when the proposal is made" (cites UI-103 from 10).
  `?uc-195` (UC-195 Send a proposal) takes a successor whose Business rules
  line `- 2b1:` ends "; [[?br-186]]" (CITES ?br-186 from 2b1); its four
  incoming edges move.
- (2) `?io-150` (IO-150): "recs-db writes the records, retirements and moves in
  the order the proposal file holds them, and no member that is not listed
  here." becomes "recs-db writes no member that is not listed here."; one
  incoming edge moves.
- (5) BR-76, BR-115, BR-118, BR-128, BR-133 and BR-173 (already successors
  here for the uses-edge fix) name their examples' records by the register's
  identifier and title, a draft by its handle; see "Example renames" below.
  A record the register does not give is named by no title: "another bounded
  context" for "Finance" (BR-128, BR-173), "a term spelled "Checkout"" where
  no register term is spelled so (BR-173). A uses edge whose term the
  rewritten examples no longer bracket is dropped (BR-118: UL-131).
- (3), (4): no change. (6) is rework.org's.

Moves after the rulings: 58 (UC-195 is now in the proposal, so its 17
edges to the business rules here are written by handle and no longer move;
UC-195's 4 and IO-150's 1 incoming edges are added).

## Items and outcomes

| Item | Record (now) | Fix | Outcome |
|---|---|---|---|
| rework 513 | ADR-189 | how an example names this system's own record where only one of its records can fill the role | drafted |
| rework 533 | ADR-134, ADR-153 (ADR-195, ADR-196) | brackets on "as they stand/stood" | already fixed (TRF-191) |
| rework 534 | ADR-187 (ADR-197) | "it" in §Consequences | already fixed (TRF-191) |
| rework 536 | IO-115, IO-118, IO-122, IO-148, IO-149 (IO-161 to IO-163, IO-165, IO-166) | cite ADR-189 | already fixed (TRF-191) |
| rework 540 | UC-147 §1b, UI-70 §4 (UC-189, UI-102) | "while answering what the system does in a situation" | already fixed (TRF-191) |
| rework 546 | UC-149 (UC-196) | the version the reification last followed | already fixed (TRF-191) |
| rework 547 | UL-99, ADR-155 (UL-141, ADR-199) | "decision" for "truth" | already fixed (TRF-194) |
| rework 548 | IO-117 (IO-164) | verb example takes a noun term with a verb sense | already fixed (TRF-191) |
| rework 549 | UC-139 (UC-187), BR-186 | a move of a never-moved edge refused when sent too | question 1 |
| rework 550 | UI-64 (UI-103) | words of a finding naming a move | already fixed (TRF-191, §2) |
| rework 564 | IO-130 (IO-157) | proposal-identifier rule | already fixed (TRF-191) |
| rework 566 | ADR-123 (ADR-194) | a retired record has no successor | already fixed (TRF-191) |
| rework 572 | UL-99, UL-111, BR-89, ADR-89 (UL-141, UL-137, BR-192, ADR-198) | "system" with an edge to UL-118 | already fixed (TRF-191, TRF-194) |
| rework 648 | IO-80 (IO-150), BR-138 | the order recs-db sends records in, said twice | question 2 |
| rework 675 | UC-131 (UC-189) §1b | can it arise at its calls | already settled: TRF-191's wording makes §1b the agent answering what the system does (UC-175), which calls UC-189 at §2a1 and §2b1 |
| rework 678 | UC-128 (UC-199) | success guarantee and retirements | already fixed (TRF-191) |
| rework 684 | UC-94, UC-119, UC-125, UC-126 (UC-187 §1a1, UC-193 §3, UC-194 §2, UC-192 §3) | cite BR-102 (BR-193) | already fixed (TRF-191) |
| rework 561 (logged, "still true") | ADR-176 | a successor as the subject of "supersedes" | question 3 |
| rework 614, 712, 751 | UI-96 (UI-49's line), UI-90 | keyed sections of UI records | left out: waits on the service reading UI sections (reification) |
| rework 556, 574 | ADR-188, ADR-168 (ADR-193) | a uses edge from no section; UL-31 named | left out: with ADR-193's retirement (ruling 11 on the group 1 sweep) |
| rework 640 | IO-150 | the source sentence | left out: kept "for now" (2026-12-09), for a business rule or ADR-108's successor |
| rework 514, 646 | none | no I/O record of a revision as sent | left out: an I/O record of its own, a later proposal |
| group-1 notes | IO-154 | undefined `name` | drafted |
| group-1 notes | SG-35, UC-171 §4 (SG-39, UC-199) | described cites edges | already fixed (TRF-192, TRF-193) |
| group-1 notes | BR-147, BR-172 (BR-186, BR-192) | example titles the register does not give | drafted |
| group-1 notes, reaching notes | BR-182 (BR-187) | example titles | already fixed (TRF-191) |
| group-1 notes | most business rules | uses edges held from no section while examples bracket the terms | drafted: 38 records, 112 edges added from a section, 75 moves (under the 100 bound) |
| group-1 notes | IO-122 (IO-163) | example rule restates BR-128 | drafted |
| group-1 notes | UI-86 (UI-103) | examples name this system's rules | ruled (keep, BR-147 named); ADR-189 now says so |
| group-1 notes | recs-db exit 2 on a refused file | | left out: reification |
| group-1 notes | IO-152 (IO-159) title; SG-30 title | | settled by rulings |
| reaching notes | UC-181 §5b1 | fewer write rules | closed by ruling (1) |
| reaching notes | UL-114 | unreached | left out: owed by the form attachments proposal |
| placement notes | BR-171 (BR-187) examples | titles alone | already fixed (TRF-191) |
| placement notes | Send a proposal §1a1 | no UI record | already fixed (UI-101) |
| placement notes | UC-173 (UC-197) | described cites edges | already fixed (TRF-193) |
| stale-text notes | UI-94 (UI-104) | `[[SG-28][…]]` | already fixed (TRF-193) |
| six-terms notes | citers' words keep old identifiers | | already fixed: the service rewrote them; no standing text names a non-standing record (scan below) |

## Interpretations made

- ADR-189: the ruling on the revised group 1 sweep (UI-86's example keeps
  naming BR-147, a lending library having no rules about proposals) settles
  what an example does; the sentence is the drafter's. "Role", not "part", so
  the word is not read as a section. The new consequence says why such an
  example goes stale: its text names the record in backticks, which no move
  rewrites.
- IO-154: the header now names where every rule the grammar uses and does not
  define comes from (title and text from IO-126, reason from IO-158), beside
  the `name` the notes logged. Each new rule is its own entry under "Each
  rule:", as an entry naming several keys is one section per key (ruling on
  the I/O form draft).
- IO-163: the example rule is the register's EX-12 ("A loan renews twice"),
  whose title the writer line already quotes; the Given/When/Then is a
  borrower's, not Ola's, since the rule is the library's.
- BR-186: a withdrawn use case other than the one superseded was needed
  (examples 6 and 9); `EX-3: Renew a loan`, superseded by `EX-15`, as the
  register's lineage gives, cites `EX-59: Lend a book`, which Ola's proposal
  supersedes. Examples 1 to 5, 7, 8 keep EX-3 as the record superseded.
- BR-192: a record a proposal proposes or a draft is named by its handle
  (?renewal-screen, ?loan), as IO-163's writer line gives; standing ones by
  the register (`EX-39: Date`, `EX-9: Back up the loans every night`). The
  third example's "never drawn twice" becomes "backed up every night", the
  decision EX-9 states.
- The uses-edge fix reads each business rule's sections as the store holds
  them (checked: the examples parsed from the text match the store's sections,
  key and text). A uses edge from no section is dropped only where the term is
  bracketed in an example and not in the rule's sentence; one held from no
  section whose term no bracket names is left as it is.

## Checks

- `timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/next-change/proposal.org`:
  needed 58, held 58, missing 0, extra 0 (75 before the rulings).
- `./recs-db check form ../rework-material/drafts/next-change/proposal.org`:
  "The change would be applied; nothing was written." (exit 0)
- Moves, by record superseded: ADR-189 7, BR-193 6, BR-151 4, UC-195 4,
  BR-160 3, BR-161 3, BR-173 3, BR-76 2, BR-127 2, BR-155 2, BR-167 2,
  BR-183 2, IO-154 2, IO-163 2, IO-150 1, BR-64, BR-114, BR-117, BR-118,
  BR-168, BR-175, BR-177, BR-178, BR-179, BR-186, BR-189, BR-192, BR-194 1
  each. Edges among the proposal's records
  are by handle (?io-163 cites ?adr-189; ?br-190 cites ?io-163 and others).
- Reachability (BR-183), walking every edge but supersedes from each use case
  of level User goal or Summary, with the proposal applied: 194 records, 190
  reached; unreached ADR-135, ADR-177, ADR-193, UL-114, the four held before.
  Every record of the proposal is reached, and none is cut off.
- Stale text: no standing record's text names a record that no longer stands
  (scan of all 194, EX, EXP and TRF left out; ADR-186's "UC-1, BR-12" are
  made-up shapes). After this proposal, UI-103's three examples name
  `BR-184`, `BR-185` and `BR-186` in backticks, which no move rewrites (see
  question 4).

## Questions for the record keeper

1. A move of a never-moved edge refused when the proposal is sent (rework 549).
   BR-186 refuses it only when the proposal is agreed to. Since TRF-191,
   recs-db refuses a moved supersede edge when it reads the file (IO-158's
   moved-edge); a moved edge of a withdrawn record, of a proposal, or of a
   record of an open proposal still passes Send a proposal and is refused only
   at Agree. (a) Send a proposal §2b1 (UC-195) cites BR-186 as well, and
   BR-186 says that refusal holds when the proposal is made or revised too,
   with an example; acceptance still checks, as records change in between.
   (b) Validate a proposal against the standing records (UC-187) gains an
   extension where the agent finds such a move before sending. (c) Leave it at
   acceptance. Recommendation: (a), the refusal comes before the review and
   the service already holds the rule; it is a service write rule to reify.
2. IO-150's writer sentence "recs-db writes the records, retirements and moves
   in the order the proposal file holds them" says what BR-138 says (rework
   648). (a) IO-150 keeps "recs-db writes no member that is not listed here."
   and drops the order, which BR-138 holds and which its "records" entry gives
   as form ("in the proposal's order"). (b) BR-138 drops its order clause and
   cites IO-150. (c) Both stand. Recommendation: (a), as a record cites
   rather than restates (BR-192) and who writes it belongs to the writers'
   records (ruling (7)).
3. ADR-176's subject (rework 561, logged "still true"): its Decision, "as a
   new record that supersedes it", reads with Superseded's verb sense as a new
   record that withdraws it and replaces it with other records. Ruling (10)
   kept the verb sense. A rough search finds a successor or a record as the
   subject of "supersedes" in at least 13 standing records (ADR-176, ADR-192,
   BR-179, BR-183, BR-186, BR-187, BR-188, DD-61, IO-126, UC-129, UC-193,
   UC-194, UI-87). (a) Leave them, closed by ruling (10). (b) ADR-176 alone
   reads "We will supersede an accepted record with a new record at every
   change to what it says, …". (c) A sweep of all of them. Recommendation:
   (a); changing one of thirteen leaves the rest reading as it does.
4. UI-103's examples name `BR-184`, `BR-185` and `BR-186` by record name in
   backticks; this proposal supersedes all three (BR-186 for its examples,
   the other two for their uses edges), so UI-103's text will name records no
   longer standing, as UI-100's did after TRF-191. (a) A successor of UI-103
   with the drawn identifiers once this proposal is accepted, as TRF-192 did.
   (b) Leave BR-184 and BR-185 out of the uses-edge fix (BR-186 still takes
   one, so (a) is owed anyway). Recommendation: (a).

## Faults found, not fixed

- Business rules that name records by a quoted title rather than the
  register's identifier and title (ADR-189), not logged in rework.org: BR-76
  ("Serve the records service over MCP"), BR-115, BR-118 (names this system's
  own titles: "Supersede a record", "Abandoned", "A record change is one
  commit of its own"), BR-128, BR-133, BR-173; BR-117, BR-167 and BR-194 quote
  titles of records drafted or listed in the example, which may be intended.
- rework.org still shows as open ([ ]) the items found already fixed above
  (513 aside): 533, 534, 536, 540, 546, 547, 548, 550, 564, 566, 572, 675,
  678, 684, and 526, 529, 537, 538, 539, 543, 551, 552, 553, 555, 557, 559,
  563, 570, 573, 580, 593 (each done by TRF-191 or TRF-194).


## Example renames, ruling (5)

```
===== BR-76
@@ -2 +2 @@
-Given Ola [[UL-130][proposed]] "Serve the records service over MCP" in one record change
+Given Ola [[UL-130][proposed]] `EX-78: Serve the catalogue over gRPC` in one record change
@@ -7 +7 @@
-Given no record "Serve the records service over MCP" exists
+Given Ola drafted the architectural decision ?grpc, which no proposal holds
===== BR-115
@@ -2,2 +2,2 @@
-Given the term "Loan" [[UL-133][stands]]
-When Ola proposes the term "Due date", which uses "Loan", and whose text cites "Loan" in double brackets with the word loan
+Given the term `EX-36: Loan` [[UL-133][stands]]
+When Ola proposes the term drafted as ?due-date, which uses `EX-36: Loan`, and whose text cites `EX-36: Loan` in double brackets with the word loan
@@ -7,3 +7,3 @@
-Given the term "Loan" stands
-When Ola proposes the term "Due date", which uses "Loan", and whose text says loan with no double brackets
-Then the system refuses the proposal, naming "Due date" and "Loan", as [[UI-103]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the term drafted as ?due-date, which uses `EX-36: Loan`, and whose text says loan with no double brackets
+Then the system refuses the proposal, naming ?due-date and `EX-36: Loan`, as [[UI-103]] gives
@@ -12,3 +12,3 @@
-Given the use case "Renew a loan" stands
-When Ola proposes the use case "Return a book", whose step 3 calls "Renew a loan" and says renews the loan with no double brackets
-Then the system refuses the proposal, naming "Return a book", its step 3 and "Renew a loan", as [[UI-103]] gives
+Given the use case `EX-3: Renew a loan` stands
+When Ola proposes the use case drafted as ?return-book, whose step 3 calls `EX-3: Renew a loan` and says renews the loan with no double brackets
+Then the system refuses the proposal, naming ?return-book, its step 3 and `EX-3: Renew a loan`, as [[UI-103]] gives
@@ -17,3 +17,3 @@
-Given the term "Loan" stands
-When Ola proposes the use case "Return a book", whose step 2 has a uses edge to "Loan", and whose text cites "Loan" in double brackets at its step 1 only
-Then the system refuses the proposal, naming "Return a book", its step 2 and "Loan", as [[UI-103]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the use case drafted as ?return-book, whose step 2 has a uses edge to `EX-36: Loan`, and whose text cites `EX-36: Loan` in double brackets at its step 1 only
+Then the system refuses the proposal, naming ?return-book, its step 2 and `EX-36: Loan`, as [[UI-103]] gives
@@ -22,3 +22,3 @@
-Given the term "Loan" stands
-When Ola proposes the UI record "The loan screen", which uses "Loan", and whose text cites "Loan" in double brackets only inside a block
-Then the system refuses the proposal, naming "The loan screen" and "Loan", as [[UI-103]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the UI record drafted as ?loan-screen, which uses `EX-36: Loan`, and whose text cites `EX-36: Loan` in double brackets only inside a block
+Then the system refuses the proposal, naming ?loan-screen and `EX-36: Loan`, as [[UI-103]] gives
@@ -27,3 +27,3 @@
-Given Ola's open proposal holds the term "Due date", which uses "Loan" and cites it in double brackets
-When Ola revises "Due date" so that it also uses the term "Loan period", and its text does not cite "Loan period" in double brackets
-Then the system refuses the revision, naming "Due date" and "Loan period", as [[UI-103]] gives
+Given Ola's open proposal holds the term `EX-37: Due date`, which uses `EX-36: Loan` and cites it in double brackets
+When Ola revises `EX-37: Due date` so that it also uses the term `EX-23: Renewal`, and its text does not cite `EX-23: Renewal` in double brackets
+Then the system refuses the revision, naming `EX-37: Due date` and `EX-23: Renewal`, as [[UI-103]] gives
@@ -32,2 +32,2 @@
-Given the standing use case "Return a book" uses the term "Loan", and its text does not cite "Loan" in double brackets
-When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
+Given the standing use case `EX-5: Return a book` uses the term `EX-36: Loan`, and its text does not cite `EX-36: Loan` in double brackets
+When Ola proposes the use case drafted as ?pay-fine, whose text cites `EX-5: Return a book` in double brackets, and which has an edge to it
@@ -37,2 +37,2 @@
-Given the term "Loan" and the use case "Renew a loan" stand
-When Ola proposes the use case "Return a book", whose step 3 has a uses edge to "Loan" and a calls edge to "Renew a loan", cites "Renew a loan" in double brackets with the words renews the loan, and says loan nowhere else
+Given the term `EX-36: Loan` and the use case `EX-3: Renew a loan` stand
+When Ola proposes the use case drafted as ?return-book, whose step 3 has a uses edge to `EX-36: Loan` and a calls edge to `EX-3: Renew a loan`, cites `EX-3: Renew a loan` in double brackets with the words renews the loan, and says loan nowhere else
@@ -42,2 +42,2 @@
-Given the term "Borrower" stands
-When Ola proposes the use case "Return a book", which uses "Borrower", whose primary actor is Borrower, and whose text cites "Borrower" in no double brackets
+Given the term `EX-19: Borrower` stands
+When Ola proposes the use case drafted as ?return-book, which uses `EX-19: Borrower`, whose primary actor is Borrower, and whose text cites `EX-19: Borrower` in no double brackets
===== BR-118
@@ -1,4 +1,4 @@
-1. The one where a [[UL-133][standing record]] says rejected
-Given the standing use case "Supersede a record" reads "Agent marks the successor rejected"
-When Ola [[UL-130][proposes]] the [[UL-15][term]] "Abandoned" for a proposed record that is not [[UL-131][accepted]]
-Then the sentence of "Supersede a record" is invalidated by the record change
+1. The one where a [[UL-133][standing record]] says refused
+Given the standing use case `EX-3: Renew a loan` reads "The librarian marks the renewal refused"
+When Ola [[UL-130][proposes]] the [[UL-15][term]] drafted as ?declined for a renewal the library does not grant
+Then the sentence of `EX-3: Renew a loan` is invalidated by the record change
@@ -6,3 +6,3 @@
-2. The one where a withdrawn record says rejected
-Given the withdrawn architectural decision "A record change is one commit of its own" reads "before the one that accepts or rejects it"
-When Ola proposes the term "Abandoned" for a proposed record that is not accepted
+2. The one where a withdrawn record says refused
+Given the withdrawn architectural decision `EX-4: Use pub/sub for overdue notices` reads "a refused renewal is sent as a notice"
+When Ola proposes the term drafted as ?declined for a renewal the library does not grant
@@ -11,3 +11,3 @@
-3. The one where an abandoned record says rejected
-Given an abandoned business rule reads "A declined proposal is rejected"
-When Ola proposes the term "Abandoned" for a proposed record that is not accepted
+3. The one where an abandoned record says refused
+Given the abandoned business rule `EX-80: A loan is due back after thirty days` reads "a renewal past thirty days is refused"
+When Ola proposes the term drafted as ?declined for a renewal the library does not grant
@@ -16,3 +16,3 @@
-4. The one where a plan says rejected
-Given a plan reads "mark the declined proposal rejected"
-When Ola proposes the term "Abandoned" for a proposed record that is not accepted
+4. The one where a plan says refused
+Given a plan reads "mark the late renewal refused"
+When Ola proposes the term drafted as ?declined for a renewal the library does not grant
===== BR-128
@@ -2,3 +2,3 @@
-Given the bounded context "Lending" [[UL-133][stands]]
-When Ola proposes the term "Loan" in "Lending"
-Then the system makes the [[UL-73][proposal]], and "Loan" belongs to "Lending"
+Given the bounded context `EX-2: Lending` [[UL-133][stands]]
+When Ola proposes the term drafted as ?loan in `EX-2: Lending`
+Then the system makes the [[UL-73][proposal]], and ?loan belongs to `EX-2: Lending`
@@ -7,3 +7,3 @@
-Given the bounded context "Lending" stands
-When Ola proposes the term "Loan" in no bounded context
-Then the system refuses the proposal, naming "Loan", as [[UI-103]] gives
+Given the bounded context `EX-2: Lending` stands
+When Ola proposes the term drafted as ?loan in no bounded context
+Then the system refuses the proposal, naming ?loan, as [[UI-103]] gives
@@ -12,3 +12,3 @@
-Given the bounded contexts "Lending" and "Finance" stand
-When Ola proposes the term "Loan" in both "Lending" and "Finance"
-Then the system refuses the proposal, naming "Loan", as [[UI-103]] gives
+Given the bounded context `EX-2: Lending` and another bounded context stand
+When Ola proposes the term drafted as ?loan in both
+Then the system refuses the proposal, naming ?loan, as [[UI-103]] gives
@@ -17,3 +17,3 @@
-Given the term "Loan" belongs to "Lending", and the bounded context "Finance" stands
-When Mara proposes a term "Loan" in "Finance"
-Then the system makes the proposal, and the two terms "Loan" each belong to their own bounded context
+Given the term `EX-36: Loan` belongs to `EX-2: Lending`, and another bounded context stands
+When Mara proposes the term drafted as ?loan, spelled Loan, in that other bounded context
+Then the system makes the proposal, and the two terms spelled Loan each belong to their own bounded context
@@ -22,3 +22,3 @@
-Given Ola's open proposal proposes the term "Loan" in "Lending"
-When Ola revises the proposal so that "Loan" is in no bounded context
-Then the system refuses the revision, naming "Loan", as [[UI-103]] gives
+Given Ola's open proposal proposes the term `EX-36: Loan` in `EX-2: Lending`
+When Ola revises the proposal so that `EX-36: Loan` is in no bounded context
+Then the system refuses the revision, naming `EX-36: Loan`, as [[UI-103]] gives
===== BR-133
@@ -2,3 +2,3 @@
-Given no record "Loan" exists
-When Ola proposes the [[UL-15][term]] "Loan" in Ola's proposal
-Then "Loan" is proposed by Ola's proposal
+Given no term of `EX-2: Lending` is titled Loan
+When Ola proposes the [[UL-15][term]] drafted as ?loan in Ola's proposal
+Then ?loan is proposed by Ola's proposal
@@ -7,2 +7,2 @@
-Given Mara's open proposal proposes the term "Loan"
-When Ola revises Ola's own proposal to add "Loan"
+Given Mara's open proposal proposes the term `EX-36: Loan`
+When Ola revises Ola's own proposal to add `EX-36: Loan`
===== BR-173
@@ -2,2 +2,2 @@
-Given the term "Loan" belongs to "Lending", and no term of "Lending" is spelled "Checkout"
-When Ola [[UL-130][proposes]] a [[UL-50][successor]] of "Loan" spelled "Checkout" in "Lending"
+Given the term `EX-36: Loan` belongs to `EX-2: Lending`, and no term of `EX-2: Lending` is spelled "Checkout"
+When Ola [[UL-130][proposes]] a [[UL-50][successor]] of `EX-36: Loan` spelled "Checkout" in `EX-2: Lending`
@@ -7,3 +7,3 @@
-Given the terms "Loan" and "Checkout" belong to "Lending"
-When Ola proposes a successor of "Loan" spelled "Checkout" in "Lending"
-Then the system refuses the proposal, naming "Checkout", as [[UI-103]] gives
+Given the terms `EX-36: Loan` and `EX-24: Hold` belong to `EX-2: Lending`
+When Ola proposes a successor of `EX-36: Loan` spelled "Hold" in `EX-2: Lending`
+Then the system refuses the proposal, naming "Hold", as [[UI-103]] gives
@@ -12,2 +12,2 @@
-Given the term "Loan" belongs to "Lending", and the term "Checkout" belongs to "Finance"
-When Ola proposes a successor of "Loan" spelled "Checkout" in "Lending"
+Given the term `EX-36: Loan` belongs to `EX-2: Lending`, and a term spelled "Checkout" belongs to another bounded context
+When Ola proposes a successor of `EX-36: Loan` spelled "Checkout" in `EX-2: Lending`
@@ -17,3 +17,3 @@
-Given the term "Checkout" belongs to "Lending"
-When Ola proposes a new term "Checkout" in "Lending"
-Then the system refuses the proposal, naming "Checkout", as [[UI-103]] gives
+Given the term `EX-24: Hold` belongs to `EX-2: Lending`
+When Ola proposes a new term spelled "Hold" in `EX-2: Lending`
+Then the system refuses the proposal, naming "Hold", as [[UI-103]] gives
@@ -22,2 +22,2 @@
-Given the terms "Loan" and "Checkout" belong to "Lending"
-When Ola proposes, in one proposal, a successor of "Checkout" spelled "Issue" and a successor of "Loan" spelled "Checkout", both in "Lending"
+Given the terms `EX-36: Loan` and `EX-24: Hold` belong to `EX-2: Lending`
+When Ola proposes, in one proposal, a successor of `EX-24: Hold` spelled "Claim" and a successor of `EX-36: Loan` spelled "Hold", both in `EX-2: Lending`
@@ -27 +27 @@
-Given Ola's open proposal and Mara's open proposal each propose a term "Checkout" in "Lending", and no term of "Lending" is spelled "Checkout"
+Given Ola's open proposal and Mara's open proposal each propose a term spelled "Checkout" in `EX-2: Lending`, and no term of `EX-2: Lending` is spelled "Checkout"
@@ -32,3 +32,3 @@
-Given the term "Checkout" belongs to "Lending"
-When Ola proposes a new term "checkout" in "Lending"
-Then the system refuses the proposal, naming "checkout", as [[UI-103]] gives
+Given the term `EX-24: Hold` belongs to `EX-2: Lending`
+When Ola proposes a new term spelled "hold" in `EX-2: Lending`
+Then the system refuses the proposal, naming "hold", as [[UI-103]] gives
```

## Changed lines

Each successor against the standing text (unified diff, no context; handles
read back as identifiers), then its edges added (+) and dropped (-). A
business rule with no text line here changed only its edges.

```
===== ADR-189 Name only the knowledge base's made-up records in an example
@@ -4 +4 @@
-We will name, in an example or a sample in a [[UL-141][record's]] text, only the made-up records the [[UL-122][knowledge base]] gives under "Each made-up record an example names has one identifier, one title and one category", each by the [[UL-126][identifier]] and the [[UL-102][title]] it gives there, and an example's [[UL-73][proposal]] by an [[UL-127][identifier]] of "EXP", "-" and a number.
+We will name, in an example or a sample in a [[UL-141][record's]] text, only the made-up records the [[UL-122][knowledge base]] gives under "Each made-up record an example names has one identifier, one title and one category", each by the [[UL-126][identifier]] and the [[UL-102][title]] it gives there, and an example's [[UL-73][proposal]] by an [[UL-127][identifier]] of "EXP", "-" and a number. Where no made-up record can fill a role in an example, only a [[UL-141][record]] of the [[UL-121][records store]], as only a business rule of the records store can refuse a [[UL-103][record change]] in an example of the reply that says why, the example names that record by its [[UL-128][record name]], and every other record it names is a made-up one.
@@ -6 +6 @@
-One identifier names one made-up record in every example, and no example reads as a record or a [[UL-73][proposal]] of the [[UL-121][records store]].
+One identifier names one made-up record in every example, and no example reads as a record or a [[UL-73][proposal]] of the [[UL-121][records store]] but one that names it for a role only it can fill. The record that holds such an example takes a [[UL-50][successor]] when the record it names does, as the example names it by an [[UL-126][identifier]] no move of an [[UL-142][edge]] rewrites.
  edge + USES UL-103 from Decision
  edge + USES UL-121 from Decision
  edge + USES UL-126 from Consequences
  edge + USES UL-128 from Decision
  edge + USES UL-142 from Consequences
  edge + USES UL-50 from Consequences
===== BR-64 New terms wait for the record keeper's agreement
  edge + USES UL-110 from 1
  edge - USES UL-110
===== BR-76 One status change per record per record change
@@ -4 +4 @@
-Given Ola [[UL-130][proposed]] "Serve the records service over MCP" in one record change
+Given Ola [[UL-130][proposed]] `EX-78: Serve the catalogue over gRPC` in one record change
@@ -9 +9 @@
-Given no record "Serve the records service over MCP" exists
+Given Ola drafted the architectural decision ?grpc, which no proposal holds
  edge + USES UL-130 from 1
  edge + USES UL-131 from 1
  edge - USES UL-130
  edge - USES UL-131
===== BR-114 A candidate word is spelled like no term of its bounded context
  edge + USES UL-110 from 1
  edge + USES UL-141 from 1
  edge - USES UL-110
  edge - USES UL-141
===== BR-115 A proposed record's text cites each term used and use case called
@@ -4,2 +4,2 @@
-Given the term "Loan" [[UL-133][stands]]
-When Ola proposes the term "Due date", which uses "Loan", and whose text cites "Loan" in double brackets with the word loan
+Given the term `EX-36: Loan` [[UL-133][stands]]
+When Ola proposes the term drafted as ?due-date, which uses `EX-36: Loan`, and whose text cites `EX-36: Loan` in double brackets with the word loan
@@ -9,3 +9,3 @@
-Given the term "Loan" stands
-When Ola proposes the term "Due date", which uses "Loan", and whose text says loan with no double brackets
-Then the system refuses the proposal, naming "Due date" and "Loan", as [[UI-103]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the term drafted as ?due-date, which uses `EX-36: Loan`, and whose text says loan with no double brackets
+Then the system refuses the proposal, naming ?due-date and `EX-36: Loan`, as [[UI-103]] gives
@@ -14,3 +14,3 @@
-Given the use case "Renew a loan" stands
-When Ola proposes the use case "Return a book", whose step 3 calls "Renew a loan" and says renews the loan with no double brackets
-Then the system refuses the proposal, naming "Return a book", its step 3 and "Renew a loan", as [[UI-103]] gives
+Given the use case `EX-3: Renew a loan` stands
+When Ola proposes the use case drafted as ?return-book, whose step 3 calls `EX-3: Renew a loan` and says renews the loan with no double brackets
+Then the system refuses the proposal, naming ?return-book, its step 3 and `EX-3: Renew a loan`, as [[UI-103]] gives
@@ -19,3 +19,3 @@
-Given the term "Loan" stands
-When Ola proposes the use case "Return a book", whose step 2 has a uses edge to "Loan", and whose text cites "Loan" in double brackets at its step 1 only
-Then the system refuses the proposal, naming "Return a book", its step 2 and "Loan", as [[UI-103]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the use case drafted as ?return-book, whose step 2 has a uses edge to `EX-36: Loan`, and whose text cites `EX-36: Loan` in double brackets at its step 1 only
+Then the system refuses the proposal, naming ?return-book, its step 2 and `EX-36: Loan`, as [[UI-103]] gives
@@ -24,3 +24,3 @@
-Given the term "Loan" stands
-When Ola proposes the UI record "The loan screen", which uses "Loan", and whose text cites "Loan" in double brackets only inside a block
-Then the system refuses the proposal, naming "The loan screen" and "Loan", as [[UI-103]] gives
+Given the term `EX-36: Loan` stands
+When Ola proposes the UI record drafted as ?loan-screen, which uses `EX-36: Loan`, and whose text cites `EX-36: Loan` in double brackets only inside a block
+Then the system refuses the proposal, naming ?loan-screen and `EX-36: Loan`, as [[UI-103]] gives
@@ -29,3 +29,3 @@
-Given Ola's open proposal holds the term "Due date", which uses "Loan" and cites it in double brackets
-When Ola revises "Due date" so that it also uses the term "Loan period", and its text does not cite "Loan period" in double brackets
-Then the system refuses the revision, naming "Due date" and "Loan period", as [[UI-103]] gives
+Given Ola's open proposal holds the term `EX-37: Due date`, which uses `EX-36: Loan` and cites it in double brackets
+When Ola revises `EX-37: Due date` so that it also uses the term `EX-23: Renewal`, and its text does not cite `EX-23: Renewal` in double brackets
+Then the system refuses the revision, naming `EX-37: Due date` and `EX-23: Renewal`, as [[UI-103]] gives
@@ -34,2 +34,2 @@
-Given the standing use case "Return a book" uses the term "Loan", and its text does not cite "Loan" in double brackets
-When Ola proposes the use case "Pay a fine", whose text cites "Return a book" in double brackets, and which has an edge to it
+Given the standing use case `EX-5: Return a book` uses the term `EX-36: Loan`, and its text does not cite `EX-36: Loan` in double brackets
+When Ola proposes the use case drafted as ?pay-fine, whose text cites `EX-5: Return a book` in double brackets, and which has an edge to it
@@ -39,2 +39,2 @@
-Given the term "Loan" and the use case "Renew a loan" stand
-When Ola proposes the use case "Return a book", whose step 3 has a uses edge to "Loan" and a calls edge to "Renew a loan", cites "Renew a loan" in double brackets with the words renews the loan, and says loan nowhere else
+Given the term `EX-36: Loan` and the use case `EX-3: Renew a loan` stand
+When Ola proposes the use case drafted as ?return-book, whose step 3 has a uses edge to `EX-36: Loan` and a calls edge to `EX-3: Renew a loan`, cites `EX-3: Renew a loan` in double brackets with the words renews the loan, and says loan nowhere else
@@ -44,2 +44,2 @@
-Given the term "Borrower" stands
-When Ola proposes the use case "Return a book", which uses "Borrower", whose primary actor is Borrower, and whose text cites "Borrower" in no double brackets
+Given the term `EX-19: Borrower` stands
+When Ola proposes the use case drafted as ?return-book, which uses `EX-19: Borrower`, whose primary actor is Borrower, and whose text cites `EX-19: Borrower` in no double brackets
  edge + USES UL-133 from 1
  edge - USES UL-133
===== BR-117 A record's title is short and tells its reader why and when to open it
  edge + USES UL-100 from 1
  edge - USES UL-100
===== BR-118 Withdrawn or abandoned records and plans hold no invalidated sentence
@@ -3,4 +3,4 @@
-1. The one where a [[UL-133][standing record]] says rejected
-Given the standing use case "Supersede a record" reads "Agent marks the successor rejected"
-When Ola [[UL-130][proposes]] the [[UL-15][term]] "Abandoned" for a proposed record that is not [[UL-131][accepted]]
-Then the sentence of "Supersede a record" is invalidated by the record change
+1. The one where a [[UL-133][standing record]] says refused
+Given the standing use case `EX-3: Renew a loan` reads "The librarian marks the renewal refused"
+When Ola [[UL-130][proposes]] the [[UL-15][term]] drafted as ?declined for a renewal the library does not grant
+Then the sentence of `EX-3: Renew a loan` is invalidated by the record change
@@ -8,3 +8,3 @@
-2. The one where a withdrawn record says rejected
-Given the withdrawn architectural decision "A record change is one commit of its own" reads "before the one that accepts or rejects it"
-When Ola proposes the term "Abandoned" for a proposed record that is not accepted
+2. The one where a withdrawn record says refused
+Given the withdrawn architectural decision `EX-4: Use pub/sub for overdue notices` reads "a refused renewal is sent as a notice"
+When Ola proposes the term drafted as ?declined for a renewal the library does not grant
@@ -13,3 +13,3 @@
-3. The one where an abandoned record says rejected
-Given an abandoned business rule reads "A declined proposal is rejected"
-When Ola proposes the term "Abandoned" for a proposed record that is not accepted
+3. The one where an abandoned record says refused
+Given the abandoned business rule `EX-80: A loan is due back after thirty days` reads "a renewal past thirty days is refused"
+When Ola proposes the term drafted as ?declined for a renewal the library does not grant
@@ -18,3 +18,3 @@
-4. The one where a plan says rejected
-Given a plan reads "mark the declined proposal rejected"
-When Ola proposes the term "Abandoned" for a proposed record that is not accepted
+4. The one where a plan says refused
+Given a plan reads "mark the late renewal refused"
+When Ola proposes the term drafted as ?declined for a renewal the library does not grant
  edge + USES UL-130 from 1
  edge + USES UL-133 from 1
  edge + USES UL-15 from 1
  edge - USES UL-130
  edge - USES UL-131
  edge - USES UL-133
  edge - USES UL-15
===== BR-126 recs-db reads no line of a block as a heading, edge or section
  edge + USES UL-129 from 2
  edge + USES UL-73 from 1
  edge - USES UL-129
  edge - USES UL-73
===== BR-127 A proposal is accepted or abandoned once
  edge + USES UL-103 from 2
  edge + USES UL-132 from 2
  edge + USES UL-140 from 2
  edge - USES UL-103
===== BR-128 A term belongs to one bounded context
@@ -4,3 +4,3 @@
-Given the bounded context "Lending" [[UL-133][stands]]
-When Ola proposes the term "Loan" in "Lending"
-Then the system makes the [[UL-73][proposal]], and "Loan" belongs to "Lending"
+Given the bounded context `EX-2: Lending` [[UL-133][stands]]
+When Ola proposes the term drafted as ?loan in `EX-2: Lending`
+Then the system makes the [[UL-73][proposal]], and ?loan belongs to `EX-2: Lending`
@@ -9,3 +9,3 @@
-Given the bounded context "Lending" stands
-When Ola proposes the term "Loan" in no bounded context
-Then the system refuses the proposal, naming "Loan", as [[UI-103]] gives
+Given the bounded context `EX-2: Lending` stands
+When Ola proposes the term drafted as ?loan in no bounded context
+Then the system refuses the proposal, naming ?loan, as [[UI-103]] gives
@@ -14,3 +14,3 @@
-Given the bounded contexts "Lending" and "Finance" stand
-When Ola proposes the term "Loan" in both "Lending" and "Finance"
-Then the system refuses the proposal, naming "Loan", as [[UI-103]] gives
+Given the bounded context `EX-2: Lending` and another bounded context stand
+When Ola proposes the term drafted as ?loan in both
+Then the system refuses the proposal, naming ?loan, as [[UI-103]] gives
@@ -19,3 +19,3 @@
-Given the term "Loan" belongs to "Lending", and the bounded context "Finance" stands
-When Mara proposes a term "Loan" in "Finance"
-Then the system makes the proposal, and the two terms "Loan" each belong to their own bounded context
+Given the term `EX-36: Loan` belongs to `EX-2: Lending`, and another bounded context stands
+When Mara proposes the term drafted as ?loan, spelled Loan, in that other bounded context
+Then the system makes the proposal, and the two terms spelled Loan each belong to their own bounded context
@@ -24,3 +24,3 @@
-Given Ola's open proposal proposes the term "Loan" in "Lending"
-When Ola revises the proposal so that "Loan" is in no bounded context
-Then the system refuses the revision, naming "Loan", as [[UI-103]] gives
+Given Ola's open proposal proposes the term `EX-36: Loan` in `EX-2: Lending`
+When Ola revises the proposal so that `EX-36: Loan` is in no bounded context
+Then the system refuses the revision, naming `EX-36: Loan`, as [[UI-103]] gives
  edge + USES UL-130 from 1
  edge + USES UL-133 from 1
  edge + USES UL-73 from 1
  edge - USES UL-130
  edge - USES UL-133
  edge - USES UL-73
===== BR-131 recs-db refuses a file that shows it would break an invariant
  edge + USES UL-15 from 1
  edge - USES UL-15
===== BR-133 A proposed record belongs to one proposal
@@ -4,3 +4,3 @@
-Given no record "Loan" exists
-When Ola proposes the [[UL-15][term]] "Loan" in Ola's proposal
-Then "Loan" is proposed by Ola's proposal
+Given no term of `EX-2: Lending` is titled Loan
+When Ola proposes the [[UL-15][term]] drafted as ?loan in Ola's proposal
+Then ?loan is proposed by Ola's proposal
@@ -9,2 +9,2 @@
-Given Mara's open proposal proposes the term "Loan"
-When Ola revises Ola's own proposal to add "Loan"
+Given Mara's open proposal proposes the term `EX-36: Loan`
+When Ola revises Ola's own proposal to add `EX-36: Loan`
  edge + USES UL-15 from 1
  edge - USES UL-15
===== BR-138 recs-db sends a file's records as the file holds them
  edge + USES UL-15 from 2
  edge + USES UL-73 from 1
  edge - USES UL-15
  edge - USES UL-73
===== BR-151 Only standing records count in a decision
  edge + USES UL-130 from 2
  edge + USES UL-141 from 1
  edge - USES UL-130
  edge - USES UL-141
===== BR-155 An updated edge names the successor sections its record rests on
  edge + USES UL-110 from 1
  edge + USES UL-129 from 1
  edge + USES UL-15 from 3
  edge + USES UL-68 from 5
  edge - USES UL-110
  edge - USES UL-129
  edge - USES UL-15
  edge - USES UL-68
===== BR-160 A successor replaces only a standing record
  edge + USES UL-130 from 1
  edge + USES UL-131 from 2
  edge + USES UL-132 from 3
  edge + USES UL-135 from 5
  edge + USES UL-141 from 1
  edge + USES UL-50 from 1
  edge + USES UL-73 from 1
  edge + USES UL-75 from 5
  edge - USES UL-130
  edge - USES UL-131
  edge - USES UL-132
  edge - USES UL-135
  edge - USES UL-141
  edge - USES UL-50
  edge - USES UL-73
  edge - USES UL-75
===== BR-161 A proposal retires only a standing record
  edge + USES UL-130 from 1
  edge + USES UL-131 from 3
  edge + USES UL-132 from 2
  edge + USES UL-141 from 1
  edge + USES UL-50 from 3
  edge + USES UL-73 from 1
  edge + USES UL-75 from 2
  edge - USES UL-130
  edge - USES UL-131
  edge - USES UL-132
  edge - USES UL-141
  edge - USES UL-50
  edge - USES UL-73
  edge - USES UL-75
===== BR-165 A proposal has a title
  edge + USES UL-130 from 1
  edge + USES UL-133 from 1
  edge + USES UL-135 from 1
  edge - USES UL-130
  edge - USES UL-133
  edge - USES UL-135
===== BR-166 A file or object is read in any case or order only where this rule says
  edge + USES UL-138 from 2
  edge + USES UL-15 from 1
  edge + USES UL-73 from 1
  edge + USES UL-75 from 4
  edge - USES UL-138
  edge - USES UL-15
  edge - USES UL-73
  edge - USES UL-75
===== BR-167 An abandoned record keeps its text and its identifier
  edge + USES UL-130 from 1
  edge + USES UL-140 from 1
  edge + USES UL-73 from 1
  edge - USES UL-130
  edge - USES UL-140
  edge - USES UL-73
===== BR-168 A record a revision removes from its proposal is abandoned
  edge + USES UL-126 from 1
  edge + USES UL-130 from 1
  edge + USES UL-133 from 3
  edge + USES UL-135 from 3
  edge + USES UL-15 from 1
  edge + USES UL-75 from 3
  edge - USES UL-126
  edge - USES UL-130
  edge - USES UL-133
  edge - USES UL-135
  edge - USES UL-15
  edge - USES UL-75
===== BR-173 No two terms of one bounded context are spelled alike
@@ -4,2 +4,2 @@
-Given the term "Loan" belongs to "Lending", and no term of "Lending" is spelled "Checkout"
-When Ola [[UL-130][proposes]] a [[UL-50][successor]] of "Loan" spelled "Checkout" in "Lending"
+Given the term `EX-36: Loan` belongs to `EX-2: Lending`, and no term of `EX-2: Lending` is spelled "Checkout"
+When Ola [[UL-130][proposes]] a [[UL-50][successor]] of `EX-36: Loan` spelled "Checkout" in `EX-2: Lending`
@@ -9,3 +9,3 @@
-Given the terms "Loan" and "Checkout" belong to "Lending"
-When Ola proposes a successor of "Loan" spelled "Checkout" in "Lending"
-Then the system refuses the proposal, naming "Checkout", as [[UI-103]] gives
+Given the terms `EX-36: Loan` and `EX-24: Hold` belong to `EX-2: Lending`
+When Ola proposes a successor of `EX-36: Loan` spelled "Hold" in `EX-2: Lending`
+Then the system refuses the proposal, naming "Hold", as [[UI-103]] gives
@@ -14,2 +14,2 @@
-Given the term "Loan" belongs to "Lending", and the term "Checkout" belongs to "Finance"
-When Ola proposes a successor of "Loan" spelled "Checkout" in "Lending"
+Given the term `EX-36: Loan` belongs to `EX-2: Lending`, and a term spelled "Checkout" belongs to another bounded context
+When Ola proposes a successor of `EX-36: Loan` spelled "Checkout" in `EX-2: Lending`
@@ -19,3 +19,3 @@
-Given the term "Checkout" belongs to "Lending"
-When Ola proposes a new term "Checkout" in "Lending"
-Then the system refuses the proposal, naming "Checkout", as [[UI-103]] gives
+Given the term `EX-24: Hold` belongs to `EX-2: Lending`
+When Ola proposes a new term spelled "Hold" in `EX-2: Lending`
+Then the system refuses the proposal, naming "Hold", as [[UI-103]] gives
@@ -24,2 +24,2 @@
-Given the terms "Loan" and "Checkout" belong to "Lending"
-When Ola proposes, in one proposal, a successor of "Checkout" spelled "Issue" and a successor of "Loan" spelled "Checkout", both in "Lending"
+Given the terms `EX-36: Loan` and `EX-24: Hold` belong to `EX-2: Lending`
+When Ola proposes, in one proposal, a successor of `EX-24: Hold` spelled "Claim" and a successor of `EX-36: Loan` spelled "Hold", both in `EX-2: Lending`
@@ -29 +29 @@
-Given Ola's open proposal and Mara's open proposal each propose a term "Checkout" in "Lending", and no term of "Lending" is spelled "Checkout"
+Given Ola's open proposal and Mara's open proposal each propose a term spelled "Checkout" in `EX-2: Lending`, and no term of `EX-2: Lending` is spelled "Checkout"
@@ -34,3 +34,3 @@
-Given the term "Checkout" belongs to "Lending"
-When Ola proposes a new term "checkout" in "Lending"
-Then the system refuses the proposal, naming "checkout", as [[UI-103]] gives
+Given the term `EX-24: Hold` belongs to `EX-2: Lending`
+When Ola proposes a new term spelled "hold" in `EX-2: Lending`
+Then the system refuses the proposal, naming "hold", as [[UI-103]] gives
  edge + USES UL-130 from 1
  edge + USES UL-132 from 6
  edge + USES UL-136 from 5
  edge + USES UL-50 from 1
  edge + USES UL-73 from 1
  edge - USES UL-130
  edge - USES UL-132
  edge - USES UL-136
  edge - USES UL-50
  edge - USES UL-73
===== BR-175 Behaviour two or more use cases share is a subfunction each calls
  edge + CITES IO-162 from 1
  edge + USES UL-110 from 1
  edge + USES UL-50 from 1
  edge - CITES IO-162
  edge - USES UL-110
  edge - USES UL-50
===== BR-176 recs-db points the service's refusal at the named record's heading
  edge + USES UL-129 from 1
  edge + USES UL-136 from 1
  edge - USES UL-129
  edge - USES UL-136
===== BR-177 recs-db writes a review file whole, at the path asked for
  edge + USES UL-130 from 1
  edge + USES UL-135 from 1
  edge + USES UL-73 from 1
  edge - USES UL-130
  edge - USES UL-135
  edge - USES UL-73
===== BR-178 The agent acts on nothing a question leaves open until it is answered
  edge + USES UL-129 from 2
  edge + USES UL-50 from 1
  edge - USES UL-129
  edge - USES UL-50
===== BR-179 A proposal's records rest only on standing ones and one another
  edge + USES UL-129 from 1
  edge + USES UL-130 from 1
  edge + USES UL-131 from 5
  edge + USES UL-132 from 4
  edge + USES UL-135 from 6
  edge + USES UL-15 from 5
  edge + USES UL-50 from 4
  edge - USES UL-129
  edge - USES UL-130
  edge - USES UL-131
  edge - USES UL-132
  edge - USES UL-135
  edge - USES UL-15
  edge - USES UL-50
===== BR-180 recs-db writes the identifiers the service drew into the file
  edge + USES UL-130 from 1
  edge + USES UL-15 from 1
  edge - USES UL-130
  edge - USES UL-15
===== BR-183 A use case leads to each record a proposal adds or would cut off
  edge + USES UL-129 from 1
  edge + USES UL-50 from 1
  edge - USES UL-129
  edge - USES UL-50
===== BR-184 No citation joins a missing record or section
  edge + USES UL-130 from 1
  edge + USES UL-73 from 2
  edge - USES UL-130
  edge - USES UL-73
===== BR-185 A proposed record's text cites only records it has an edge to
  edge + USES UL-133 from 1
  edge + USES UL-15 from 1
  edge + USES UL-76 from 3
  edge - USES UL-133
  edge - USES UL-15
  edge - USES UL-76
===== BR-186 A proposal moves each standing record's edge to what it supersedes
@@ -1 +1 @@
-Rule: Leaving out the [[UL-142][edges]] of each [[UL-141][record]] the [[UL-73][proposal]] [[UL-136][supersedes]], a proposal is [[UL-132][accepted]] only while it holds a move of each edge of a [[UL-133][standing record]] to a record it supersedes: each edge by which the record [[UL-129][cites]], uses, calls or imports it, and each edge from a [[UL-15][term]] to it as the term's bounded context, each moved as [[ADR-195 §Decision]] gives. A supersede edge, a proposal's edges, as [[ADR-192 §Decision]] gives them, and the edges of a [[UL-134][withdrawn]] record or of a record of an open proposal are never moved: a proposal that holds a move of one is refused, naming the move.
+Rule: Leaving out the [[UL-142][edges]] of each [[UL-141][record]] the [[UL-73][proposal]] [[UL-136][supersedes]], a proposal is [[UL-132][accepted]] only while it holds a move of each edge of a [[UL-133][standing record]] to a record it supersedes: each edge by which the record [[UL-129][cites]], uses, calls or imports it, and each edge from a [[UL-15][term]] to it as the term's bounded context, each moved as [[ADR-195 §Decision]] gives. A supersede edge, a proposal's edges, as [[ADR-192 §Decision]] gives them, and the edges of a [[UL-134][withdrawn]] record or of a record of an open proposal are never moved: a proposal that holds a move of one is refused when it is made, revised or agreed to, naming the move.
@@ -4,2 +4,2 @@
-Given step 2 of the use case "Return a book" cites step 4 of "Renew a loan"
-  And Ola's proposal supersedes "Renew a loan", and moves that edge to step 5 of its [[UL-50][successor]]
+Given step 2 of the use case `EX-5: Return a book` cites step 4 of `EX-3: Renew a loan`
+  And Ola's proposal supersedes `EX-3: Renew a loan`, and moves that edge to step 5 of its [[UL-50][successor]]
@@ -7 +7 @@
-Then step 2 of "Return a book" cites step 5 of the successor
+Then step 2 of `EX-5: Return a book` cites step 5 of the successor
@@ -10,2 +10,2 @@
-Given step 2 of the use case "Return a book" cites step 4 of "Renew a loan"
-  And Ola's proposal supersedes "Renew a loan", and holds no move of that edge
+Given step 2 of the use case `EX-5: Return a book` cites step 4 of `EX-3: Renew a loan`
+  And Ola's proposal supersedes `EX-3: Renew a loan`, and holds no move of that edge
@@ -13 +13 @@
-Then the system refuses to accept it, naming "Return a book", the edge at its step 2, and "Renew a loan", as [[UI-103]] gives
+Then the system refuses to accept it, naming `EX-5: Return a book`, the edge at its step 2, and `EX-3: Renew a loan`, as [[UI-103]] gives
@@ -16,2 +16,2 @@
-Given Ola's proposal supersedes "Renew a loan", and moves each edge of a standing record to it
-  And Mara's use case "Pay a fine", whose step 3 cites "Renew a loan", has since been accepted
+Given Ola's proposal supersedes `EX-3: Renew a loan`, and moves each edge of a standing record to it
+  And Mara's use case `EX-71: Pay a fine`, whose step 3 cites `EX-3: Renew a loan`, has since been accepted
@@ -19 +19 @@
-Then the system refuses to accept it, naming "Pay a fine", the edge at its step 3, and "Renew a loan", as [[UI-103]] gives
+Then the system refuses to accept it, naming `EX-71: Pay a fine`, the edge at its step 3, and `EX-3: Renew a loan`, as [[UI-103]] gives
@@ -22 +22 @@
-Given step 2 of the use case "Return a book" cites step 4 of "Renew a loan"
+Given step 2 of the use case `EX-5: Return a book` cites step 4 of `EX-3: Renew a loan`
@@ -25 +25 @@
-Then "Return a book" and "Renew a loan" are superseded
+Then `EX-5: Return a book` and `EX-3: Renew a loan` are superseded
@@ -28,2 +28,2 @@
-Given the term "Loan" belongs to the bounded context "Lending"
-  And Ola's proposal supersedes "Lending", and holds no move of that edge
+Given the term `EX-36: Loan` belongs to the bounded context `EX-2: Lending`
+  And Ola's proposal supersedes `EX-2: Lending`, and holds no move of that edge
@@ -31 +31 @@
-Then the system refuses to accept it, naming "Loan", the edge to its bounded context, and "Lending", as [[UI-103]] gives
+Then the system refuses to accept it, naming `EX-36: Loan`, the edge to its bounded context, and `EX-2: Lending`, as [[UI-103]] gives
@@ -34,2 +34,2 @@
-Given step 2 of the withdrawn use case "Lend a reference book" cites step 4 of "Renew a loan"
-  And Ola's proposal supersedes "Renew a loan", and moves each edge of a standing record to it
+Given step 2 of the withdrawn use case `EX-3: Renew a loan`, superseded by `EX-15: Renew a loan for a fixed period`, cites step 4 of `EX-59: Lend a book`
+  And Ola's proposal supersedes `EX-59: Lend a book`, and moves each edge of a standing record to it
@@ -37 +37 @@
-Then Ola's proposal is accepted, and step 2 of "Lend a reference book" still cites step 4 of "Renew a loan"
+Then Ola's proposal is accepted, and step 2 of `EX-3: Renew a loan` still cites step 4 of `EX-59: Lend a book`
@@ -40,2 +40,2 @@
-Given step 3 of the use case "Pay a fine", in Mara's open proposal, cites "Renew a loan"
-  And Ola's proposal supersedes "Renew a loan", and moves each edge of a standing record to it
+Given step 3 of the use case `EX-71: Pay a fine`, in Mara's open proposal, cites `EX-3: Renew a loan`
+  And Ola's proposal supersedes `EX-3: Renew a loan`, and moves each edge of a standing record to it
@@ -43 +43 @@
-Then Ola's proposal is accepted, and step 3 of "Pay a fine" still cites "Renew a loan"
+Then Ola's proposal is accepted, and step 3 of `EX-71: Pay a fine` still cites `EX-3: Renew a loan`
@@ -46 +46 @@
-Given Ola's proposal supersedes "Renew a loan" with a successor, and moves each edge of a standing record to it
+Given Ola's proposal supersedes `EX-3: Renew a loan` with a successor, and moves each edge of a standing record to it
@@ -48 +48 @@
-Then the successor's supersede edge still names "Renew a loan"
+Then the successor's supersede edge still names `EX-3: Renew a loan`
@@ -51,2 +51,2 @@
-Given step 2 of the withdrawn use case "Lend a reference book" cites step 4 of "Renew a loan"
-  And Ola's proposal supersedes "Renew a loan", and moves that edge to step 5 of its successor
+Given step 2 of the withdrawn use case `EX-3: Renew a loan`, superseded by `EX-15: Renew a loan for a fixed period`, cites step 4 of `EX-59: Lend a book`
+  And Ola's proposal supersedes `EX-59: Lend a book`, and moves that edge to step 5 of its successor
@@ -54 +54,6 @@
-Then the system refuses to accept it, naming the move of the edge at step 2 of "Lend a reference book" to step 5 of the successor, as [[UI-103]] gives
+Then the system refuses to accept it, naming the move of the edge at step 2 of `EX-3: Renew a loan` to step 5 of the successor, as [[UI-103]] gives
+
+10. The one where the edge of a withdrawn use case is moved when the proposal is made
+Given step 2 of the withdrawn use case `EX-3: Renew a loan`, superseded by `EX-15: Renew a loan for a fixed period`, cites step 4 of `EX-59: Lend a book`
+When Ola proposes a successor of `EX-59: Lend a book`, and moves that edge to step 5 of the successor
+Then the system refuses the proposal, naming the move of the edge at step 2 of `EX-3: Renew a loan` to step 5 of the successor, as [[UI-103]] gives
  edge + CITES UI-103 from 10
===== BR-187 No chain of up to eleven edges leads back to its start
  edge + USES UL-129 from 1
  edge + USES UL-130 from 1
  edge + USES UL-133 from 1
  edge + USES UL-50 from 1
  edge - USES UL-129
  edge - USES UL-130
  edge - USES UL-133
  edge - USES UL-50
===== BR-188 A record has edges only to its category and those it points to
  edge + USES UL-129 from 1
  edge + USES UL-130 from 1
  edge + USES UL-133 from 1
  edge + USES UL-50 from 1
  edge - USES UL-129
  edge - USES UL-130
  edge - USES UL-133
  edge - USES UL-50
===== BR-189 A record holds one decision
  edge + USES UL-130 from 1
  edge - USES UL-130
===== BR-190 A file or object not wholly in its form is refused whole
  edge + USES UL-102 from 6
  edge + USES UL-121 from 6
  edge + USES UL-15 from 3
  edge + USES UL-75 from 6
  edge + USES UL-76 from 8
  edge - USES UL-102
  edge - USES UL-121
  edge - USES UL-15
  edge - USES UL-75
  edge - USES UL-76
===== BR-191 recs-db does not send a file twice
  edge + USES UL-15 from 2
  edge - USES UL-15
===== BR-192 A record cites another record rather than restate it
@@ -4,3 +4,3 @@
-Given the style guide record "A date is written day, month, year" [[UL-133][stands]]
-When Ola [[UL-130][proposes]] the UI record "The renewal screen", whose text says each date in it is written as "A date is written day, month, year" gives, citing it in double brackets
-Then a change to how a date is written is made in "A date is written day, month, year" alone, and "The renewal screen" follows it
+Given the style guide record `EX-39: Date` [[UL-133][stands]]
+When Ola [[UL-130][proposes]] the UI record drafted as ?renewal-screen, whose text says each date in it is written as `EX-39: Date` gives, citing it in double brackets
+Then a change to how a date is written is made in `EX-39: Date` alone, and ?renewal-screen follows it
@@ -9,3 +9,3 @@
-Given the style guide record "A date is written day, month, year" stands
-When Ola drafts the UI record "The renewal screen", whose text says each date in it is written as 3 March 2026 is, with no edge to "A date is written day, month, year"
-Then the draft breaks the rule; its text cites "A date is written day, month, year" in place of the example
+Given the style guide record `EX-39: Date` stands
+When Ola drafts the UI record ?renewal-screen, whose text says each date in it is written as 3 March 2026 is, with no edge to `EX-39: Date`
+Then the draft breaks the rule; its text cites `EX-39: Date` in place of the example
@@ -14,2 +14,2 @@
-Given the architectural decision "Never draw a loan number twice" stands
-When Ola drafts the term "Loan number" as "The number of a loan. It is never drawn twice."
+Given the architectural decision `EX-9: Back up the loans every night` stands
+When Ola drafts the term ?loan as "A book lent to a borrower. It is backed up every night."
  edge + USES UL-130 from 1
  edge + USES UL-133 from 1
  edge - USES UL-130
  edge - USES UL-133
===== BR-193 A sentence is invalidated only by a record change that applies where it does
  edge + USES UL-110 from 1
  edge + USES UL-129 from 3
  edge + USES UL-136 from 1
  edge - USES UL-110
  edge - USES UL-136
===== BR-194 A word cites a term only where its definition could replace it
  edge + USES UL-141 from 2
  edge - USES UL-141
===== IO-150 A proposal as sent to the service
@@ -40 +40 @@
-recs-db writes the records, retirements and moves in the order the proposal file holds them, and no member that is not listed here. Where it sends a retirement alone, from its retire command, source is the identifier of the record it retires.
+recs-db writes no member that is not listed here. Where it sends a retirement alone, from its retire command, source is the identifier of the record it retires.
===== IO-154 A review file
@@ -3 +3 @@
-Format: ABNF (RFC 5234), for a review file. h1 is as [[IO-126]] gives it, [[UL-126][identifier]] as [[IO-157]] gives it.
+Format: ABNF (RFC 5234), for a review file. h1, title and text are as [[IO-126]] gives them, [[UL-126][identifier]] and proposal-identifier as [[IO-157]] gives them, and proposal-title and reason as [[IO-158]] gives them.
@@ -9 +9 @@
-    keywords     = "#+TITLE: " name LF "#+STATUS: " status LF
+    keywords     = "#+TITLE: " proposal-identifier ": " proposal-title LF "#+STATUS: " status LF
@@ -13 +13,2 @@
-- name: the [[UL-73][proposal's]] name, its [[UL-127][identifier]] and its [[UL-138][title]].
+- proposal-identifier: the [[UL-73][proposal's]] [[UL-127][identifier]].
+- proposal-title: the proposal's [[UL-138][title]].
  edge + CITES IO-158
===== IO-163 The text of a business rule
@@ -22 +22 @@
-    Rule: Each term belongs to exactly one bounded context.
+    Rule: A loan renews twice.
@@ -24,4 +24,4 @@
-    1. The one where Ola proposes a term in no bounded context
-    Given the bounded context `EX-2: Lending` stands
-    When Ola proposes the term ?loan in no bounded context
-    Then the system refuses the proposal, naming ?loan
+    1. The one where a borrower renews a loan a third time
+    Given a borrower renewed a loan twice
+    When the borrower renews it again
+    Then the library refuses the renewal
@@ -33 +33 @@
-    Each term belongs to exactly one bounded context.
+    A loan renews twice.
@@ -35,4 +35,4 @@
-    1. The one where Ola proposes a term in no bounded context
-    Given the bounded context `EX-2: Lending` stands
-    When Ola proposes the term ?loan in no bounded context
-    Then the system refuses the proposal, naming ?loan
+    1. The one where a borrower renews a loan a third time
+    Given a borrower renewed a loan twice
+    When the borrower renews it again
+    Then the library refuses the renewal
===== UC-195 Send a proposal
@@ -29 +29 @@
-- 2b1: [[BR-184]]; [[BR-152]]; [[BR-76]]; [[BR-133]]; [[BR-179]]; [[BR-165]]; [[BR-188]]; [[BR-187]]; [[BR-183]]; [[BR-185]]; [[BR-115]]; [[BR-173]]; [[BR-128]]; [[BR-176]]
+- 2b1: [[BR-184]]; [[BR-152]]; [[BR-76]]; [[BR-133]]; [[BR-179]]; [[BR-165]]; [[BR-188]]; [[BR-187]]; [[BR-183]]; [[BR-185]]; [[BR-115]]; [[BR-173]]; [[BR-128]]; [[BR-176]]; [[BR-186]]
  edge + CITES BR-186 from 2b1
```
