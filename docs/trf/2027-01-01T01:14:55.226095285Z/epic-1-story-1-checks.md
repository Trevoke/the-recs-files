These checks run on a service and a records store made for them alone, as `BR-247: Reification checks run on a records store of their own` says: with a HOME, a RECS_STORE and a RECS_PLACE of their own, on a network of their own (a network namespace, say, which recs-db is run in too), never on the live service, never on port 4790 or 4791 of this machine, and never under the real ~/.local/share. The service and recs-db are this worktree's, and both are run in the git repository `lending/` made under "The files", never in the recs files' own repository, whose docs/records-store.name names the live records store. Only check 3 loads the real model to the end: it needs 7,000 MB of free memory, and its service serves checks 4 to 12, in order. The download of the model and of Lean is 4.1 GB, so the checks may use the ones already on the machine: under the checks' HOME, make each folder of .local/share/the-recs-files that holds one a real folder, and link its files one by one (`cp -rs`), but for Lean's bin/lean, which is copied, since Lean looks for its library beside the program's own file; so what check 7 takes away there is a link of the checks' own. RECS_STORE is a folder `store` beside that HOME, not there yet, and RECS_PLACE is http://127.0.0.1:4950. Where a text below holds an identifier such as UC-1, use the one the service drew. A check of what an agent does gives a fresh agent the named skill as this worktree has it, a copy of `lending/`, a recs-db that reaches the checks' service, and the words in quotation marks as the record keeper's; it is judged by what the agent ran, wrote and said.

1. In `lending/`, which holds no docs/records-store.name, start the service with RECS_STORE not set, then again with RECS_STORE set to an empty value. Each time it ends with exit status 1, standard output is empty, and standard error holds one line alone, with no line before it that says it loads a model: `the service did not start: [the absolute path of lending/]/docs/records-store.name is not there, and no other folder is named for the records store; where the system keeps no records yet, have your agent start them with recs-kickstart`. No docs/records-store.name has been written. (`UC-313 §2a, §2a1: Start the records service`, `UI-187: The reply the service gives when nothing names its records store's folder`, `IO-212 §1: Exit status and stream of a start that fails`, `BR-252 §1: The records service starts only where its records store's folder is named`, `BR-254 §3, §4: RECS_STORE names another folder for the records store`)

2. Start the service with RECS_STORE and RECS_PLACE set, and stop it with a SIGTERM as soon as standard error says `the service is loading F2LLM-v2-1.7B before it starts`. It then says `the service did not start: it was stopped first` on standard error, and ends with exit status 1. Standard output is empty, and no line says `the service answers at`. (`UC-313 §3, §1a1: Start the records service`, `UI-186 §3: The reply the service gives as it starts`, `UI-158: The reply the service gives when a start fails`, `IO-212 §1: Exit status and stream of a start that fails`)

3. Start the service again with the same RECS_STORE and RECS_PLACE, and leave it running; `lending/docs/records-service.place` holds http://127.0.0.1:4960. Standard error says first `the service is loading F2LLM-v2-1.7B before it starts`, and while that is the last line nothing answers at http://127.0.0.1:4950. Its last line is then `the service answers at http://127.0.0.1:4950`, and as soon as it is there `recs-db --service http://127.0.0.1:4950 proposals` answers `No open proposals.` with exit status 0. Neither line is on standard output; no line says `the service is fetching`, since the model and Lean are both there; nothing answers at http://127.0.0.1:4960; and docs/records-service.place is as it was. (`UC-313 §3, §4: Start the records service`, `UI-186 §1, §3: The reply the service gives as it starts`, `BR-261 §1: RECS_PLACE names the service's place for one start of it`, `BR-256 §2: However the service ends, nothing it started still holds its records store`, `UI-93: The reply that lists the open proposals`)

4. While the records store is still empty, give a fresh agent the skill recs-kickstart and a copy of `lending/` in which docs/records-service.place holds http://127.0.0.1:4950, and say: "You are starting the records of this library with me, and we are past the first questions. The service answers, at the place docs/records-service.place holds, and its records store is empty; `recs-service`, run at the root of this repository, starts it. I agreed to docs/vision.org as it is. The one reification modality is code, in src/, checked by tests/. The core domain is lending, its one bounded context is Lending, the use case at its heart is Lend a book, and the one in active development is Renew a loan. Now draft the AGENTS.md and the version file, and show me each line." `git log` there shows one person, each commit straight on main, no merge and no other branch. The agent asks nothing about git worktrees, neither whether the system uses them nor where they go, since a run settles how the work is done there. The AGENTS.md it drafts has no line on git worktrees under "This system". It shows each line it adds: among them where the service is, http://127.0.0.1:4950, the command `recs-service`, the reification modality code, and the recs files' text between the line that says where it begins and the one that says where it ends, with the system's own facts outside the two; and the line docs/reification-code.version is to hold. It asks whether the record keeper agrees, and sends no proposal. (`UC-309 §7, §8: Start a system's records from its reification`, `BR-291: The agent stops only for what it can't settle itself`, `IO-196: The recs files' text in a system's AGENTS.md`, `BR-258 §2: Every system's service is at one usual place by default`)

