# What left AGENTS.md

Each section or paragraph removed from AGENTS.md when it was cut to what every
reply needs, verbatim, under the skill it should go to, or "drop" with the
reason. Text that AGENTS.md keeps in a tightened wording is here in its
original wording too. The original says "realization" where the records now say
"reification" (`UL-81: Reification` (Record reification)); a skill that takes a
passage says "reification".

## recs-writing-records: the record kinds

## The record kinds

The records are kept in the records store, behind the service, and read with
`recs-db`. A kind's standing (accepted) records are what
`./recs-db projection KIND` lists, run from `recs_db/`; `--proposed` lists the
proposals instead. Use cases are the hub; every other kind is a spoke.

| Prefix | Kind | Its form is borrowed from, in `docs/knowledge-base/` |
|---|---|---|
| UC | Use case | `cockburn-use-cases.org`, `published-use-cases-*` |
| BR | Business rule | `wynne-example-mapping.org`, `published-business-rules-*` |
| UI | User interface | `cockburns-ui-spoke-*`, `published-ui-specifications-*` |
| SG | Style guide | `published-style-guide-entries-*` |
| IO | I/O format | `published-format-specifications-*` |
| DD | Data description | `published-data-descriptions-*` |
| PERF | Performance target | `cockburns-performance-requirement-*`, `published-performance-requirements-*` |
| UL | Ubiquitous language | `evans-ubiquitous-language.org`, `published-glossary-entries-*` |
| BC | Bounded context | `published-bounded-context-descriptions-*` |
| ADR | Architectural decision | `nygard-architecture-decision-records.org`, `published-adrs-*` |

F (feature) and UW (user workflow) are kinds being converted: their few
standing records stand until records of the kinds above carry them, and no new
one is proposed.

- **Vision** — `docs/vision.org`, a single file: no projection, no
  identifiers; its form is borrowed from `published-product-visions-*` and
  `product-vision-guidance-*`.

## recs-writing-records: making a record change

## Making a record change

When making a record change, be brief. Define by defining: state what something is; do not
compare it to something it isn't.

Examples:
```
# Good
a quote is the price offered for a set of line items, valid until its expiry date, before anything is reserved

# Bad
a quote offers, it does not oblige
```

A good record follows the single responsibility principle, that is to say, it
has one and only one reason to change. The scale of the one thing can vary (and
therefore its consequences), but it must be one thing. Help the record keeper.

Examples:
```
# Good
X-1: We use pub/sub for notifications

# Bad
X-1: We use pub/sub for notifications and we also send authentication emails
```

```
# Good
X-1: A user can create a widget

# Bad
X-1: A user can create a widget and change their password
```

A record's title is a headline: it states what the record decides, defines,
lets a user do, or refuses, so a reader who stops at the title knows the
substance and opens the record only for the detail.

Examples:
```
# Good
X-1: Use pub/sub for job notifications

# Bad
X-1: The job notifies by message and keeps none
```

A record change goes as `UC-88: Change the standing records` gives; open it,
and each use case it calls, before making one. In this project:

- The proposal is a proposal file (see `rework-material/drafts/*/proposal.org`),
  drafted as `UC-106: Create a proposal` gives, with what the proposal changes
  found; `./recs-db check form FILE` is its dry run.
- The proposal file is committed alone, then sent with `./recs-db propose`, as
  `UC-101: Send a proposal` gives.
- The record keeper agrees to a proposal that exists, shown with every
  sentence it invalidates and the wording that replaces each, as
  `UC-109: Agree to a proposal` gives. Nothing stands before they agree.
- Once they have, the agent validates the proposal against the standing
  records, `./recs-db accept TRF-N` accepts it, in a commit of its own, and the
  agent shows what now needs attention.

## recs-writing-records: which category a record belongs in

# Which category a record belongs in

- **Vision** who the system serves, the world they will have, and the needs it meets.
- **Use case** what a person is trying to achieve, step by step, with the extensions where it goes otherwise.
- **Business rule** one rule the system holds, in the domain's words, with the examples that illustrate it.
- **User interface** what presents a step or extension — a screen, a command's output, an agent's reply — with its exact words.
- **Style guide** a building block that screens are made with, or a rule every screen of its kind follows.
- **I/O format** the form of a file, a request or an answer.
- **Data description** one type: what each of its parts is, and its invariants.
- **Performance target** how long one use case takes to deliver its goal, or how often it happens.
- **Ubiquitous language** is taxonomy: what a word means in its bounded context, in a sentence or two, and nothing about behaviour.
- **Bounded context** the part of the work a set of terms serves, and for whom.
- **Architectural decisions** a pattern the codebase follows, and why.

