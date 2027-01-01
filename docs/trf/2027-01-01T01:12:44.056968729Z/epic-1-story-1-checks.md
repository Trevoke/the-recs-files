# Reification checks: the migration is over, and a file names each record by the one identifier it has

Run these on services and records stores made for them alone, with a HOME, a RECS_STORE and a RECS_PLACE of their own, on a network of their own: never on the live service on 127.0.0.1:4790, never on port 4791, and never under the real `~/.local/share`. The Lean and the model the release pins are put where that HOME has them before the network is cut off, and one service runs at a time, since each takes the memory its model needs.

"The merged reification" is a checkout of the revision the change was merged at; "the reification before" is a checkout of commit 90ae9039. "The copy" is `records/store`, with `records/store.attachments` beside it, of the merged revision, for both. `recs-db` is run from `recs_db/` of the checkout whose service runs, with `--service` and that service's place. A file is written as given, its lines from the margin, in a folder outside both checkouts. Every propose and revise below is a dry run.

Checks 1 to 6 run on one service of the merged reification, started with RECS_STORE naming a folder that is not there, so that it makes the copy its records store, as `UC-313 §3a, §3a1: Start the records service` gives.

1. **A record asked for by the identifier it had is shown, and the reply says it was renumbered.** Ask `recs-db show UL-20261015-hw61`, then `recs-db show UL-13`. Seen: the first reply opens with `UL-20261015-hw61 was renumbered UL-13: Sweep.`, and after that line is, word for word, the second reply, which opens `UL-13: Sweep` and has no such line; each ends with exit status 0, on standard output. Ask the same of a record that was retired, `recs-db show UW-20261014-c2yr`: it opens `UW-20261014-c2yr was renumbered UW-2: Redefine a term.`, and gives `Retired since`, the version and the reason. Ask `recs-db show UL-20261015-hw61 --as-of 2026-12-01`: it opens with the same line as the first, and then gives UL-13 as `Accepted since 2026-11-28T13:54:22.209928960Z`. Ask `recs-db show UL-20261015-zzzz`, which no record ever had: `no record UL-20261015-zzzz`, with exit status 1. This is `UI-185 §2, §4, §5: The reply that shows a record` and `IO-182: Exit statuses and streams of recs-db`.

2. **Its lineage and its edges are still found by that identifier, and so is the record by a search of all.** Ask `recs-db lineage UL-20261015-hw61`: it answers as `recs-db lineage UL-13` does,

   ```
   Superseded by:
     UL-54: Sweep (Retired)
   ```

   Ask `cites`, `cited-by --all` and `uses --all` of `UL-20261015-hw61` and of `UL-13`: each answers the same for both. Ask `recs-db search UL-20261015-hw61 --all --limit 1`: the record listed above the line `Nearest in meaning, though they may not bear on the search:` is `UL-13: Sweep`. Ask `recs-db lineage UL-20261015-zzzz`: `no record UL-20261015-zzzz`, with exit status 1. The replies are those of `UI-117: The reply that lists the records a record supersedes and its successors`, `UI-177: The reply that lists a record's edges`, `UI-148: The reply that lists the records with an edge to a record` and `UI-157: The reply that lists the records a search finds`, none of which the change supersedes or retires, so each finds what it found before it.

