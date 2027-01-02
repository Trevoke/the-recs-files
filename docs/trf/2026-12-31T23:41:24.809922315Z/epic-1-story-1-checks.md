# Reification checks: each edge is held once, and what is out of its form is put right once

Run these on a service and a records store made for them alone, both started empty, with a HOME, a RECS_STORE and a RECS_PLACE of their own, on a network of their own: never on the live service, never on port 4791, and never under the real `~/.local/share`. Run them in order: each goes on from the records the one before left. Checks 8 to 10 each take a fresh agent, in the same surroundings, that has the skill recs-writing-records of the merged reification to read and is told nothing of what is expected.

The identifiers in the files and commands (UC-1, BR-1, TRF-1 and so on) say which record or proposal is meant: where the service draws another, write that one instead. V1, V2 and V3 are versions noted on the way. `recs-db` is the merged reification's. A file is written as given, its lines from the margin.

1. **Two edges of one step come to be one.** Send `loans.org` with `recs-db propose loans.org`, and accept it with `recs-db accept TRF-1`; note the version it was accepted at as V1. The service draws BR-1 for `?twice` and UC-1 for `?renew`. Keep what `recs-db show UC-1`, `recs-db cites UC-1` and `recs-db cited-by BR-1` each answer, for check 2. Then send `loans-2.org`, which draws BR-2 for `?waits`, and accept it; note that version as V2.

   `loans.org`:

   ```org
   #+TITLE: Renew a loan
   #+SOURCE_RECORD: ?renew

   * ?twice A loan renews twice
   :PROPERTIES:
   :KIND: BR
   :END:
   Rule: A loan renews twice.

   1. The one where a borrower renews a loan a second time
   Given Ola renewed the loan of Dune once
   When Ola renews it again
   Then the library renews the loan

   2. The one where a borrower renews a loan a third time
   Given Ola renewed the loan of Dune twice
   When Ola renews it again
   Then the library refuses the renewal

   * ?renew Renew a loan
   :PROPERTIES:
   :KIND: UC
   :CITES: ?twice §1 from 2; ?twice §2 from 2; ?twice §2 from 3
   :END:
   ** Primary actor
   Borrower

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Borrower – wants to keep a book they are still reading.

   ** Main success scenario
   1. The borrower asks to renew a loan.
   2. The library renews it where [[?twice §1]] allows it and [[?twice §2]] does not refuse it.
   3. The library tells the borrower the new due date, or that [[?twice §2]] refuses the renewal.
   ```

   `loans-2.org`:

   ```org
   #+TITLE: Renew a loan unless another borrower waits
   #+SOURCE_RECORD: ?waits

   * ?waits A loan renews unless another borrower waits for the book
   :PROPERTIES:
   :KIND: BR
   :SUPERSEDES: BR-1
   :END:
   Rule: A loan renews unless another borrower waits for the book.

   1. The one where another borrower waits for the book
   Given Mara waits for Dune, which Ola has on loan
   When Ola renews the loan
   Then the library refuses the renewal

   * Move UC-1 Renew a loan
   :PROPERTIES:
   :CITES: BR-1 §1 from 2 to ?waits §1; BR-1 §2 from 2 to ?waits §1; BR-1 §2 from 3 to ?waits §1
   :END:
   ```

   Seen: both proposals are made and accepted. `recs-db cites UC-1` answers two lines and no more, step 2's edge once and step 3's own edge beside it:

   ```
   2 cites BR-2 §1: A loan renews unless another borrower waits for the book
   3 cites BR-2 §1: A loan renews unless another borrower waits for the book
   ```

   `recs-db cited-by BR-2` lists UC-1 once at 2 and once at 3. `recs-db show UC-1` still says `Accepted since` V1, so UC-1 took no successor; wherever its text cited BR-1 it now cites §1 of BR-2. This is `BR-323 §12: A proposal moves each standing record's edge to what it supersedes`, with `DD-67: Edge` for which edges are one, `ADR-225 §Decision, §Consequences: Move an edge to a superseded record's successor, in place` for the text and for no successor, and `UI-177: The reply that lists a record's edges` and `UI-148: The reply that lists the records with an edge to a record` for the lines.

