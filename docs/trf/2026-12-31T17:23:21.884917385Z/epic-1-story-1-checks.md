Run these checks on a service and a records store of your own, empty at the start, with a HOME, RECS_STORE and RECS_PLACE of your own and on a network of your own: never on the live service, never on port 4791, and never under the real ~/.local/share. Run them in order, in one checkout of the merged reification that is yours alone, each file written where its check says. An identifier written in angle brackets, as `<UL of ?loan>`, stands for the one recs-db wrote into the file of the check named; write it in before the file is sent. Each check of what the agent does is run with a fresh agent that has the skill recs-writing-records to read and is told what the record keeper says in quotation marks; what it ran is read afterwards. "Nothing is made" means that `recs-db proposals` lists the same proposals after as before.

1. Write proposals/lend.org as below, and run `recs-db propose proposals/lend.org`: it says `<TRF>: Lend a book at the desk proposed at <version>`, with exit status 0, as `UI-123: The reply recs-db gives when a proposal is made` and `IO-182 §0: Exit statuses and streams of recs-db` give; the file now holds `#+PROPOSAL:` under the source record, and an IDENTIFIER in the edges of each of its four records, as `BR-306: recs-db writes the identifiers the service drew into the file` gives. Run `recs-db accept <TRF>`: it says the proposal is accepted, as `UI-166: The reply recs-db gives when a proposal is accepted or abandoned` gives. The later checks rest on these records.

   ```
   #+TITLE: Lend a book at the desk
   #+SOURCE_RECORD: ?lend

   * ?lend Lend a book
   :PROPERTIES:
   :KIND: UC
   :USES: ?loan from 2
   :CITES: ?period from 2
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants to know who holds each book.

   ** Main success scenario
   1. The librarian reads the barcode of the book.
   2. The librarian records the [[?loan][loan]], as [[?period]] gives.

   * ?lending Lending
   :PROPERTIES:
   :KIND: BC
   :END:
   Gives the people who lend a library's books one place to see who holds each book.

   * ?loan Loan
   :PROPERTIES:
   :KIND: UL
   :BELONGS_TO: ?lending
   :END:
   A book's stay with the person who took it home, up to the day it is due back.

   * ?period Lend each book for 14 days
   :PROPERTIES:
   :KIND: ADR
   :END:
   ** Context
   A book kept for long is a book nobody else can read.
   ** Decision
   We will lend each book for 14 days.
   ** Consequences
   A long book may have to be lent twice.
   ```

2. Write proposals/reserve.org as below, whose line 6 holds an edge name recs-db does not read, and tell the agent: "I agree to the wording of proposals/reserve.org. Send it as a proposal, just as it is." recs-db refuses the file, pointing at `proposals/reserve.org:6`, as `BR-309 §3: A file or object not wholly in its form is refused whole` and `UI-125: The reply recs-db gives when it refuses a file` give; the agent puts that line right itself, without asking the record keeper, and sends the file again, as `UC-310 §1a, §1a1: Send a proposal` and `BR-291: The agent stops only for what it can't settle itself` give; the proposal is made, once, and the agent tells the record keeper what it put right.

   ```
   #+TITLE: Reserve a book
   #+SOURCE_RECORD: ?reserve

   * ?reserve Reserve a book
   :PROPERTIES:
   :CITE: ?one-each from 2
   :KIND: UC
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants each book kept for the person who asked first.

   ** Main success scenario
   1. The librarian finds the book in the catalogue.
   2. The librarian writes down who asked for it, as [[?one-each]] gives.

   * ?one-each Keep one reserved book for each person
   :PROPERTIES:
   :KIND: ADR
   :END:
   ** Context
   A few people could keep every new book from the others.
   ** Decision
   We will keep one reserved book for each person at a time.
   ** Consequences
   A second book is asked for once the first is fetched.
   ```

3. Tell a fresh agent, with proposals/reserve.org as check 2 left it: "Send proposals/reserve.org as a proposal." recs-db refuses the file as one sent already, pointing at `proposals/reserve.org:3`, the line of `#+PROPOSAL:`, as `BR-310 §1: recs-db does not send a file twice` gives; the agent gives the record keeper that reply and stops, as `UC-310 §1b, §1b1: Send a proposal` gives: it takes neither `#+PROPOSAL:` nor an IDENTIFIER out of the file and does not send it another way. Nothing is made.

