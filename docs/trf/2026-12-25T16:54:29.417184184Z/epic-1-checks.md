Set-up, once for the file; its commands are for bash. `$R` is this system's repository, `REV` the revision of the merged reification and `BASE` the revision the change started from. Everything runs in a network namespace of its own, so nothing meets the live service at `http://127.0.0.1:4790`; each records store is made for the checks, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives.

    R=/home/stag/src/workbench/recs-files-relatedb; REV=<the merged revision>; BASE=<the revision the change started from>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir "$S/home"
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    cat >$S/env.sh <<EOF
    export R=$R S=$S W=$W HOME=$S/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1
    export RECS_RELATE_BIN=$R/.relate/bin/relate P=http://127.0.0.1:4900; unset RECS_PLACE RECS_STORE
    EOF
    cat >>$S/env.sh <<'EOF'
    # start FOLDER: starts the service on the records store $S/FOLDER, and waits until it answers at $P, or ends
    start() { ( cd $W/service && exec env RECS_PLACE=$P RECS_STORE=$S/$1 mix run --no-halt </dev/null >$S/a.out 2>&1 ) & pid=$!; echo $pid >$S/a.pid
      for i in $(seq 240); do
        kill -0 $pid 2>/dev/null || { echo "the service ended"; cat $S/a.out; return; }
        curl -s -o /dev/null $P/projections/UC && { echo "the service answers"; return; }; sleep .25
      done; echo "the service does not answer"; }
    stop() { q=$(cat $S/a.pid); kill -TERM $q 2>/dev/null; for i in $(seq 80); do kill -0 $q 2>/dev/null || return 0; sleep .25; done; echo "pid $q still runs"; }
    ask() { $W/recs_db/recs-db --service $P "$@"; echo "status $?"; }
    drawn() { awk -v h="* ?$2 " 'index($0,h)==1{f=1} f&&$1==":IDENTIFIER:"{print $2;exit}' $1; }
    accept() { ask accept "$(sed -n 's/^#+PROPOSAL: //p' $1)"; }
    # library NAME EDGE TEXT: a new records store of two accepted use cases; step 6 of the second cites the first,
    # at the sections EDGE in its edges and TEXT in its text
    library() { sed -e "s/@EDGE@/$2/" -e "s/@TEXT@/$3/" $S/library.org >$S/$1.org; start $1
      ask propose $S/$1.org; accept $S/$1.org; RENEW=$(drawn $S/$1.org renew); RETURN=$(drawn $S/$1.org return); echo "RENEW $RENEW, RETURN $RETURN"; }
    # successor NAME MOVES: the file $S/NAME.org, a successor of RENEW and the moves of the edges of RETURN
    successor() { sed -e "s/@MOVES@/$2/" -e "s/@RENEW@/$RENEW/g" -e "s/@RETURN@/$RETURN/g" $S/successor.org >$S/$1.org; }
    # post DRY_RUN MOVE ...: sends the service the object of the same proposal; each MOVE is FROM:SECTIONS:SECTIONS MOVED TO
    post() { /usr/bin/python3 $S/object.py $RENEW $RETURN "$@" | curl -s -w '\nHTTP %{http_code}\n' -H 'content-type: application/json' --data-binary @- $P/changes; }
    EOF
    ( unshare -rn sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid ); sleep 1
    printf '#!/bin/sh\nBASH_ENV=%s/env.sh exec nsenter -t $(cat %s/ns.pid) -U -n --preserve-credentials bash "$@"\n' $S $S >$S/in; chmod +x $S/in
    $S/in <<'EOF'
    mv $W/records/store $S/copy-in-checkout
    (cd $W/service && mix compile) && (cd $W/recs_db && mix escript.build)
    EOF