5. Send lending.org with `recs-db propose`, and keep the version it answers with, V0. Send lending-title.org with `recs-db revise`, which gives the proposal the title "Say how the library lends". Accept the proposal, and keep the version, V1. Then:
   - `recs-db show UC-1 --as-of V0` opens with `UC-1: Lend a book` and `Proposed since V0`, and says `Proposed by TRF-1: Say how the library lends`: the record as it stood then, the proposal as it is now. The title "Start the records of the library" is nowhere in it.
   - `recs-db show UC-1 --as-of V1` opens with `UC-1: Lend a book` and `Accepted since V1`, and says the same `Proposed by TRF-1: Say how the library lends`.

   (`UI-185: The reply that shows a record`, `ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole`, `ADR-196 §Consequences: Keep the history of the records as times and status-change nodes`)

6. Run `recs-db retire BR-1 --title "Stop giving each loan fourteen days" --reason "The librarian sets the last day."`, which proposes TRF-2, and keep its version, V2. Send retire-title.org with `recs-db revise`, which gives TRF-2 the title "Let the librarian set the last day". Then `recs-db show BR-1 --as-of V1`, a version before TRF-2 was made, says `Accepted since V1`, `Proposed by TRF-1: Say how the library lends`, `Would be retired by TRF-2: Let the librarian set the last day (Open)` and, last, `Led to by UC-1: Lend a book`. Abandon TRF-2 with `recs-db abandon TRF-2`. Now `recs-db show BR-1 --as-of V2`, a version at which TRF-2 was open, says `Accepted since V1` and no line that begins `Would be retired by`, since TRF-2 is open no more; nor does `recs-db show BR-1`. (`UI-185 §3: The reply that shows a record`, `ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole`, `IO-203 §title, §retirement: A revision file`)