3. **A proposal file that names a record by the identifier it had is refused at its line, in each place it names one, and nothing is sent.** Keep what `recs-db proposals` answers. Send `renew.org` with `recs-db --json propose renew.org --dry-run`.

   `renew.org`:

   ```org
   #+TITLE: Renew a loan
   #+SOURCE_RECORD: ?renew

   * ?renew Renew a loan
   :PROPERTIES:
   :KIND: UC
   :SUPERSEDES: UC-1
   :CITES: BR-1 §1 from 2
   :USES: UL-13 from 1
   :CALLS: UC-2 from 3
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
   1. The borrower [[UL-13][asks]] to renew a loan.
   2. The library renews it, as [[BR-1 §1]] gives.
   3. The library [[UC-2][tells the borrower the new due date]].

   * ?loan Loan
   :PROPERTIES:
   :KIND: UL
   :BELONGS_TO: BC-2
   :END:
   A book lent to a borrower, due back on its due date.

   * ?renewal Renewal
   :PROPERTIES:
   :KIND: DD
   :IMPORTS: DD-1
   :END:
   [[DD-1]]
   #+begin_src lean
   /-- A renewal is a number of days a loan is made longer by. -/
   structure Renewal where
     /-- How many days longer the loan is. -/
     days : Nat
   #+end_src

   * Retire UL-24 Clarification
   No one says it.

   * Move UC-2 Find the sentences a proposal invalidates
   :PROPERTIES:
   :CITES: UC-1 §1 from 2 to ?renew §1
   :END:
   ```

   Seen: recs-db finds no line out of its form, and sends the file: the reply is the service's, one JSON object, here one that refuses the change, as the records the file names no longer stand. Then, each time from the file as given, write one line as below and send it again:

   | Line | Write it as |
   |---|---|
   | 2 | `#+SOURCE_RECORD: UL-20261015-yr9q` |
   | 4 | `* UC-20261128-4wsa Renew a loan`, with line 2 as `#+SOURCE_RECORD: UL-24` and line 54 ending `to ?loan` |
   | 7 | `:SUPERSEDES: UC-20261128-4wsa` |
   | 8 | `:CITES: BR-20261128-2j6n §1 from 2` |
   | 9 | `:USES: UL-20261015-hw61 from 1` |
   | 10 | `:CALLS: UC-20261128-6gta from 3` |
   | 25 | `1. The borrower [[UL-20261015-hw61][asks]] to renew a loan.` |
   | 26 | `2. The library renews it, as [[BR-20261128-2j6n §1]] gives.` |
   | 27 | `3. The library [[UC-20261128-6gta][tells the borrower the new due date]].` |
   | 32 | `:BELONGS_TO: BC-20261202-rngh` |
   | 39 | `:IMPORTS: DD-20261203-18ke` |
   | 41 | `[[DD-20261203-18ke]]` |
   | 49 | `* Retire UL-20261015-yr9q Clarification` |
   | 52 | `* Move UC-20261128-6gta Find the sentences a proposal invalidates` |
   | 54 | `:CITES: UC-20261128-4wsa §1 from 2 to ?renew §1` |
   | 54 | `:CITES: UC-1 §1 from 2 to UC-20261128-4wsa §1` |

   Seen: each time one line in words, not JSON, that opens with the file's path as given, `:`, the number of the line in the table and `: `, and says in a sentence what is wrong there; exit status 1, on standard output. The words, under `--json`, show that recs-db refused the file itself and the service was not sent it. Write line 7 as `:SUPERSEDES: UC-1, UC-20261128-zzzz`, an identifier no record ever had: it is refused at line 7 in the same way. At the end `recs-db proposals` answers as it did, and each file is as it was written. This is `IO-231 §identifier: A handle or an identifier in a file`, in the places `IO-224: A proposal file`, `IO-229: A record in a file`, `IO-225: An edge in a record's text` and `IO-226: The text of a data description` have a record named, with `BR-309: A file or object not wholly in its form is refused whole`, `UI-125: The reply recs-db gives when it refuses a file`, `IO-182: Exit statuses and streams of recs-db` and, for the words, `IO-215: recs-db's answer under --json`.

4. **A revision file is refused so too.** Send `sweep.org` with `recs-db --json revise sweep.org --dry-run`.

   `sweep.org`:

   ```org
   #+REVISES: TRF-33

   * UL-13 Sweep
   :PROPERTIES:
   :KIND: UL
   :BELONGS_TO: BC-2
   :END:
   One pass through a library.

   * Retire UL-24 Clarification
   No one says it.

   * Move UC-2 Find the sentences a proposal invalidates
   :PROPERTIES:
   :CITES: UC-1 §1 from 2 to UL-13
   :END:

   * Remove UL-31 Recs files
   ```

   Seen: recs-db finds no line out of its form, and the reply is the service's, one JSON object that refuses the change, as TRF-33 is no open proposal. Then, each time from the file as given, write one line as below and send it again:

   | Line | Write it as |
   |---|---|
   | 3 | `* UL-20261015-hw61 Sweep` |
   | 6 | `:BELONGS_TO: BC-20261202-rngh` |
   | 10 | `* Retire UL-20261015-yr9q Clarification` |
   | 13 | `* Move UC-20261128-6gta Find the sentences a proposal invalidates` |
   | 15 | `:CITES: UC-1 §1 from 2 to UL-20261015-hw61` |
   | 18 | `* Remove UL-20261128-h0vf Recs files` |

   Seen: each time one line in words that opens with the file's path as given and that line's number, with exit status 1, and `recs-db proposal TRF-33` answers as before. This is `IO-231 §identifier: A handle or an identifier in a file`, in the places `IO-203: A revision file` has a record named, with `BR-309: A file or object not wholly in its form is refused whole` and `UI-125: The reply recs-db gives when it refuses a file`.

