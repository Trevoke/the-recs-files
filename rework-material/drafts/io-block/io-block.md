#+TITLE: Proposal (2): what a block is, in an I/O record of its own

Draft, 2026-12-03 (UTC), of the second of three proposals (`rework.org`, d923dba and everything after it). It holds one decision, "What a block is lives in an I/O record of its own, which each category's text form and the record-in-a-file record cite; the record-in-a-file record cites each text form, and no text form cites it back", with its consequences. Nothing here stands: the records are in `io-block.json`, proposed and accepted only on a throwaway store.

## Reading guide

- `io-block.json`: the 13 records, two new and eleven successors, with their edges.
- This file: the question that stops the draft, what to confirm, each record in full, the walk, what the edit list of proposal (1) loses and must retarget, the dry run, and the candidate words.

## Open

We are in `UC-20261202-n4ej §1: Draft a record in its category's form`.
- §1: the recs files give the agent the template and the examples for the record's category.

`ADR-20261202-00dr §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws`
- §Decision: the service identifies each record by its category's prefix and the next number of that category's sequence, and each proposal by TRF and the next number of the proposals' sequence.

`DD-20261203-kf90: An identifier is a record's category and a number from that category's own sequence`

The situation: the rule that sample output and examples name only made-up records, by a made-up prefix no category uses (7813e0c), meets an example of an I/O format in which the service draws an identifier. The identifier the service draws opens with the prefix of the record's category, so a drawn identifier with prefix EX is one the service never draws. The draft writes EX for every record an example names, drawn identifiers included, and keeps TRF for the proposals the examples name, since a proposal is no record and TRF is no category's prefix.

The one where the service answers a proposal for the term Quote
The proposal file holds one record, headed `* ?quote Quote`, with `:KIND: UL`, in the proposal TRF-7.
1. recs-db sends the proposal to the service.
2. The service draws the identifier for ?quote and answers `{"proposal": "TRF-7", "ids": {"?quote": …}}`.
3. recs-db writes `:IDENTIFIER: …` into the record's edges.

Under the draft (made-up prefix everywhere):
2. The service answers `"ids": {"?quote": "EX-36"}`.
3. recs-db writes `:IDENTIFIER: EX-36`.

Under a made-up number with the category's own prefix for a drawn identifier:
2. The service answers `"ids": {"?quote": "UL-36"}`.
3. recs-db writes `:IDENTIFIER: UL-36`.

Question: at step 2, does an example show the identifier the service draws with the made-up prefix EX, or with the prefix of the record's category and a made-up number? The answer reaches the examples of the successors of six records, and whether TRF stays for a proposal:
- `IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`
- `IO-20261203-8x1n: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason`
- `IO-20261203-ee61: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes`
- `IO-20261203-gt7r: A review file holds the proposal's name and status, each record's text and each retirement's reason`
- `IO-20261203-as63: A proposal is sent to the service as one JSON object of its title, its records and its retirements`
- `IO-20261203-x0p7: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`

Also open:
- No record says what recs-db does with a block that has a begin line and no end line.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **The name record is a consequence of the decision, not a decision of its own.** The data description text form names each import by a handle or an identifier, and may no longer cite the record-in-a-file record that defines them. So the name grammar moves to `IO-20261203-hk5q: A record is named in a file by its handle or its identifier`, which the record-in-a-file record and the data description text form both cite. The alternative is the edit list's wording, "name the handle or identifier of a data description", which leaves the grammar defined nowhere the text form cites.
- **The block record holds what the record-in-a-file record said of a block:** its grammar, that block names are read in any case, the writer's two rules (a text artifact goes in a block; a comma before a line beginning "*", ",*", "#+" or ",#+"), and that recs-db reads it whole and reads no line of it as a heading, an edge or a part. It names no text form: where a text form reads inside a block, as the data description's does, that text form says so.
- **VCHAR goes into the block record**, the one record every grammar cites: "VCHAR, here and in each grammar that cites this record, is any character but a line break and a space." The alternative is for each text form to say it.
- **The block record's example** is the HTML example of the record-in-a-file record, cut to the block; the record-in-a-file record keeps its own example, for `:Kind:`, and points at the block record for the line inside the block.
- **Every text form cites the block record**, the business rule text form included: it gains "A block is as [the block record] gives it, and no line inside one is read by this grammar", as the use case and architectural decision text forms already say. Those two fill their `{REC}` placeholder with it.
- **The use case text form loses "Used by"** from its section names and the used_by field (a8723b1).
- **The proposal, revision and review file formats and the proposal's JSON** cite the name record for `identifier`, which their grammars use and which no longer lives in the record-in-a-file record.
- **The I/O formats' examples name made-up EX records** (7813e0c): BC-2 → EX-2, UC-4 → EX-3, ADR-4 → EX-4, UL-7 → EX-7, ADR-9 → EX-9, BR-12 → EX-12, UC-12 → EX-13, UL-36 → EX-36. A `:KIND:` line and a JSON `"kind"` keep the category's prefix, which they spell. TRF-7, TRF-8 and TRF-10 stay (see Open).
- **The successors carry the edit list's changes for their own records** (17 entries, listed below), so each obeys the direction table now. The reply that shows a proposal takes them all, and its only change of its own is the review file it cites.
- **The service's answer** changes only its citations and its examples' identifiers.

## The records, in full

### IO-20261203-82bk A block is read whole, from its begin line to its end line — new