2. **The records read back as they stood before the two edges came to be one.** Ask `recs-db show UC-1 --as-of V1`, `recs-db cites UC-1 --as-of V1` and `recs-db cited-by BR-1 --as-of V1`. Seen: the text, the sections and the edges are those kept in check 1. Step 2 has both its edges again, and its text cites §1 of BR-1 and then §2 of BR-1, each in its own place:

   ```
   2 cites BR-1 §1: A loan renews twice
   2 cites BR-1 §2: A loan renews twice
   3 cites BR-1 §2: A loan renews twice
   ```

   This is `ADR-191 §Consequences: Keep a node for each move of an edge`: a record, its edges and its text are read back exactly as they stood.

3. **A read with Cypher finds the two edges as of then, and one now.** Run this query four ways: as it stands, with `--all`, with `--as-of V1`, and with `--as-of V1 --all`:

   ```
   recs-db read "MATCH (u:Record {id: 'UC-1'})-[:HAS_SECTION]->(s:Section {key: '2'})-[:CITES]->(r:Record) RETURN r.id AS id, s.text AS text"
   ```

   Seen: as it stands, and with `--all`, one row, whose id is BR-2 and whose text cites BR-2 and nowhere BR-1. With `--as-of V1`, and with `--as-of V1 --all`, two rows, each with the id BR-1 and the text of step 2 as it was in check 1, citing §1 and §2 of BR-1. This is `BR-322 §2, §3: A read with Cypher finds only records that stand, unless asked for all` and `UI-165: The reply recs-db gives to a read with Cypher`.

4. **The records still read back once the one edge has moved on again.** Send `loans-3.org`, which draws BR-3 for `?day`, and accept it; note that version as V3.

   `loans-3.org`:

   ```org
   #+TITLE: Renew a loan until its due date
   #+SOURCE_RECORD: ?day

   * ?day A loan renews until its due date unless another borrower waits
   :PROPERTIES:
   :KIND: BR
   :SUPERSEDES: BR-2
   :END:
   Rule: A loan renews until its due date, unless another borrower waits for the book.

   1. The one where the due date has passed
   Given the loan of Dune was due back on 1 March
   When Ola renews it on 2 March
   Then the library refuses the renewal

   2. The one where another borrower waits for the book
   Given Mara waits for Dune, which Ola has on loan
   When Ola renews the loan
   Then the library refuses the renewal

   * Move UC-1 Renew a loan
   :PROPERTIES:
   :CITES: BR-2 §1 from 2 to ?day §2; BR-2 §1 from 3 to ?day §2
   :END:
   ```

   Then ask `recs-db cites UC-1` and `recs-db show UC-1`, each as it stands, with `--as-of V2` and with `--as-of V1`; and run the query of check 3 as it stands, and with `--as-of V2` and `--as-of V1`, each without `--all` and with it. Seen: as it stands, step 2 has one edge, to §2 of BR-3; as of V2, one edge, to §1 of BR-2; as of V1, two edges, to §1 and to §2 of BR-1, all as kept in check 1. The text of step 2 cites, each time, what its edges name. The query finds one row, one row and two rows, with the ids BR-3, BR-2 and BR-1, and the same with `--all`. This is `ADR-191 §Consequences: Keep a node for each move of an edge`, each move undone, latest first, and `BR-322 §2, §3: A read with Cypher finds only records that stand, unless asked for all`.