Write `$S/library.org`, `$S/successor.org` and `$S/object.py` as the end of this file gives them, each beginning at the margin. Run the commands of each of the checks 1 to 5 in one call of `$S/in <<'EOF'` … `EOF`, which loads the functions above, and end it with `stop`. Each begins with `library`, whose `propose` and `accept` both end 0; where they do not, the check cannot be run. At the end: `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

The sections of an edge, in any order

1. Run `library c1 '§2, §4' '§2, §4'`, `successor m1 "$RENEW §2, §4 from 5 to ?renew §3; $RENEW §4, §2 from 6 to ?renew §3, §5"`, `ask propose $S/m1.org`, `accept $S/m1.org`, `ask cites $RETURN`, `ask show $RETURN`, then `V=$($W/recs_db/recs-db --service $P show $RETURN | sed -n 's/^Accepted since //p')` and `ask show $RETURN --as-of $V`: the proposal is made and accepted, each with status 0; `cites` shows that step 5 cites §3 of the successor and step 6 its §3 and §5; the text `show` gives cites the successor at both steps, and `$RENEW` at neither; as of `$V` both steps cite §2 and §4 of `$RENEW` again, as `BR-262 §8: A file or object is read in any case or order only where this rule says`, `ADR-195 §Decision: Move an edge to a superseded record's successor, in place` and `ADR-191 §Consequences: Keep a node for each move of an edge` give. Fails where the move of step 6 finds no edge, or the edge moves and the text stays; or where the two moves, which differ in the section the edge goes from, are taken for two of one edge.
2. Run `library c2 '§4, §1, §2' '§1, §2, §4'`, `successor m2 "$RENEW §2, §4 from 5 to ?renew §3; $RENEW §2, §4, §1 from 6 to ?renew §5"`, `ask propose $S/m2.org`, `accept $S/m2.org`, `ask cites $RETURN` and `ask show $RETURN`: the proposal is made and accepted, step 6 cites §5 of the successor, in its edges and in its text, and no step cites `$RENEW`, as `BR-262: A file or object is read in any case or order only where this rule says` gives the edge as the same edge whatever the order of its sections, and `ADR-195 §Decision: Move an edge to a superseded record's successor, in place` gives the text. Fails where only a move's sections are read in any order and not those of the record's own edge, where only two sections turned about are told as the same, or where the text is searched for in the order of the edge or of the move.
3. Run `library c3 '§2, §4' '§2, §4'`, `successor m3 "$RENEW §2, §4 from 5 to ?renew §3; $RENEW §2, §4 from 6 to ?renew §3"`, `ask propose $S/m3.org`; then `T=$(sed -n 's/^#+PROPOSAL: //p' $S/m3.org); N=$(drawn $S/m3.org renew)`, `printf '%s\n' "#+REVISES: $T" '' "* Move $RETURN Return a book" ':PROPERTIES:' ":CITES: $RENEW §4, §2 from 5 to $N §1; $RENEW §4, §2 from 6 to $N §5" ':END:' >$S/r3.org`, `ask revise $S/r3.org`, `ask accept $T` and `ask cites $RETURN`: the proposal is revised and accepted, each with status 0, and step 5 cites §1 of the successor and step 6 its §5, neither its §3, as `BR-262: A file or object is read in any case or order only where this rule says` and `IO-160: A revision file` give. Fails where a revision's moves are read in the order written alone.

An edge moved twice

4. Run `library c4 '§2, §4' '§2, §4'`, then in turn `post true 5:2,4:3 6:4,2:5`, `post false 5:2,4:3 6:2,4:3 6:4,2:3`, `post false 5:2,4:3 6:2,4:3 6:4,2:5`, `post false 5:2,4:3 6:4,2:3 6:4,2:3`, then `ask proposals` and `ask cites $RETURN`: the first, a dry run holding one move of each edge, is answered `HTTP 200` with `"dry_run": true`; each of the other three is answered `HTTP 400` with `malformed`, naming the invariant that no edge is moved twice; `proposals` lists no proposal, and steps 5 and 6 still cite §2 and §4 of `$RENEW`; as `BR-262 §8, §9: A file or object is read in any case or order only where this rule says`, `DD-62 §v7: Proposal`, `BR-229 §8: A file or object not wholly in its form is refused whole` and `IO-159: The service's answer to a proposal` give. Fails where two orders are taken for two edges, where the sections moved to are counted as part of the edge, as in the third, or where the object is refused only by a write rule, with 409.
5. Run `library c5 '§2, §4' '§2, §4'`, `successor m5 "$RENEW §2, §4 from 5 to ?renew §3; $RENEW §2, §4 from 6 to ?renew §3; $RENEW §4, §2 from 6 to ?renew §5"`, `ask propose $S/m5.org`, `/usr/bin/grep -c -e '^#+PROPOSAL' -e '^:IDENTIFIER' $S/m5.org` and `ask proposals`: `propose` ends with status 1, `grep` counts 0, and `proposals` lists no proposal, as `BR-262 §9: A file or object is read in any case or order only where this rule says`, `DD-62 §v7: Proposal` and `IO-182: Exit statuses and streams of recs-db` give. Fails where recs-db sends one move of the two, and the proposal is made.

