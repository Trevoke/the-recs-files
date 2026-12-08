# The form of an I/O record: research from Cockburn and the format-specification tradition

Researched 2026-12-08. Read-only; no record was changed. Everything below is
a candidate for the record keeper. Nothing here is decided.

## 1. Sources

Cockburn, read first-hand (downloaded on 2026-12-08, text extracted with
`pdftotext -layout`, each quote checked against the extraction):

- **[d99 p.N]**: *Writing Effective Use Cases*, draft ©1999, 204 pp. The page
  is the "Page N of 204" footer that closes each page.
  https://people.inf.elte.hu/molnarba/Informaciorendszerek_ELTE/Writing_effective_Use_cases_Cockburn.pdf
- **[d3 p.N]**: *Writing Effective Use Cases*, pre-publication draft #3,
  2000-02-21, abridged. The page is the "Page N" running header that opens
  each page. https://kurzy.kpi.fei.tuke.sk/zsi/resources/CockburnBookDraft.pdf
- **[TR96 p.N]**: "Basic Use Case Template", HaT TR.96.03a, version 2,
  1998-10-26. https://www.cs.helsinki.fi/u/mluukkai/ohmas09/usecase.pdf
- **[PEUC p.N]**: Adolph, Bramble, Cockburn and Pols, *Patterns for Effective
  Use Cases* (2002), chapter 1 only (publisher's sample). Co-written; not
  Cockburn's sole voice. The Adornments pattern itself (p.133) was **not**
  read; only chapter 1's sentences about it.
  https://ptgmedia.pearsoncmg.com/images/0201721848/samplechapter/adolphch01.pdf
- **[Ten Years Later]**: "Use Cases, Ten Years Later", *STQE*, Mar–Apr 2002,
  read through a fetch tool that answered a question about it (secondhand
  in that sense). It says nothing on I/O formats or interfaces.
  https://www.dsc.ufcg.edu.br/~garcia/cursos/ger_processos/seminarios/Crystal/Use%20Cases,%20Ten%20Years%20Later.htm

Could not reach:

- The published book (2001), chapter 16 "The Missing Requirements", with its
  sections on precision in data requirements and cross-linking to other
  requirements. A web search found only the table of contents.
- Cockburn's later talks: no talk on I/O formats or protocols was found.
  alistair.cockburn.us gives 404 for the template pages (as the knowledge
  base already records).

The format-specification tradition:

- The knowledge-base entry
  `docs/knowledge-base/published-format-specifications-give-the-grammar-what-each-field-means-what-a-reader-must-do-with-it-and-examples.org`
  (cited **[KB-fmt]**): RFC 3339, RFC 9457, RFC 9110 §10.2.3, JSON:API,
  JSON Lines, Git's status formats, OpenAPI's sample. Not redone here.
- Added, fetched from rfc-editor.org on 2026-12-08 as text:
  - **[RFC 5234 §N]** ABNF. https://www.rfc-editor.org/rfc/rfc5234.txt
  - **[RFC 2119]**, **[RFC 8174 §2]** the requirement key words.
    https://www.rfc-editor.org/rfc/rfc2119.txt,
    https://www.rfc-editor.org/rfc/rfc8174.txt
  - **[RFC 7322 §N]** the RFC Style Guide.
    https://www.rfc-editor.org/rfc/rfc7322.txt
  - **[RFC 9413]** "Maintaining Robust Protocols".
    https://www.rfc-editor.org/rfc/rfc9413.txt

This project's own sources: the thirteen standing I/O records (section 5),
`rework.org` lines 72, 93 and 353, and the survey
`rework-material/skills-analysis/record-forms-survey.md`.

## 2. What the sources give

### 2a. Cockburn: placement, never a form

Cockburn gives no example of an I/O format or protocol written out. Not one
in the two drafts, the template or the patterns chapter. What he gives is
where it goes and why it leaves the use case. Quoted in full below, because
this absence is the main finding.

The spoke, in draft #3's figure:

> Figure 1. "Hub-and-spoke" model of requirements. Use cases connect many
> other requirements details. ... they help crosslink user profile
> information, business rules and data format requirements. [d3 p.28]

The figure's spokes in d3 are Performance, UI requirements, "I/O formats &
protocols", "Data formats" and Business Rules [d3 p.28]. **The 1999 figure
has no "Data formats" spoke**: it shows Performance, "GUI requirements", "I/O
formats & protocols" and Business Rules only [d99 p.89]. The knowledge base
(`cockburn-use-cases.org`) cites both pages for the five-spoke list; the
fifth spoke is d3's alone.

The edge from the use case to the format, in the 1999 text under that figure:

> I/O data formats are not part of the use case, but the use case names the
> need for the data, and so we can hyperlink from the use case to the data
> description (see more on Data Descriptions, below). [d99 p.89]

Note that Cockburn's own sentence runs "I/O data formats" into "the data
description". He does not keep the I/O spoke and the data spoke apart.

The requirements outline's question:

> Chapter 4. The technology to be used
> 4a. What technology requirements are there for this system?
> 4b. What systems will this system interface with, with what requirements?
> [d3 p.27; d99 p.19 numbers it Q2]

What a use case does not hold:

> They don't detail external interfaces, data formats, business rules and
> complex formulae. [d3 p.26]

The secondary actor is where the protocol is found:

> A secondary actor of a use case is an external actor which provides a
> service to the SuD. We collect secondary actors to identify the external
> interfaces the system will use, and the protocol that crosses that
> interface. [d99 p.29]

The template's channel fields, the nearest thing to an I/O field he wrote
down [TR96 p.2]:

> Channel to primary actor: <e.g. interactive, static files, database>
> Secondary Actors: <list of other systems needed to accomplish use case>
> Channel to Secondary Actors: <e.g. interactive, static, file, database, timeout>

with the advice to fill them last:

> 5. Finally, when you are in the final stages of project estimating, you
> need to identify all the systems to which you will have to build
> interfaces. Fill in: [the three lines above] [TR96 p.8]

Filled in, in his samples:

> Channel to primary actor: may be phone, file or interactice
> Secondary Actors: credit card company, bank, shipping service
> Channels to Secondary Actors: [TR96 p.5, blank in the original]

> Channel to primary actor: Internet browser, mail system, or equivalent
> Secondary Actors: Vendor
> Channels to Secondary Actors: fax, phone, car [d99 p.24]

His one story of a real interface, the printing tape:

> On day one, our system prepared a magnetic tape with the things to be
> printed. At some time, the printing system read the tape and printed
> whatever it could. It prepared a tape containing the results of the
> printing job, complete with error records for anything it couldn't print.
> On day two, our system read the results back in, and discovered what had
> been printed correctly and what not. The design job for interfacing to that
> tape was significant, and completely different from what we had been
> expecting. [d99 p.34]

What teams write instead of use cases for an inner interface:

> My experience is that, typically, these use cases are never written, but a
> command-response protocol is documented in text, instead. [d99 p.36]

The template section once named for I/O:

> I/O Variations
> <put here the variations that will cause eventual bifurcation in the scenario>
> <step or variation # > <list of variations> [d99 p.65]

(Draft #3 renames it "Technology and Data Variations List" [d3 p.69].) What
goes there:

> The few times I have encountered it, were for technology differences in the
> input and output of the system. [d99 p.78]

> The difference might only be in the data format and technology of the
> interface. [d99 p.79]

Two filled-in variation lists, a team's [d99 p.164] and his own [d99 p.171]:

> Technology Variations:
> 8. Settlement payment is
>    a. by check
>    b. by interbank transfer
>    c. by automatic prepayment of next installment
>    d. by creation and payment of another policy

> Technology Variations
> 1. Buyer may use
>    phone in,
>    fax in,
>    use web order form,
>    electronic interchange

Where a team files field-level detail, among other homes:

> Some put it into a chapter of the requirements file called "Data
> requirements", or "External data formats". [d99 p.91]

The co-written patterns, Adornments:

> One aspect of this is to remove performance requirements, data formats, and
> ideas for the user interface from the use case text, and document them
> separately as Adornments (p. 133). This practice keeps the use case robust
> with respect to shifting technologies and user interface designs, yet clean
> of unnecessary, confusing clutter. [PEUC p.22]

> A much better approach is to create an Adornment by simply attaching the
> form to the back of the use case and writing in the appropriate step: "User
> provides the information on form XYZ (see attachment)." [PEUC p.4]

That is all Cockburn gives. In plain words: he names the spoke, says the use
case step names the data and the spoke details it, says the secondary actor
and its channel are where interfaces are found, and says the I/O detail
changes on its own schedule ("brittle", [d99 p.90]; "robust with respect
to shifting technologies", [PEUC p.22]). He gives no sections, no template
and no example of the spoke's own text. He defers to "some other format"
[PEUC p.4]; for I/O, that format is the specification tradition below.

### 2b. The format-specification tradition

[KB-fmt] already quotes seven specifications in full; the pattern it draws
(grammar first, one short entry per field, obligations apart, meaning per
situation, two to five read examples, a promise about change, no rationale)
is taken as established here. Its examples are not re-quoted. Added:

ABNF names its rules, and the name is what an entry is keyed by:

> The name of a rule is simply the name itself, that is, a sequence of
> characters, beginning with an alphabetic character, and followed by a
> combination of alphabetics, digits, and hyphens (dashes).
> NOTE: Rule names are case insensitive. [RFC 5234 §2.1]

The key words are optional, and only capitals carry them:

> These words can be used as defined here, but using them is not required.
> Specifically, normative text does not require the use of these key words.
> ... a lot of normative text does not use them and is still normative.
> [RFC 8174 §2]

and are to be used sparingly:

> Imperatives of the type defined in this memo must be used with care and
> sparingly. In particular, they MUST only be used where it is actually
> required for interoperation or to limit behavior which has potential for
> causing harm [RFC 2119, quoted in RFC 7322 §4.8.2]

An RFC opens by saying what it specifies:

> Each RFC must include an Introduction section that (among other things)
> explains the motivation for the RFC and (if appropriate) describes the
> applicability of the document, e.g., whether it specifies a protocol ...
> [RFC 7322 §4.8]

On lenient readers:

> The robustness principle, often phrased as "be conservative in what you
> send, and liberal in what you accept", has long guided the design and
> implementation of Internet protocols. However, it has been interpreted in
> a variety of ways. While some interpretations help ensure the health of
> the Internet, others can negatively affect interoperability over time.
> When a protocol is actively maintained, protocol designers and
> implementers can avoid these pitfalls. [RFC 9413, Abstract]

## 3. What the examples share

Cockburn contributes no sections, so this is drawn from [KB-fmt] and the RFCs
above, with Cockburn's placement points added where they fit.

| Section | What it holds | Required? | Source |
|---|---|---|---|
| What it specifies | One sentence: which format or protocol, its notation, who sends it to whom | Required (RFC 7322 "must include an Introduction") | RFC 7322 §4.8; Cockburn's channel and secondary actor [TR96 p.2; d99 p.29] |
| The grammar | ABNF, a template line, or a list of members | Required where the format has a syntax | [KB-fmt] all seven |
| One entry per named rule or member | Its type where the grammar cannot say it, its meaning in one sentence, its default where absent, its stability | Required for each named rule a reader must understand | RFC 9457 §3.1.x; JSON:API; RFC 3339 range comments |
| Meaning per situation | One sentence per context the value appears in | Where the value means different things | RFC 9110 Retry-After; JSON:API 409 |
| Producer obligations | What a writer must do that the grammar cannot say | Where there are any | RFC 3339 case note; Git quoting rule |
| Reader obligations | What a reader accepts, ignores, refuses | Where there are any | RFC 9457 "Consumers SHOULD NOT parse"; Git v2 "ignore headers they don't recognize" |
| A promise about change | Whether the form is stable, versioned, or may change | Where scripts read it | Git porcelain; RFC 9413 |
| Examples, each read | Two to five, chosen for edge cases, each followed by one sentence | Required in practice; every working example in [KB-fmt] has them | [KB-fmt] |

Where the sources disagree:

- **Key words.** RFCs use capitals for obligations; RFC 8174 says normative
  text need not use them. JSON Lines and Git use plain verbs. The tradition
  does not require capitals.
- **Lenient or strict readers.** The robustness principle says accept
  liberally; RFC 9413 says that, for an actively maintained protocol,
  liberal acceptance can harm interoperability. Git v2 tells readers to
  ignore what they do not know; JSON:API servers MUST refuse certain inputs.
  Both stand in the tradition; each record must say which.
- **Cockburn's spoke versus the data spoke.** Cockburn runs "I/O data formats"
  into "the data description" [d99 p.89] and leaves field details to "Data
  requirements" or "External data formats" at the team's choice [d99 p.91].
  The specification tradition keeps the spelling (syntax) and the meaning
  (type and range) in one entry. Neither source separates "what values are
  valid" from "how they are spelled"; this project does (section 4).

## 4. What an I/O record is for, and what it keeps out

An I/O record says how something that crosses the system's edge is spelled,
so that a writer and a reader agree on it without reading each other's code.
Cockburn's test for crossing the edge is the secondary actor and its channel:
"the protocol that crosses that interface" [d99 p.29]. In this project the
other side may be a person writing a file (the record keeper, the agent),
another program (the records service), or a person reading a file (the review
file).

It holds: the notation, the grammar, what each named rule means, defaults, who
writes and who reads, what the writer must do, what the reader accepts and
refuses, whether the form may change, and examples.

It keeps out, and where each goes instead:

- **When and why the data is sent**: a use case step, which names the need
  and cites the I/O record (Cockburn: "the use case names the need for the
  data" [d99 p.89]). This project does it: `UC-101: Send a proposal` cites
  the proposal file's record at step 1.
- **What values are valid and what they mean as a thing of the domain**: a
  data description. rework.org line 72 (2026-12-03): the data description is
  "what a proposal consists of"; "its JSON spelling is an I/O record". This is
  the split that Cockburn leaves open [d99 p.91]; the triage
  (`rework-material/cockburn-spokes/triage.md`, Q3) puts it as "data says
  what values are valid and I/O says how they are spelled".
- **Words a person reads, and how they are laid out**: a UI record, under the
  style guide. rework.org line 93 (2026-12-07): "how it is presented is a UI
  matter ..., not an I/O record, which holds a schema". The triage adds:
  wording read by a program is I/O; wording read by a person is UI.
- **Why the format is so**: an architectural decision. [KB-fmt]: "No
  rationale in the field entry." The standing I/O records follow this; they
  cite the decision (for example the version string's decision) instead.
- **A rule of the business the data must obey**: a business rule, cited.
- **Timing targets** on the exchange: a performance record.
- **What a word means**: a term.
- **The answer to a request**: an I/O record of its own that cites the
  request; the request's record names no answer (rework.org line 72,
  2026-12-03).
- **A technology variation** (paid by check or by transfer): the use case's
  "Technology and data variations" section names it [d99 p.79]; the I/O
  record for each channel, where one is needed, holds its spelling.

## 5. This project's standing I/O records, measured against section 3

`./recs-db projection IO` lists thirteen. Each was opened with `show`.

| Record | What crosses the edge | Writer → reader |
|---|---|---|
| `IO-71: A record is named in a file by its handle or its identifier` | a name in a file | person → recs-db |
| `IO-72: A block is read whole, from its begin line to its end line` | a block in a record's text | person → recs-db |
| `IO-73: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves` | the review file | recs-db → person |
| `IO-74: A business rule's text opens with its rule and numbers its examples` | a category's text | person → recs-db |
| `IO-75: An architectural decision's text holds its context, decision and consequences, in that order` | a category's text | person → recs-db |
| `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines` | a category's text | person → recs-db |
| `IO-77: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` | an HTTP answer | service → recs-db |
| `IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` | the revision file | person → recs-db |
| `IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves` | the proposal file | person → recs-db |
| `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` | an HTTP request | recs-db → service |
| `IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` | an edge in a record's text | person → recs-db, recs-db → person |
| `IO-82: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` | a category's text, and a Lean file | person → recs-db, recs-db → Lean |
| `IO-83: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text` | a record in a file | person → recs-db |

### The shape they share, unwritten

Every one of the thirteen follows this order:

1. **An opening line** naming the notation and the subject:
   "Grammar (ABNF, RFC 5234), for …" (eleven records), or "Format: JSON
   (RFC 8259): one object, …" (the answer's and the request's records). Where
   the file is org, it says "written in org mode".
2. **Borrowed rules**, in the same paragraph: "h1 is as [[IO-83]…] gives it",
   "VCHAR is as [[IO-72]…] gives it". Each borrowing is a CITES edge to the
   record that defines the rule. This is how the records reuse grammar
   without restating it.
3. **The grammar**, indented four spaces: ABNF, or for JSON a template of the
   object with its members' types.
4. **One entry per named rule**, under a lead line that varies: "Each part:",
   "Each part of a name:", "Each part of a record:", "Each member:",
   "Each section:", "Each field, …". Each entry is one line: the name, what it
   is, and its default ("It has no default.", "Absent, the title stays.").
   The four form records add a sentence that the category "has no fields"
   where it has none.
5. **Who writes it and who reads it, and whether its form may change**, in a
   short paragraph, in four records only: the review file ("written by
   recs-db, in org mode, for a person to read, and recs-db never reads it. Its
   form may change from one release of recs-db to the next, and it carries no
   version of its form."), the proposal file ("carries no version of its
   form: its form is this record's, and a change to it is this record's
   successor"), the revision file, and the request (its endpoint and content
   type).
6. **"The writer:"**, a list of what the writer does that the grammar cannot
   say (order, once, blank lines, one line however long).
7. **The reader's obligations**: "recs-db, reading:", "recs-db:" or "The
   service:", a list: what it reads leniently (keyword case), what it sends,
   what it refuses, and that it points at the line. In the three older form
   records this is one sentence, "recs-db refuses …; pointing at the line",
   not a list.
8. **Examples**: "Example:", "Example, <what it shows>:", "Example,
   refused:", each an indented or `#+begin_example` block followed by one
   sentence that reads it. Examples use the made-up prefix EX and keep the
   real prefix of a format's own identifier (TRF-7).

### Where they match the sources

- Grammar first, then entries, then obligations, then read examples: exactly
  [KB-fmt]'s pattern.
- One line per entry, with its default: as RFC 9457 and JSON:API.
- No rationale in the record; the reason is a cited decision.
- Examples read in one sentence, and refused examples chosen for the edge
  case: as RFC 3339's leap second.
- Who writes and who reads: Cockburn's channel and secondary actor [TR96
  p.2], and Git's two audiences.
- The use case cites the I/O record, never the reverse: Cockburn's hub edge
  [d99 p.89]. `Send a proposal` cites the proposal file's and the revision
  file's records at step 1; `Review a proposal` cites the review file's at
  step 3; `Draft a record in its category's form` cites the four form records
  at step 1. No I/O record cites a use case.

### Where they depart

- **No RFC 2119 capitals.** Obligations are plain verbs: "The writer
  writes", "recs-db refuses". RFC 8174 §2 allows this. The tradition's
  "obligations apart from description" is kept by the separate "The writer:"
  and "recs-db, reading:" lists, not by capitals.
- **Strict readers.** recs-db refuses what it does not read (an unknown edge
  name, an unknown keyword, an unknown member). This is the opposite of Git
  v2's "ignore headers they don't recognize", and in line with RFC 9413 for
  a format maintained in one place. Only keyword and edge-name case is read
  leniently. The records state the strictness each time; no record states it
  once.
- **The change promise is mostly missing.** Only four of thirteen say whether
  their form may change. The tradition (Git porcelain, RFC 9413) treats this
  as needed wherever a program reads the format.
- **Lead-line labels vary**: "Each part", "Each member", "Each section",
  "Each field"; "recs-db, reading:", "recs-db:", "The service:". Nothing reads
  them, so nothing holds them to one spelling.
- **The four form records are thinner than the other nine.** None names
  who writes and reads; the business rule's, the decision's and the use
  case's records give refusals as one sentence, not a list; none of the four
  has a refused example, though recs-db refuses texts of all four
  categories. The data description's form record is the fullest of the four.
- **No section is citable.** An I/O record has no fields and no sections
  (`A record in a file is a heading … and its text`: "a record of any other
  category has no fields and no sections"). A use case can cite the proposal
  file's record whole, but not its "title" entry. RFC 9457 makes each member
  its own numbered subsection, which other documents cite (§3.1.3).
- **Examples are not sections either**, so a reply cannot point at "the
  refused example" (survey Q3).
- **Meaning per situation** appears only in the answer's record (one object
  per HTTP status). The others have one context each, so this is not a gap.

## 6. A candidate form

*Candidate only; the record keeper decides.* It writes down the shape the
thirteen records already follow, fills the three gaps the sources point at
(who writes and reads, whether the form may change, a refused example where
the reader refuses), and fixes the lead lines so a reader could find them.
It must hold the four form records too; a note after the grammar shows how.

### The sections, in the order a writer fills them

1. **Opening line** (required). "Grammar (ABNF, RFC 5234), for <what>[,
   written in <notation>]." or "Format: <notation> (<its RFC>): <what>."
   Why: the RFC's introduction says what it specifies (RFC 7322 §4.8); the
   reader knows the notation before the grammar.
2. **Borrowed rules** (where any). In the opening paragraph: each rule this
   record uses but another I/O record defines, "<rule> is as [[X-n]…] gives
   it". Why: one definition per rule; the edge says where.
3. **Grammar** (required). Indented four spaces. ABNF for text, a template
   for JSON. A comment on a rule gives only what ABNF cannot say (a range, "up
   to the next blank line"), as RFC 3339 does.
4. **Entries** (required where the grammar names a rule a reader must
   understand). Lead line "Each part:" (or, in a category's form, "Each
   field:" and "Each section:"). One line each: the rule's name, what it is in
   one sentence, its default ("It has no default." or "Absent, …"). A
   category's form says how a citation names each section, and says "has no
   fields" where it has none. Why: RFC 9457, JSON:API.
5. **Who writes it, who reads it, whether it may change** (required). One
   short paragraph: the writer, the reader, and either "It carries no version
   of its form: a change to it is this record's successor" or what it
   promises. Why: Cockburn's channel and secondary actor [TR96 p.2; d99
   p.29]; Git's porcelain promise; four standing records already do it.
6. **The writer** (where the grammar does not say everything). Lead line
   "The writer:", a list of what the writer must do that the grammar cannot
   say.
7. **The reader** (required where a program reads it). Lead line "<reader>,
   reading:", a list: what it reads leniently, what it does with what it
   reads, each refusal and where it points. Why: RFC 9457's "Consumers SHOULD
   NOT"; RFC 9413 asks that strictness be stated.
8. **Examples** (required, one or more). Lead line "Example:" or "Example,
   <what it shows>:", a block, then one sentence that reads it. One refused
   example for each kind of refusal the reader makes, where it makes any.
   Examples name only made-up records, by a made-up prefix; a format's own
   made-up identifier keeps its real prefix.

Kept out, as section 4 lists: why (decision), valid values as a thing of the
domain (data description), wording a person reads (UI), when it is sent (use
case), the answer to a request (its own I/O record).

### Grammar sketch of the form itself

So the form can hold itself and the four form records. Written in the
standing records' notation; the names are descriptive, not proposed terms.

    io-text      = opening LF *(LF entries) [LF channel] [LF writer] [LF reader] 1*(LF example)
    opening      = ("Grammar (ABNF, RFC 5234), for " / "Format: ") 1*(VCHAR / SP) LF
                   1*(grammar-line)                 ; the grammar, indented four spaces
    grammar-line = 4SP 1*(VCHAR / SP) LF
    entries      = entries-lead LF 1*("- " 1*(VCHAR / SP) LF) *(1*(VCHAR / SP) LF)
    entries-lead = "Each part:" / "Each member:" / "Each field:" / "Each section:"
    channel      = 1*(1*(VCHAR / SP) LF)            ; who writes, who reads, whether it may change
    writer       = "The writer:" LF 1*("- " 1*(VCHAR / SP) LF)
    reader       = reader-name ", reading:" LF 1*("- " 1*(VCHAR / SP) LF)
    example      = "Example" [", " 1*(VCHAR / SP)] ":" LF LF block LF 1*(VCHAR / SP) LF

Against the four form records: `A business rule's text opens with its rule
and numbers its examples` fits with "Each section:" as its entries and its
refusal sentence rewritten as a "recs-db, reading:" list. `An architectural
decision's text …` fits the same way. `A use case's text gives its fields and
sections …` fits with two entry lists ("Each field" and the sections), and
its closing paragraph ("The writer writes the sections in the order …") as a
writer list. `A data description's text …` fits already, with its extra
paragraph on the Lean file as a further entry. Each of the four lacks the
channel paragraph and a refused example.

### Worked example 1: a file another program reads

    * X-8 A loan export is one CSV line per open loan, of its book's barcode, its borrower's card and its due date
    :PROPERTIES:
    :KIND: IO
    :CITES: X-3; X-5 §Decision
    :END:
    Format: CSV (RFC 4180), for the file the library sends the county's
    overdue service each night. due-date is as [[X-3]] gives it.

        loan-export  = header CRLF *(loan CRLF)
        header       = "barcode,card,due"
        loan         = barcode "," card "," due-date
        barcode      = 14DIGIT
        card         = "C" 6DIGIT

    Each part:
    - barcode: the lent book's barcode. It has no default.
    - card: the borrower's library card. It has no default.
    - due-date: the day the loan is due back, in the library's time zone. It has no default.

    The export is written by the library system and read by the county's
    overdue service, once a night, as [[X-5 §Decision]] gives. Its header and
    its columns do not change; a new column is a successor of this record.

    The writer:
    - writes one line for each loan open at midnight, in barcode order;
    - writes the header even when no loan is open.

    The county's service, reading:
    - reads the header and refuses the file where it is not the one above;
    - refuses a line whose barcode is not fourteen digits, and reads the other lines.

    Example:

        barcode,card,due
        31234000056789,C004211,2027-03-14

    One open loan: book 31234000056789, lent on card C004211, due back on 14 March 2027.

    Example, refused:

        barcode,card,due,branch
        31234000056789,C004211,2027-03-14,North

    The header has a fourth column, so the county's service refuses the file.

Points it shows: a borrowed rule by a CITES edge (`X-3` stands for the data
description of a date); the reason for the nightly export left to a decision
(`X-5`); the channel paragraph with its change promise; the reader's
strictness stated; a refused example.

### Worked example 2: a category's form, the shape the four form records take

    * X-12 A menu item's text opens with its price and lists its allergens
    :PROPERTIES:
    :KIND: IO
    :CITES: X-10
    :END:
    Grammar (ABNF, RFC 5234), for the text of a record whose KIND is MI,
    written in org mode. VCHAR is as [[X-10]] gives it.

        mi-text      = "Price: " price LF *(LF allergen)
        price        = 1*DIGIT "." 2DIGIT
        allergen     = "- " allergen-key ". " 1*(VCHAR / SP) LF
        allergen-key = 1*DIGIT

    Each field:
    - price: the price in euros. It has no default.

    Each section:
    - Allergen: each allergen line; its key its number, its text the allergen,
      cited as §1, §2.

    The text is written by the kitchen's record keeper and read by the menu
    service. It carries no version of its form: a change to it is this
    record's successor.

    The writer numbers the allergens from 1, in order.

    The menu service, reading:
    - refuses a text that does not open with "Price: ", pointing at line 1;
    - refuses two allergens of one number, pointing at the second.

    Example:

        Price: 12.50

        - 1. Gluten
        - 2. Sesame

    A price of 12.50 and two allergens, cited as §1 and §2.

    Example, refused:

        - 1. Gluten

    The text does not open with "Price: ", so the menu service refuses it,
    pointing at line 1.

Points it shows: the same form holds a category's form; entries split into
fields and sections, with how a citation names a section; the change promise
and a refused example, which the four standing form records lack.

## 7. Open questions

1. Is the I/O record's form advice only, or does recs-db read it and refuse a
   record that breaks it (and so does `IO-83` take a successor)?
2. Should each entry of an I/O record become a section a use case can cite
   (`X-8 §barcode`), as RFC 9457 numbers each member?
3. Should an I/O record's examples become sections, so a reply can cite "the
   refused example"?
4. Is the "who writes, who reads, whether it may change" paragraph required in
   every I/O record, as the sources suggest, or only where a program reads it?
5. Should the lead lines be fixed to one spelling each ("Each part:", "<reader>,
   reading:"), and which?
6. Does the project want RFC 2119 capitals in I/O records, or keep plain
   verbs, as every standing record does?
7. Should strict reading (refuse what is not read) be stated once, in a
   business rule the I/O records cite, rather than in each record?
8. Do the four form records take successors to add the change paragraph and
   a refused example, in one proposal each?
9. The project has no word for the sections named here as "opening line",
   "entries", "channel paragraph" and "lead line"; are plain descriptions
   enough, or does Record management need terms for them?
10. Cockburn's "channel" (interactive, file, database, timeout) has no home
    in this project's use case form; should a use case name the channel at
    the step that cites the I/O record, or does the I/O record's own channel
    paragraph suffice?
