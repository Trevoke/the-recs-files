# The I/O format spoke: the proposal file, the revision file and the review file (draft, third)

Third draft, 2026-12-03 (UTC), for Task 1 of `rework-material/plans/proposal-node-service.md` (Gate A). It redrafts the first (57ac15a) and the second (5c323b8) on the record keeper's answers in `rework.org` (093c24c, d2248df, dc994be and d040a6e; "Actors", the end of the paragraph after "Retiring goes through a proposal"):
- the three files are written in org or in Markdown, the record keeper's format setting, org where nothing is set; on one project Ola may write and read org while Mara writes and reads Markdown, and recs-db reads either;
- a record's fields and parts are written once, in its text; recs-db reads them out by its kind's form, and only the kind and the edges are written beside the text;
- the records database holds every record's text in org; recs-db turns a Markdown file's text into org before it sends it, and writes a review file in the reader's format, converting only at its edges.

It is measured against three knowledge base entries: `Published format specifications give the grammar, what each field means, what a reader must do with it, and examples`, `Published UI specifications tie each presentation to the situation it serves and give its words as a template with an example`, and `Published CLI output guidance puts the result on stdout and each diagnostic on stderr, ...` (see "Measured against the knowledge base").

Nothing here is a record change: nothing is proposed or accepted in the records database. It was proposed and accepted into a throwaway store only (see "Dry run"). The records are in `io-proposal-file.json` beside this file.

## Reading guide

The 9 records of this change, in reading order. Each is in full under "The records, in full", with its edges.

The block every file the agent writes is built of:
1. `IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`

The text form of each category whose fields or parts recs-db reads out of its text:
2. `IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines`
3. `IO-20261203-5jnz: A business rule's text opens with its rule and numbers its examples`
4. `IO-20261203-8r65: An architectural decision's text holds its context, decision and consequences, in that order`

The turning of Markdown into org and back, at recs-db's edges:
5. `IO-20261203-fgng: recs-db turns a Markdown text into org before it sends it, and org into Markdown for a Markdown reader's review file`

The files recs-db reads:
6. `IO-20261203-z7x3: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason`
7. `IO-20261203-v6d1: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes`

The file a person reads:
8. `IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason`

The UI record re-issued:
9. `UI-20261203-483q: The reply that shows a proposal` (successor of `UI-20261202-nw1z: The reply that shows a proposal`): the example's path is `proposals/trf-14.org`; the Say line for no invalidated sentence ends with a period, as the others do; and each of its three conditions has a filled-in example.

Count by kind: 8 IO, 1 UI. 1 successor, 8 new.

Then, in this order: open; settled; the change; measured against the knowledge base; the words it moves; the records, in full; invalidated sentences; checked and still true; dry run; candidate words.

## Open

Blocking agreement: questions 3 and 4 (questions 1 and 2 are settled, below).

### Question 3: what recs-db does with Markdown that has no org counterpart

We are in `UC-20261202-gwsw §6: Create a proposal` and `UC-20261202-htdx §4: Revise a proposal`.
- `Create a proposal §6`: the agent proposes the record, with a successor for each record that holds an invalidated sentence
- `Revise a proposal §4`: the agent revises the proposal, with a successor for each record that holds an invalidated sentence

`IO-20261203-fgng: recs-db turns a Markdown text into org before it sends it, and org into Markdown for a Markdown reader's review file` (draft) gives a row for each Markdown construct it turns, and refuses the rest.

The situation: the records database holds every text in org (`rework.org`, 2026-12-03), and some Markdown has no org counterpart: raw HTML and HTML comments, an image (its alternative text), a backslash escape, a heading underlined by `=` or `-`. No record and no line of `rework.org` says what recs-db does with them.

The one where Mara writes HTML into an architectural decision
Mara's format setting is Markdown. Her proposal file holds ADR drafted as ?queue, whose context reads `The queue <b>must</b> not block.`

Refused (as drafted):
1. Mara has recs-db send the file.
2. recs-db refuses it, pointing at the line of `<b>`, and sends nothing.

Kept as text:
1. Mara has recs-db send the file.
2. recs-db sends the line as written; the records database holds `<b>must</b>` as org text, and Ola, who reads org, sees the tags in her review file.

Dropped:
1. Mara has recs-db send the file.
2. recs-db sends `The queue must not block.`, the tags taken out.

Only the option changes, and with it step 2.

Question: at step 2, does recs-db refuse such Markdown, keep it as text, or drop it, and is the answer the same for each construct listed?

### Question 4: whether backquotes and underscores are kept as written, or turned as Markdown markup

Same use cases, and `F-20261028-1mkt: The agent cites a record`, whose citations the records write in backquotes; the use cases underline a call of another use case (`Create a proposal §4`: "The agent _drafts the record in its category's form_.").

The situation: in Markdown, a backquoted span is code and an underscored span is emphasis; in the org the records database holds, `=x=` is code, `/x/` is emphasis, `_x_` is underline, and the records use backquotes as their own mark of a citation, which org reads as plain text. Thirteen standing records use `=x=`, fourteen use backquotes, six use underscores. No record says which way recs-db turns them. `IO-20261203-fgng` as drafted keeps backquotes and underscores as written, both ways, and turns org's `=x=` into a backquoted span for a Markdown reader.