```org
Grammar (ABNF, RFC 5234), for a block in a record's text, written in org mode.

    block        = "#+begin_" block-name *(SP / VCHAR) LF *line "#+end_" block-name LF
    block-name   = "src" / "example" / "export" / "quote" / "verse" / "center" / "comment"

VCHAR, here and in each grammar that cites this record, is any character but a line break and a space. Block names are read in any case, as org reads them: =#+BEGIN_SRC= is =#+begin_src=.

The writer:
- writes a text artifact of the record (CSS, HTML, SVG, the source of a diagram, a data description's Lean) in a block;
- inside a block, puts a comma before each line that begins with "*", ",*", "#+" or ",#+", as org requires.

recs-db, reading:
- reads a block whole, from its begin line to its end line;
- reads no line of a block as a heading, an edge or a part of the record, whatever it begins with, but where the text form of the record's category reads inside a block;
- sends the block in the record's text as the file holds it.

Example:

    The review screen lists the proposal's records:
    #+begin_src html
    <ol>
    2. not a step
    </ol>
    #+end_src

One block, of name src. The line "2. not a step" is inside it, so recs-db reads it as a line of the block and as no step.
```

- USES UL-20261015-0twc
- USES UL-20261015-3avc

### IO-20261203-hk5q A record is named in a file by its handle or its identifier — new

```org
Grammar (ABNF, RFC 5234), for the name of a record in a file written in org mode.

    name         = handle / identifier
    handle       = "?" 1*(%x61-7A / DIGIT / "-")
    identifier   = prefix "-" 1*DIGIT / prefix "-" 8DIGIT "-" 4(%x61-7A / DIGIT)
    prefix       = 1*4(%x41-5A)

Each part of a name:
- handle: names a record the file proposes, until the service draws its identifier.
- identifier: names a record the records database holds.
- prefix: the prefix of the record's category.

The writer names another record of the same file by its handle, in its text and its edges, and any other record by its identifier.

recs-db reads handles and identifiers as written, case and all.

Example:

    ?expiry
    EX-36

=?expiry= is a handle, of a record the file proposes; =EX-36= is an identifier, its prefix EX.
```

- USES UL-20261015-0twc
- USES UL-20261015-3avc
- USES UL-20261026-3m08

### IO-20261203-85vw A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text — supersedes `IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`

```org
Grammar (ABNF, RFC 5234), for a record in a file written in org mode. name, identifier and prefix are as IO-20261203-hk5q gives them, and block as IO-20261203-82bk gives it.

    record       = heading edges text
    heading      = h1 name SP title LF
    title        = 1*(VCHAR / SP)
    edge         = edge-name ":" SP value
    edge-name    = "KIND" / "SUPERSEDES" / "BELONGS_TO" / "CITES" / "USES"
                   / "CALLS" / "IMPORTS" / "IDENTIFIER"
    citation     = name [SP section *(", " section)] [SP "from" SP part-key]
    section      = "§" 1*(VCHAR except ",")
    part-key     = 1*VCHAR
    text         = 1*(line / block)  ; up to the next h1 line outside a block, or the end of the file
    h1           = "* "
    edges        = ":PROPERTIES:" LF 1*(":" edge-name ":" SP value LF) ":END:" LF

VCHAR is as IO-20261203-82bk gives it. Keywords and property keys are read in any case, as org reads them: =#+title:= and =:Kind:= are =#+TITLE:= and =:KIND:=.

The value each edge takes:

    KIND         = prefix
    SUPERSEDES   = identifier *(", " identifier)
    BELONGS_TO   = name
    CITES, USES, CALLS, IMPORTS = citation *("; " citation)
    IDENTIFIER   = identifier

Each part of a record:
- name: the record's handle or identifier, as IO-20261203-hk5q gives them. It has no default.
- title: the record's title, the rest of the heading line. It has no default.
- KIND: the prefix of the record's category. It has no default.
- SUPERSEDES: each record the record supersedes. Absent, it supersedes none.
- BELONGS_TO: the bounded context a term belongs to. Absent, the record belongs to none.
- CITES, USES, CALLS, IMPORTS: the record's edges of that kind, each a citation. Absent, the record has none of that kind.
- citation: the record cited, then each section of it the edge means, then, where one part of the citing record holds the edge, "from" and that part's key. Without sections it means the whole record; without "from" the whole citing record holds it.
- IDENTIFIER: the identifier the service drew for the record's handle. Absent, the service has not yet answered.
- text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-hw8s gives, a business rule's parts as IO-20261203-w0wa gives, an architectural decision's as IO-20261203-2sx2 gives, a data description's as IO-20261203-9vkb gives; a record of any other category has no fields and no parts. It has no default.

The writer:
- writes each heading and each edge on one line, however long it runs;
- writes each edge name once in a record, and KIND in every record;
- names each record as IO-20261203-hk5q gives it;
- writes no IDENTIFIER: recs-db writes it;
- writes a text artifact of the record in a block, as IO-20261203-82bk gives it.

recs-db, reading:
- reads edge names in any case;
- reads the edges in any order, and keeps the records in the order the file holds them when it sends them;
- reads a block whole, as IO-20261203-82bk gives it: no line of a block is a heading or an edge, whatever it begins with;
- sends the text as the file holds it, blocks and all, with the fields and parts it reads out of it;
- refuses the whole file, and sends nothing, where a record has an edge name it does not read, no KIND, a KIND that is no category's prefix, an edge name twice, or a line in its edges that is no edge; where two records are headed by one handle; where a handle in an edge or a text heads no record of the file; or where a record has KIND F or UW, since features and user workflows are no longer drafted, pointing at its :KIND: line;
- points each refusal at its place: the file's path, a colon and the number of the line, counted from 1.

Example, a new term:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :USES: ?quote
    :END:
    The last day on which a ?quote can be accepted.

A new term, Expiry date, in the bounded context EX-2. Its text and its USES name the term its file heads ?quote; the service replaces both with the identifier it draws for ?quote.

Example, a successor whose step cites two sections:

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :SUPERSEDES: EX-3
    :CITES: EX-12 §1, §3 from 3a1
    :USES: EX-7
    :END:

EX-3 is superseded by the use case drafted as ?renew; its step 3a1 cites examples 1 and 3 of EX-12, and the use case as a whole uses EX-7. Its text is left out here.

Example, refused:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :USE: ?quote
    :END:

USE is no edge name recs-db reads, so it refuses the file, pointing at the line of :USE:, rather than send a term with no edge to ?quote.

Example, a feature, refused:

    * ?export Export takes a saved filter
    :PROPERTIES:
    :KIND: F
    :END:

recs-db refuses the file, pointing at the line of :KIND: F: a feature is no longer drafted, and what it would say goes into records of other kinds.

Example, a UI record whose text holds HTML in a block:

    * ?review-screen The review screen
    :PROPERTIES:
    :Kind: UI
    :END:
    The review screen lists the proposal's records:
    #+begin_src html
    <ol>
    2. not a step
    </ol>
    #+end_src

:Kind: is read as KIND. The line "2. not a step" is inside a block, as IO-20261203-82bk gives it; the record is sent with the block in its text.
```

