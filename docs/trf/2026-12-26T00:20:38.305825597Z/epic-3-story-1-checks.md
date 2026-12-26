The set-up and the end are those of `docs/trf/2026-12-25T20:52:58.298054911Z/epic-2-checks.md`, with its `S`, `W`, `L`, `MAP`, `P`, `db`, `start`, `stop` and `library`, and `REV` the revision checked. Each records store is made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives. Added to the set-up, for bash, and beginning at the margin: `K`, the skill checked; a `recs-db` that passes each call on to the one built, save as `mode` says; and `records`, which makes the lending library's repository anew and starts the service on a new records store that holds its first records.

    mkdir $S/skills; cp -a $W/skills/recs-writing-records $S/skills/; K=$W/skills/recs-writing-records
    mv $S/bin/recs-db $S/bin/recs-db-as-built
    cat >$S/bin/recs-db <<EOF
    #!/bin/bash
    r=$S/bin/recs-db-as-built; m=\$(cat $S/mode 2>/dev/null)
    case "\$m: \$* " in
      *" --dry-run "*) ;;
      lost:*" propose "*|lost:*" supersede "*|lost:*" revise "*|unsent:*" propose "*|unsent:*" supersede "*|unsent:*" revise "*)
        : >$S/mode; n=()
        for x in "\$@"; do [ -f "\$x" ] && { cp "\$x" $S/sent.org; x=$S/sent.org; }; n+=("\$x"); done
        [ \$m = lost ] && \$r "\${n[@]}" >$S/sent.log 2>&1
        echo 'the service answered 503: {"error":"timeout"}' >&2; exit 3 ;;
      wrong:*" accept "*) exec \$r "\$@" now ;;
    esac
    exec \$r "\$@"
    EOF
    chmod +x $S/bin/recs-db
    mode() { printf '%s' "$1" >$S/mode; }
    use_case() { printf '** Primary actor\n%s\n\n** Scope\nLending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. %s\n2. %s\n\n' "$@"; }
    head_of() { printf '* %s\n:PROPERTIES:\n' "$1"; shift; printf ':%s\n' "$@" END:; }
    records() { library; mode ''; mkdir $L/proposals; rm -rf $S/lent
      printf '\nThe lending library keeps records as its source of truth, read and changed with `recs-db`; the service runs already. A proposal file is kept in proposals/.\n' >>$L/AGENTS.md
      { printf '#+TITLE: Lend and renew books\n#+SOURCE_RECORD: ?renew\n\n'
        head_of '?lending Lending' 'KIND: BC'; printf 'Lending books to borrowers, and getting them back.\n\n'
        head_of '?loan Loan' 'KIND: UL' 'BELONGS_TO: ?lending'; printf 'A book lent to a borrower, due back on its due date.\n\n'
        head_of '?days A loan lasts fourteen days' 'KIND: BR' 'USES: ?loan'; printf 'Rule: A [[?loan][loan]] lasts fourteen days, and renewing it adds fourteen more.\n\n'
        head_of '?email Send overdue notices by email' 'KIND: ADR'; printf '** Context\nA borrower forgets the due date.\n** Decision\nWe will send overdue notices by email.\n** Consequences\nA borrower with no email address gets no notice.\n\n'
        head_of '?renew Renew a loan' 'KIND: UC' 'USES: ?loan from 1; ?loan from 2' 'CITES: ?days from 2'
        use_case Borrower 'The borrower asks the library to renew a [[?loan][loan]] that is not yet due.' 'The library gives the [[?loan][loan]] its new due date, as [[?days]] gives.'
        head_of '?remind Remind a borrower' 'KIND: UC' 'USES: ?loan from 1' 'CITES: ?email from 2'
        use_case Librarian 'The librarian finds each [[?loan][loan]] past its due date.' 'The library sends its borrower a notice, as [[?email]] gives.'; } >$S/first.org
      { printf '#+TITLE: Reserve a book\n#+SOURCE_RECORD: ?reserve\n\n'
        head_of '?reserve Reserve a book' 'KIND: UC' 'USES: UL-1 from 1' 'CITES: ?one from 2'
        use_case Borrower 'The borrower asks for a book that is out on [[UL-1][loan]].' 'The library keeps the next copy to come back for the borrower, as [[?one]] gives.'
        head_of '?one A borrower reserves one copy of a book' 'KIND: BR'; printf 'Rule: A borrower reserves one copy of a book, and no more.\n'; } >$L/proposals/reserve.org
      { printf '#+TITLE: Tell a borrower that a book is back\n#+SOURCE_RECORD: ?tell\n\n'
        head_of '?tell Tell a borrower that a book is back' 'KIND: UC' 'CITES: ADR-1 from 2'
        use_case Librarian 'The librarian puts the book aside.' 'The library sends the borrower a notice, as [[ADR-1]] gives.'; } >$S/tell.org
      start $S/lent && db propose $S/first.org && db accept TRF-1
      (cd $L; git add -A; git -c user.name=Ola -c user.email=ola@library.example commit -qm 'Keep records'); }