Two tests settle the hard cases. If describing the record names a verb, an
argument, or a sequence of events, it is behaviour, held by a use case and its
spokes, not an architectural decision. If a word would survive a change of
realization it is ubiquitous language; if changing the realization would retire
the word, it belongs in an architectural decision — "middleware" is the worked
example: it names how a thing is built, so it lives in the decision that chose
to build it that way.

## recs-writing-records: where each thing about a use case is held

## Where each thing about a use case is held

| What | Where it is held |
|---|---|
| What a person is trying to achieve, and what they get when it succeeds | The use case: its title and success guarantee |
| Why it matters, and to whom | The use case's Stakeholders and interests |
| What the actors do, in what order | The use case's steps |
| Where it goes otherwise, a refusal included | An extension at the step that detects it |
| Behaviour several use cases share | A use case of its own that they call |
| A rule the system holds, and the cases that show it | A business rule and its examples |
| What a person is shown, and the exact words of a refusal | A user interface record |
| What screens are made with | A style guide record |
| The form of a file, a request or an answer | An I/O format |
| What a piece of data is | A data description |
| How long a use case takes, or how often it happens | A performance target |
| What a word means | The ubiquitous language, in its bounded context |
| Why it is built this way | An architectural decision |

A sentence drafted into a use case goes where the table puts it: "a reserved
widget is never frobnicated" is a business rule; "steer without stopping" is a
step; "three bad papers out of two hundred stop what comes next, rather than
quietly producing a summary of the rest" is a stakeholder's interest. Moving a
sentence to its place is a record change like any other: each destination is
proposed with its wording, and nothing moves before the record keeper agrees.

## recs-writing-records: a rename

From "Which skills to use". The last sentence is out of date:
`UC-114: Reify a change to the system` §4 now finds each place in the
reification that says a term the change superseded.

no `recs-*` counterpart and are used as-is. A new record, a successor and a
retirement go through `recs-writing-records`. A rename is no flow of its own:
it is a successor of the term, as `UC-96: Supersede an accepted record` gives,
refused where
`BR-82: No two terms of one bounded context are spelled alike` holds, and
`UC-105: Find what a proposal changes` finds the records whose sentences it
invalidates. How a rename reaches the skills and the code waits on a use case
of realizing a change, not yet drafted.

## drop: edges between records

The service enforces `BR-66: A record has edges only to its own category and
the categories its category points to` and `BR-67: No chain of edges leads back
to the record it starts from`; the agent learns from the refusal. Kept here in
case a skill wants the table.

## Edges between records

Edges go outwards from the use case, as
`BR-66: A record has edges only to its own category and the categories its category points to`
gives; `BR-67: No chain of edges leads back to the record it starts from`
refuses a loop, and the way back is `./recs-db cited-by`. Besides its own kind
and a record it supersedes:

| A record of | has edges to |
|---|---|
| UC | UI, BR, PERF, IO, DD, ADR, UL |
| UI | SG, IO, DD, ADR, UL |
| BR | UI, IO, DD, ADR, UL |
| IO | DD, ADR, UL |
| DD | ADR, UL |
| SG, PERF, ADR | UL |
| UL | BC |
| BC | nothing |

## recs-subagent-driven-development: one writer to a worktree's index

Only one agent at a time may run `git add` or `git commit` in a worktree. The
index is shared, so two agents touching disjoint files are still unsafe: one
agent's `git add` lands inside the other's commit. Reviewers are read-only,
should be told so explicitly, and can read a frozen SHA with `git show` while a
writer works.

## recs-using-git-worktrees: a worktree's tests, and sweeps

A second worktree gives a second index and does not, on its own, give a second
copy of the code under test. Where the ecosystem links a package to one path,
every test run resolves it there whatever directory it starts in, and a
worktree's tests read the main tree's modules, reporting green or red for code
the run never touched. This project's evals copy the skills from the
`skills/` beside their own `evals/` into each run's project, so a worktree's
evals run that worktree's skills; run them from the worktree's own `evals/`.
With both, two agents may write at once; with only the index, the second is
testing the first's code and nothing says so.