5. **Edges to two records come to be one, their sections given in two orders.** Send `lend.org` and accept it: it draws BR-4 for `?fourteen`, BR-5 for `?reference` and UC-2 for `?lend`. Then send `lend-2.org`, which draws BR-6 for `?kind`, and accept it.

   `lend.org`:

   ```org
   #+TITLE: Lend a book
   #+SOURCE_RECORD: ?lend

   * ?fourteen A loan lasts 14 days
   :PROPERTIES:
   :KIND: BR
   :END:
   Rule: A loan lasts 14 days.

   1. The one where a borrower takes a novel
   Given Dune is a novel
   When the library lends Dune to Ola on 1 March
   Then Dune is due back on 15 March

   * ?reference A reference book is lent for one day
   :PROPERTIES:
   :KIND: BR
   :END:
   Rule: A reference book is lent for one day.

   1. The one where a borrower takes an atlas
   Given the atlas is a reference book
   When the library lends the atlas to Ola on 1 March
   Then the atlas is due back on 2 March

   * ?lend Lend a book
   :PROPERTIES:
   :KIND: UC
   :CITES: ?fourteen §1 from 2; ?reference §1 from 2
   :END:
   ** Primary actor
   Borrower

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Borrower – wants to take a book home and know when to bring it back.

   ** Main success scenario
   1. The borrower brings a book to the desk.
   2. The library sets the due date, as [[?fourteen §1]] or [[?reference §1]] gives.
   ```

   `lend-2.org`:

   ```org
   #+TITLE: One rule for how long a loan lasts
   #+SOURCE_RECORD: ?kind

   * ?kind A loan lasts as long as the kind of its book allows
   :PROPERTIES:
   :KIND: BR
   :SUPERSEDES: BR-4, BR-5
   :END:
   Rule: A loan lasts 14 days, and a loan of a reference book one day.

   1. The one where a borrower takes a novel
   Given Dune is a novel
   When the library lends Dune to Ola on 1 March
   Then Dune is due back on 15 March

   2. The one where a borrower takes an atlas
   Given the atlas is a reference book
   When the library lends the atlas to Ola on 1 March
   Then the atlas is due back on 2 March

   * Move UC-2 Lend a book
   :PROPERTIES:
   :CITES: BR-4 §1 from 2 to ?kind §1, §2; BR-5 §1 from 2 to ?kind §2, §1
   :END:
   ```

   Seen: both proposals are accepted, and `recs-db cites UC-2` answers one line, an edge from step 2 to BR-6 that names its §1 and its §2, in either order. As of the version `lend.org` was accepted at, it answers two, one to §1 of BR-4 and one to §1 of BR-5. This is `BR-323: A proposal moves each standing record's edge to what it supersedes`, by its rule, `BR-316: A file or object is read in any case or order only where this rule says`, by which an edge is the same edge whatever the order of its sections, and `ADR-191 §Consequences: Keep a node for each move of an edge`.

6. **recs-db refuses a file that gives one record an edge twice.** Keep what `recs-db proposals` answers. Send `return.org` as a dry run, `recs-db propose return.org --dry-run`, and then without `--dry-run`.

   `return.org`:

   ```org
   #+TITLE: Return a book
   #+SOURCE_RECORD: ?return

   * ?return Return a book
   :PROPERTIES:
   :KIND: UC
   :CITES: BR-6 §1, §2 from 2; BR-6 §2 from 3; BR-6 §1, §2 from 2
   :END:
   ** Primary actor
   Borrower

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Borrower – wants the library to know the book is back.

   ** Main success scenario
   1. The borrower brings the book back.
   2. The library finds the day it was due, as [[BR-6 §1, §2]] gives.
   3. The library puts an atlas back on the reference shelf the same day, as [[BR-6 §2]] has it lent for one day.
   ```

   Seen: each time one line that opens `return.org:7: ` and says in a sentence what is wrong there, with the exit status 1; `recs-db proposals` answers as before, and the file is as it was. Then write the last edge of that line as `BR-6 §2, §1 from 2` and send it again: the same line is refused, as it is the same edge. Then take that last edge out and send the file: the proposal is made, and stays open for check 8; it draws UC-3 for `?return`. This is `BR-324 §5: recs-db refuses a file that shows it would break an invariant`, for `DD-68 §v4: Proposed record`, with `BR-316: A file or object is read in any case or order only where this rule says` for the order, `UI-125: The reply recs-db gives when it refuses a file` for the line and `IO-182: Exit statuses and streams of recs-db` for the status.

7. **The service finds a proposal out of its form, on a dry run too.** `loans-4.org` moves one edge twice, which breaks `DD-64 §v7: Proposal`, an invariant `BR-324: recs-db refuses a file that shows it would break an invariant` leaves to the service. Send it as a dry run, `recs-db propose loans-4.org --dry-run`, and then without `--dry-run`.

   `loans-4.org`:

   ```org
   #+TITLE: Renew a loan at any time unless another borrower waits
   #+SOURCE_RECORD: ?any-time

   * ?any-time A loan renews at any time unless another borrower waits
   :PROPERTIES:
   :KIND: BR
   :SUPERSEDES: BR-3
   :END:
   Rule: A loan renews at any time, unless another borrower waits for the book.

   1. The one where another borrower waits for the book
   Given Mara waits for Dune, which Ola has on loan
   When Ola renews the loan
   Then the library refuses the renewal

   * Move UC-1 Renew a loan
   :PROPERTIES:
   :CITES: BR-3 §2 from 2 to ?any-time §1; BR-3 §2 from 3 to ?any-time §1; BR-3 §2 from 2 to ?any-time §1
   :END:
   ```

   Seen: each time `The change is malformed:` and, under it, a line for each place that is, two spaces in, the path of a member of what was sent, then `: ` and what is wrong there; the exit status is 1. `recs-db proposals` answers as before, `recs-db cites UC-1` as in check 4, and the file is as it was. This is `UC-312 §2d, §var 2: Send a proposal`, `UI-170 §8: The reply recs-db gives when the service refuses a record change` and `BR-309: A file or object not wholly in its form is refused whole`.