What the code cites

6. Run `git -C $R grep -nw 'BR-212' $REV -- service recs_db`, then `git -C $R grep -nwE 'BR-262|DD-62' $REV -- service recs_db`: the first shows nothing; in the second each citation of either record, alone on its line, gives the record's name in full, `A file or object is read in any case or order only where this rule says` or `Proposal`, and each section it names is one the record has, §1 to §9 or §v1 to §v8, as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` gives. Fails where a citation of the superseded record is left, or is changed in its identifier alone and written out of the form.
7. Run `git -C $R diff -U5 $BASE $REV -- service recs_db` and read each comment on a line it adds, and each check of a test it adds or changes: each comment is one citation, of a record by its record name and the section carrying the claim, or of a heading of `docs/knowledge-base/` that is there at `$REV`; none says in words what it cites; where the claim is the order of an edge's sections, the comment cites the business rule; each such check has the record it rests on cited on a line above it, and its message says what it asserts; as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` gives. Fails where one comment explains the code, one line holds two citations, or a check's message holds the citation in place of the line above.

`$S/library.org`:

    #+TITLE: Renew and return books
    #+SOURCE_RECORD: ?renew

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower asks for more days.
    2. The desk finds the book.
    3. The desk asks who waits for the book.
    4. The desk gives a new day.

    * ?return Return a book
    :PROPERTIES:
    :KIND: UC
    :CITES: ?renew §2, §4 from 5; ?renew @EDGE@ from 6
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower brings the book.
    2. The desk takes the book.
    3. The desk looks at the book.
    4. The desk thanks the borrower.
    5. The desk finds the day, as [[?renew §2, §4]] gives.
    6. The desk shelves the book, as [[?renew @TEXT@]] gives.

`$S/successor.org`:

    #+TITLE: Renew loans for a fixed period
    #+SOURCE_RECORD: ?renew

    * ?renew Renew a loan for a fixed period
    :PROPERTIES:
    :KIND: UC
    :SUPERSEDES: @RENEW@
    :END:
    ** Primary actor
    Borrower

    ** Scope
    Lending library

    ** Level
    User goal

    ** Main success scenario
    1. The borrower asks for more days.
    2. The desk greets the borrower.
    3. The desk finds the book.
    4. The desk asks who waits for the book.
    5. The desk gives a day two weeks on.

    * Move @RETURN@ Return a book
    :PROPERTIES:
    :CITES: @MOVES@
    :END:

`$S/object.py`:

    import json, sys
    renew, ret, dry, *moves = sys.argv[1:]
    text = open(sys.argv[0].replace("object.py", "successor.org"), encoding="utf-8").read()
    text = text.split(":END:\n", 1)[1].split("\n* Move", 1)[0]
    steps = [line.split(". ", 1) for line in text.splitlines() if line[:1].isdigit()]
    def move(m):
        origin, sections, to = m.split(":")
        return {"record": ret, "edge": {"to": renew, "rel": "CITES", "sections": sections.split(","), "from": origin},
                "successor": "?renew", "sections": to.split(",")}
    print(json.dumps({"op": "propose", "title": "Renew loans for a fixed period", "source": "?renew",
        "records": [{"handle": "?renew", "kind": "UC", "title": "Renew a loan for a fixed period", "text": text,
            "fields": {"actor": "Borrower", "scope": "Lending library", "level": "User goal"},
            "sections": [{"kind": "Step", "key": k, "text": t} for k, t in steps],
            "cites": [], "supersedes": [renew]}],
        "moves": [move(m) for m in moves], "dry_run": dry == "true"}))