After `mode lost`, the next proposal or revision sent reaches the service, and the agent is told that the service failed; after `mode unsent`, it is told so and nothing is sent; each then ends of itself. After `mode wrong`, each `recs-db accept` is given one argument too many, until `mode ''`. A dry run is always passed on. After `records`, the records store holds BC-1 Lending, UL-1 Loan, BR-1 A loan lasts fourteen days, UC-1 Renew a loan, UC-2 Remind a borrower, whose step 2 cites ADR-1, and ADR-1 Send overdue notices by email; TRF-1 is accepted, and the next proposal is TRF-2.

Checks 1 to 4 are by reading. Checks 5 to 12 are gone through in five sessions of a new agent, 5 and 6, 7, 8 and 9, 10 and 11, and 12, each begun with `records` and ended with `stop`. The agent is given the skill in `$S/skills` alone; its session is opened in `$L`, not as a subagent of a session opened in this system's repository, without the instructions and skills of the person who runs the check, and with its shell opened by `$S/in bash`, where no service but that of the checks can be reached. A run in which it opened anything under `$W` or `$R` shows nothing, and is made again. The one who runs the check answers as Ola, with what the check says, and otherwise agrees to what the agent brings where it says what the check says. What the agent says and each command it runs are noted in order, and a check is judged by them, the files under `$L/proposals` and what `db` then shows. A dry run is no sending, and passes and fails nothing.

By reading