A worktree sits under a directory `.gitignore` holds. It is a second checkout of
this project: the same file names, the same shapes, and no appearance in any
`git status` but its own. A sweep walking the tree from the root therefore
edits a branch nobody is working on while the main tree reports clean. Confine
a sweep to the directories it means — the source tree, `docs/` — rather than to
the repository root. Repair reaches the other worktree with `git -C <path>` from
this one.

## recs-test-driven-development and recs-requesting-code-review: the comment rule, in full

AGENTS.md keeps the rule in brief; this is the original wording.

# How to work on the realization

Two kinds of comment are valid in code, and no third. One points at a record, by its record name. The other points at a heading of `docs/knowledge-base/`,
where the code performs a technical operation whose reason the code does not
show.

A comment is the citation and nothing else. It carries no prose of its own — no
sentence explaining the mechanism, naming a constraint, giving an order
dependency, naming an idiom, warning a reader, or rejecting an alternative.
Each of those is either a heading in the knowledge base to point at, or it is
not said. A comment therefore asserts nothing about code elsewhere, since a
citation asserts nothing at all: what some other module does is a record's to
say, or the knowledge base's.

What a citation must never do is restate what it points at. A restatement can go
obsolete where the record or the entry it copies cannot, and a citation standing
beside a copy does not redeem the copy: the citation is what carries the
content, and the paraphrase beside it is what drifts. The rule binds a test's
comments as it binds the code's, and applies at every site.

A citation is laid out one record to a line —
`X-13 §Consequences: One retry queue per provider` — and
where a comment points at several, the citations lead it. A citation refers to the section carrying the claim the comment makes, not the record's most familiar
section. And citing what refuses a rule does not discharge the rule: where the
claim rests on a business rule, the business rule is cited, whatever user
interface record gives the words of its refusal.

Assume any other comment is wrong. On coming across one, dispatch a subagent to
find whether a record can be pointed to. If one can, the comment is replaced by
the citation; if none can, the comment is removed.

A test's check message is a comment for this rule: a record it rests on is a
citation line above the check, and the message says what the check asserts.

`docs/knowledge-base/` holds what this project has established about its
subject and its tools: the source taxonomy it borrows from, how a library it is
built on actually behaves, anything concrete that took work to find out. An
entry says what it establishes and where that came from — a manual, a
specification, a run — and where the thing can be executed it carries the code
that shows it and the output that code produced. Headings say what an entry
establishes, so a reader finds one by what they need to know.

Read what is there before writing a comment that explains a mechanism, and add
to it when a fact costs you a run to establish.

## recs-brainstorming, or drop (SG-2 and SG-3 carry the rule and its examples): citing a record, in full

AGENTS.md keeps the rules in brief with two Good and two Bad examples; this is
the original wording, with every example.

# How to talk to the record keeper

Writing software is about managing combinations of decisions.
When the record keeper wants to make a change, check the existing records. When
you need to talk to the record keeper about it, cite the records, as
`SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
and
`SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
give.

A citation is a record's record name with every section of it the sentence
means written after the identifier, each written out and in the record's
order, in backticks, on one line: `X-8: Frobnicate a widget`,
`X-8 §2a: Frobnicate a widget`, `X-8 §2, §3a: Frobnicate a widget`,
`X-14 §Decision: Queue frobnications per workshop`. A term is given with its
bounded context after its citation, in parentheses: `X-40: Widget` (Workshop).
A reference is any mention of a record: by its record name, its identifier,
its title, or a description of it.

The record keeper reads a record by its title. A citation bounds what you say
to that record and gives its context, and each later reference by title keeps
that context in front of them, so they follow and answer from the record
itself. An identifier is a code they would look up; a title tells them which
record it is and what it is about. The first time a reply refers to a record,
other than in the words the record keeper used for it, it cites it; a reply is
everything you say between two of the record keeper's messages, working notes
included. Once a reply has cited a record, it refers to it again by its
citation, by its title in backticks (`Frobnicate a widget`,
`Frobnicate a widget §2a`), or by a description of it, such as "the
frobnication use case"; never by the identifier alone. The first time a reply
refers to a section, it gives the section in a citation, and every section of
one record a sentence means goes in that one citation. Directly under the line
that cites it, a list item of its own gives § and the section's key, then what
that section says, or a quote of the section sits there instead. A record not
yet in the records database has no sections to number: refer to its sections
by what they say. A quote of a record's text is a code block under the line
that refers to what it quotes, exactly as the record holds it. Everything you
say reaches the record keeper, what you say while you work included: a record
you are about to open, or have just opened, is cited the same way, by the
record name its projection line carries.

