# The form of a performance record: research

Research for the record keeper. Nothing here is decided. Retrieved 2026-12-08.

The ruling this works under (rework.org, "Placement tests"): "PERF is
Cockburn's narrow sense: a target for how long one use case takes to deliver
its goal, or how often it happens — a measure that bears on the user's
experience. Internal timeouts are extension timeouts; internal capacities are
an extension plus an architectural decision."

This builds on two knowledge base entries and does not repeat them:
`docs/knowledge-base/cockburns-performance-requirement-is-a-time-and-frequency-target-on-one-use-case.org`
(below: "the Cockburn entry") and
`docs/knowledge-base/published-performance-requirements-state-a-share-of-occurrences-a-time-bound-what-starts-and-stops-the-clock-and-the-conditions.org`
(below: "the published entry"). It also builds on
`rework-material/cockburn-spokes/perf.md`, whose downloaded copies are gone;
every Cockburn quote below was checked again against a fresh download today.

What this file adds:
- Cockburn's 1997 paper, which asks for **peak rates and times** beside the
  frequency, and lets the measure sit at any goal level, not only user goal.
- TR96's own span of a scenario, "from trigger to goal delivery", which gives
  the clock a start and a stop that the Cockburn entry says his field lacks.
- TR96's table form of the template and its staging, quoted whole.
- How the samples Cockburn reprints handle time: a 30-second inactivity
  limit that the rewrite drops, a timeout whose value goes to a business
  rule, and a timing question kept in the business rule list.
- A reading of "performance" in the 1999 draft's weeding list, which is not
  about speed.
- The constraint this project's own records put on a performance record:
  it may cite only terms, so the use case cites it, not the reverse.

## 1. Sources

