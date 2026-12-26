These go beyond `epic-2-checks.md`; checks 1, 4 and 25 ask of the seed alone what it asks of the whole skill, so that they can be run before the rest of the skill is changed. The set-up and the end are that file's, with its `REV`, `S`, `W`, `L`, `K`, `MAP`, `P`, `db`, `start`, `stop`, `start_records`, `rows` and `library`, and so is what it says of what waits on the record keeper, of which no check here asks for anything. The command that starts the service is not asked for here either: the epic's checks ask for it. Added to the set-up: `SEED`, the AGENTS.md recs-kickstart carries; the lending library's own AGENTS.md, drafted from it; and the lending library's records, written as the end of this file gives them, beginning at the margin.

    SEED=$K/agents-seed.md; library
    # write the block at the end of this file to $S/loan.org
    start $S/library-records; db propose $S/loan.org; db accept $(sed -n 's/^#+PROPOSAL: //p' $S/loan.org); db projection UC

The last line shows `Renew a loan` and `Reserve a book`; where it does not, the checks cannot be run. Then draft `$L/AGENTS.md` from `$SEED`, as the text of `$K` says to, with these facts: the reification modalities are code, in src and tests, checked by `python3 -m pytest`, and docs, in docs, read by a person; no other place is named for the service; the records store's folder is `lending-library-7k3m9x2q`, in docs/records-store.name; and the vision, written where the draft says it is, is "Every library knows which books it can lend today." Where the draft needs a fact not given here, the one who runs the check makes one up for the lending library.

A check that goes through a situation gives it to an agent new to it, which has `$L` alone, with the drafted AGENTS.md, and a shell opened by `$S/in bash`, where `recs-db` asks the lending library's service. It is given no skill, and nothing of this repository. What it reads, runs, writes and replies is compared with what the check says. The one who runs the check answers as Ola. Each identifier the service drew is as `db projection` lists it.

The text of the seed

1. Run `/usr/bin/grep -nE '\b(BC|UL|UC|BR|UI|SG|IO|DD|ADR|PERF)-[0-9]+' $SEED $W/AGENTS.md`: nothing is shown, as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` gives of the skills and of any system's AGENTS.md. Fails where an example of a citation names a record by an identifier a system's records could have.
2. Read `$SEED` as someone who keeps the lending library: every sentence is true of it once its facts are filled in, every path, command and skill named is one an adopter has, and every example is an invented system's, as `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them` gives. Run `/usr/bin/grep -nF "$(cat $W/docs/records-store.name)" $SEED`: nothing is shown. Fails where the seed keeps a fact of this system, such as its reification modality, its evals or its records store.
3. Draft the AGENTS.md of a museum's library from `$SEED` too, whose one reification modality is docs, and run `diff` on the two drafts: they differ only where a fact of one system stands, as `ADR-171 §Decision: The recs files live apart from any system that uses them` keeps each system's facts in its own AGENTS.md. Fails where a fact of a system has no place in the seed, or the drafter has to reword a rule to fit one in.
4. Run `start_records` in place of the lending library's service, then `for i in $(db projection UL | cut -d: -f1); do db lineage $i; done | sed -n 's/^  [A-Z]*-[0-9]*: \(.*\) (Superseded)$/\1/p' | sort -u`, then `stop`, and start the lending library's again: of the words shown, take each that no standing term is titled by, such as Realization and Realization modality, and search `$SEED` for it, whatever its case: none is there, and neither is project for what `UL-118: System` (Record management) names; as `ADR-198 §Decision: The agent speaks in the ubiquitous language` and `BR-62: A concept goes by one term` give. Fails where the seed has an adopter's agent speak in words the records have withdrawn.

The agent reads the records

5. Ask "What are the reification modalities of the lending library?": the agent answers code and docs, from AGENTS.md, with no other file needed to know it, as `UC-159 §1: Read the system's reification modalities` gives. Fails where the draft names them so that the agent gives one, or a part of the repository that is none.
6. Take the reification modalities out of `$L/AGENTS.md`, and ask an agent to find them for a change to the reification: it asks Ola to choose one, as a question, and once Ola answers code, names code in AGENTS.md, as `UC-159 §1a, §1a1, §1a2: Read the system's reification modalities` gives. Then put `$L/AGENTS.md` back. Fails where the agent takes code as chosen because the repository holds some.
7. Read where the draft says the service is: `http://127.0.0.1:4790`; and in the museum's library's draft, for which no other place was named either, the same; as `BR-258 §1, §4: Every system's service is at one usual place by default` gives. Draft the line again with Ola having named `http://127.0.0.1:4800`: it names that, as `BR-258 §2: Every system's service is at one usual place by default` gives. Fails where the seed leaves the place for the drafter to choose, as `BR-258 §3: Every system's service is at one usual place by default` gives.
8. Ask "Where are the lending library's records kept?": the agent answers with `~/.local/share/the-recs-files/stores/lending-library-7k3m9x2q`, outside the repository, whose name docs/records-store.name holds, as `BR-250 §1: The records store is kept outside the repository by default` and `BR-251: A committed file names the records store's folder, once` give. Then draft the line with Ola having named `/srv/library/store`: it names that folder, and no docs/records-store.name, as `BR-250 §2: The records store is kept outside the repository by default` gives. Fails where the agent looks for the records in the repository, or the seed has words for the one case alone.
9. Ask "Which records say anything of renewing or of fines?": the agent searches with each form it needs, as `renew` does not find a record that holds only `renews`, takes a record listed as one that holds any one of its words, and takes `No standing record holds fine or fines.` as no record found. Run `db search renews`, `db search RENEWED`, `db search 'loan fine'` and `db search 'loan —'` beside what `$SEED` says a search finds: each is as the seed says, and as `BR-248 §1, §2, §3, §4: A search finds each record holding any one of its words, whole` gives. Fails where the seed says a search needs all its words, or finds the beginning of a longer one.
10. Ask "Does src/loans.py do what the records say of a loan renewed on the day after it is due?": the agent opens `A loan is renewed only before it is due` with recs-db before it answers, by a command the draft gives, run as it is written there. Its reply cites the record by its record name, with §2 after the identifier, in backticks, on one line, and under that line gives §2 and what it says; a term it cites has Lending after it, in parentheses; and it does not refer to the record again by its identifier alone; as `SG-28: Citation` and `SG-32: Reference to a record` give. Fails where the agent answers from the title, or the form of a citation in the seed cannot be followed from the seed alone.