5. **The service finds such an identifier out of the form of what it is sent, and writes nothing.** POST each object below to `/changes` of the checks' own service, with content type application/json:

   ```json
   {"op": "propose", "title": "Say clarification no more", "source": "UL-20261015-yr9q", "retires": [{"id": "UL-20261015-yr9q", "reason": "No one says it."}], "dry_run": true}
   ```

   ```json
   {"op": "propose", "title": "Define a loan", "source": "?loan", "records": [{"handle": "?loan", "kind": "UL", "title": "Loan", "text": "A book lent to a borrower.\n", "cites": [{"to": "BC-20261202-rngh", "rel": "BELONGS_TO"}], "supersedes": ["UL-20261015-hw61"]}], "dry_run": true}
   ```

   ```json
   {"op": "revise", "proposal": "TRF-33", "remove": ["UL-20261015-hw61"], "dry_run": true}
   ```

   Seen: each time HTTP status 400 and an object of one member, `malformed`, whose places are in the members that hold such an identifier: `change.source` or `change.retires[0]`; `change.records[0].cites[0]` or `change.records[0].supersedes[0]`; `change.remove[0]`. Then send each with the identifier the record has in its place (UL-24, BC-2 and UL-13): none is answered with 400. `recs-db proposals` answers as it did before check 3. This is `BR-309: A file or object not wholly in its form is refused whole`, `IO-230: A proposal as sent to the service`, `IO-191: A revision as sent to the service`, `IO-231 §identifier: A handle or an identifier in a file` and `IO-197 §malformed: The service's answer to a record change`.

6. **A line of a block that holds such an identifier names no record.** In `renew.org` as given, put these three lines after line 34, the text of Loan, and send it as in check 3:

   ```org
   #+begin_example
   [[UL-20261015-hw61][sweep]]
   #+end_example
   ```

   Seen: recs-db finds no line out of its form, and the reply is the service's, as for the file as given. This is `BR-201 §2: recs-db reads no line of a block as a heading, edge or section`.

7. **The reification before the change and the merged one answer the same reads alike, withdrawn records among them.** Make two records stores from the copy, each in a folder of its own, its attachments beside it in the folder of the same name with `.attachments` after it. Start the service of the reification before on the first, run the reads below with its own recs-db, and keep each reply, standard output, standard error and exit status; stop it, and do the same with the merged reification on the second. Take the reads only once `recs-db search loan` ends with no line that says standing records `cannot be compared by meaning yet`. With each service, first make the two lists of identifiers:

   ```
   recs-db read "MATCH (r:Record) RETURN r.id AS id ORDER BY id" --all
   recs-db read "MATCH (r:Record) WHERE r.former_id IS NOT NULL RETURN r.id AS id, r.former_id AS had ORDER BY id" --all
   ```

   The reads:
   - `show ID`, `--json show ID` and `lineage ID` for each identifier of the first list: proposed, accepted, superseded, retired and abandoned records, whichever the copy holds, ADR-223, IO-201 and UI-181 among them;
   - `show`, `lineage`, `cites`, `cited-by --all`, `uses --all`, `show --as-of 2026-12-01` and `search --all`, for each identifier a record had, of the second list, and `context` for each of those that opens with UC;
   - `cites`, `cited-by`, `cited-by --all` and `uses --all`, for each standing record;
   - `projection` for each of UC, BR, UI, SG, IO, DD, PERF, UL, BC and ADR, as it stands, with `--proposed` and with `--as-of 2026-12-01`; `projection UL BC-8`; and `projection UL BC-20261202-rngh`;
   - `context` for each standing use case;
   - `search migration`, `search migration --all`, `search sweep --all` and `search renumbered`;
   - `proposals`, and `proposal TRF-N` and `proposal TRF-N --file PATH` for TRF-1, TRF-33, TRF-282 and TRF-289, the file written each time compared too;
   - `since 2026-12-01`, and `since 2026-12-01 --as-of 2026-12-10`;
   - `check citations` and `check compile`;
   - `show XX-9999` and `show UL-20261015-zzzz`.

   Seen: the two lists are the same, neither is empty, and the second holds both superseded and retired records; every reply is the same, character for character, with the same exit status. TRF-289 supersedes or retires no record of a read but `UI-181: The reply that shows a record`, whose successor, `UI-185: The reply that shows a record`, says the same of what the reply says: so no reply differs. `ADR-223: Migrate the records once, in place` is among the records shown, and is given as `Retired since 2027-01-01T01:12:44.056968729Z`, with its reason, as `UI-185 §2: The reply that shows a record` gives.