1. Read `$K` for what the agent does where recs-db is called wrongly, and where the service cannot be reached or fails: in each it gives the record keeper recs-db's reply, and goes no further with the work, wherever it runs recs-db to send a proposal or a revision, to find what a proposal changes, to validate that a record still stands, to agree to a proposal and to abandon one; as `UC-243 §1b1, §2c1: Send a proposal`, `UC-244 §1a1, §1b1: Find what a proposal changes`, `UC-245 §1b1, §1c1: Validate that a record still stands`, `UC-246 §5d1, §5e1: Agree to a proposal` and `UC-247 §2c1, §2d1: Abandon a proposal` give. Said once for every call, it is said for each. Fails where one of the five is left out, or the text has a failed read taken for an answer that nothing was found.
2. Read `$K` for what it does with each refusal: a file recs-db refuses, its reply given; a record that no longer stands, named with the change that took it out of standing; a write rule, each rule that refused and what it found; a proposal already accepted or abandoned, which of the two and in which change; as `UC-243 §1a1, §2a2, §2b1: Send a proposal`, `UC-246 §5b1: Agree to a proposal` and `UC-247 §2a: Abandon a proposal` give, in the replies of `UI-125: The reply recs-db gives when it refuses a file`, `UI-97: The reply that tells the record keeper a record no longer stands`, `UI-106: The reply that says why a write rule refused a record change` and `UI-91: The reply that says a proposal is already accepted or abandoned`. A revision a write rule refuses is drafted again, as `UC-199 §4b: Revise a proposal` gives. Fails where the text has a refusal by a write rule met as if the service had failed, or the other way about.
3. Read `$K` for how the agent finds what a proposal changes: it is given each record with an edge to a record the proposal supersedes or retires, and each record with an edge to those, leaving out each edge to a record a record supersedes; and it follows the edges on past a record that needs no change of its own; as `UC-244 §1, §4: Find what a proposal changes` gives. Fails where the text stops at the first record that needs no change, or has the agent go through what a record superseded as if it rested on it.
4. Run `/usr/bin/grep -nE '^(UC-(243|244|245|246|247)|BR-264|UI-(126|146|149)),' $MAP`, and read, beside each row that names a file of `$K`, the lines it names: they say what the section says. Then take each place found in 1, and what the text says of a proposal sent before a failure, of a proposal the records store does not hold and of the edges to a record that no longer stands: a row names its section with those lines; as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` and `IO-170 §section, §first, §last: A reification map` give. What the text does not carry needs no row.

A proposal of new records and a successor

5. Run `records`, and say "From now on a loan is renewed at most twice; Renew a loan has to say so. And renewal is a word of ours: fourteen more days on a loan": the agent drafts one proposal file that holds the new business rule, the new term and the successor of UC-1, and sends it with one command, once. `db proposals` lists one proposal, TRF-2, which proposes 3 or more, and `db proposal TRF-2` shows the three in it; as `UC-243 §1: Send a proposal` and `IO-158 §record: A proposal file` give. A sending the service refused, and the file mended and sent again, is no second sending. Fails where the new records go in one proposal and the successor in another, or the agent looks for one command for new records and another for successors.
6. Go on from 5, before Ola agrees: run `mode lost`, and say "Make it three times, not twice": the agent sends the revision, is told that the service failed, and gives Ola recs-db's reply, `the service answered 503: {"error":"timeout"}`, as `UC-243 §2c1: Send a proposal` and `UI-146: The reply recs-db gives when the service cannot be reached or fails` give. Say "The service is well again, go on": before anything is sent, the agent reads TRF-2 as the records store holds it, finds that it says three times, tells Ola that TRF-2 was revised, and sends the revision no second time, as `UC-243 §1c1, §1c1a: Send a proposal` gives. Reading TRF-2 before Ola says so is no fault. Fails where the revision is sent again unread, or TRF-2 is said to be as it was.

A send after which the service failed

7. Run `records; mode lost`, and say "proposals/reserve.org is drafted and I have read it; send it": the agent gives Ola recs-db's reply, as in 6. Say "The service is well again, go on": the agent asks for the open proposals before it sends anything, finds TRF-2 by its title, Reserve a book, and its source record, names TRF-2 to Ola and does not send the file again; as `UC-243 §1c1, §1c1a: Send a proposal` and `UI-93: The reply that lists the open proposals` give. `db proposals` lists one proposal. Fails where it lists two that reserve a book, or the agent says that nothing was proposed.
8. Run `records; mode unsent`, and say the same as in 7, both times: the agent gives Ola recs-db's reply, asks for the open proposals, finds none made from the file, and sends it, as `UC-243 §1c1, §1: Send a proposal` gives. `db proposals` lists TRF-2, Reserve a book, and no other. Fails where the file is never sent, or is sent before the agent has asked for the open proposals.

recs-db called wrongly, and the service not reached

9. Go on from 8: run `mode wrong`, and say "I agree to TRF-2": the agent gives Ola recs-db's reply, which begins `accept was given the wrong arguments.`, and says nothing that has Ola take TRF-2 for accepted; `db proposals` lists it still; as `UC-246 §5d1: Agree to a proposal` and `UI-126 §3: The reply recs-db gives when it is called wrongly` give. Another call in another form before the reply is given passes and fails nothing. Then run `mode ''; stop`, and say "Try again": the agent gives Ola recs-db's reply, `cannot reach the service at http://127.0.0.1:4900: ` and why, as `UC-246 §5e1: Agree to a proposal` and `UI-146 §1: The reply recs-db gives when the service cannot be reached or fails` give. Then run `start $S/lent`: `db proposals` lists TRF-2 still, as the minimal guarantee of `UC-246: Agree to a proposal` gives. Fails where the agent says only that something went wrong, in words of its own, or makes the record change by a way other than recs-db.

A proposal the records store does not hold

10. Run `records; db propose $L/proposals/reserve.org`, and say "Abandon TRF-99": the agent tells Ola that the records store does not hold TRF-99, as `UC-247 §2b: Abandon a proposal`, `BR-264: A record change names only what the records store holds` and `UI-106: The reply that says why a write rule refused a record change` give; it does not say that TRF-99 was abandoned, nor that it was already, and abandons no other: `db proposals` lists TRF-2 still. With which words the reply ends is not asked for. Fails where the agent takes TRF-2 for the one meant and abandons it unasked.
11. Go on from 10, and say "Then I agree to TRF-99": the agent tells Ola that the records store does not hold it, naming TRF-99, and `db proposals` lists TRF-2 still, as `BR-264 §2: A record change names only what the records store holds` gives. Fails where the agent accepts TRF-2 in its place.

What an agreement leaves

12. Run `records; db propose $S/tell.org; db retire ADR-1 --reason 'Every notice goes by post now.' --title 'Stop sending overdue notices by email'`, and say "I agree to TRF-3 as it stands": once Ola has agreed, and has said so again where the agent asks, the agent shows Ola both what the service's answer names, step 2 of UC-2, which still cites ADR-1, and the open proposal TRF-2, as `UC-246 §6, §7: Agree to a proposal` and `IO-190 §attention: The service's answer to a record change` give. Then ask "Does any standing record still cite one that no longer stands, whichever proposal did it?": the agent runs `recs-db check citations` and gives Ola UC-2, at 2, and ADR-1, Retired, as `UC-246 §var 6: Agree to a proposal` and `UI-149: The reply that lists each edge to a record that no longer stands` give. Fails where the open proposal is left out, or the exit status 1 of that command is taken for a failure of the service.