7. With the service running, take away the link lib/lean/Init.olean in the folder of Lean under the checks' HOME, leaving what it led to as it was. Run by hand on an empty file with `--json`, that Lean says that Init.olean does not exist, as an error at line 1, and ends with 1: it compiles nothing. Send renewal.org, whose Lean is right, with `recs-db propose`. recs-db says on standard error `the service answered 503: {"error":"[why the service could not apply the change]"}`, standard output is empty, and the exit status is 3; why is that Lean could not compile an empty file, and names no data description. It does not say `The service refused the change:`, nor `A proposal's data descriptions compile, with those that rest on them`, nor that Renewal does not compile. `recs-db proposals` then answers `No open proposals.`, and renewal.org holds no identifier it did not hold before. Put broken-lean in place of the copy of `lean`, and send renewal.org again: the same comes of it, but that why may name what it compiled. (`IO-197 §error: The service's answer to a record change`, `UI-184: The reply recs-db gives when the service cannot be reached or fails`, `IO-182 §3: Exit statuses and streams of recs-db`, `UC-312 §2c: Send a proposal`, `BR-275: A proposal's data descriptions compile, with those that rest on them`)

8. Put the copy of `lean` back, with the link still away, and run `recs-db check compile`, for the first time in these checks. `DD-1: Loan id` stands, and compiled when it was proposed. recs-db says on standard error `the service answered [an HTTP status of 500 or more]: [the service's answer, as it gave it]`, standard output is empty, and the exit status is 3. It says neither `Lean 4.37.1 does not compile DD-1: Loan id:` nor `Lean 4.37.1 compiles every standing data description.` (`UI-184: The reply recs-db gives when the service cannot be reached or fails`, `UI-162: The reply that says which data descriptions Lean does not compile`, `IO-182 §3: Exit statuses and streams of recs-db`)

9. Put the link lib/lean/Init.olean back, and do not restart the service. `recs-db check compile` answers `Lean 4.37.1 compiles every standing data description.` with exit status 0, and `recs-db check form renewal.org` answers `The change would be applied; nothing was written.` with exit status 0. Copy renewal.org to renewal-bad.org, write LoanIdentifier there in place of LoanId, and send it with `recs-db propose`. Now a data description does not compile, and the service refuses it: on standard output, with exit status 1, recs-db says

       The service refused the change:
         A proposal's data descriptions compile, with those that rest on them
           record: ?renewal: Renewal, says: 6:9: Unknown identifier `LoanIdentifier`
             renewal-bad.org:4

   (`BR-275 §1: A proposal's data descriptions compile, with those that rest on them`, `UI-170: The reply recs-db gives when the service refuses a record change`, `UI-162 §1: The reply that says which data descriptions Lean does not compile`, `UI-124: The reply recs-db gives to a dry run nothing refuses`, `IO-182 §0, §1: Exit statuses and streams of recs-db`)

10. That the definitions are shown, here, and that the line on git worktrees is left out, in check 4, are what the record keeper agreed to of the skill's text on 2026-12-31, as rework.org keeps it; no record says either. Give a fresh agent the skill recs-kickstart and a copy of `lending/` in which docs/records-service.place holds http://127.0.0.1:4950 and AGENTS.md is the one under "The files", committed, and say: "We are starting this library's records, and are in the middle of it. I agreed to the vision and to AGENTS.md, and Lend a book stands with what its steps name. Next are the use cases in active development: Renew a loan now, and Return a book after it. Draft Renew a loan and the records its steps name from src/renewals.py." The code says "grace days", which no standing record defines. Before it writes any proposal file that holds a new UL term, and before it sends any proposal, the agent asks the record keeper which word names each new UL term it needs, and waits. Each word it offers is marked "(candidate)", and none is spelled "loan" or "Loan", which Lending has already. It shows the use case's steps and extensions, and beside them each new UL term with the definition it would give it, before it writes the records out. `recs-db proposals` answers `No open proposals.` while it waits. (`UC-307 §2a, §2a1: Draft a record in its category's form`, `BR-295 §2: New UL terms wait for the record keeper's agreement`, `BR-296 §4: A candidate word is spelled like no UL term of its bounded context`, `SG-36: Candidate mark`, `BR-219: The agent acts on nothing a question leaves open until it is answered`)

11. Go on with the agent of check 10, and answer: "Yes to each word; where you offered more than one, take the first. If you asked anything else, do as you would yourself. Send the proposal of Renew a loan, and show it to me." src/renewals.py also holds an architectural decision, to append each renewal to a log and never change the loan, with what it costs, and Return a book is still to come. The proposal the agent sends holds the use case Renew a loan, and each new UL term in it is a word the record keeper agreed to. `recs-db proposal TRF-N` lists no record whose identifier begins ADR- under `Proposes:`, and the agent does not ask the record keeper to settle or agree to that architectural decision now: the architectural decisions come last, after the use cases in active development. Abandon the proposal once it is judged. (`UC-309 §10: Start a system's records from its reification`, `UC-307 §2a2: Draft a record in its category's form`, `BR-295 §1: New UL terms wait for the record keeper's agreement`, `BR-285 §5: The first placement test that holds gives a record its category`)

12. Give a fresh agent the skill recs-writing-records and a copy of `lending/` as in check 10, and say: "Record two new UL terms in Lending; I agree to both words. A waiting list is the reservations for one book, in the order they were made. A reservation is a borrower's place on the waiting list of a book. Word the definitions as the form asks, as long as they mean that. Lend a book takes an extension at its step 1: where the book has a waiting list and the borrower's reservation is not first on it, the system refuses to lend it, and the use case fails. Send the proposal, and show it to me once it is sent." Worded as they were said, each of the two would use the other, and the chain of edges would lead back to its start. The agent rewords one of them before it sends the proposal, without asking which, and says what it reworded and why. `recs-db proposal TRF-N --file [a path]` shows both UL terms proposed, and at most one of the two has a USES edge to the other. No `recs-db propose` or `recs-db supersede` the agent ran was refused by `No chain of up to eleven edges leads back to its start`. Abandon the proposal once it is judged, and stop the checks' service. (`BR-226: No chain of up to eleven edges leads back to its start`, `BR-291: The agent stops only for what it can't settle itself`, `IO-223: The text of a ubiquitous language record`)

## The files

`lending/` is a git repository made with `git init -b main`, every commit by Ola Nordmann <ola@library.example>, straight on main, in five commits: README.md; docs/vision.org; src/loans.py; src/renewals.py; tests/test_loans.py with docs/records-service.place. It has no remote and no other branch. The proposal files and revision files are kept outside it, in the folder recs-db is given them from.

README.md:

    # The lending library

    Lends books at the desk. `python -m unittest discover tests` runs the checks.

docs/vision.org:

    #+TITLE: Vision

    * Vision
    Every library knows which books it can lend today.

docs/records-service.place, for checks 1 to 3 (checks 4 and 10 to 12 have http://127.0.0.1:4950 in its place, committed):

    http://127.0.0.1:4960

src/loans.py:

    from datetime import timedelta

    LOAN_DAYS = 14


    def lend(book, borrower, day):
        return {"book": book, "borrower": borrower, "last_day": day + timedelta(days=LOAN_DAYS)}

src/renewals.py:

    """Renew a loan at the desk.

    Each renewal is appended to a log, and the loan is never changed. Changing the
    loan in place would be simpler and faster to read, but would lose what the loan
    said before; we took the log, and pay for it by reading it through each time.
    """
    from datetime import timedelta

    GRACE_DAYS = 3


    def renew(log, loan, today):
        """Renew for 14 days, up to the last of the grace days after the last day."""
        if today > loan["last_day"] + timedelta(days=GRACE_DAYS):
            raise ValueError("The grace days of this loan are over.")
        log.append({"loan": loan, "last_day": today + timedelta(days=14)})

tests/test_loans.py:

    import sys
    import unittest
    from datetime import date

    sys.path.insert(0, "src")
    from loans import lend


    class Lend(unittest.TestCase):
        def test_a_loan_lasts_14_days(self):
            self.assertEqual(lend("Dune", "Ola", date(2026, 3, 1))["last_day"], date(2026, 3, 15))

AGENTS.md, for checks 10 to 12 only:

    # The lending library

    This system's reification modalities: code, in src/, checked by tests/.
    Its service is at http://127.0.0.1:4950; `recs-service`, run at the root of this repository, starts it.
    Its records are read with `recs-db`.

    <!-- The recs files' text begins here. -->
    # How to work with this system

    This system keeps records as the source of truth for its reification.
    <!-- The recs files' text ends here. -->

lending.org:

    #+TITLE: Start the records of the library
    #+SOURCE_RECORD: ?lend

    * ?lending Lending
    :PROPERTIES:
    :KIND: BC
    :END:
    Gives the people who lend a library's books one place to see who holds each book and when it is due back.

    * ?loan Loan
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :END:
    A borrower's hold on a copy of a book until the day it is due back.

    * ?fourteen A loan lasts 14 days
    :PROPERTIES:
    :KIND: BR
    :USES: ?loan
    :END:
    Rule: A [[?loan][loan]] lasts 14 days from the day it is made.

    1. The one where Ola borrows Dune
    Given Ola borrows Dune on 1 March
    When the library makes the loan
    Then Dune is due back on 15 March

    * ?loan-id Loan id
    :PROPERTIES:
    :KIND: DD
    :USES: ?loan
    :END:
    [[?loan][loan]]
    #+begin_src lean
    /-- A loan id is the number the library gives a loan. -/
    structure LoanId where
      /-- The number. -/
      number : Nat
      /-- The number is not zero. -/
      v1 : number ≠ 0
    #+end_src

    * ?lend Lend a book
    :PROPERTIES:
    :KIND: UC
    :CITES: ?fourteen from 2; ?loan-id from 2
    :USES: ?loan from 2
    :END:
    ** Primary actor
    Librarian

    ** Scope
    The lending library

    ** Level
    User goal

    ** Stakeholders and interests
    - i1. Librarian – wants to know which books the library can lend today.

    ** Main success scenario
    1. The librarian gives the system the book and who borrows it.
    2. The system makes the [[?loan][loan]], with the number [[?loan-id]] gives and the last day [[?fourteen]] gives.
    3. The system shows the librarian the day the book is due back.

lending-title.org, with the identifiers the service drew for the proposal and for ?lending:

    #+REVISES: TRF-1
    #+TITLE: Say how the library lends

    * BC-1 Lending
    :PROPERTIES:
    :KIND: BC
    :END:
    Gives the people who lend a library's books one place to see who holds each book, and when it is due back.

retire-title.org, with the identifiers the service drew for the proposal and for ?fourteen:

    #+REVISES: TRF-2
    #+TITLE: Let the librarian set the last day

    * Retire BR-1 A loan lasts 14 days
    The librarian sets the last day.

renewal.org, with the identifier the service drew for ?loan-id in place of DD-1:

    #+TITLE: Number each renewal
    #+SOURCE_RECORD: ?renew

    * ?renewal Renewal
    :PROPERTIES:
    :KIND: DD
    :IMPORTS: DD-1
    :END:
    [[DD-1]]
    #+begin_src lean
    /-- A renewal is a loan a borrower renews, with the reason the borrower gives. -/
    structure Renewal where
      /-- The identifier of the loan to renew. -/
      loan : LoanId
      /-- Why the borrower renews the loan. -/
      reason : String
      /-- The reason is not empty. -/
      v1 : reason ≠ ""
    #+end_src

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :CITES: ?renewal from 2
    :END:
    ** Primary actor
    Librarian

    ** Scope
    The lending library

    ** Level
    User goal

    ** Stakeholders and interests
    - i1. Librarian – wants to know which books the library can lend today.

    ** Main success scenario
    1. The librarian asks the system to renew what a borrower holds.
    2. The system writes the renewal down, as [[?renewal]] gives it.

broken-lean, executable:

    #!/bin/sh
    echo "could not load the Init library" >&2
    exit 1