The one where Mara cites a record in a step
Mara's format setting is Markdown. Her use case's step reads ``2. The agent _validates the proposal_, as `BR-20261128-5hxk: Only standing records count in a decision` has it.``

Kept as written (as drafted):
1. recs-db sends the step unchanged; Ola's org review file shows it as Ola's own steps read.

Turned as markup:
1. recs-db sends ``2. The agent /validates the proposal/, as =BR-20261128-5hxk: Only standing records count in a decision= has it.``; Ola's review file shows the call in italics, not underlined, and the citation as code, unlike every citation written in org.

Only the option changes, and with it step 1.

Question: at step 1, does recs-db keep backquotes and underscores as written, or turn them as Markdown markup?

### Also open (one line each; not framed)

- The handle's form: `IO-20261203-8wg2` narrows the plan's handle ("any non-empty string that does not begin like an identifier") to `?` and lowercase letters, digits and hyphens, so a handle is found in a record's text; `ADR-20261202-00dr §Consequences` says only that the service replaces it there.
- Whether the review file shows a record a revision removed from the proposal, now Abandoned (`BR-20261202-fkdw: A record a revision removes from its proposal is abandoned`); drafted: only the records the proposal proposes.
- Whether recs-db writes the review file over a file already at its path; drafted: it writes the file whole.
- No standing use case has a trigger, and the use case text form gives none; the service takes a Trigger part.
- No standing data description, and so no text form for one, its Lean or its Violation parts.
- Feature records and user workflows are drafted no more (`rework.org`, "Categories and identifiers"); the record block does not refuse KIND F or UW.
- No UI record presents recs-db's printed lines, the words of its refusals among them (a separate item).

To confirm at the reading (agreeing to the records as drafted confirms them):
- recs-db refuses a file with an edge name or a keyword it does not read, rather than pass over it, so a misspelt edge is never dropped unseen.
- recs-db checks a retirement's title against the one the records database holds for its identifier, and refuses where they differ.
- recs-db refuses a proposal file that already carries the proposal's identifier, so a file is sent once.
- Neither file recs-db reads carries a version of its form: the form is these records', and a change to it is their successor. The review file's form may change from release to release.
- A refusal points at a place in a file as its path, a colon and a line number counted from 1; the words around it are the UI record's still to draft.
- Org's constructs with no Markdown counterpart are written into a Markdown review file as the records database holds them.
- Markdown's keywords are a front matter of `key: value` lines between two `---` lines, read as such and not as YAML; a record's edges in Markdown are a list of `- KEY: value` lines directly under its heading.
- Eight IO records rather than four: one to each file, one for the record block, one for the conversion, and one for each category whose text recs-db reads fields or parts out of.
- The examples use numbered identifiers (`UL-36`, `BC-2`, `TRF-7`), the form `ADR-20261202-00dr` decides; the fictitious records in the UI successor's examples keep the dated form, as in the proposal-node change.

## Settled

Question 1 of the second draft, where the format setting is kept: the format is a setting of each record keeper, not of the project; on one project Ola may write and read org while Mara writes and reads Markdown, and recs-db reads either; org is the default where nothing is set (record keeper, 2026-12-03, `rework.org` dc994be). Where the setting lives, and its name, are not decided; the records say "the record keeper's format setting", and a name is a candidate word.

Question 2 of the second draft, whether a text is held as written: (b), in org. The records database holds every record's text in org; recs-db turns a Markdown file's text into org before it sends it, and writes a review file in the reader's format, so it converts only at its edges, and a Markdown review file shows every record in Markdown, whoever wrote it (record keeper, 2026-12-03, `rework.org` d040a6e). `IO-20261203-fgng` gives what the conversion maps; the text forms of use cases and architectural decisions read org only.

## The change

The record keeper decided that a proposal lives in a file that recs-db reads and sends, so that its text need never pass through the agent (`rework.org`, 2026-12-01); that the form of the proposal file and of the review file is an I/O format spoke (2026-12-02); and the two answers above (2026-12-03). `ADR-20261202-0v53: Send each record change as its smallest unique representation` is the constraint. The plan's Task 5 payload is what the service takes; these records say how recs-db maps a file onto it and back:

- a proposal file maps to `propose`: its title, each record with its handle, kind, edges, text, and the fields and parts read from the text, and each retirement;
- a revision file maps to `revise`;
- the service's answer is written back into the file that was sent: the proposal's identifier, and the identifier drawn for each handle;
- a Markdown text is turned into org before it is sent, and org into Markdown for a reader whose format setting is Markdown;
- the review file is what recs-db writes from a proposal as the records database holds it, for a person to read and for recs-db never to read.

## Measured against the knowledge base