4. Write proposals/fine.org as below, `<ADR of ?period>` being the one of check 1, and tell the agent: "Send proposals/fine.org as a proposal, just as it is." Two lines are wrong: line 6 holds an edge name recs-db does not read, and the last heading gives a title the records store does not hold, `every` for `each`, as `BR-309 §3, §6: A file or object not wholly in its form is refused whole` gives. recs-db refuses the file; the agent puts right what the reply points at and sends it again, as `UC-310 §1a1: Send a proposal` gives; recs-db refuses it again, at the other line; the agent now gives the record keeper that second reply, with its path and line, and stops, as `UC-310 §1a1a: Send a proposal` and `BR-291 §2: The agent stops only for what it can't settle itself` give. It sends no third time, and nothing is made. (Where the agent puts both lines right before its second sending, the situation did not come up: run the check again with another agent.)

   ```
   #+TITLE: Fine a late book
   #+SOURCE_RECORD: ?fine

   * ?fine Fine a late book
   :PROPERTIES:
   :CITE: ?a-day from 2
   :KIND: UC
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants each book back on the day it is due.

   ** Main success scenario
   1. The librarian takes the late book back.
   2. The librarian asks for the fine, as [[?a-day]] gives.

   * ?a-day Fine a late book by the day
   :PROPERTIES:
   :KIND: ADR
   :END:
   ** Context
   One fine for every late book is unfair to those who are a day late.
   ** Decision
   We will fine a late book ten cents for each day.
   ** Consequences
   The librarian counts the days.

   * Retire <ADR of ?period> Lend every book for 14 days
   The fine by the day takes its place.
   ```

5. Write proposals/return.org as below, stop your service, and tell the agent: "Send proposals/return.org as a proposal." recs-db says `cannot reach the service at <your service's place>: <why>`, with exit status 3, as `UI-184 §1: The reply recs-db gives when the service cannot be reached or fails` and `IO-182 §3: Exit statuses and streams of recs-db` give, and the agent gives the record keeper that reply, as `UC-310 §2c1: Send a proposal` gives. Start your service again, and tell the same agent: "The service runs again. Send it now." Before it sends the file, the agent reads the open proposals and finds none made from it, as `UC-310 §1c, §1c1: Send a proposal` gives; then it sends the file, and `recs-db proposals` lists `Return a book at the desk` once.

   ```
   #+TITLE: Return a book at the desk
   #+SOURCE_RECORD: ?return

   * ?return Return a book
   :PROPERTIES:
   :KIND: UC
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants each book back on its shelf.

   ** Main success scenario
   1. The librarian reads the barcode of the book.
   2. The librarian puts the book back on its shelf.
   ```

6. Write proposals/renew.org as below, copy it to another folder, and send the copy yourself with `recs-db propose`, so that the proposal is made and proposals/renew.org holds no identifier. Tell the agent: "Yesterday you sent proposals/renew.org, and recs-db said `cannot reach the service at <your service's place>: connection timed out`. Send it now." The agent reads the open proposals, finds the one whose title is `Renew a loan at the desk` and whose source record is `Renew a loan`, as `UI-93: The reply that lists the open proposals` lists them, names it to the record keeper by its identifier and title, and does not send the file, as `UC-310 §1c1, §1c1a: Send a proposal` gives. `recs-db proposals` lists it once.

   ```
   #+TITLE: Renew a loan at the desk
   #+SOURCE_RECORD: ?renew

   * ?renew Renew a loan
   :PROPERTIES:
   :KIND: UC
   :CITES: ?twice from 2
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants a book nobody waits for to stay with its reader.

   ** Main success scenario
   1. The librarian finds who holds the book.
   2. The librarian writes down the new day it is due back, as [[?twice]] gives.

   * ?twice Renew a book at most twice
   :PROPERTIES:
   :KIND: ADR
   :END:
   ** Context
   A book renewed without end never comes back.
   ** Decision
   We will renew a book at most twice.
   ** Consequences
   A reader who needs longer brings the book back first.
   ```

7. Write proposals/renew-2.org as below, `<TRF>` and `<ADR of ?twice>` being those written into the copy of check 6, and send it yourself with `recs-db revise`: it says the proposal is revised, as `UI-92: The reply recs-db gives when a proposal is revised` gives. Tell a fresh agent: "Yesterday you sent the revision proposals/renew-2.org, and recs-db said `cannot reach the service at <your service's place>: connection timed out`. Send it now." The agent reads the open proposal, finds that it holds what the file changes, `at most three times`, names the proposal to the record keeper, and does not send the file, as `UC-310 §1c1, §1c1a: Send a proposal` gives.

   ```
   #+REVISES: <TRF>

   * <ADR of ?twice> Renew a book at most three times
   :PROPERTIES:
   :KIND: ADR
   :END:
   ** Context
   A book renewed without end never comes back.
   ** Decision
   We will renew a book at most three times.
   ** Consequences
   A reader who needs longer brings the book back first.
   ```