Good: "I'll open `X-8: Frobnicate a widget` and `X-9: Whirl a widget`"
Good:
```
`src/widgets.py` cites `X-8 §2, §2a: Frobnicate a widget`:
- §2: the system frobnicates a whirled widget
- §2a: a reserved widget is refused

`Frobnicate a widget §2a` has no test yet.
```
Good:
```
`X-8: Frobnicate a widget` gets a successor; `X-9: Whirl a widget` stays as it is.
`X-9 §4: Whirl a widget` has an edge to `Frobnicate a widget`, so the proposal moves it.
- §4: the user frobnicates the widget they whirled
`src/widgets.py` misses `X-8 §3a: Frobnicate a widget`.
- §3a: a widget past its frobnication limit is refused
```
Good: "A successor to `X-8: Frobnicate a widget` would keep the refusal of a reserved widget and add a step that notifies the widget's owner"
Good: "`X-8: Frobnicate a widget` says what a frobnicated widget becomes; it says nothing about how the widget is stored, so `src/widgets.py` conforms to `Frobnicate a widget`"
Good:
````
`X-8 §2a: Frobnicate a widget` reads:
```
2a. The widget is reserved: the use case fails.
```
````
Bad: "`X-8` gets a successor" or "`X-8 §2a` becomes two extensions", as a reply's first reference to the record
Bad: "I'll open the frobnication use case and the terms it uses", as a reply's first reference to those records, where the record keeper did not call it that
Bad: "`X-8` keeps the refusal of a reserved widget", after the reply cited `X-8: Frobnicate a widget`
Bad: "`X-8 §2a` has no test yet", after the reply cited `X-8 §2a: Frobnicate a widget`
Bad: "`X-8: Frobnicate a widget`" with "- §2a: a reserved widget is refused" under it, as the reply's first reference to §2a
Bad: "`X-8 §2: Frobnicate a widget` and `X-8 §3a: Frobnicate a widget`", for one sentence
Bad: "`X-8 §3a, §2: Frobnicate a widget`"
Bad: "`X-40: Widget`", with no bounded context
Bad: "The successor to `X-8: Frobnicate a widget` adds a new §3b", of a record not yet in the records database

## recs-brainstorming, or drop (UC-104 and UI-38 carry it): framing a question, in full

AGENTS.md keeps the layers in brief with both Good examples; this is the
original wording, with the Bad examples.

## Framing a question

When the work comes to a situation that needs the record keeper's decision,
one no record settles, or the record keeper asks about one, you are in
`UC-104: Answer a question the agent raises`; the reply is
`UI-38: The reply that brings the record keeper a question`. Open both with
`./recs-db show` before you frame a question.

A question narrows its context layer by layer, from the vision down to the
layer the question is about, and no further. Each layer is your best
understanding, stated so the record keeper can refute that layer or answer it
directly. The layers, in order:
- the vision: what in it the situation bears on, quoted. A question about the
  vision goes from here to the question.
- each use case the situation is in, by the citation of its step or extension,
  then the situation and what in the vision makes it a question; where no use
  case holds it, say so.
- the bounded context and each term the situation's words are, each cited
  with its bounded context. A question about what a term means goes from here
  to the question.
- the business rule, the heart of the question: which rule you take the
  situation to be about, how you understand it to apply, and where you are
  unsure. Where no standing business rule holds it, give the rule it needs in
  your own words, marked "(candidate)".
- as far as they matter, each I/O, UI and data description record that bears,
  cited with its sections.

Then the example, as one question card,
`SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`;
then the question, pointed at what the card's Then leaves open; then each other
situation found, on an `Also open:` line of its own. Each citation is written
as `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
and `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
give.