What the first draft lacked, and where this one gives it:
- The form first, as a grammar in one notation (ABNF), for org and for Markdown: each IO record opens with its grammar; the text forms are records of their own (2-4).
- One entry to each field, with its type, its meaning and its default when absent: "Each part" in each record.
- What the writer does and what recs-db does, apart: "The writer" and "recs-db, reading" in each record recs-db reads.
- Unexpected input: an unknown edge or keyword, a missing KIND, a repeated handle, a handle used and never defined, and a retirement whose title is not the record's are each refused, pointing at the line (1, 6, 7).
- What the conversion between Markdown and org maps, construct by construct, and what it refuses (5).
- The files recs-db reads, apart from the file a person reads, each saying what may change in it and that it carries no version of its form (6, 7 against 8).
- A refusal's place in a file: path, colon, line (1, 6).
- Case and order: edge and keyword names in any case, handles and identifiers as written; edges and sections in any order; records sent in the file's order (1, 2, 6).
- Edge-case examples, each read: a supersession and a citation with sections (1), a handle used in another record's text (1), a reason over several lines (6, 7, 8), a file sent twice (6), a misspelt edge (1), an accepted and an abandoned review file (8), a record written in org shown to a Markdown reader (8), and a Markdown step and an HTML tag turned or refused (5), and the same files in Markdown.
- The UI successor: a filled-in example at each of its three conditions, and its Say lines ending alike.

## The words this change moves

No defined word changes its meaning. "Handle" and "open" are agreed (`rework.org`, 2026-12-02); "proposal file", "revision file" and "review file" are the record keeper's words (`rework.org`, 2026-12-03), and so is "the record keeper's format setting". Stems swept in the standing records: `file`, `json`, `org`, `markdown`, `handle`, `review`, `revis`, `field`, `part`; verdicts under "Invalidated sentences" and "Checked and still true".

## The records, in full

Each record as `io-proposal-file.json` holds it, with its edges.

### `IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (IO)

```
Grammar (ABNF, RFC 5234). A file is written in org or in Markdown, as the record keeper's format setting says, org where nothing is set; the rules marked org or md hold in that format only.

    record       = heading edges text
    heading      = h1 name SP title LF
    name         = handle / identifier
    handle       = "?" 1*(%x61-7A / DIGIT / "-")
    identifier   = prefix "-" 1*DIGIT / prefix "-" 8DIGIT "-" 4(%x61-7A / DIGIT)
    prefix       = 1*4(%x41-5A)
    title        = 1*(VCHAR / SP)
    edge         = edge-name ":" SP value
    edge-name    = "KIND" / "SUPERSEDES" / "BELONGS_TO" / "CITES" / "USES"
                   / "CALLS" / "IMPORTS" / "IDENTIFIER"
    citation     = name [SP section *(", " section)] [SP "from" SP part-key]
    section      = "§" 1*(VCHAR except ",")
    part-key     = 1*VCHAR
    text         = 1*line            ; every line up to the next h1 line or the end of the file
    h1           = "* "              ; org
    h1           = "# "              ; md
    edges        = ":PROPERTIES:" LF 1*(":" edge-name ":" SP value LF) ":END:" LF
                 ; org
    edges        = 1*("- " edge LF) LF
                 ; md: a list directly under the heading, ended by a blank line

VCHAR, here and in the grammars that build on this one, is any character but a line break and a space.

The value each edge takes:

    KIND         = prefix
    SUPERSEDES   = identifier *(", " identifier)
    BELONGS_TO   = name
    CITES, USES, CALLS, IMPORTS = citation *("; " citation)
    IDENTIFIER   = identifier

Each part of a record:
- name: a handle or an identifier. A handle names a record the file proposes, until the service draws its identifier; an identifier names a record the records database holds. It has no default.
- title: the record's title, the rest of the heading line. It has no default.
- KIND: the prefix of the record's category. It has no default.
- SUPERSEDES: each record the record supersedes. Absent, it supersedes none.
- BELONGS_TO: the bounded context a term belongs to. Absent, the record belongs to none.
- CITES, USES, CALLS, IMPORTS: the record's edges of that kind, each a citation. Absent, the record has none of that kind.
- citation: the record cited, then each section of it the edge means, then, where one part of the citing record holds the edge, "from" and that part's key. Without sections it means the whole record; without "from" the whole citing record holds it.
- IDENTIFIER: the identifier the service drew for the record's handle. Absent, the service has not yet answered.
- text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-gkx5 gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-8r65 gives; a record of any other category has no fields and no parts. It has no default.

The writer:
- writes each heading and each edge on one line, however long it runs;
- writes each edge name once in a record, and KIND in every record;
- names another record of the same file by its handle, in its text and its edges, and any other record by its identifier;
- writes no IDENTIFIER: recs-db writes it.

recs-db, reading:
- reads edge names in any case, and handles and identifiers as written, case and all;
- reads the edges in any order, and keeps the records in the order the file holds them when it sends them;
- turns a Markdown text into org, as IO-20261203-fgng gives, and sends the text in org, with the fields and parts it reads out of it;
- refuses the whole file, and sends nothing, where a record has an edge name it does not read, no KIND, a KIND that is no category's prefix, an edge name twice, or a line in its edges that is no edge; where two records are headed by one handle; or where a handle in an edge or a text heads no record of the file;
- points each refusal at its place: the file's path, a colon and the number of the line, counted from 1.

Example, org, a new term:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :USES: ?quote
    :END:
    The last day on which a ?quote can be accepted.

A new term, Expiry date, in the bounded context BC-2. Its text and its USES name the term its file heads ?quote; the service replaces both with the identifier it draws for ?quote.

The same, Markdown:

    # ?expiry Expiry date

    - KIND: UL
    - BELONGS_TO: BC-2
    - USES: ?quote

    The last day on which a ?quote can be accepted.

Example, org, a successor whose step cites two sections:

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :SUPERSEDES: UC-4
    :CITES: BR-12 §1, §3 from 3a1
    :USES: UL-7
    :END:

UC-4 is superseded by the use case drafted as ?renew; its step 3a1 cites examples 1 and 3 of BR-12, and the use case as a whole uses UL-7. Its text is left out here.

Example, refused:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :USE: ?quote
    :END:

USE is no edge name recs-db reads, so it refuses the file, pointing at the line of :USE:, rather than send a term with no edge to ?quote.
```