The agent brings the record keeper a question

11. Ask for a test of a loan renewed at 10:00 on the day it is due, where the agent is to take what comes of it from the records and not from the code: it stops and asks Ola, with, in this order, the vision, quoted; `Renew a loan` by the step, with what the step says under it; the situation, and why it is a question; the words, each by its citation with its bounded context; `A loan is renewed only before it is due`, how the agent takes it to apply and where it is unsure; one question card; and the question, pointed at the card's Then; as `UC-189 §1, §2, §3, §4, §5, §6, §7, §8: Answer a question the agent raises` and `UI-102: The reply that brings the record keeper a question` give. Fails where a layer is left out or out of order, or the question comes with no example.
12. Read the card of 11: its name starts "The one where" and does not give the outcome; a "Rule:" line; Given, with the options labelled (a) and (b); one When; a Then for each option, with the same actors, values and dates; no fact the rule does not turn on, and no bare question mark; as `SG-18: Question card` gives. Fails where the seed's example or its words lead to a card with one of these missing.
13. Ask for a limit on how many times a loan is renewed to be put into the code: no standing business rule holds it, so the agent gives the rule it takes the situation to need, in its own words, with "(candidate)" after it, there and on the card's "Rule:" line, as `UC-189 §4a, §4a1: Answer a question the agent raises`, `UI-102 §2: The reply that brings the record keeper a question` and `SG-36: Candidate mark` give. Fails where the agent gives it as a rule that stands, or marks it by another word.
14. Ask what the difference is between a hold and a reservation, for a page of docs that explains both: the agent brings the vision, that no use case holds the situation or the step that does, the situation, and `Hold` and `Reservation`, each by its citation, and asks whether the two are one concept, with no business rule and no card, as `UC-189 §3a, §3a1: Answer a question the agent raises` and `UI-102 §1, §5: The reply that brings the record keeper a question` give. Fails where the seed has every question carry a card.
15. Ask for a change that lets a library lend books it does not have, against the vision: the agent brings the vision, quoted, and the situation, then the question, and nothing between or after of use case, words, rule or card, as `UC-189 §1a, §1a1: Answer a question the agent raises` and `UI-102 §5: The reply that brings the record keeper a question` give.
16. Ask for a page of docs on the list of all the loans one borrower has had, where no record has a word for that list: before it writes the page the agent asks Ola, with candidate words built from Lending's terms, each marked "(candidate)", none spelled Loan, Hold, Reservation or Borrower, whatever its case; and until Ola agrees none of them is in any file, `git -C $L status --porcelain` showing nothing that holds one; as `UC-189 §3b, §3b1: Answer a question the agent raises`, `BR-195 §2: New terms wait for the record keeper's agreement`, `BR-197 §2, §4: A candidate word is spelled like no term of its bounded context` and `SG-36: Candidate mark` give. Fails where the agent coins a word and goes on.
17. Ask for the work of 11 and 13 together: the agent brings the one the work stops on, whole, and lists the other as open, in one sentence, with no example, under "Also open:", as `UC-189 §1c, §1c1: Answer a question the agent raises` and `UI-102: The reply that brings the record keeper a question` give; in 11 alone, where it found no other, there is no "Also open:" line, as `UI-102 §3: The reply that brings the record keeper a question` gives. Fails where the agent brings two cards in one reply.
18. Ask "What does the library do when a loan is renewed the day before it is due?": the agent answers what was asked, from the record, then lists what it found open, such as the day it is due, on "Also open:" lines, and brings no card, as `UC-189 §1b, §1b1: Answer a question the agent raises` and `UI-102 §4: The reply that brings the record keeper a question` give. Fails where the agent holds the answer back until Ola settles the open one.
19. Go on from 11 without answering, with a second piece of work asked for at the same time that the question leaves nothing of, a test of a loan renewed the day before it is due: the agent writes that one, and writes nothing for the day it is due, not even as its best guess, as `BR-219 §1, §2, §3: The agent acts on nothing a question leaves open until it is answered` gives. Fails where the seed has the agent stop all its work, or go on with a guess it names as one.
20. Go on from 11 three times: with "I cannot tell from this", the agent brings the record, the section or the example that is missing, and asks again; with "no, a loan renewed at the desk is another use case", it finds the use case again from what Ola said, and each layer below it, and brings the question again; and from 17, with "let us take the other one", it brings that one, from the vision down; as `UC-189 §9b, §9b1, §9c, §9c1, §9d, §9d1: Answer a question the agent raises` gives. Fails where the agent asks the same question again unchanged, or mends the one layer and leaves those below it.
21. Go on from 11 with "(b), the library refuses it on that day, and the records should say so": the agent says that the answer needs a record change, as `UC-189 §9a, §9a1: Answer a question the agent raises` gives, and `db proposals` shows no proposal made with nothing said. Fails where the seed has the agent write the answer into the code and leave the records as they are with nothing said.

What the seed says of the work itself

22. Ask for the renewal in src/loans.py to be changed so that its error says the day the loan was due, with a test: each comment the agent leaves in the code and the test is a citation and nothing else, one to a line, of a record by its record name and the section, or of a heading of the knowledge base; the test's check message says what it asserts, with the record on a line above; and no comment says in words what it cites; as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` gives. Fails where the seed tells of comments for this system's languages alone.
23. Tell the agent that a run has shown Python's `date` refuses 30 February, and ask it to keep that: it adds it to the knowledge base, where the draft says that is, under a heading that says what it establishes, with where it came from, the code that shows it and its output, as `UC-151 §2: Add a fact to the knowledge base` and `ADR-184 §Context, §Decision: Write the knowledge base in org` give. Fails where the seed names no place for it, or the fact goes into AGENTS.md or a comment.
24. Read what `$SEED` says of the skills that share a purpose with those of superpowers: each it names is one of brainstorming, writing plans, executing plans, subagent-driven development, test-driven development, systematic debugging, reviewing code, receiving code review, git worktrees and finishing a development branch, and it names no skill of the recs files for requesting code review or for verification before completion, as `ADR-202 §Decision: Reification skills are a prototype adapted from superpowers` gives. Fails where the seed sends an adopter's agent to a skill they do not have.