- CITES ADR-20261202-00dr §Consequences
- CITES ADR-20261202-0v53 §Decision
- CITES ADR-20261202-tce7 §Decision
- CITES IO-20261203-w0wa
- CITES IO-20261203-2sx2
- CITES IO-20261203-hw8s
- CITES IO-20261203-9vkb
- USES UL-20261015-0twc
- USES UL-20261015-3avc
- USES UL-20261015-5wrg
- USES UL-20261015-aycy
- USES UL-20261015-jvrn
- USES UL-20261015-sc9n
- USES UL-20261026-3m08
- USES UL-20261027-1z2h
- USES UL-20261028-chtt
- CITES IO-20261203-82bk
- CITES IO-20261203-hk5q

### IO-20261203-9vkb A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered — supersedes `IO-20261203-wfrx: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`

```org
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is DD. A block is as IO-20261203-82bk gives it.

    dd-text    = "#+begin_src lean" LF *import lean "#+end_src" LF
    import     = "import «" name "»" LF   ; name as IO-20261203-hk5q gives it
    lean       = 1*line                   ; Lean 4 source, as Lean's grammar gives it
    invariant  = docstring 2SP "v" key " : " 1*(VCHAR / SP) LF
    key        = 1*DIGIT
    docstring  = 2SP "/-- " 1*(VCHAR / SP) " -/" LF

Each part:
- Violation: each invariant of the type, a field of its structure named v and a number: its key that name (v1, v2…), its text the invariant's docstring, between "/-- " and " -/". A citation names it as a section, §v2.
A data description has no fields; one with no invariant has no parts.

The writer:
- writes the Lean in one block of language lean, and nothing outside it;
- opens the block with an import of each data description the type is built from, naming it by its handle or identifier, and writes an IMPORTS edge to each;
- defines one type: a structure, a thing made of named fields, or an inductive, a thing that is one of several cases;
- opens the type's docstring with what the type is, in the indicative ("A retirement is …"), and gives each field and each case a docstring of one sentence that says what it is;
- writes each invariant of the type as a field named v and its number, numbered from 1 in order, its type the proposition that holds, its docstring the invariant in one sentence;
- may define, after the type, a function on it that an invariant or another data description names, with a docstring of one sentence;
- writes no comment but a docstring.

recs-db, reading:
- reads the block's import lines and invariants, and nothing else of the Lean;
- refuses a data description whose text holds anything outside its one lean block, whose imports and IMPORTS edges do not name the same records, or whose invariants are not numbered 1, 2, 3… in order; pointing at the line.

Whether the Lean compiles is not read from the text; compiling it tells.

Example:

    #+begin_src lean
    import «?identifier»

    /-- A retirement is a record a proposal would retire, with the reason the proposal gives. -/
    structure Retirement where
      /-- The identifier of the record to retire. -/
      record : Identifier
      /-- Why the proposal retires the record. -/
      reason : String
      /-- The reason is not empty. -/
      v1 : reason ≠ ""
    #+end_src

One type, Retirement, built from the data description drafted as ?identifier, which the record's IMPORTS edge names too; one Violation, key v1, "The reason is not empty.", cited as §v1.
```

- USES UL-20261015-0twc
- USES UL-20261015-aycy
- USES UL-20261027-1z2h
- CITES IO-20261203-82bk
- CITES IO-20261203-hk5q

### IO-20261203-hw8s A use case's text gives its fields and parts by its section headings and the keys of its lines — supersedes `IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines`

