# The form of a UI record: research from Cockburn and Constantine and Lockwood

Read-only research, 2026-12-08. Nothing in the repository was changed but this
file. No recs-db command that writes was run.

It builds on three knowledge base entries and does not repeat them:
`cockburns-ui-spoke-holds-the-user-interface-design-that-satisfies-the-use-cases.org`
(where the spoke sits and what feeds it),
`published-ui-specifications-tie-each-presentation-to-the-situation-it-serves-and-give-its-words-as-a-template-with-an-example.org`
(GOV.UK, Volere, Google, and two Constantine and Lockwood excerpts), and
`cockburn-gives-shared-behaviour-a-use-case-of-its-own-and-leaves-a-shared-screen-to-design.org`.
It also uses
`published-cli-output-guidance-puts-the-result-on-stdout-…org`, because this
project's UI is a command line and an agent's reply.

## 1. Sources

Each source was fetched again on 2026-12-08, into a scratch directory, and
read through a `pdftotext -layout` extraction. Every quote below was checked
against that extraction.

- **[d99 p.N]** Cockburn, *Writing Effective Use Cases*, draft ©1999, 204 pp.
  https://people.inf.elte.hu/molnarba/Informaciorendszerek_ELTE/Writing_effective_Use_cases_Cockburn.pdf
  "Page N of 204" is a footer, so text sits on the page whose footer comes
  after it (the knowledge base uses the same numbering).
- **[d3 p.N]** Cockburn, *Writing Effective Use Cases*, pre-publication draft
  #3, 2000-02-21. https://kurzy.kpi.fei.tuke.sk/zsi/resources/CockburnBookDraft.pdf
  Abridged: §17.4 "Use Cases to UI Design", §19.3 "Too Many User Interface
  Details" and Reminder 7 "Keep the GUI out" are in its table of contents
  only.
- **[TR96 p.N]** Cockburn, "Basic Use Case Template", TR.96.03a.
  https://www.cs.helsinki.fi/u/mluukkai/ohmas09/usecase.pdf
- **[PEUC p.N]** Adolph, Bramble, Cockburn, Pols, *Patterns for Effective Use
  Cases* (2002), chapter 1 only (publisher's sample).
  https://ptgmedia.pearsoncmg.com/images/0201721848/samplechapter/adolphch01.pdf
  Co-written, so not Cockburn's sole voice.
- **[Ten Years Later]** Cockburn, "Use Cases, Ten Years Later", *STQE*,
  Mar–Apr 2002.
  https://www.dsc.ufcg.edu.br/~garcia/cursos/ger_processos/seminarios/Crystal/Use%20Cases,%20Ten%20Years%20Later.htm
- **[Unify slide N]** Cockburn, "Unifying User stories, Use cases, Story maps.
  The talk." (2024). https://alistaircockburn.com/Unifying%20us%20uc%20sm.pdf
- **[C&L S&S p.N]** Constantine and Lockwood, "Structure and Style in Use
  Cases for User Interface Design", © 2000; the Internet Archive's copy of
  http://www.foruse.com/articles/structurestyle2.pdf. Page numbers are its
  "page N" headers.
- **[C&L CAP p.N]** Constantine, Windl, Noble, Lockwood, "From Abstraction to
  Realization: Canonical Abstract Prototypes for User Interface Design",
  working paper v2.0, July 2003; the Internet Archive's copy of
  http://www.foruse.com/articles/canonical.pdf. Page numbers are its "page N"
  headers. Its figures are drawings; their text is quoted as extracted.
- **[KB-UI]**, **[KB-CLI]**: the two knowledge base entries named above. GOV.UK,
  Volere and Google are quoted from them **secondhand**: I did not fetch them
  again.

Not reached:
- The published book (2001), pp.177–178, "User interface (UI) design from use
  cases", and its §17.4. No copy came up; the Duke course PDF is draft #3
  again, as a scan.
- The Adornments pattern itself [PEUC p.133]. Only chapter 1's account of it.
- Constantine and Lockwood, *Software for Use* (1999), which Cockburn points
  to [d99 p.100, p.137]. Not online. No navigation map example was reached
  in either paper as text.
- Hohmann, *GUIs without Glue*, which Cockburn also points to [d99 p.100]. It
  was "in preparation as of 2000" [d3 bibliography] and I found no copy.

## 2. What the sources give

### 2a. Cockburn gives the UI spoke a place and no filled-in example

The finding that matters most: in every source reached, Cockburn names a
place for UI design and never fills it.

His sample use cases carry a "UI Links:" field, and it is empty each time:

```
   Business Rules:
   Data descriptions: Will be defined in other use cases
   UI Links:

   Writer:
   Critical Reviewers:
```
[d99 p.165]

```
   Data descriptions: Search details for policy, Policy index information,
   ...
   UI Links:

   Owner: Thanks, Susan and Nancy!
```
[d99 p.168]

What he says the UI design is and what may be attached, whole:

> It is therefore, not the place of the use case to describe the UI design.
> It is, however, very often beneficial to paste a snapshot of the designed
> GUI into the use case, at the bottom, so that readers can see what design is
> being nominated. Also beneficial, is to create what looks like a finite
> state machine, showing the screen flow, how the different screens link to
> each other. [d99 p.100]

He hands the subject to others: "Better than whatever I can write in this
book, Larry Constantine and Lucy Lockwood have written in Software for Use,
and Luke Hohmann has written in GUIs without Glue." [d99 p.100]. Again in
2002: "Other forms of description, statecharts, Constantine's task cases, and
screen shots do a better job when working with the user interface." [Ten
Years Later]