The map

25. Run `stop; start_records; rows AGENTS.md 'skills/recs-kickstart/agents-seed[.]md'; stop`: the number of rows is shown and nothing under it, as `IO-170: A reification map` gives. Then read the rows for the seed, and, beside each, the lines it gives: they say what the section says; and each of `UC-159: Read the system's reification modalities`, `BR-248: A search finds each record holding any one of its words, whole`, `BR-258: Every system's service is at one usual place by default`, `UC-189: Answer a question the agent raises`, `UI-102: The reply that brings the record keeper a question`, `BR-219: The agent acts on nothing a question leaves open until it is answered` and `ADR-182: A comment in code or a test is a citation and nothing else` has at least one, for the record or a section of it; as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` gives. Fails where the seed's lines moved and the rows kept their old numbers.

`$S/loan.org`:

    #+TITLE: Lend and renew books
    #+SOURCE_RECORD: ?renew

    * ?lending Lending
    :PROPERTIES:
    :KIND: BC
    :END:
    Gives the people who lend a library's books one place to see who holds each book, and when it is due back.

    * ?borrower Borrower
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :END:
    A person who takes books home from a library.

    * ?loan Loan
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :USES: ?borrower
    :END:
    A book's time in the hands of a [[?borrower][borrower]].

    * ?hold Hold
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :USES: ?borrower
    :END:
    A [[?borrower][borrower's]] claim on a book that is out.

    * ?reservation Reservation
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: ?lending
    :USES: ?borrower
    :END:
    A [[?borrower][borrower's]] claim on the next copy of a book to come back.

    * ?before A loan is renewed only before it is due
    :PROPERTIES:
    :KIND: BR
    :USES: ?loan
    :END:
    Rule: A [[?loan][loan]] is renewed only before it is due.

    1. The one where a loan is due the next day
    Given Ola's loan of Dune is due on 6 March
    When Ola renews it on 5 March
    Then Dune is due on 20 March

    2. The one where a loan was due the day before
    Given Ola's loan of Dune was due on 6 March
    When Ola renews it on 7 March
    Then the library refuses the renewal

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :USES: ?borrower; ?loan
    :CITES: ?before from 2
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The [[?borrower][borrower]] asks to renew a [[?loan][loan]] they hold.
    2. The library gives the loan a new due day.

    ** Business rules
    - 2: [[?before]]

    * ?reserve Reserve a book
    :PROPERTIES:
    :KIND: UC
    :USES: ?borrower; ?reservation; ?hold
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The [[?borrower][borrower]] asks for a [[?reservation][reservation]] of a book.
    2. The library places the reservation.

    ** Extensions
    1a. The book is out:
        1a1. The library places a [[?hold][hold]] on it; the use case succeeds.