8. **Nothing of the migration is left to run.** In the merged reification:
   - run `recs-db` with no arguments: none of the commands it lists migrates, renumbers or moves records outside a proposal, and the list is the same as that of the reification before;
   - run `mix help --names` from `service/`, and from `recs_db/`: no task of the system's own migrates or renumbers records;
   - run `git grep -inE 'migrat|renumber' -- service recs_db`, and read each place it gives: none is code, a test or a script that renumbers a record, rewrites its citations, writes a past proposal as a node, or reads the titles of the past proposals, the edit list, or the pairs of old and new identifiers. What finds a record by the identifier it had, and says that it was renumbered, is there still, and is no part of the migration.

   This is the reason `ADR-223: Migrate the records once, in place` was retired for, that no record is to be migrated again and its code is removed.

9. **Nothing that reifies cites a record the change withdrew.** In the merged reification run `git grep -nE '\b(ADR-223|IO-201|UI-181)\b' -- service recs_db skills AGENTS.md 'docs/reification-*-map.csv'`. Seen: no place it gives is a citation of one of the three. Plans under `docs/trf/` are not looked at: they keep the citations they were written with. This is `UC-305 §1, §4: Reify a change in the system's reification modalities` and `ADR-224 §Decision: A plan keeps the citations it was written with`.

10. **A reification map names each record by the identifier it has.** In the merged reification run `cut -d, -f1 docs/reification-*-map.csv | grep -nvE '^(record|[A-Z]{1,4}-[0-9]+)$'`. Seen: it gives no line. This is `IO-227 §record: A reification map` and `IO-231 §identifier: A handle or an identifier in a file`.

11. **A records store that holds sections of the label Part is still refused at the start, and the refusal names no command that is gone.** Make a third records store from the copy, in a folder of its own, and, with no service on it, give the sections of one record that label in place of their own, with the HOME of the checks:

    ```
    .relate/bin/relate -d FOLDER "MATCH (r:Record {id: 'UC-313'})-[:HAS_SECTION]->(s:Section) SET s:Part REMOVE s:Section RETURN count(s) AS n"
    ```

    It answers a number above 0; note it. Start the service of the merged reification with RECS_STORE naming that folder. Seen: it does not start. It ends with exit status 1, and nothing on standard output; the last line on standard error opens `the service did not start: ` and says why on that one line, in words from which the record keeper learns that this records store holds sections of the label Part. It tells them to run no migration, and any command it names is one `recs-db` with no arguments or `mix help --names` from `service/` lists. Then ask `.relate/bin/relate -d FOLDER "MATCH (s:Part) RETURN count(s) AS n"`: the number is the one noted, so the start changed none of them. This is `UC-313 §4a, §4a1: Start the records service`, with its minimal guarantee, `UI-158: The reply the service gives when a start fails` and `IO-212 §1: Exit status and stream of a start that fails`.