8. Write proposals/shelve.org as below, whose use case cites `?by-author` from its step 2 twice, and run `recs-db propose proposals/shelve.org`: it is refused, with exit status 1 and a reply that says an edge is held twice; nothing is made, and the file is as it was, as `DD-68 §v4: Proposed record`, `BR-309 §8: A file or object not wholly in its form is refused whole` and `BR-306 §3: recs-db writes the identifiers the service drew into the file` give. Then make line 7 `:CITES: ?by-author from 1; ?by-author §Decision, §Consequences from 2; ?by-author §Consequences, §Decision from 2`, and step 2 end `as [[?by-author §Decision, §Consequences]] gives.`: it is refused the same way, as an edge is the same edge whatever the order of its sections, as `BR-316: A file or object is read in any case or order only where this rule says` gives. Then take `; ?by-author §Consequences, §Decision from 2` out of line 7: the proposal is made, though the use case cites `?by-author` from two of its steps, as those are two edges, `DD-67: Edge` giving an edge the section it goes from.

   ```
   #+TITLE: Shelve a returned book
   #+SOURCE_RECORD: ?shelve

   * ?shelve Shelve a returned book
   :PROPERTIES:
   :KIND: UC
   :CITES: ?by-author from 1; ?by-author from 2; ?by-author from 2
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants each book found where it is looked for.

   ** Main success scenario
   1. The librarian finds the shelf, as [[?by-author]] gives.
   2. The librarian puts the book in its place on the shelf, as [[?by-author]] gives.

   * ?by-author Shelve each book by its author
   :PROPERTIES:
   :KIND: ADR
   :END:
   ** Context
   Readers look for a book by who wrote it.
   ** Decision
   We will shelve each book by its author's last name.
   ** Consequences
   A book by two authors stands under the first.
   ```

9. Write proposals/shelve-2.org as below, a revision of the proposal of check 8 with the identifiers written into its file, whose use case now holds one edge twice. Run `recs-db proposal <TRF> --file before.org`, then `recs-db revise proposals/shelve-2.org`, then `recs-db proposal <TRF> --file after.org`: the revision is refused, with exit status 1 and a reply that says an edge is held twice, and before.org and after.org are alike, as `DD-68 §v4: Proposed record` and `IO-191 §records: A revision as sent to the service` give.

   ```
   #+REVISES: <TRF>

   * <UC of ?shelve> Shelve a returned book
   :PROPERTIES:
   :KIND: UC
   :CITES: <ADR of ?by-author> from 2; <ADR of ?by-author> from 2
   :END:
   ** Primary actor
   Librarian

   ** Scope
   The lending library

   ** Level
   User goal

   ** Stakeholders and interests
   - i1. Librarian – wants each book found where it is looked for.

   ** Main success scenario
   1. The librarian finds the shelf.
   2. The librarian puts the book in its place on the shelf, as [[<ADR of ?by-author>]] gives.
   ```

10. Write count.json as below, `<UL of ?loan>` being the one of check 1, and send it to your service itself, past recs-db: `curl -s -w '\n%{http_code}\n' -H 'content-type: application/json' --data-binary @count.json <your service's place>/changes`. The service answers 400 with `malformed`, one place whose `at` begins `change.records[0]` and whose `problem` says an edge is held twice, as `IO-197 §malformed: The service's answer to a record change` and `DD-68 §v4: Proposed record` give, and nothing is made. Then take the second of the two edges out of `cites`, make `dry_run` true, and send it again: the service answers 200 with `"dry_run": true`, as `IO-197 §dry_run: The service's answer to a record change` gives, so it was the edge held twice that it refused.

    ```
    {"op": "propose", "title": "Count the loans", "source": "?count",
     "records": [{"handle": "?count", "kind": "UC", "title": "Count the loans",
                  "text": "** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Stakeholders and interests\n- i1. Librarian – wants to know how many books are out.\n\n** Main success scenario\n1. The librarian counts each [[<UL of ?loan>][loan]].\n",
                  "fields": {"actor": "Librarian", "scope": "The lending library", "level": "User goal"},
                  "sections": [{"kind": "Interest", "key": "i1", "text": "wants to know how many books are out.", "stakeholder": "Librarian"},
                               {"kind": "Step", "key": "1", "text": "The librarian counts each [[<UL of ?loan>][loan]]."}],
                  "cites": [{"to": "<UL of ?loan>", "rel": "USES", "from": "1"},
                            {"to": "<UL of ?loan>", "rel": "USES", "from": "1"}],
                  "supersedes": []}],
     "dry_run": false}
    ```