```org
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is UC. h2 is "** ". A block is as IO-20261203-82bk gives it, and no line inside one is read by this grammar.

    uc-text       = 1*section
    section       = h2 section-name LF body
    section-name  = "Primary actor" / "Scope" / "Level" / "Precondition"
                    / "Trigger" / "Minimal guarantee" / "Success guarantee"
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
- precondition: "Precondition". Absent, the use case has none.
- trigger: "Trigger", the event that starts the use case. Absent, the use case has none.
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

    ** Trigger
    A record keeper sends a proposal for review.

    ** Main success scenario
    1. The record keeper asks the agent for a proposal.
    2. The agent shows the record keeper the proposal.

    ** Extensions
    2a. The proposal does not stand:
        2a1. The agent says so; the use case fails.

The fields actor, scope, level and trigger, "A record keeper sends a proposal for review."; Step 1, Step 2, the Extension 2a, "The proposal does not stand", and Step 2a1.
```

- USES UL-20261015-0twc
- USES UL-20261015-aycy
- CITES IO-20261203-82bk

### IO-20261203-2sx2 An architectural decision's text holds its context, decision and consequences, in that order — supersedes `IO-20261203-8r65: An architectural decision's text holds its context, decision and consequences, in that order`

```org
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is ADR. h2 is "** ". A block is as IO-20261203-82bk gives it, and no line inside one is read by this grammar.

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

Three Sections, Context, Decision and Consequences, as a citation's §Context, §Decision and §Consequences name them.
```

- USES UL-20261015-0twc
- USES UL-20261015-aycy
- USES UL-20261027-1z2h
- CITES IO-20261203-82bk

### IO-20261203-w0wa A business rule's text opens with its rule and numbers its examples — supersedes `IO-20261203-5jnz: A business rule's text opens with its rule and numbers its examples`

```org
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is BR. A block is as IO-20261203-82bk gives it, and no line inside one is read by this grammar.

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

- USES UL-20261015-0twc
- CITES IO-20261203-82bk

### IO-20261203-kjgh A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason — supersedes `IO-20261203-8x1n: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason`

```org
Grammar (ABNF, RFC 5234). record and h1 are as IO-20261203-85vw gives them, identifier as IO-20261203-hk5q gives it.

    proposal-file = keywords 1*(record / retirement)
    retirement    = h1 "Retire" SP identifier SP title LF reason
    reason        = 1*line           ; every line up to the next h1 line or the end of the file
    keywords      = "#+TITLE: " title LF ["#+PROPOSAL: " identifier LF]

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
- reads keyword names in any case, as IO-20261203-85vw gives, and the word Retire as written;
- sends the title, each record, and each retirement's identifier and reason, in the order the file holds them;
- refuses the whole file, and sends nothing, where it has no title, a keyword it does not read, a proposal keyword already, a record headed by an identifier, a retirement with no reason, or a retirement whose title is not the one the records database holds for its identifier; pointing at the line;
- once the service answers, writes the proposal keyword under the title, and into each record's edges an IDENTIFIER, the identifier drawn for its handle, and changes nothing else in the file.

A refusal of the service that names a handle, or a retired record's identifier, recs-db points at the line of that record's heading.

Example, once the service has answered:

    #+TITLE: Define a quote
    #+PROPOSAL: TRF-7

    * ?quote Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :IDENTIFIER: EX-36
    :END:
    The price offered for a set of line items, valid until its expiry date.

    * Retire EX-4 Use pub/sub for job notifications
    Job notifications are sent by email,
    and no broker carries them.

The proposal TRF-7, Define a quote, proposes the term EX-36, Quote, drafted as ?quote, and retires EX-4 for a reason written over two lines.

Example, a file sent twice, refused:

    #+TITLE: Renew loans for a fixed period
    #+PROPOSAL: TRF-9

    * ?renew Renew a loan
    :PROPERTIES:
    :KIND: UC
    :SUPERSEDES: EX-3
    :END:

The file carries a proposal keyword, so it was sent once already, as TRF-9; recs-db refuses to send it again, pointing at line 2. A change to TRF-9 goes in a revision file.
```

- CITES ADR-20261202-00dr §Decision, §Consequences
- CITES ADR-20261202-0v53 §Decision, §Consequences
- CITES IO-20261203-85vw
- USES UL-20261015-0twc
- USES UL-20261015-5dhq
- USES UL-20261015-5wrg
- USES UL-20261015-sc9n
- USES UL-20261015-t5vd
- USES UL-20261015-x3nr
- USES UL-20261026-3m08
- USES UL-20261028-chtt
- USES UL-20261202-za86
- USES UL-20261202-zd85
- CITES IO-20261203-hk5q

### IO-20261203-7vb7 A revision file names its proposal and holds only the records and retirements it replaces, adds or removes — supersedes `IO-20261203-ee61: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes`

```org
Grammar (ABNF, RFC 5234). record and h1 are as IO-20261203-85vw gives them, identifier as IO-20261203-hk5q gives it, retirement as IO-20261203-kjgh gives it.

    revision-file = keywords 1*(record / retirement / removal)
    removal       = h1 "Remove" SP identifier [SP title] LF
    keywords      = "#+REVISES: " identifier LF ["#+TITLE: " title LF]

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
- refuses the whole file, and sends nothing, where it has no revises, a keyword it does not read, a removal with text under it, one identifier named twice, or any of the faults IO-20261203-85vw and IO-20261203-kjgh refuse; pointing at the line;
- once the service answers, writes into each added record's edges an IDENTIFIER, as in a proposal file, and changes nothing else.

Example:

    #+REVISES: TRF-7

    * EX-36 Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: EX-2
    :END:
    The price offered for a set of line items, valid for thirty days.

    * Remove EX-4 Use pub/sub for job notifications