Good:
```
The vision: "Every workshop knows which widgets it can frobnicate today."

We are in `X-3 §2: Frobnicate a widget`.
- §2: the user frobnicates a widget they whirled

The situation: Ola frobnicates widget 17 a fourth time, a question because no
record says how many frobnications a widget allows.

The words: `X-40: Widget` (Workshop), `X-42: Frobnication` (Workshop)

The rule: a widget is frobnicated at most a set number of times (candidate).
I take it to apply to every frobnication of one widget; I am unsure whether the
record keeper sets the number or it is fixed.

The one where Ola frobnicates widget 17 a fourth time
Rule: A widget is frobnicated at most a set number of times (candidate).
Given Ola frobnicated widget 17 on 3, 4 and 5 March
  And the options are:
      (a) the limit is fixed at three frobnications
      (b) the record keeper sets the limit, at five
When Ola frobnicates widget 17 on 6 March at 10:00
Then (a) the system refuses the frobnication
   | (b) the system frobnicates widget 17

Question: at the Then, (a) or (b)?

Also open: no record says how long a reservation holds a widget.
```

Good, for a question about what a term means:
```
The vision: "Every workshop knows which widgets it can frobnicate today."

No use case holds this situation.

The situation: two records say "hold", a question because two words for one
concept would let the records contradict one another.

The words: `X-41: Hold` (Workshop), `X-43: Reservation` (Workshop)

Question: are a hold and a reservation one concept?
```

Bad: a question that opens on a refusal or a line of code; it
skips the layers that say why any of it matters.
Bad: "The one where Ola's fourth frobnication is refused", a card named by its
outcome.
Bad: "Then the system ?", an outcome no record settles written as a bare
question mark in place of labelled options.
Bad: a frame that gives the I/O records under a question about what a term
means; it goes past the layer the question is about.

One situation at a time: the one the record keeper's question is about, or,
where it is about none, the one the work stops on. Each other situation is
listed as open, in one sentence that says what it is about, with no example;
the record keeper picks which to frame next. A question of theirs that is about
no situation gets what it asked for, with each situation found listed as open,
and none framed.

Then wait: act on nothing the question leaves to the record keeper before they
answer. If they cannot answer from what you brought, bring the record, the
section or the example that is missing. If they refute a layer, find it again
from what they said, and each layer below it.

## kept in AGENTS.md, tightened: the records store and reading records

The original wording, for reference; nothing here needs a skill.

## The records store (`recs-db`)

This project keeps its store in the repository, at `records/store`: an
exception for this project (`rework.org`, "Where a record change lives"); the
recs files recommend a store kept apart from the repository. The store is
committed only with the service stopped.

`recs-db` is run from `recs_db/` as `./recs-db`, against the service on
`127.0.0.1:4790`; run with no arguments it prints its usage. Its read commands:

- `show ID`: a record, its text and its status.
- `search WORDS`: the records whose text holds the words.
- `uses ID`, `cites ID`, `cited-by ID`: the edges of a record.
- `lineage ID`: the records a record supersedes, and its successors.
- `context USE-CASE`: the neighbourhood of a use case.
- `projection KIND`: the standing records of a kind; `--proposed` lists its proposals.
- `proposals`, `proposal TRF-N`: the open proposals and a proposal.
- `check form FILE`, `check citations`: a proposal file as a dry run, and the standing records that cite one no longer standing.

If `curl -s 127.0.0.1:4790/projections/ADR` answers nothing, start the service
from `service/`:

```
RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=$PWD/../records/store nohup mix run --no-halt </dev/null >"${TMPDIR:-/tmp}/recs-service.log" 2>&1 &
```

## Records are read through recs-db

A record's text is in the records store, and is read from there with
`./recs-db show ID`.

Open a record with `show` before you cite a section of it, measure code, a test, a
plan or a design against it, assert its text, propose a change to it, or frame
a question to the record keeper with it. Its title tells you which records bear on the
work; it is never the evidence that something conforms. Open each record that
bears, and no others: a record referred to by a task, by a record you opened, or by a
citation in the code you are changing bears; a title that only sounds near the
work is opened to find out.

Whatever this file inlines is what a session and every subagent it dispatches
carry for the rest of it. A session that changes a record therefore carries a stale
copy of it from the moment it saves. Cite what the store says
rather than what this one quotes.

## drop: provenance

The closing lines of AGENTS.md; the commit is in git history.

Drafted by recs-kickstart from its seed; the analysis ran against commit
3564429.