| Cite as | Source | Reached |
|---|---|---|
| `[TR96 p.N]` | Cockburn, "Basic Use Case Template", HaT TR.96.03a v2, 1998-10-26. https://www.cs.helsinki.fi/u/mluukkai/ohmas09/usecase.pdf | Yes, PDF through `pdftotext`. Page N is the "Page -N-" footer that closes the page |
| `[d99 p.N]` | Cockburn, *Writing Effective Use Cases*, draft ©1999, 204 pp. https://people.inf.elte.hu/molnarba/Informaciorendszerek_ELTE/Writing_effective_Use_cases_Cockburn.pdf | Yes. "Page N of 204" closes page N, so text after it is on N+1 |
| `[d3 p.N]` | Cockburn, *Writing Effective Use Cases*, pre-publication draft #3, 2000-02-21. https://kurzy.kpi.fei.tuke.sk/zsi/resources/CockburnBookDraft.pdf | Yes |
| `[SUCwG]` | Cockburn, "Structuring Use Cases with Goals", HaT TR 1995.01, published in *JOOP* Sep–Oct and Nov–Dec 1997; his web copy as archived 2008-10-04. http://web.archive.org/web/20081004215610/http://alistair.cockburn.us/Structuring+use+cases+with+goals | Yes, HTML. No page numbers; cited by its heading "Opportunity 1" |
| `[PEUC p.N]` | Adolph, Bramble, Cockburn, Pols, *Patterns for Effective Use Cases*, 2002, ch. 1 (publisher's sample). https://ptgmedia.pearsoncmg.com/images/0201721848/samplechapter/adolphch01.pdf | Yes. **Co-written: not Cockburn's voice alone** |
| `[PEUC idx]` | The same book's index. https://ptgmedia.pearsoncmg.com/images/0201721848/index/adolphindex.pdf | Yes |
| `[UCF]` | "Use Case Fundamentals", a digest of `[SUCwG]` by "Peter", on Cockburn's site under "Articles by other people". https://www.cs.uno.edu/~jaime/Courses/4210/useCaseFundamentals.html | Yes. **Secondhand**: not Cockburn's text |
| `[pub]` | *Writing Effective Use Cases*, Addison-Wesley, 2001, the publisher's sample pages. https://ptgmedia.pearsoncmg.com/images/9780201702255/samplepages/0201702258.pdf | Front matter only; no performance passage in it |

Not reached:
- **The Adornments pattern itself** `[PEUC p.133–137]`, with its worked
  "Wings Over the World with Adornments" `[PEUC idx]`, and "Performance
  information, 127" `[PEUC idx]`. The book is paywalled; only ch. 1 is free.
- **The published 2001 book's body**, so its own "Buy Something" and its
  template's related-information fields are known only from the drafts.
- **Later talks.** Jacobson and Cockburn, "Use Cases are Essential", *ACM
  Queue* 21(5), 2023 (https://queue.acm.org/detail.cfm?id=3631182) answered
  403 to every fetch, and a further attempt was refused. I found no other
  later talk of Cockburn's that speaks of performance.
- Cockburn's template page at cs.otago.ac.nz answered 404.

## 2. What the sources give

Each quote is exact. Cockburn gives no performance record standing alone:
every example is a field of a use case or a column of a table keyed by use
case. That is itself the finding.

### TR96: the field, its worked example, and when it is filled `[TR96]`

The plain-text template, under "RELATED INFORMATION (optional)" `[TR96 p.2]`:

```
Priority: <how critical to your system / organization>
Performance Target: <the amount of time this use case should take>
Frequency: <how often it is expected to happen>
```

The same template's span of the main scenario `[TR96 p.2]`:

```
MAIN SUCCESS SCENARIO
<put here the steps of the scenario from trigger to goal delivery, and any cleanup after>
```

The worked "Buy Goods", plain form `[TR96 p.4]`:

```
RELATED INFORMATION
Priority: top
Performance Target: 5 minutes for order, 45 days until paid
Frequency: 200/day
```

The same use case in table form `[TR96 p.7]`:

```
RELATED IN-          5. Buy Goods
FORMATION
Priority:            top
Performance          5 minutes for order, 45 days until paid
Frequency            200/day
Channel to actors    not yet determined
```

Its "Success End Condition" `[TR96 p.6]`: "Buyer has goods, we have money for
the goods."

The staging `[TR96 p.8]`: Frequency is filled in the first pass, with
Priority, "for all the use cases you need to consider at this time"; then "4.
You now have the system's functionality captured. When you are ready to work
on your estimations, fill in: Performance Target: <the amount of time this use
case should take>".

### The 1997 paper: response time, frequency, and peak rates, at any goal level `[SUCwG, "Opportunity 1"]`

> Goals provide a short catch-phrase with which to identify a functional
> requirement. But there are also non-functional requirements and other bits
> of information one wishes to capture, such as: What is required response
> time for this user goal? What is its frequency of occurrence of this goal,
> its peak rates and times? What is the relative priority of this function?
> Which users may use it? Which business rules does it rely upon? What is the
> relative size or complexity of this user goal?

> The goals and the hierarchical structure in which they reside provide a
> useful way to organize these data. The information can be put at whichever
> level of the hierarchy best suits it. Obviously, user goals are the right
> ones to use much of the time, but complexity measures might also be
> attached to the subfunctions.

The digest of this paper on his site (secondhand) puts a "Notes" field on the
use case header and again on each step: "Notes: Misc. notes regarding
performance issues, frequency of use and other issues." `[UCF]`

### The drafts: the field renamed, and filled loosely

Draft #3's fully dressed "Buy Something" `[d3 p.23]`:

```
Priority- various
Releases - several
Response time - various
Freq of use - 3/day
```

The 1999 draft's "Buy goods" as a project-information row `[d99 p.171]`:

```
 Priority      Release Due       Response time               Rate of use
 Top           Rel. 1.0          5 minutes for order,        200/day
                                 45 days until paid
```

The samples from real projects carry only frequency, written by their teams
(secondhand as to authorship):

- "Frequency of occurrence: Every claim is evaluated, this can happen several
  times a day." `[d99 p.163]`
- "Frequency of occurrence: to be documented" `[d99 p.164]`
- "Frequency of occurrence: ??" `[d99 p.168]`

### Where the field goes `[d99]`

> Some of the information can profitably be attached to each use case. Use
> case priority, expected frequency of occurrence, performance demand,
> delivery date, list of secondary actors, and open issues, can be placed at
> the end of the use case. The template I use has a section at the end for
> all this sort of information. Different projects adjust this collection of
> information to contain whatever they feel is important to them.
> `[d99 p.88]`

The spreadsheet "With the use case name in the leftmost column" lists among
its columns "• performance requirement" `[d99 p.88–89]`.

Tests: the test team "will design performance and load tests for the system.
These last two are not derived from the use cases." `[d99 p.103]`

### How the samples Cockburn reprints handle a time limit

FirePond's "before" version of "Research a solution" (written by Russell
Walters and Dave Scott, secondhand) `[d99 p.146]`:

> At any point during the Research Solution process, if the Shopper hasn't
> had any activity by a pre-determined time-out period, the system will
> prompt the Shopper about no activity, and request whether they want to
> continue. If the Shopper doesn't respond to the continue request within a
> reasonable amount of time (30 seconds) the use case ends, otherwise the
> Shopper will continue through the process.

The "after" version, which Cockburn presents as the good one, has no
inactivity limit at all `[d99 p.149–151]`.

The insurance sample ("Thanks, Susan and Nancy!") writes a timeout as an
extension and sends its value to a rule `[d99 p.168]`:

```
   6b. Timeout: Clerk has saved the loss temporarily, intending to return, System decides it is
time to commit and log the loss, but handling adjuster has still not been entered:
               6b1. System assigns default adjuster (see business rule)
```

and opens its business rule list with a timing question `[d99 p.168]`:

```
   0. When does saved loss goes to System A (timelines)?
```

### What "performance" does not mean in the weeding list `[d99 p.72–73]`

The brainstorm list has "Critical performance failures of the SuD that you
must detect" `[d99 p.72]`, and the weeding rule "Exclude most failures that
are merely incorrect performance of the SuD … 'ATM issues transaction
receipt' is an example of an action that is not considered worth detecting
failures on" `[d99 p.73]`. Here "performance" means the system doing its
action correctly (the dispenser jammed), not doing it fast. It is no source
for a time target.

### The co-written patterns book `[PEUC]`

> Performance requirements, complex business rules, data structures, and
> product line descriptions are all valuable, but better captured with other
> requirements tools such as tables, formulas, or state machines—or placed in
> another section of the requirements document. `[PEUC p.4]`

> One aspect of this is to remove performance requirements, data formats,
> and ideas for the user interface from the use case text, and document them
> separately as Adornments (p. 133). `[PEUC p.22]`

The other published forms (Volere, Planguage, the SRE book, web.dev) are
quoted in the published entry and not repeated.

## 3. What the examples share

Cockburn's examples have these sections. "Required" means Cockburn always
fills it where he fills the field at all.

| Section | What it holds | Cockburn | The published entry's sources |
|---|---|---|---|
| The use case it belongs to | The record is keyed by one use case's name | Always: a field of the use case, or a row keyed by its name `[TR96 p.2; d99 p.88; SUCwG]` | Volere's library case traces to one use case; the others name one operation |
| A bound on time | A duration with its unit | Optional ("(optional)" `[TR96 p.2]`), and filled late, at estimation `[TR96 p.8]` | Always, with a unit |
| What stops the clock | The event the bound ends on | Named in words: "for order", "until paid" `[TR96 p.4]` | Named in the exact ones (Planguage's scale, Volere 0010) |
| What starts the clock | The event the bound runs from | Never written; the use case's span is "from trigger to goal delivery" `[TR96 p.2]` | Named in the exact ones |
| More than one stop | Two targets on one use case | Yes: "5 minutes for order, 45 days until paid" | Planguage's levels; SRE's curve |
| A share of occurrences | The percentage that must meet it | Never | Usually: 90, 95, 99 percent; never 100 |
| Frequency | Occurrences per period | Always beside it: "200/day", "3/day" | Volere keeps volumes in a capacity section apart |
| Peak rates and times | The busiest rate and when | Asked for `[SUCwG]`, never shown filled | SRE classes of client; none for peaks |
| Conditions | Platform, class of caller, payload | Never | Planguage, SRE, Core Web Vitals |
| How it is measured | The meter | Never | Planguage, SRE |
| Who asked, or why | The stakeholder or the reason | Never in the field; the use case's stakeholders and interests stand beside it | Volere's rationale; Wiegers's source note |

Where they disagree:
- **Precision.** Cockburn writes a phrase ("5 minutes for order"), even
  "various". The published sources want a share, a clock start and stop, and
  a meter. The published entry notes Cockburn leaves out "from when the clock
  runs". I disagree in part: TR96 defines the scenario as running "from
  trigger to goal delivery" `[TR96 p.2]`, so in his frame the clock starts at
  the trigger unless the target says otherwise. "45 days until paid" then
  reads as trigger (the buyer's request) to payment. He never says so in
  words; this is my reading.
- **Level.** The Cockburn entry says the target is on "one use case"; the
  1997 paper adds that it goes "at whichever level of the hierarchy best
  suits it", with user goals "the right ones to use much of the time"
  `[SUCwG]`. It does not have to be a user-goal use case.
- **What the measure bears on.** The ruling says "a measure that bears on the
  user's experience". The Cockburn entry and the earlier research say
  frequency is "a load the system carries that no actor experiences", and "45
  days until paid" is a business duration, not a screen wait. Cockburn's
  anchor is the use case's goal, not experience. See Open questions.

## 4. What a performance record is for, and what it keeps out

**For.** One target on one use case's delivery of its goal: how long the goal
may take, from the trigger to an event the use case reaches, or how often the
use case happens, with its peak. A use case's text keeps no number of this
kind in its steps `[d3 p.146; PEUC p.22]`.

**Kept out, and where it goes instead:**
- **A time limit the system reacts to** (the shopper's 30 seconds, the
  saved loss's commit, a secondary actor that never replies `[d99 p.74]`):
  an extension of the use case. The condition is the extension's; the value,
  where a stakeholder sets it, is a business rule the step cites ("see
  business rule" `[d99 p.168]`). The ruling: "Internal timeouts are extension
  timeouts."
- **An internal capacity or budget** (a queue length, RAIL's 50 ms inside
  the 100 ms goal): an extension where the system must react, plus an
  architectural decision for the value. The ruling says so. ADR-112's
  "tens of milliseconds" is of this kind (section 5).
- **A measured result of a design** ("answers a proposal in tens of
  milliseconds"): a consequence in the architectural decision that caused it.
  It is not a target anyone set.
- **A product-wide bound** ("Any interface … 2 seconds", Volere): no single
  use case holds it. Under the ruling it is no performance record. It could
  be a style guide record if it governs every reply, or one performance
  record per use case. See Open questions.
- **The thresholds a target is drawn from** (Nielsen's 0.1, 1 and 10 seconds):
  knowledge base, cited as the reason, not a record.
- **How the system is tested for load** `[d99 p.103]`: test design, not a
  record.
- **The word for the operation timed**: a term. The record uses it.
- **Failure to perform an action correctly** ("Critical performance
  failures" `[d99 p.72]`): an extension. It is not speed.

**Edges, in this project.** `BR-66: A record has edges only to its own
category and the categories its category points to`:
- Rule: "a use case points to user interfaces, business rules, performance
  requirements, …; … a style guide, a performance requirement and an
  architectural decision to terms".

So a performance record cites only terms. It cannot cite the use case it
measures, and under `BR-81: A proposed record's text cites in double brackets
only records it has an edge to` its text cannot name the use case in double
brackets. The use case cites the performance record; `cited-by` gives the use
case. This matches the ruling for UI records (rework.org, 2026-12-03: "a UI
record names no use case step it serves: the edges and `cited-by` give
both"). It matches Cockburn too: the hub names the spoke `[d99 p.89]`.

## 5. This project's standing performance records

`./recs-db projection PERF`: "No standing PERF records."
`./recs-db projection PERF --proposed`: "No proposed PERF records."

None stands and none is proposed. No form record exists either (the survey,
`rework-material/skills-analysis/record-forms-survey.md` §1a: "none, and no
PERF record stands … Every part, and an instance to draw it from"). recs-db
reads no section of one: `IO-83: A record in a file is a heading of its handle
or identifier and its title, its category and edges, and its text` gives "a
record of any other category has no fields and no sections".

The category's word is unsettled in the records:
- `DD-36: A category is one of the kinds of record, named by its prefix`
  says "A performance record, prefix PERF".
- `A record has edges only to its own category and the categories its
  category points to` says "performance requirements".

No term record defines either.

Nearest records holding a time, each correctly outside the category:
- `ADR-112 §Context, §Consequences: Check for a chain of edges leading back
  to its start up to eleven edges long, and let a longer one through`:
  - §Context: a check of every length "gave no answer within 20 seconds";
    the staged check "answered a whole proposal in 10 to 57 milliseconds"
  - §Consequences: "The check answers a proposal in tens of milliseconds,
    however many records it cites."

  This is a measured result of an internal design choice, not a target on a
  use case's goal. It stays in the decision.
- `ADR-102 §Context: Manage concurrent access to the records through a
  service we ship` gives "31 seconds in the longest run", a measurement.

The prototype the record keeper ruled on, `rework-material/reshape/E.json`
(Stone, pre-store identifiers), drafted three performance records with
"requirement", "measure" and "examples". Under the ruling, two of the three
leave the category (the two seconds becomes an extension timeout; the 1024
queue an extension plus an architectural decision). The one that stays (the
five seconds, a target on "Interrupt a release") shows the shape a first
record took: one sentence, a measure naming the bound and from what to what,
and examples in Given–When–Then.

**What a first one in this project would look like.** It would hang on a
use case at user-goal level whose goal the record keeper waits on, such as
`UC-106: Create a proposal`, cited from that use case. It would say, in
terms only, how long from the record keeper telling the agent what is to be
recorded to the proposal being made, and in what share of proposals. No
record and no rework.org ruling states such a number; it is the record
keeper's to set, if any. The form below does not need one to exist first,
but the DD precedent (rework.org line 72: the DD form drawn "from the first
DD … over inventing a data description form before any data description
exists") suggests waiting for one. See Open questions.

## 6. A candidate form (the record keeper decides)

Candidate. It keeps Cockburn's two measures and his anchor on one use case,
and takes from the published sources only what makes the target checkable:
the clock's start and stop, and the share.

### The sections, in the order a writer fills them

1. **Target** (required). One sentence: the bound with its unit, what
   starts the clock, what stops it, and the share of occurrences that meet
   it. Or, for a frequency: the count, per period.
   - Why: every source has a bound; the exact ones name both events;
     without a share a bound reads as "every time", which the SRE book
     calls "unrealistic and undesirable".
   - The start is the use case's trigger unless the sentence names another
     event `[TR96 p.2]`; the stop is an event the use case reaches, often
     its success guarantee. Both are said in terms, since the record cites
     no use case.
2. **Peak** (frequency only, optional). The busiest rate and when it falls.
   - Why: `[SUCwG]` asks "its peak rates and times"; a daily count alone
     hides the hour that loads the system.
3. **Conditions** (optional). What the target holds under, where it does
   not hold everywhere: a class of actor, a size of input.
   - Why: Planguage, the SRE book and Core Web Vitals name them; Cockburn
     never does, so it is optional.
4. **Why** (optional). The stakeholder interest or the threshold the
   number comes from, by citation (a knowledge base heading for Nielsen's
   limits).
   - Why: Volere's rationale and Wiegers's source note; it tells a later
     reader whether the number can move.
5. **Examples** (optional, numbered, as a business rule's). "The one where
   …", Given–When–Then, showing one occurrence that meets the target and one
   that misses it.
   - Why: the project's business rules carry their precision in examples;
     the Stone prototype gave performance records examples. Cockburn gives
     none.

One record holds one target. Cockburn's "5 minutes for order, 45 days until
paid" becomes two records, and "200/day" a third, under `UL-1: Record`
(Record management):
- "A short statement of one truth about a system".

Kept out of the form: a meter (how it is measured belongs to the test, per
`[d99 p.103]`); levels such as stretch and wish (Planguage's, not
Cockburn's); a product-wide bound.

What recs-db would need: a `form/3` clause in
`recs_db/lib/recs_db/record_text.ex` and a grammar in an I/O record, in the
shape of `IO-74: A business rule's text opens with its rule and numbers its
examples`. A candidate grammar sketch, in that record's style:

```
perf-text    = "Target: " target LF [LF "Peak: " text LF]
               [LF "Conditions: " text LF] [LF "Why: " text LF]
               *(LF example)
target       = 1*(VCHAR / SP)
example      = example-key ". The one where " text LF 1*(line)
```

recs-db would refuse a text that does not open with "Target: ".

### Worked example 1: a time target (invented domain, a bicycle repair shop)

The terms: `X-40: Repair` (Workshop), `X-41: Booking` (Workshop),
`X-42: Customer` (Workshop). The use case: `X-3: Book a repair`, user goal,
whose trigger is "A customer asks to book a repair" and whose success
guarantee is "The booking is confirmed to the customer".

```
X-8: Nine bookings in ten are confirmed within two minutes of the customer asking

Target: Nine [[X-41][bookings]] in ten are confirmed to the [[X-42][customer]] within two minutes of the customer asking to book a [[X-40][repair]].

Conditions: A booking made at the counter, not by telephone.

Why: The customer waits at the counter while the booking is made.

1. The one where Ada's booking is confirmed in ninety seconds
Given Ada asks at 10:00:00 to book a repair of her bicycle
When the booking is confirmed to her at 10:01:30
Then the booking meets the target

2. The one where Ben's booking takes three minutes
Given Ben asks at 11:00:00 to book a repair
When the booking is confirmed to him at 11:03:00
Then the booking misses the target, and counts in the one in ten
```

The use case cites it; the performance record does not cite the use case:

```
** Main success scenario
1. The customer asks to book a repair.
2. The system offers the free slots.
3. The customer chooses a slot.
4. The system confirms the booking to the customer, as [[X-8]] gives.
```

### Worked example 2: a frequency, with its peak

```
X-9: Up to three hundred repairs are booked a day, sixty in the busiest hour

Target: Up to three hundred [[X-40][repairs]] are booked a day.

Peak: Sixty in one hour, between 08:00 and 09:00 on a Monday.
```

A different target on the same goal, "the repair is done within three days of
the booking", is a third record, as "45 days until paid" is a second target
beside "5 minutes for order" `[TR96 p.4]`.

What stays out of these records: "a booking left unconfirmed for ten minutes
is released" is an extension of `X-3: Book a repair`, with the ten minutes
in a business rule the step cites; "the slot list is cached for 30 seconds"
is an architectural decision.

## 7. Open questions for the record keeper

1. Is the category's word "performance record" (`DD-36`) or "performance
   requirement" (`BR-66`), and does it need a term record?
2. The ruling says "a measure that bears on the user's experience": does a
   frequency, which no actor experiences, still belong, as Cockburn has it?
3. Does one record hold one target, so that "5 minutes for order, 45 days
   until paid, 200/day" becomes three records?
4. Where in a use case does the citation of a performance record go: in the
   step that reaches the clock's stop, or in a section of its own at the end,
   as Cockburn's related information and `IO-76`'s "Business rules" section?
5. Is the share of occurrences required, and is "every time" the reading
   when it is absent?
6. Does the clock start at the use case's trigger unless the target names
   another event?
7. Does a performance record carry examples, as a business rule does?
8. Where does a bound on every reply of the system go, since no single use
   case holds it?
9. Does the form wait for a first performance record, as the data
   description form did, and if so, is a time on `UC-106: Create a
   proposal` or another use case one the record keeper wants to set?
10. The candidate sections need names ("Target", "Peak", "Conditions",
    "Why"); none is a term here, and each awaits agreement.