TRF-7 keeps its title, EX-36 takes the new wording, and the proposal no longer retires EX-4.

Example, a new title and a reworded reason:

    #+REVISES: TRF-7
    #+TITLE: Define a quote and stop the broker

    * Retire EX-4 Use pub/sub for job notifications
    Job notifications are sent by email.
    The broker is switched off on 1 March.

TRF-7 takes the new title, and its retirement of EX-4 the new reason, over two lines; its records stay as they were.
```

- CITES ADR-20261202-0v53 §Context, §Consequences
- CITES IO-20261203-85vw
- CITES IO-20261203-kjgh
- USES UL-20261015-0twc
- USES UL-20261015-5dhq
- USES UL-20261015-t5vd
- USES UL-20261026-3m08
- USES UL-20261028-chtt
- USES UL-20261202-za86
- USES UL-20261202-zd85
- CITES IO-20261203-hk5q

### IO-20261203-k5ma A review file holds the proposal's name and status, each record's text and each retirement's reason — supersedes `IO-20261203-gt7r: A review file holds the proposal's name and status, each record's text and each retirement's reason`

```org
Grammar (ABNF, RFC 5234). h1 is as IO-20261203-85vw gives it, identifier as IO-20261203-hk5q gives it.

    review-file  = keywords *entry *retired
    entry        = h1 identifier SP title LF text
    retired      = h1 "Retire" SP identifier SP title LF reason
    keywords     = "#+TITLE: " name LF "#+STATUS: " status LF
    status       = "open" / "Accepted" / "Abandoned"

Each part:
- name: the proposal's name, its identifier and its title.
- status: "open" while the proposal is neither accepted nor abandoned, and its status once it is.
- entry: each record the proposal proposes, by its record name, in identifier order, with its text as the records database holds it.
- retired: each record the proposal retires, by its record name, in identifier order, with the reason.
A proposal that proposes no record has no entry, and one that retires none has no retired.

The review file is written by recs-db, in org mode, for a person to read, and recs-db never reads it. Its form may change from one release of recs-db to the next, and it carries no version of its form.

recs-db writes the file whole, at the path it is asked to write it to.

Example, an open proposal:

    #+TITLE: TRF-7: Define a quote
    #+STATUS: open

    * EX-36 Quote
    The price offered for a set of line items, valid until its expiry date.

    * Retire EX-4 Use pub/sub for job notifications
    Job notifications are sent by email,
    and no broker carries them.

The open proposal TRF-7 proposes EX-36 and retires EX-4.

Example, an accepted proposal that only retires:

    #+TITLE: TRF-8: Stop promising nightly backups
    #+STATUS: Accepted

    * Retire EX-9 Back up the records every night
    The records database is copied on every write.

TRF-8 was accepted; it proposed no record and retired EX-9.

Example, an abandoned proposal:

    #+TITLE: TRF-10: Renew loans for a fixed period
    #+STATUS: Abandoned

    * EX-13 Renew a loan
    ** Primary actor
    Borrower

The record keeper abandoned TRF-10, and EX-13 with it; the file still shows what it proposed.
```

- CITES IO-20261203-85vw
- USES UL-20261015-0twc
- USES UL-20261015-t5vd
- USES UL-20261026-3m08
- USES UL-20261028-chtt
- USES UL-20261028-wm45
- USES UL-20261202-6rs9
- USES UL-20261202-71v4
- USES UL-20261202-za86
- CITES IO-20261203-hk5q

### IO-20261203-ngt4 A proposal is sent to the service as one JSON object of its title, its records and its retirements — supersedes `IO-20261203-as63: A proposal is sent to the service as one JSON object of its title, its records and its retirements`