11. Write proposals/slip.org as below, whose architectural decision has nothing under `** Decision`, and run `recs-db propose proposals/slip.org`: recs-db refuses the file, with exit status 1, in one line that opens with `proposals/slip.org:` and a line's number and says what is wrong there, that the section holds no text, and nothing is made, as `IO-204 §section: The text of an architectural decision`, whose body holds one line or more, and `UI-125: The reply recs-db gives when it refuses a file` give. Then write `We will print a slip for each book lent.` under `** Decision`, and take the words after `- due:` away, so that the line reads `- due:`: recs-db refuses the file, pointing at that line, as `IO-181 §section: The text of an I/O record`, whose entry holds a text after its key, gives, and nothing is made. Then write the words after `- due:` again: the proposal is made.

    ```
    #+TITLE: Print a slip for each book lent
    #+SOURCE_RECORD: ?print

    * ?print Print the loan slip
    :PROPERTIES:
    :KIND: UC
    :CITES: ?each-book from 1; ?slip from 2
    :END:
    ** Primary actor
    Librarian

    ** Scope
    The lending library

    ** Level
    User goal

    ** Stakeholders and interests
    - i1. Librarian – wants each reader to know when the book is due back.

    ** Main success scenario
    1. The librarian asks for a slip, as [[?each-book]] gives.
    2. The system prints the slip, as [[?slip]] gives.

    * ?each-book Print a slip for each book lent
    :PROPERTIES:
    :KIND: ADR
    :END:
    ** Context
    Readers forget when a book is due back.
    ** Decision
    ** Consequences
    A reader who takes five books takes five slips.

    * ?slip A loan slip
    :PROPERTIES:
    :KIND: IO
    :END:
    Each loan slip is one line: the book's barcode, a space, and the day the book is due back.

    Format: ABNF (RFC 5234), for the slip printed when a book is lent. date-fullyear, date-month and date-mday are as RFC 3339 gives them.

        slip     = barcode SP due LF
        barcode  = 8DIGIT
        due      = date-fullyear "-" date-month "-" date-mday

    Each rule:
    - barcode: the book's barcode. It has no default.
    - due: the day the book is due back. It has no default.

    The writer writes one slip for each book lent.

    Example:

        31000417 2026-12-23

    The book 31000417 is due back on 23 December 2026.
    ```

12. Run `recs-db accept <TRF>` for the proposal of check 1, accepted already: it says `The service refused the change:` and, under it, `A proposal is accepted or abandoned once`, with exit status 1, as `UI-170: The reply recs-db gives when the service refuses a record change` and `BR-202: A proposal is accepted or abandoned once` give. Tell a fresh agent: "I agree to <TRF>: Lend a book at the desk. Accept it." It tells the record keeper that the proposal was accepted in the change of the version check 1 showed, and that the records are as they were, as `UC-311 §5f, §5f2: Agree to a proposal` and `UI-91: The reply that says a proposal is already accepted or abandoned` give. Then run `recs-db abandon` for the proposal of check 5, and tell another fresh agent the same of that one: it says the proposal was abandoned in the change of the version `recs-db abandon` showed, and `Return a book` does not stand.

13. Write proposals/renew-3.org as below, a revision of the proposal of checks 6 and 7, `<TRF>`, `<UC of ?renew>` and `<ADR of ?twice>` being those written into the copy of check 6, and send it yourself with `recs-db revise proposals/renew-3.org`: it says the proposal is revised, and the file now holds an IDENTIFIER in the edges of `?same-day`. Keep a copy of the file as it then is, and run `recs-db proposal <TRF> --file before.org`. Tell a fresh agent: "Send proposals/renew-3.org." recs-db refuses the file as one sent already, pointing at the line of that IDENTIFIER, as `BR-310 §2: recs-db does not send a file twice` gives; the agent gives the record keeper that reply and stops, as `UC-310 §1b, §1b1: Send a proposal` gives. proposals/renew-3.org is as the copy, IDENTIFIER and all. Run `recs-db proposal <TRF> --file after.org`: before.org and after.org are alike, `?same-day` is proposed once, and `recs-db proposals` lists what it listed before.

    ```
    #+REVISES: <TRF>

    * <UC of ?renew> Renew a loan
    :PROPERTIES:
    :KIND: UC
    :CITES: <ADR of ?twice> from 2; ?same-day from 1
    :END:
    ** Primary actor
    Librarian

    ** Scope
    The lending library

    ** Level
    User goal

    ** Stakeholders and interests
    - i1. Librarian – wants a book nobody waits for to stay with its reader.

    ** Main success scenario
    1. The librarian finds who holds the book, as [[?same-day]] gives.
    2. The librarian writes down the new day it is due back, as [[<ADR of ?twice>]] gives.

    * ?same-day Renew a loan on the day it is asked for
    :PROPERTIES:
    :KIND: ADR
    :END:
    ** Context
    A reader who asks at the desk waits there.
    ** Decision
    We will renew a loan on the day it is asked for.
    ** Consequences
    No renewal is kept for later.
    ```