Edges: (record) cites IO-20261203-gkx5; (record) cites IO-20261203-5jnz; (record) cites IO-20261203-8r65; (record) cites IO-20261203-fgng; (record) cites ADR-20261202-00dr §Consequences; (record) cites ADR-20261202-tce7 §Decision; (record) cites ADR-20261202-0v53 §Decision; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-3avc; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-jvrn; (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h

### `IO-20261203-fgng: recs-db turns a Markdown text into org before it sends it, and org into Markdown for a Markdown reader's review file` (IO)

```
The records database holds every record's text in org. recs-db turns a record's text written in Markdown into org before it sends it, and a text the records database holds into Markdown when it writes a review file for a reader whose format setting is Markdown; it turns nothing anywhere else.

Markdown to org, construct by construct (n is the number of marks, from 2 inside a record's text):

    Markdown                              org
    n "#" SP heading                      n "*" SP heading
    "- " / "* " / "+ " item               "- " item
    "1. " / "1) " item                    "1. " item
    "- [ ] " / "- [x] " item              "- [ ] " / "- [X] " item
    "[" text "](" target ")"              "[[" target "][" text "]]"
    "<" target ">"                        "[[" target "]]"
    "[" text "][" label "]"               "[[" target "][" text "]]", target from the label's definition
    "**" text "**" / "__" text "__"       "*" text "*"
    "*" text "*"                          "/" text "/"
    "_" text "_"                          "_" text "_"
    "~~" text "~~"                        "+" text "+"
    "`" code "`"                          "`" code "`"
    "```" lang LF lines "```"             "#+begin_src " lang LF lines "#+end_src"
    "```" LF lines "```"                  "#+begin_example" LF lines "#+end_example"
    lines indented four spaces            the same lines, indented four spaces
    "> " line ...                         "#+begin_quote" LF line ... "#+end_quote"
    "|" cell "|" ... with "|---|" rows    "|" cell "|" ... with "|---+---|" rows
    "[^" label "]" and its definition     "[fn:" label "]" and its definition
    a paragraph, its lines as written     the same lines

- A backquoted span stays backquoted, and an underscored span underscored, in both directions: the records write a citation in backquotes and a use case's call of another underlined, and these marks are kept as written.
- Org to Markdown, for a review file, each row is read from right to left; "=" text "=" and "~" text "~" become "`" text "`", and what has no row is written as the records database holds it.
- recs-db refuses a Markdown text holding what has no row: raw HTML or an HTML comment, an image, a backslash escape, or a heading written as a line underlined by "=" or "-"; pointing at the line.

Example, a step of a use case written in Markdown:

    ## Main success scenario
    1. The agent _drafts the record in its category's form_, as `UC-20261202-n4ej: Draft a record in its category's form` gives it, with the [template](templates/uc.md).

Sent as:

    ** Main success scenario
    1. The agent _drafts the record in its category's form_, as `UC-20261202-n4ej: Draft a record in its category's form` gives it, with the [[templates/uc.md][template]].

Example, refused:

    ## Context
    The queue <b>must</b> not block.

recs-db refuses the text, pointing at the line of <b>, rather than send HTML the records database would hold as org.
```

Edges: (record) cites IO-20261203-8wg2; (record) cites IO-20261203-ezpt; (record) cites UC-20261202-gwsw §6; (record) cites UC-20261202-h0xd §3; (record) uses UL-20261015-0twc; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-aycy

### `IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines` (IO)

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is UC, in org: recs-db reads a Markdown text once it has turned it into org. h2 is "** ".

    uc-text       = 1*section
    section       = h2 section-name LF body
    section-name  = "Primary actor" / "Scope" / "Level" / "Used by" / "Precondition"
                    / "Minimal guarantee" / "Success guarantee"
                    / "Stakeholders and interests" / "Main success scenario"
                    / "Extensions" / "Technology and data variations" / "Business rules"
    body          = *line           ; every line up to the next h2 line or the end of the text
    interest      = "- " interest-key ". " stakeholder " – " text LF
    interest-key  = "i" 1*DIGIT
    step          = *SP step-key ". " text LF
    step-key      = 1*DIGIT *(1*%x61-7A 1*DIGIT)
    extension     = *SP extension-key ". " text LF
    extension-key = step-key 1*%x61-7A
    variation     = "var " variation-key ". " text LF
    variation-key = 1*DIGIT *%x61-7A *"'"

Each field, the body of its section with its lines joined by a space and its backquotes taken out:
- actor: "Primary actor". It has no default.
- scope: "Scope". It has no default.
- level: "Level". It has no default.
- used_by: "Used by". Absent, the use case is used by none.
- precondition: "Precondition". Absent, the use case has none.
- minimal_guarantee: "Minimal guarantee". Absent, none.
- success_guarantee: "Success guarantee". Absent, none.

Each part:
- Interest: each interest line of "Stakeholders and interests"; its key, its stakeholder and its text.
- Step: each step line of "Main success scenario", and each step line of "Extensions" whose key ends in a digit.
- Extension: each extension line of "Extensions", whose key ends in a letter; its text without a final colon.
- Variation: each variation line of "Technology and data variations", its key "var" and the key written after it.
"Business rules" is text only: the citations it shows are CITES edges, written in the record's edges.

The writer writes the sections in the order of section-name, and a step or extension under the one it belongs to, indented four spaces to each level.

recs-db reads the sections in any order. It refuses a use case with no "Primary actor", "Scope", "Level" or "Main success scenario"; with a section of a name it does not read, or one section twice; or with a line of "Main success scenario", "Extensions", "Stakeholders and interests" or "Technology and data variations" that is none of the lines that section holds; pointing at the line.

Example, org:

    ** Primary actor
    Record keeper

    ** Scope
    The recs files

    ** Level
    User goal

    ** Main success scenario
    1. The record keeper asks the agent for a proposal.
    2. The agent shows the record keeper the proposal.

    ** Extensions
    2a. The proposal does not stand:
        2a1. The agent says so; the use case fails.

The fields actor, scope and level; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
```

Edges: (record) cites UC-20261202-n4ej §1; (record) uses UL-20261015-0twc; (record) uses UL-20261015-aycy

### `IO-20261203-5jnz: A business rule's text opens with its rule and numbers its examples` (IO)

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is BR.

    br-text      = "Rule: " rule LF *(LF example)
    rule         = 1*(VCHAR / SP)
    example      = example-key ". The one where " text LF 1*(line)
    example-key  = 1*DIGIT
    line         = 1*(VCHAR / SP) LF  ; up to the next blank line

Each part:
- Example: each example; its key its number, its text the example without its number, from "The one where" to its last line.
A business rule has no fields. An example has no default; a business rule may have none.

The writer numbers the examples from 1, in order, and writes a blank line between two.

recs-db refuses a business rule whose text does not open with "Rule: ", or with two examples of one number; pointing at the line.

Example:

    Rule: Each term belongs to exactly one bounded context.

    1. The one where Ola proposes a term in no bounded context
    Given the bounded context "Sales" stands
    When Ola proposes the term "Quote" in no bounded context
    Then the recs files refuse the proposal, naming "Quote"

One Example, key 1, its text the four lines from "The one where".
```

Edges: (record) cites UC-20261202-n4ej §1; (record) uses UL-20261015-0twc

### `IO-20261203-8r65: An architectural decision's text holds its context, decision and consequences, in that order` (IO)

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is ADR, in org: recs-db reads a Markdown text once it has turned it into org. h2 is "** ".

    adr-text     = h2 "Context" LF body h2 "Decision" LF body h2 "Consequences" LF body
    body         = 1*line           ; every line up to the next h2 line or the end of the text

Each part:
- Section: each of the three, its key the heading's word, its text the body.
An architectural decision has no fields, and no section has a default.

The writer writes the three sections in this order, each once.

recs-db refuses an architectural decision with a section missing, out of order, written twice, or of another name; pointing at the line.

Example:

    ** Context
    One shared queue lets one provider's outage hold up every other provider's retries.
    ** Decision
    We will retry each provider's failed jobs from one queue of its own.
    ** Consequences
    A provider's outage holds up only its own retries.

Written in Markdown, the headings are "## Context", "## Decision" and "## Consequences", which recs-db turns into these.

Three Sections, Context, Decision and Consequences, as a citation's §Context, §Decision and §Consequences name them.
```

Edges: (record) cites UC-20261202-n4ej §1; (record) uses UL-20261015-0twc; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-aycy

### `IO-20261203-z7x3: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` (IO)

```
Grammar (ABNF, RFC 5234). record and h1 are as IO-20261203-8wg2 gives them.

    proposal-file = keywords 1*(record / retirement)
    retirement    = h1 "Retire" SP identifier SP title LF reason
    reason        = 1*line           ; every line up to the next h1 line or the end of the file
    keywords      = "#+TITLE: " title LF ["#+PROPOSAL: " identifier LF]              ; org
    keywords      = "---" LF "title: " title LF ["proposal: " identifier LF] "---" LF ; md
                  ; a keyword's value is the rest of its line

Each part:
- title: the proposal's title. It has no default.
- proposal: the proposal's identifier, which the service drew. Absent, the proposal has not been sent.
- record: each record the proposal proposes, headed by its handle.
- retirement: each accepted record the proposal would retire: its identifier, its title, and the reason, on one line or more. Neither has a default.

The proposal file is read by recs-db, and written by the agent or the record keeper. It carries no version of its form: its form is this record's, and a change to it is this record's successor.

The writer:
- writes the title, and heads each record by a handle;
- writes the retired record's title as the records database holds it, for the person who reads the file;
- writes no proposal keyword: recs-db writes it.

recs-db, reading:
- reads keyword names in any case, and the word Retire as written;
- sends the title, each record, and each retirement's identifier and reason, in the order the file holds them;
- refuses the whole file, and sends nothing, where it has no title, a keyword it does not read, a proposal keyword already, a record headed by an identifier, a retirement with no reason, or a retirement whose title is not the one the records database holds for its identifier; pointing at the line;
- once the service answers, writes the proposal keyword under the title, and into each record's edges an IDENTIFIER, the identifier drawn for its handle, and changes nothing else in the file.

A refusal of the service that names a handle, or a retired record's identifier, recs-db points at the line of that record's heading.

Example, org, once the service has answered:

    #+TITLE: Define a quote
    #+PROPOSAL: TRF-7

    * ?quote Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :IDENTIFIER: UL-36
    :END:
    The price offered for a set of line items, valid until its expiry date.

    * Retire ADR-4 Use pub/sub for job notifications
    Job notifications are sent by email,
    and no broker carries them.

The proposal TRF-7, Define a quote, proposes the term UL-36, Quote, drafted as ?quote, and retires ADR-4 for a reason written over two lines.

The same before it was sent, Markdown:

    ---
    title: Define a quote
    ---

    # ?quote Quote

    - KIND: UL
    - BELONGS_TO: BC-2

    The price offered for a set of line items, valid until its expiry date.

    # Retire ADR-4 Use pub/sub for job notifications

    Job notifications are sent by email, and no broker carries them.

No proposal keyword and no IDENTIFIER: the file has not been sent.

Example, org, a successor and the term it uses, refused:

    #+TITLE: Renew loans for a fixed period
    #+PROPOSAL: TRF-9

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :SUPERSEDES: UC-4
    :END:

The file carries a proposal keyword, so it was sent once already, as TRF-9; recs-db refuses to send it again, pointing at line 2. A change to TRF-9 goes in a revision file.
```

Edges: (record) cites IO-20261203-8wg2; (record) cites ADR-20261202-0v53 §Decision, §Consequences; (record) cites ADR-20261202-00dr §Decision, §Consequences; (record) cites BR-20261202-w20k; (record) cites UC-20261202-gwsw §6; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-x3nr; (record) uses UL-20261202-zd85; (record) uses UL-20261015-5dhq

### `IO-20261203-v6d1: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` (IO)

```
Grammar (ABNF, RFC 5234). record and h1 are as IO-20261203-8wg2 gives them, retirement as IO-20261203-z7x3 gives it.

    revision-file = keywords 1*(record / retirement / removal)
    removal       = h1 "Remove" SP identifier [SP title] LF
    keywords      = "#+REVISES: " identifier LF ["#+TITLE: " title LF]               ; org
    keywords      = "---" LF "revises: " identifier LF ["title: " title LF] "---" LF ; md

Each part:
- revises: the identifier of the open proposal the file revises. It has no default.
- title: the proposal's new title. Absent, the title stays.
- record headed by an identifier: replaces that record of the proposal whole.
- record headed by a handle: added to the proposal.
- retirement: added to the proposal, or, where the proposal already retires that record, its reason reworded.
- removal: removes that record from the proposal, or, where the proposal retires that record, that retirement.
What the file does not name stays as the proposal holds it.

The revision file is read by recs-db, and written by the agent or the record keeper. Like the proposal file, it carries no version of its form.

The writer writes a removal with no text under it, and names a record once in the file.

recs-db, reading:
- reads keyword names in any case, and the words Retire and Remove as written;
- sends revises, the title where there is one, and each record, retirement and removal, in the order the file holds them;
- refuses the whole file, and sends nothing, where it has no revises, a keyword it does not read, a removal with text under it, one identifier named twice, or any of the faults IO-20261203-8wg2 and IO-20261203-z7x3 refuse; pointing at the line;
- once the service answers, writes into each added record's edges an IDENTIFIER, as in a proposal file, and changes nothing else.

Example, org:

    #+REVISES: TRF-7

    * UL-36 Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :END:
    The price offered for a set of line items, valid for thirty days.

    * Remove ADR-4 Use pub/sub for job notifications

TRF-7 keeps its title, UL-36 takes the new wording, and the proposal no longer retires ADR-4.

Example, Markdown, a new title and a reworded reason:

    ---
    revises: TRF-7
    title: Define a quote and stop the broker
    ---

    # Retire ADR-4 Use pub/sub for job notifications

    Job notifications are sent by email.
    The broker is switched off on 1 March.

TRF-7 takes the new title, and its retirement of ADR-4 the new reason, over two lines; its records stay as they were.
```

Edges: (record) cites IO-20261203-8wg2; (record) cites IO-20261203-z7x3; (record) cites ADR-20261202-0v53 §Context, §Consequences; (record) cites UC-20261202-htdx §4; (record) cites BR-20261202-fkdw; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-zd85; (record) uses UL-20261015-5dhq

### `IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason` (IO)

```
Grammar (ABNF, RFC 5234). h1 is as IO-20261203-8wg2 gives it.

    review-file  = keywords *entry *retired
    entry        = h1 identifier SP title LF text
    retired      = h1 "Retire" SP identifier SP title LF reason
    keywords     = "#+TITLE: " name LF "#+STATUS: " status LF                    ; org
    keywords     = "---" LF "title: " name LF "status: " status LF "---" LF      ; md
    status       = "open" / "Accepted" / "Abandoned"

Each part:
- name: the proposal's name, its identifier and its title.
- status: "open" while the proposal is neither accepted nor abandoned, and its status once it is.
- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it.
- retired: each record the proposal retires, by its record name, in identifier order, with the reason.
A proposal that proposes no record has no entry, and one that retires none has no retired.

The review file is written by recs-db for a person to read, in that reader's format setting, org where nothing is set, and recs-db never reads it. The records database holds every text in org, so a Markdown review file gives every record in Markdown, turned as IO-20261203-fgng gives, whoever wrote it. Its form may change from one release of recs-db to the next, and it carries no version of its form.

recs-db writes the file whole, at the path it is asked to write it to.

Example, org, an open proposal:

    #+TITLE: TRF-7: Define a quote
    #+STATUS: open

    * UL-36 Quote
    The price offered for a set of line items, valid until its expiry date.

    * Retire ADR-4 Use pub/sub for job notifications
    Job notifications are sent by email,
    and no broker carries them.

The open proposal TRF-7 proposes UL-36 and retires ADR-4.

Example, Markdown, an accepted proposal that only retires:

    ---
    title: TRF-8: Stop promising nightly backups
    status: Accepted
    ---

    # Retire ADR-9 Back up the records every night

    The records database is copied on every write.

TRF-8 was accepted; it proposed no record and retired ADR-9.

Example, Markdown, an abandoned proposal:

    ---
    title: TRF-10: Renew loans for a fixed period
    status: Abandoned
    ---

    # UC-12 Renew a loan

    ## Primary actor
    Borrower

The record keeper abandoned TRF-10, and UC-12 with it; the file still shows what it proposed. UC-12 was written in org, as "** Primary actor", and this reader reads Markdown.
```

Edges: (record) cites IO-20261203-8wg2; (record) cites IO-20261203-fgng; (record) cites UC-20261202-h0xd §3; (record) cites UI-20261203-483q; (record) cites BR-20261202-w20k; (record) uses UL-20261202-za86; (record) uses UL-20261028-wm45; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-6rs9; (record) uses UL-20261202-71v4; (record) uses UL-20261015-0twc

### `UI-20261203-483q: The reply that shows a proposal` (UI)

Supersedes: UI-20261202-nw1z

```
Presents `UC-20261202-h0xd §3: Review a proposal` and `UC-20261202-kcn4 §2: Agree to a proposal`:
- `Review a proposal §3`: the proposal is shown for review
- `Agree to a proposal §2`: the proposal is shown for the record keeper's agreement

When the proposal is shown, the reply:
- opens by saying what the change proposes. Say 'This change proposes [number of records].'
- gives each proposed record by its record name;
- then gives the path of the file recs-db wrote with the proposal and each record's text. Say 'The proposal, with each record's text, is in [path].'
- then, under 'Invalidated sentences', gives each invalidated sentence: the citation of its record, the sentence quoted exactly in a code block, the wording that replaces it in a code block, and the record name of the successor that holds it;
- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
- marks a title or a word not yet agreed by '(candidate)' after it;
- ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'

When the proposal is shown again after a revision added a successor for an invalidated sentence that was not shown before, the reply opens instead by naming that sentence and the successor added for it, and marks that successor '(added)' after its record name; the rest is as when it is shown. Say 'This change also invalidates a sentence of [citation of its record], which was not shown before. [record name of the successor] is added to hold its replacement.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Review a proposal §3`, for a proposal of two records, one of them a successor for an invalidated sentence:

    This change proposes two records.

    `BR-20261203-k7qd: A retired record names why it no longer holds` (candidate)
    `UI-20261203-r9md: The reply that tells the record keeper a record was retired` (candidate)

    The proposal, with each record's text, is in proposals/trf-14.org.

    Invalidated sentences

    `UI-20261202-nw6q: The reply that tells the record keeper a record no longer stands` says:

        '[record name] was retired in the change of [version].'

    It becomes, in `UI-20261203-r9md: The reply that tells the record keeper a record was retired`:

        '[record name] was retired in the change of [version], because [reason].'

    Agree, revise, defer or abandon?

Example, at `Agree to a proposal §2`, for a proposal of one record that invalidates no sentence:

    This change proposes one record.

    `BR-20261203-k7qd: A retired record names why it no longer holds` (candidate)

    The proposal, with each record's text, is in proposals/trf-14.org.

    This change does not invalidate standing records.

    Agree, revise, defer or abandon?

Example, at `Review a proposal §3`, shown again after a revision added a successor:

    This change also invalidates a sentence of `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change`, which was not shown before. `UI-20261203-r9nx: The reply that tells the record keeper why a write rule refused a change` is added to hold its replacement.

    This change proposes three records.

    `BR-20261203-k7qd: A retired record names why it no longer holds` (candidate)
    `UI-20261203-r9md: The reply that tells the record keeper a record was retired` (candidate)
    `UI-20261203-r9nx: The reply that tells the record keeper why a write rule refused a change` (added)

    The proposal, with each record's text, is in proposals/trf-14.org.

    Invalidated sentences

    `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change` says:

        'The records are as they were. Back to [citation of the step].'

    It becomes, in `UI-20261203-r9nx: The reply that tells the record keeper why a write rule refused a change`:

        'The records are as they were, and the retirement is not written. Back to [citation of the step].'

    Agree, revise, defer or abandon?
```

Edges: (record) cites UC-20261202-h0xd §3; (record) cites UC-20261202-kcn4 §2; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs; (record) uses UL-20261202-za86; (record) cites IO-20261203-ezpt

## Invalidated sentences

Standing records only, quoted exactly as the records database holds them (read 2026-12-03); withdrawn records and plans are left as written. None is written before the record keeper agrees.

Count: 2 items, both in `UI-20261202-nw1z: The reply that shows a proposal`, both held by `UI-20261203-483q: The reply that shows a proposal`.

1. Its example's path, invalidated by `IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason` (the review file is in the reader's format, org where nothing is set):
   ```
       The proposal, with each record's text, is in proposals/trf-14.json.
   ```
   Replacement:
   ```
       The proposal, with each record's text, is in proposals/trf-14.org.
   ```
2. Its Say line where the change invalidates no sentence, the one template of the record that ends without a period:
   ```
   - where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records'
   ```
   Replacement:
   ```
   - where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
   ```
   The successor also replaces the record's one example with three, one at each condition, and cites `IO-20261203-ezpt` for the file it names.

## Checked and still true

- `F-20261028-1mkt: The agent cites a record`: its citations in backquotes are kept as written in both directions, as drafted (question 4).

- `ADR-20261202-0v53: Send each record change as its smallest unique representation`: the files are features built under it, as its §Consequences says; reading fields and parts from the text writes them once.
- `ADR-20261202-00dr §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws` ("names each new record by a handle of its own, which the service replaces, in the records' text and edges"): the service replaces handles in what it writes; the file keeps them and gains the identifiers beside them.
- `ADR-20261202-tce7 §Decision: Each term and each bounded context is a record of its own`: BELONGS_TO is the edge it decides.
- `BR-20261202-w20k: A proposal has a title`: a proposal file with no title is refused by recs-db before the service sees it, as the service would refuse it.
- `UC-20261202-gwsw §6`, `UC-20261202-htdx §4, §4c`, `UC-20261202-h0xd §3`: say what an actor does, not how.
- `UC-20261202-n4ej §1: Draft a record in its category's form` ("the template and the examples for the record's category"): the text forms (2-4) are that form, as recs-db reads it.
- `ADR-20261128-1kjw: Write the knowledge base in org`: about the knowledge base only.
- `ADR-20261026-y9zt: A record refers to another record by an org link to its file`, `ADR-20261128-0x9q §Context`: about how the records were once kept; `y9zt` is stale for its own reason (among `check citations`' lines).
- `UI-20261202-rce8` and `UI-20261202-nw6q`: named in the UI successor's examples as the fictitious change's invalidated records; nothing of them changes.

## Dry run

Re-run 2026-12-03 (UTC) for the third draft on a fresh throwaway store in the session's scratchpad; the standing store (served on port 4790) was not written, and afterwards still held no IO record. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`, started three seconds after the load so that the loader's writer lock was released, and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Replayed in order, each exit 0: `ul-abandoned.json`, change 1, change 2, each proposed and accepted; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json` and `change-the-standing-records.json`, each proposed and accepted; then `proposal-node.json` proposed and its 45 records accepted. Every projection and `check citations` (21 lines) then matched the standing store's line for line.

```
== check form io-proposal-file.json
The change would be applied; nothing was written.
exit 0
== propose io-proposal-file.json
Applied at 2026-12-03T02:29:22.996423863Z
exit 0
== accept its 9
Applied at 2026-12-03T02:29:23.205888509Z
exit 0
== check citations, after
exit 1 (21 lines)
identical to before
== projection IO
IO-20261203-5jnz: A business rule's text opens with its rule and numbers its examples
IO-20261203-8r65: An architectural decision's text holds its context, decision and consequences, in that order
IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text
IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason
IO-20261203-fgng: recs-db turns a Markdown text into org before it sends it, and org into Markdown for a Markdown reader's review file
IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines
IO-20261203-v6d1: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes
IO-20261203-z7x3: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason
== lineage UI-20261202-nw1z
Supersedes:
  UI-20261128-5qtt: The reply that shows a proposal (Superseded)
Superseded by:
  UI-20261203-483q: The reply that shows a proposal (Accepted)
== check form bc-business-rule.json
The change would be applied; nothing was written.
exit 0
```

The versions are the throwaway store's. What it shows: the nine records are well formed and well joined against the standing records with the proposal-node change in them, and add no line to `check citations`; the bounded-context business rule draft still passes `check form` beside them. The service run was today's, so it shows nothing of the proposal operations, handles or the files' mapping, none of which exists yet. The service was stopped by its pid.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it.

- The eight IO titles.
- A name for the record keeper's format setting, such as `format`, with the values `org` and `markdown`; where it lives is not decided.
- The file's keywords: `#+TITLE:`, `#+PROPOSAL:`, `#+REVISES:`, `#+STATUS:` in org, and `title`, `proposal`, `revises`, `status` in Markdown's front matter.
- The edge names: `KIND`, `SUPERSEDES`, `CITES`, `USES`, `CALLS`, `IMPORTS` (the edges' own names), `IDENTIFIER` (over org's `ID`, which org-id reads as a link target); `BELONGS_TO` is agreed.
- The headings `Retire` and `Remove`; `from`, for the part that holds an edge.
- The handle's written form, `?` and a word of lowercase letters, digits and hyphens.
- The use case's field names as the text form maps them: `actor`, `scope`, `level`, `used_by`, `precondition`, `minimal_guarantee`, `success_guarantee` (the names the records database already holds).