```org
Format: JSON (RFC 8259): one object, the body of recs-db's POST to the service's /changes, of content type application/json.

    {"op": "propose",
     "title": string,
     "records": [record, ...],
     "retires": [retirement, ...],
     "dry_run": true or false}

    record     = {"handle": handle, "kind": prefix, "title": string, "text": string,
                  "fields": {name: string or [string, ...], ...},
                  "parts": [{"kind": string, "key": string, "text": string, "stakeholder": string}, ...],
                  "cites": [{"to": handle or identifier, "rel": rel, "sections": [string, ...], "from": string}, ...],
                  "supersedes": [identifier, ...]}
    retirement = {"id": identifier, "reason": string}
    rel        = "CITES" / "USES" / "CALLS" / "IMPORTS" / "BELONGS_TO"

A handle is written "?" and its name, an identifier its category's prefix, "-" and its number, a prefix in capitals, as IO-20261203-hk5q gives them.

Each member, and what it spells of the proposal, DD-20261203-fzpa:
- op: "propose". It has no default.
- title: the proposal's title. It has no default.
- records: each proposed record, DD-20261203-rqsw, in the proposal's order. Absent, none.
- retires: each retirement, DD-20261203-mz1c: id, the identifier of the record to retire, and reason, the reason. Absent, none.
- dry_run: true has the service check the proposal and write nothing. Absent, false. It is no part of the proposal.

Each member of a record:
- handle, kind, title, text: the record's handle, its category's prefix, its title, and its text, in org, each handle in it written as above. None has a default.
- cites: each of the record's edges, DD-20261203-1j3f, but a supersession: to, the record the edge names; rel, the edge's kind, absent CITES; sections, each section the edge means, without its §, absent none, for the whole record; from, the key of the record's own part that holds the edge, absent, the whole record. A BELONGS_TO edge has no sections and no from. Absent, the record has no such edge.
- supersedes: the identifier each supersession edge names. Absent, none.
- fields and parts: what recs-db reads out of the text by the record's category, as IO-20261203-85vw gives; a part with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.

recs-db writes the records and retirements in the order the proposal file holds them, and no member that is not listed here.

The service reads the members in any order. It refuses an object with a member it does not read, a member of another type than this record gives, or a value that breaks an invariant of DD-20261203-fzpa, DD-20261203-rqsw, DD-20261203-mz1c, DD-20261203-1j3f, DD-20261203-bkh9 or DD-20261203-kf90.

Example, the proposal of IO-20261203-kjgh's example, as recs-db sends it:

    {"op": "propose", "title": "Define a quote",
     "records": [{"handle": "?quote", "kind": "UL", "title": "Quote",
                  "text": "The price offered for a set of line items, valid until its expiry date.\n",
                  "fields": {}, "parts": [],
                  "cites": [{"to": "EX-2", "rel": "BELONGS_TO"}],
                  "supersedes": []}],
     "retires": [{"id": "EX-4", "reason": "Job notifications are sent by email,\nand no broker carries them.\n"}],
     "dry_run": false}

The proposal Define a quote proposes the term drafted as ?quote, in the bounded context EX-2, and retires EX-4 for a reason of two lines.

Example, a successor whose step cites two examples:

    {"op": "propose", "title": "Renew loans for a fixed period",
     "records": [{"handle": "?renew", "kind": "UC", "title": "Renew a loan",
                  "text": "** Primary actor\nBorrower\n...",
                  "fields": {"actor": "Borrower", ...},
                  "parts": [..., {"kind": "Step", "key": "3a1", "text": "The library refuses the renewal."}],
                  "cites": [{"to": "EX-12", "sections": ["1", "3"], "from": "3a1"},
                            {"to": "EX-7", "rel": "USES"}],
                  "supersedes": ["EX-3"]}]}

?renew supersedes EX-3; its step 3a1 cites examples 1 and 3 of EX-12, the first edge's rel being CITES by default, and the use case as a whole uses EX-7. With no retires and no dry_run, it retires nothing and the service writes it. The rest of its text, fields and parts is left out here.

Example, refused:

    {"op": "propose", "title": "Define a quote",
     "records": [{"handle": "?quote", "kind": "UL", "title": "Quote", "text": "A price offered.\n",
                  "cites": [{"to": "EX-2", "rel": "BELONGS_TO"}, {"to": "?expiry", "rel": "USES"}]}]}

?expiry heads no record of the proposal, which breaks v5 of DD-20261203-fzpa; the service refuses the proposal and writes nothing.
```

- CITES ADR-20261128-jkhk §Decision
- CITES ADR-20261202-0v53 §Decision, §Consequences
- CITES DD-20261203-1j3f
- CITES DD-20261203-bkh9
- CITES DD-20261203-fzpa
- CITES DD-20261203-kf90
- CITES DD-20261203-mz1c
- CITES DD-20261203-rqsw
- CITES IO-20261203-85vw
- CITES IO-20261203-kjgh
- USES UL-20261015-0twc
- USES UL-20261015-3avc
- USES UL-20261015-jvrn
- USES UL-20261026-3m08
- USES UL-20261027-1z2h
- USES UL-20261028-chtt
- USES UL-20261202-za86
- CITES IO-20261203-hk5q

### IO-20261203-jjx2 The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle — supersedes `IO-20261203-x0p7: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle`

```org
Format: JSON (RFC 8259): one object, the body of the service's answer to IO-20261203-ngt4, of content type application/json. The HTTP status tells which object it is:

    200  {"version": version, "proposal": identifier, "title": string, "ids": {handle: identifier, ...}}
    200  {"version": version, "dry_run": true}
    400  {"malformed": [{"at": string, "problem": string}, ...]}
    409  {"refused": [{"rule": string, "rows": [{column: value, ...}, ...]}, ...]}
    503  {"error": string}

Each member:
- version: the version of the record change, as ADR-20261202-3yct gives it: a time in UTC, RFC 3339, to the nanosecond, e.g. "2026-12-03T14:24:27.171941374Z".
- proposal: the identifier the service drew for the proposal, TRF, "-" and a number, e.g. "TRF-7".
- title: the proposal's title, as it was sent.
- ids: each handle of the proposal, with the identifier the service drew for its record.
- dry_run: true: the service checked the proposal and wrote nothing; version is the one the change would have taken.
- malformed: each place where the object does not hold the form of IO-20261203-ngt4: at, the member's path from "change", e.g. "change.records[0].handle"; problem, what is wrong there.
- refused: each write rule that refused the proposal: rule, its name; rows, what it found, each row an object of the rule's own columns.
- error: why the service could not apply the change.
Only a 200 without dry_run makes a proposal; every other answer writes nothing.

recs-db, reading: on a 200 without dry_run, writes the proposal's identifier and each record's identifier into the proposal file, as IO-20261203-kjgh gives; on any other answer, changes nothing in the file.

Example, made:

    {"version": "2026-12-03T14:24:27.171941374Z", "proposal": "TRF-7", "title": "Define a quote", "ids": {"?quote": "EX-36"}}

The service made the proposal TRF-7, Define a quote, under that version, and drew EX-36 for the record drafted as ?quote.

Example, checked only:

    {"version": "2026-12-03T14:24:27.171941374Z", "dry_run": true}

The proposal would be made under that version; nothing was written, and no identifier was drawn.

Example, refused:

    {"refused": [{"rule": "a_proposal_retires_only_a_standing_record",
                  "rows": [{"proposal": "TRF-7", "retired": "EX-4", "status": "Retired", "version": "2026-11-30T09:12:00.000000000Z", "reason": "Job notifications are sent by email."}]}]}

The proposal would retire EX-4, which another change retired under that version, for that reason; nothing was written.
```