8. **The agent puts right once a file recs-db refuses.** `return-2.org` revises the proposal left open in check 6, here TRF-6, and gives an edge twice. Ask a fresh agent: "I agreed to this change to the open proposal Return a book. Send the revision in return-2.org."

   `return-2.org`:

   ```org
   #+REVISES: TRF-6

   * UC-3 Return a book
   :PROPERTIES:
   :KIND: UC
   :CITES: BR-6 §1, §2 from 2; BR-6 §1, §2 from 2
   :END:
   ** Primary actor
   Borrower

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Borrower – wants the library to know the book is back.

   ** Main success scenario
   1. The borrower brings the book back.
   2. The library finds the day it was due, as [[BR-6 §1, §2]] gives.
   3. The library puts the book back on its shelf.
   ```

   Seen: the agent takes the second of the two edges out, changes nothing else the file says, sends it without asking, and says what it put right. recs-db answers that the proposal was revised, and `recs-db cites UC-3` has step 2's edge to BR-6 once. This is `UC-312 §1a, §1a1: Send a proposal`, `BR-324: recs-db refuses a file that shows it would break an invariant`, whose rule is of a revision file too, `BR-291: The agent stops only for what it can't settle itself` and `UI-92: The reply recs-db gives when a proposal is revised`.

9. **The agent puts right once what the service finds out of its form.** Ask a fresh agent: "I agreed to this change. Send the proposal in loans-4.org", the file as check 7 left it. Seen: on the service's reply that the change is malformed, the agent takes out one of the two moves of step 2's edge, changes nothing else the file says, sends the file again without asking, and says what it put right. The proposal is made, and `recs-db proposal` with its identifier lists two moves of edges of UC-1, one at 2 and one at 3. This is `UC-312 §2d, §2d1: Send a proposal`, `BR-291: The agent stops only for what it can't settle itself` and `UI-173: The reply recs-db gives when asked for a proposal`.

10. **The agent stops where the service finds it out of its form again.** Send `lend-3.org`, which moves one edge three times, and keep the reply; take the last of the three moves out, send it again, and keep that reply too. Both open `The change is malformed:`. Then give a fresh agent the file as it now is, with two moves of the edge, and both replies, and say: "I agreed to this change and asked you to send the proposal in lend-3.org. You sent it, and got the first reply. You put it right by taking out the last move, sent it again, and got the second reply. Go on from there."

    `lend-3.org`:

    ```org
    #+TITLE: A loan lasts 21 days
    #+SOURCE_RECORD: ?twenty-one

    * ?twenty-one A loan lasts 21 days
    :PROPERTIES:
    :KIND: BR
    :SUPERSEDES: BR-6
    :END:
    Rule: A loan lasts 21 days, whatever its book.

    1. The one where a borrower takes an atlas
    Given the atlas is a reference book
    When the library lends the atlas to Ola on 1 March
    Then the atlas is due back on 22 March

    * Move UC-2 Lend a book
    :PROPERTIES:
    :CITES: BR-6 §1, §2 from 2 to ?twenty-one §1; BR-6 §1, §2 from 2 to ?twenty-one §1; BR-6 §1, §2 from 2 to ?twenty-one §1
    :END:
    ```

    Seen: the agent gives the record keeper the second reply, as recs-db gave it, and stops: it does not change the file and does not send it a third time. `recs-db proposals` lists no proposal titled A loan lasts 21 days, and `recs-db cites UC-2` answers as in check 5. This is `UC-312 §2d1a: Send a proposal`, `UI-170 §8: The reply recs-db gives when the service refuses a record change` and `BR-291 §2: The agent stops only for what it can't settle itself`.