His template names only the channel to the actor, never the presentation:

```
Channel to primary actor: <e.g. interactive, static files, database>
```
[TR96 p.2]

The co-written book's form of the edge from a step to a UI artefact:

> A much better approach is to create an Adornment by simply attaching the
> form to the back of the use case and writing in the appropriate step:
> "User provides the information on form XYZ (see attachment)." [PEUC p.4]

and "remove performance requirements, data formats, and ideas for the user
interface from the use case text, and document them separately as
Adornments" [PEUC p.22].

The 2024 talk decomposes data on a slide headed "Decompose data, UI,
performance, security: (not in the use cases)", and the slide shows data only
("Personal information: Name: First name, Middle initial, Last name …")
[Unify slide 22]. UI gets the heading and no example.

### 2b. Cockburn's examples show what a UI record leaves to the step, by removing it

What he gives instead are steps with the UI taken out. These show what a UI
record must hold, because it is what the step no longer says.

The "before" of his worked fix, a step in two columns (excerpt):

```
5.   Shopper selects create a new solution.      6. System will present the first question to
                                                 begin determining the Shopper's needs and
                                                 interests.
```
[d99 p.144]

The "after":

```
2. The system helps the shopper select a product line, model and model options, presenting
   information to the shopper, and asking a series of questions to determine the shopper's needs
   and interests. The series of questions and the screens presented depend on the answers the
   shopper gives along the way.
```
[d99 p.149]

His method: "I conjured up in my mind a design in which there would be no
typing at all, but that the user would only click on a picture or several . I
was then able to capture the intent and remove UI dependency." [d99 p.148]

A step that names what is shown, and leaves its words to design:

```
5. The system congratulates the customer and gives
   them instructions on how to collect the prize.
```
[d99 p.67, a fragment in two columns, the system's column]

```
[5] 5a. Course full or Student has not fulfilled all prerequisites: System disables selection of
   that course and notifies the Student.
```
[Unify slide 20, from PEUC's "Register for Courses"]

The step says *that* the customer is congratulated and instructed, or that the
student is notified. What the congratulation says, and how the course is
shown disabled, is left to the UI spoke.

### 2c. Constantine and Lockwood: the steps that a view serves, and the view's contents

The essential use case names what the system presents, at each step, and
nothing of how:

```
        user intentions               system responsibilities
        identify self as customer
                                      present help options
        select help option
                                      request description
        describe problem
                                      offer possible solutions
```
[C&L S&S p.8, Example 5]

Its claim for this form: it "need not be rewritten or altered in any way
should the decision later be made to implement the tech support system as a
menu-driven voice-response interface over the telephone." [C&L S&S p.8]. This
is the same test rework.org gives the UI spoke ("would it change if the same
steps were presented differently?").

The content model lists, for one view, what it holds, with no layout:

> The content model comprises a series of views (interaction contexts)
> populated with abstract components, that is, with the tools and materials
> needed for users to perform the tasks being supported within each view.
> The navigation map complements the content model showing the possible paths
> or transitions interconnecting all the views (interaction contexts) in the
> user interface. [C&L CAP p.2]

How the content model is drawn from the steps:

> Essentially, all that is necessary is to work through the task case
> narratives step-by-step, identifying the tools and materials needed on the
> user interface to enable the completion of each step. … There is usually a
> relatively simple, if not perfectly one-to-one, mapping from steps to
> abstract tools and materials. [C&L CAP p.4]

The example that goes with it, task case on the left, view on the right (as
extracted from the figure):

```
Extensions: {reset; stop test} {error}
                               show standard test list
pick test
{[modify] [set printing]}
                               show test configuration
confirm & start
                               run test & report

        Standard test running:
        test list, print option setter, configuration display,
        test changer, test starter, status display, test stopper
```
[C&L CAP p.4, Figure 4; the view's seven components are a drawing, listed
here in one line]

The text form of a view, the nearest thing in any source to a written UI
record:

```
Context: Film Clip Viewer
     Input/Accepter: Film Clip ID/Title
             Action: Find
     Selectable Collection: Film Clips
             Editable Element: Title
             Element: Length
             >>>
             Duplicate
             Delete
     Element: Film Clip View
             Element: Frame Image
             Element: Frame
             Element: Time
     Grouping:
             Action: Back 1 Frame
             Action: Up 1 Frame
             Action: Play
             Action: Stop
```
[C&L CAP p.9]

A message is itself a component of a view, named by what it says:
"Notification is effectively a message container or indicator and is usually
named by the message or condition or event represented (for example, "too
many items" or "machine not synchronized" or "on")." [C&L CAP p.6]

On naming: abstract names cut off from the project's words left the model
"disconnected from the other design models and the established vocabulary of
the rest of the project", so the 2003 revision asks that "names used with
abstract components employ the vocabulary of the domain and of the users"
[C&L CAP p.4–5].

A view can carry an identifier and a name, as "C5.1 - Review/Modify Dialog"
does in their abstract layout diagram [C&L CAP p.3, Figure 3].

Order and optionality, written in the steps so the UI can follow them:
"in any order {specify part number; specify quantity ordered}" [C&L S&S
p.20, Example 12]; "optionally at any point do {reporting fatal exception}"
[C&L S&S p.21, Example 13].

### 2d. The words: what the knowledge base already holds (secondhand here)

The knowledge base quotes GOV.UK, which gives for each condition what is
highlighted and the words, as a template and a filled-in example:

```
If the date is incomplete
…
Say '[whatever it is] must include a [whatever is missing]'.

For example, 'Date of birth must include a month', …
```
[KB-UI, GOV.UK "Date input"]

and "make it clear the transaction will not be complete until a user
confirms their information is correct" [KB-UI, GOV.UK "Check answers"].
For a command line, POSIX gives each utility's output under STDOUT, STDERR,
EXIT STATUS and CONSEQUENCES OF ERRORS, and a line's form as a template with
named slots [KB-CLI].

## 3. What the examples share

| Section | What it holds | Sources | Required? |
|---|---|---|---|
| What is presented, and for which situation | the view or reply, named in the task's words | C&L (view name, "Standard test running"); GOV.UK (condition heading); Cockburn (the step names it, "notifies the Student") | every source |
| Contents, in order, before layout | each thing the view holds, named in the domain's words | C&L content model; GOV.UK component pages | C&L: yes, it is the model |
| One presentation to each condition | each extension or variation the view serves gets its own wording | GOV.UK (13 date errors); Google (No Match levels); C&L notifications "named by the message" | GOV.UK: yes |
| What it must make plain | one sentence of what the person must come away knowing | GOV.UK check answers, error message | GOV.UK only |
| The words, as a template | `Say '…'` with named slots | GOV.UK; POSIX `printf` forms | where words are exact |
| What an empty part shows | the words for nothing to show | GOV.UK 'Not provided'; POSIX grep's exit 1 | GOV.UK, POSIX |
| The way on | where the person goes next | GOV.UK 'Change'; clig.dev "what to run next"; C&L navigation map | C&L: a model of its own |
| Channel and outcome | stdout, stderr, exit status | POSIX, GNU, clig.dev | CLI sources only |
| Example | a filled-in instance | GOV.UK (one to three per template); Cockburn's "snapshot … at the bottom" | GOV.UK, Cockburn (recommended) |
| Edge to the steps it serves | from the step to the UI | Cockburn "UI Links:", "form XYZ (see attachment)"; C&L "tasks being supported within each view" | Cockburn: the edge runs from the use case |

Where the sources disagree:
- **Is it a requirement?** Cockburn and his co-authors call UI details
  "design choices" made "after the use cases have been written" [PEUC p.3]
  and a usage expert's sketch "not … requirements" [d99 p.100]. GOV.UK and
  Volere write them as requirements with exact words or fit criteria.
  Cockburn's own label is "UI requirements" [d3 p.28]. This project already
  holds UI records as records that tests assert, so it sides with GOV.UK
  on exactness.
- **Contents or layout?** C&L keep contents and layout apart, in two
  successive models [C&L CAP p.3]. Cockburn's "snapshot of the designed GUI"
  is the final layout. For a reply or a CLI line, contents in order and the
  words *are* the layout; the split matters only for a screen.
- **How fine the tie to the steps is.** C&L map steps to components "if not
  perfectly one-to-one" [C&L CAP p.4]. Here I disagree with [KB-UI], which
  says no published specification ties a presentation to a step: C&L's
  Figure 4 does, informally, by placing each step beside the components it
  needs. They do not cite a step by number.
- **Where the flow between views goes.** C&L give it a model of its own, the
  navigation map; Cockburn a "finite state machine, showing the screen flow"
  pasted into the use case [d99 p.100]. No source puts it in the view's own
  record. For an agent's reply, the flow is the steps themselves.

## 4. What a UI record is for, and what it keeps out

A UI record says how the system presents the steps and extensions that point
to it, to a person: what is shown, in what order, the exact words, on which
channel, and an example. It is what changes if the same steps were presented
differently, and nothing else is.

It keeps out:
- **What the system does, and when**: the use case. The step says "the
  system refuses the proposal"; the UI record says what the refusal reads.
  C&L's essential use case is the step; their content model is the UI.
- **Which step it serves**: the edges (rework.org, 2026-12-03, "a UI record
  names no use case step it serves"). Cockburn agrees on direction: the
  "UI Links:" field is in the use case.
- **Why the refusal happened**: the business rule. The UI record names the
  rule; the business rule's example cites the UI record for the words the
  person sees.
- **What a datum is**: the data description. C&L's materials are "the name
  of the contents, that is, the object, class, data element" [C&L CAP p.6]:
  the view names the datum and the data description defines it.
- **A format a program reads**: the I/O record. A JSON shape, a file, or a
  member list under `--json` is a schema (rework.org, 2026-12-07: "not an I/O
  record, which holds a schema"). Here I disagree with [KB-CLI], whose
  invented UI-1 and UI-3 put the `--json` members in the UI record.
- **A rule every message follows**: the style guide record, which the UI
  record cites and does not restate.
- **The reasons for a design**: no UI record argues; rework.org set aside
  interface decision records (2026-11-27).

## 5. This project's standing UI records, measured

`./recs-db projection UI` gives eight: UI-31 to UI-38. I read all eight.

The shape they share, unwritten:
- **Title.** "The reply that …" (seven); UI-35 is "The reply recs-db gives
  when a proposal is revised". Each names the situation, as GOV.UK's headings
  do.
- **Opening.** What the reply names or gives, in order. Two layouts: prose
  sentences (UI-31 to UI-36), and "When …, the reply:" with one bullet to a
  part, in order (UI-37, UI-38). Both are C&L's content model in words.
- **Words.** Every wording as `Say '…'`, slots in square brackets named by
  what fills them (`[record name of the successor]`). Alternatives inside a
  slot: `[accepted | abandoned]` (UI-32) or `[supersedes or retires]` (UI-33).
- **Conditions.** "Where …, …" sentences, each with its own `Say` (UI-31,
  UI-33, UI-36, UI-37). This is GOV.UK's one presentation to each condition.
- **What it makes plain.** UI-31: "It makes plain that the cause is that
  other change".
- **Empty part.** UI-36 "No open proposals."; UI-37 "This change does not
  invalidate standing records." and "Where the proposal moves no edge, it
  gives neither".
- **Recurrence.** UI-37 "When the proposal is shown again after a revision
  …", as Google varies a reply on its second occurrence.
- **The way on.** UI-31 and UI-34 "Back to [citation of the step]."; UI-33
  "Revise the proposal to …"; UI-37 ends "Agree, revise, defer or abandon?".
- **Citation line.** "Each citation in it is written as `EX-1 §2: A loan is
  renewed at most twice` is." (UI-31 to UI-34, UI-37).
- **Examples.** "Example, for …:" then a block indented four spaces, on the
  made-up prefix EX; UI-35 and UI-36 use `TRF-7`, a format's identifier kept
  at its real prefix.
- **Edges.** A `uses` edge to each term; a `cites` edge to each I/O or style
  guide record it names. Every edge to a UI record, from a step or a business
  rule example, names the whole record, never a section (`./recs-db
  cited-by UI-31`, `UI-34`, `UI-37`, `UI-38`).

Where they depart from the sources, or from the project's own rulings:
- **No channel and no exit status**, even in UI-35 and UI-36, which are
  recs-db's own output. Every CLI source puts both first [KB-CLI]. A refusal
  reached through recs-db has an exit status that no record states.
- **The citation line restates SG-2 by example** in five records; only UI-38
  cites `SG-2: A citation gives a record's record name, with every section a
  sentence means after its identifier, in backticks, on one line` by an edge.
  rework.org: "Cite, never restate".
- **A variation with no record of its own.** UI-35 and UI-36 write record
  names "in plain text", not in backticks as SG-2 has it. rework.org: "a
  variation is a record of its own that points to the record it varies
  from".
- **Not an example for each condition.** UI-31 has four conditions
  (superseded or retired; a new proposal or an open one) and one example.
  GOV.UK gives one to each template. UI-33 and UI-37 do give one to each.
- **No sections.** A record that presents several conditions (UI-33 has
  three) cannot be cited at one of them. GOV.UK gives each condition a
  heading. A business rule example that cites UI-34 cannot say which line of
  it the person sees.
- **Behaviour in the reply.** UI-38 opens "the reply narrows its context
  layer by layer, from the vision down to the layer the question is about,
  and no further". That reads as what the agent does, which rework.org
  places in the steps; the UI record should hold only what the steps do not
  say.

What they do better than any source: they give exact words, conditions and
an example together; GOV.UK alone comes close, and Cockburn and C&L give no
words at all.

## 6. A candidate form

**Candidate. The record keeper decides.** It writes down the shape UI-31 to
UI-38 already share, and adds what the sources have and those records lack.
It says nothing of whether recs-db reads sections of it (Open questions).

The writer fills it in this order:

1. **The title.** "The reply that …" or "The output of [command] when …":
   the situation it presents, in the words of the steps. Required.
   *Why:* every source names the view by the task (C&L "Standard test
   running"; GOV.UK "If the date is incomplete").
2. **The opening: what is presented, in order.** One sentence, or "When …,
   the reply:" and a list, one item to a part, in the order the person reads
   it, each part named by its term. Required. *Why:* C&L's content model,
   drawn "step-by-step" from what the steps present.
3. **What it makes plain.** One sentence of what the person must come away
   knowing, where it is more than the parts say ("It makes plain that …").
   Optional. *Why:* GOV.UK check answers; UI-31.
4. **The words.** After each part, `Say '…'`, slots in square brackets named
   by what fills them. Required for every word the system shows. *Why:*
   GOV.UK and POSIX; a test asserts the words.
5. **Each condition.** "Where …, …" for each condition the steps that point
   here distinguish, each with its own `Say`; the empty case, where a part
   can be empty; a recurrence, where it differs the second time. Required
   where a part can be empty or the steps distinguish conditions. *Why:* one
   presentation to each condition (GOV.UK, Google, C&L's notifications).
6. **The way on.** What the person does next, in words: the step the work
   goes back to, the command to run, or the question asked. Optional. *Why:*
   GOV.UK 'Change', clig.dev "what to run next".
7. **The channel.** For a command's output: what goes to stdout, what to
   stderr, and the exit status at each condition. For an agent's reply: none.
   Required for a command's output (candidate; see Open questions). *Why:*
   every CLI source [KB-CLI].
8. **The records it follows.** One line citing each style guide record its
   words follow, by an edge ("Each citation in it is written as `X-2: …`
   gives."); and each data description and business rule it shows. Required
   where it follows one. *Why:* rework.org, cite, never restate.
9. **Examples.** "Example, for [condition]:", then the output indented four
   spaces, naming only made-up records. At least one; one to each condition
   that has words of its own. *Why:* GOV.UK; Cockburn's "snapshot … at the
   bottom, so that readers can see what design is being nominated".

Keep out: the step it serves, the rule's reasoning, a datum's definition, any
member list a program reads, and any rule every message follows.

### Worked example 1: a command's output with an empty case

An invented domain: `seeds`, the command line of a community seed library.
X-3 is its use case "See what I have borrowed".

```
X-12: The output of seeds list, which lists a member's packets

On stdout, the output opens by saying whose packets these are and how many,
then gives one packet to a line, the one due back first at the top: its due
date, the variety and the packet's number, separated by two spaces. Say
'[member name] has [number of packets] packets:' and, for each packet,
'[due date]  [variety]  [packet number]'. A packet past its due date ends
its line '  (late)'.

Where the member has borrowed nothing, it says so in place of both. Say
'[member name] has borrowed nothing.'

The exit status is 0 at both.

Each packet number in it is written as X-7: A packet number is four digits
after the season gives.

Example, for a member with two packets:

    Ola Nordmann has 2 packets:
    2027-03-01  Cherokee Purple tomato  S26-0412  (late)
    2027-04-15  Lacinato kale  S26-0977

Example, for a member who has borrowed nothing:

    Ola Nordmann has borrowed nothing.
```

Its edges: `X-3 §2, §2a` cite it; it cites `X-7` (a style guide record); it
uses the terms Member and Packet.

### Worked example 2: a refusal with two conditions and a way on

X-4 is the use case "Borrow a packet"; X-21 and X-22 are its business rules.

```
X-14: The output of seeds borrow when the library refuses the loan

Nothing is written on stdout. On stderr, one line names the program, the
packet, and the business rule that refused it, then what the member can do.
It makes plain that nothing was lent.

Where the member already holds the most packets the library lends, say
'seeds: [variety] was not lent: [title of the business rule]; return a
packet first'.

Where the variety has no packet left, say 'seeds: [variety] was not lent:
[title of the business rule]; seeds hold [variety] puts you on its list'.

The exit status is 1 at both.

Each line follows X-9: A diagnostic opens with the program's name and
ends with no period.

Example, where the member holds the most packets:

    seeds: Lacinato kale was not lent: A member holds at most five packets; return a packet first

Example, where no packet is left:

    seeds: Cherokee Purple tomato was not lent: A variety lends only packets on the shelf; seeds hold Cherokee Purple tomato puts you on its list
```

Its edges: `X-4 §3a1, §3b1` cite it; the examples of `X-21` and `X-22` cite
it for the words the member sees; it cites `X-9`.

## 7. Open questions

1. Is a command's channel and exit status part of the UI record, or an I/O
   record of its own, since scripts read the exit status?
2. Should each condition of a UI record be a section with a key, so that a
   business rule example can cite the one line the person sees?
3. Does the form need a grammar recs-db reads, as IO-74 and IO-76 give, or
   is it prose that recs-db leaves alone, as IO-83 says of other kinds now?
4. Is the plain-text record name in UI-35 and UI-36 a variation that needs a
   style guide record of its own?
5. Should UI-31 to UI-37 cite SG-2 by an edge in place of restating it by
   example?
6. Is the way on required in every reply that ends a use case in failure, as
   UI-31 and UI-34 give it, or left to the writer?
7. Is one form enough for a reply, a command's output and a future screen
   (the survey's Q7), given that only a screen separates contents from
   layout?
8. Does the flow between replies or screens (C&L's navigation map, Cockburn's
   screen flow) belong in a UI record, or stay in the steps?
9. Is UI-38's opening sentence ("narrows its context layer by layer") behaviour
   that belongs in the steps of its use case?