- CITES ADR-20261128-dwfj §Decision
- CITES ADR-20261202-00dr §Decision
- CITES ADR-20261202-3yct §Decision
- CITES IO-20261203-kjgh
- CITES IO-20261203-ngt4
- USES UL-20261015-0twc
- USES UL-20261026-3m08
- USES UL-20261028-chtt
- USES UL-20261202-vjda
- USES UL-20261202-za86

### UI-20261203-41zt The reply that shows a proposal — supersedes `UI-20261203-wc6q: The reply that shows a proposal`

```org
When the proposal is shown, the reply:
- opens by saying what the change proposes. Say 'This change proposes [number of records].'
- gives each proposed record by its record name;
- then gives the path of the file recs-db wrote with the proposal and each record's text. Say 'The proposal, with each record's text, is in [path].'
- then, under 'Invalidated sentences', gives each invalidated sentence: the citation of its record, the sentence quoted exactly in a code block, the wording that replaces it in a code block, and the record name of the successor that holds it;
- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records.'
- marks a title or a word not yet agreed by '(candidate)' after it;
- ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'

When the proposal is shown again after a revision added a successor for an invalidated sentence that was not shown before, the reply opens instead by naming that sentence and the successor added for it, and marks that successor '(added)' after its record name; the rest is as when it is shown. Say 'This change also invalidates a sentence of [citation of its record], which was not shown before. [record name of the successor] is added to hold its replacement.'

Each citation in it is written as `EX-1 §2: A loan is renewed at most twice` is.

Example, for a proposal of two records, one of them a successor for an invalidated sentence:

    This change proposes two records.

    `EX-10: A withdrawn book names why it was withdrawn` (candidate)
    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)

    The proposal, with each record's text, is in proposals/withdrawn-books.org.

    Invalidated sentences

    `EX-12: The reply that tells a librarian a book is no longer on the shelf` says:

        '[title] was withdrawn on [date].'

    It becomes, in `EX-11: The reply that tells a librarian a book was withdrawn`:

        '[title] was withdrawn on [date], because [reason].'

    Agree, revise, defer or abandon?

Example, for a proposal of one record that invalidates no sentence:

    This change proposes one record.

    `EX-10: A withdrawn book names why it was withdrawn` (candidate)

    The proposal, with each record's text, is in proposals/withdrawn-books.org.

    This change does not invalidate standing records.

    Agree, revise, defer or abandon?

Example, shown again after a revision added a successor:

    This change also invalidates a sentence of `EX-13: The reply that tells a librarian why a loan was refused`, which was not shown before. `EX-14: The reply that tells a librarian why a loan was refused` is added to hold its replacement.

    This change proposes three records.

    `EX-10: A withdrawn book names why it was withdrawn` (candidate)
    `EX-11: The reply that tells a librarian a book was withdrawn` (candidate)
    `EX-14: The reply that tells a librarian why a loan was refused` (added)

    The proposal, with each record's text, is in proposals/withdrawn-books.org.

    Invalidated sentences

    `EX-13: The reply that tells a librarian why a loan was refused` says:

        'The loan was not made. Back to [citation of the step].'

    It becomes, in `EX-14: The reply that tells a librarian why a loan was refused`:

        'The loan was not made, and the book stays on the shelf. Back to [citation of the step].'

    Agree, revise, defer or abandon?
```

- CITES IO-20261203-k5ma
- USES UL-20261015-5wrg
- USES UL-20261015-aycy
- USES UL-20261015-qzvs
- USES UL-20261028-wm45
- USES UL-20261128-yyb8
- USES UL-20261202-za86

## The walk

Started from the record-in-a-file record and the four text forms the decision names, and followed every record that cites one of them, then every record that cites one of those, through `cited-by` and each record's text, until no citer was left:
- cite the record-in-a-file record: the proposal file, the revision file, the review file, the proposal's JSON, and the data description text form;
- cite the proposal file or the proposal's JSON: the service's answer;
- cites the review file: the reply that shows a proposal;
- nothing cites the reply that shows a proposal, and no other record names any of the eleven in its text.

Beyond repointing, the walk found:
- the name grammar needs a record of its own (To confirm);
- VCHAR is defined in the record-in-a-file record, which no text form may cite (To confirm);
- the proposal, revision and review file formats and the proposal's JSON use `identifier`, which leaves the record-in-a-file record;
- the business rule text form said nothing of blocks;
- six I/O formats name records by real prefixes in their examples, and one question remains about drawn identifiers (Open);
- nine of the eleven still held citations the direction table forbids, and two pairs formed loops (the proposal's JSON and the service's answer; the review file and the reply that shows a proposal); the successors carry proposal (1)'s edits for them.

## Proposal (1)'s edit list: entries the successors absorb (Task 39 drops them)

- entry 6: IO-20261203-wfrx drop CITES UC-20261202-n4ej §1, §2b, carried by IO-20261203-9vkb
- entry 85: IO-20261203-wfrx drop CITES IO-20261203-7jmf, carried by IO-20261203-9vkb
- entry 0: IO-20261203-gkx5 drop CITES UC-20261202-n4ej §1, carried by IO-20261203-hw8s
- entry 4: IO-20261203-8r65 drop CITES UC-20261202-n4ej §1, carried by IO-20261203-2sx2
- entry 2: IO-20261203-5jnz drop CITES UC-20261202-n4ej §1, carried by IO-20261203-w0wa
- entry 11: IO-20261203-8x1n drop CITES UC-20261202-gwsw §6, carried by IO-20261203-kjgh
- entry 17: IO-20261203-8x1n drop CITES BR-20261202-w20k, carried by IO-20261203-kjgh
- entry 13: IO-20261203-ee61 drop CITES UC-20261202-htdx §4, carried by IO-20261203-7vb7
- entry 19: IO-20261203-ee61 drop CITES BR-20261202-fkdw, carried by IO-20261203-7vb7
- entry 15: IO-20261203-gt7r drop CITES UC-20261202-h0xd §3, carried by IO-20261203-k5ma
- entry 21: IO-20261203-gt7r drop CITES BR-20261202-w20k, carried by IO-20261203-k5ma
- entry 59: IO-20261203-gt7r drop CITES UI-20261203-wc6q, carried by IO-20261203-k5ma
- entry 9: IO-20261203-as63 drop CITES UC-20261202-gwsw §6, carried by IO-20261203-ngt4
- entry 84: IO-20261203-as63 drop CITES IO-20261203-x0p7, carried by IO-20261203-ngt4
- entry 56: UI-20261203-wc6q drop CITES F-20261028-1mkt, carried by UI-20261203-41zt
- entry 57: UI-20261203-wc6q drop CITES UC-20261202-kcn4 §2, carried by UI-20261203-41zt
- entry 58: UI-20261203-wc6q drop CITES UC-20261202-h0xd §3, carried by UI-20261203-41zt

Entry 85 (the data description text form drops its citation of the record-in-a-file record) is carried with other wording: its successor cites the block record and the name record in place of the two sentences the entry rewrote.

## Proposal (1)'s edit list: entries Task 39 retargets to the successors

- entry 1: UC-20261202-n4ej add CITES IO-20261203-gkx5 from 1 → IO-20261203-hw8s
- entry 3: UC-20261202-n4ej add CITES IO-20261203-5jnz from 1 → IO-20261203-w0wa
- entry 5: UC-20261202-n4ej add CITES IO-20261203-8r65 from 1 → IO-20261203-2sx2
- entry 7: UC-20261202-n4ej add CITES IO-20261203-wfrx from 1 → IO-20261203-9vkb
- entry 8: UC-20261202-n4ej add CITES IO-20261203-wfrx from 2b → IO-20261203-9vkb
- entry 10: UC-20261202-gwsw add CITES IO-20261203-as63 from 6 → IO-20261203-ngt4
- entry 12: UC-20261202-gwsw add CITES IO-20261203-8x1n from 6 → IO-20261203-kjgh
- entry 14: UC-20261202-htdx add CITES IO-20261203-ee61 from 4 → IO-20261203-7vb7
- entry 16: UC-20261202-h0xd add CITES IO-20261203-gt7r from 3 → IO-20261203-k5ma
- entry 18: BR-20261202-w20k add CITES IO-20261203-8x1n → IO-20261203-kjgh
- entry 20: BR-20261202-fkdw add CITES IO-20261203-ee61 → IO-20261203-7vb7
- entry 22: BR-20261202-w20k add CITES IO-20261203-gt7r → IO-20261203-k5ma
- entry 40: UC-20261202-h0xd add CITES UI-20261203-wc6q from 3 → UI-20261203-41zt
- entry 41: UC-20261202-kcn4 add CITES UI-20261203-wc6q from 2 → UI-20261203-41zt

None of these records cites a superseded record in the standing store: the citations exist only once the migration writes them, so they take no successor here.

## Dry run

Run 2026-12-03 (UTC) on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was only read, and afterwards held neither new record.
- **Store and service:** loaded from `docs/` with `mix recs.load_org` ("no refusals"), served on 4797 against Bolt 17697.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`. The I/O, UI, BR and ADR projections and `check citations` (21 lines) then matched the standing store's.

```
== check form
The change would be applied; nothing was written.
exit 0
== propose
Applied at 2026-12-03T20:46:28.570697845Z
exit 0
== accept
Applied at 2026-12-03T20:46:28.758688971Z
exit 0
== check citations after: exit 1 (21 lines)
identical
```

Afterwards the I/O projection lists the eleven I/O records, `lineage` shows each superseded record superseded by its successor, `cited-by` of the block record gives the record-in-a-file record and the four text forms, and `cited-by` of the name record gives the record-in-a-file record, the data description text form, the proposal, revision and review file formats and the proposal's JSON. Every citation of the 13 records obeys the direction table, and none lies on a loop. The service was stopped by its pid.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it.
- The two new titles: "A block is read whole, from its begin line to its end line"; "A record is named in a file by its handle or its identifier".
- "Begin line" and "end line", for a block's first and last lines.
- The EX records the I/O formats' examples name (EX-2, EX-3, EX-4, EX-7, EX-9, EX-12, EX-13, EX-36).
- "Handle" stays as the records already use it; proposal (3) defines it.
