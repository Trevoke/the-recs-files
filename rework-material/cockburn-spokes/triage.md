# A triage flow for hub-and-spoke requirements, from Cockburn's own method

## Sources and how they are cited

- **[d3 p.N]**: *Writing Effective Use Cases*, pre-publication draft #3, 2000-02-21 (`dl/d3.txt`). Page numbers come from the "Page N" running headers, which open each page. The front matter (Reminders, Writing Process) has no header. Its printed footers are 1 and 2, and it is cited as **[d3 front]**. The draft is abridged: it has pp.2–70, 142–150, 200–204 and 224–240, and many sections are reduced to "...".
- **[d99 p.N]**: the 1999 draft, 204 pp. (`dl/d99.txt`). Its page numbers come from the "Page N of 204" footers, which close each page.
- **[pub TOC]**: the published book (2001), but only its table of contents, read from the Pearson sample (`dl/pearson.txt`). This is secondhand for content: it confirms the section titles and nothing more. The published ch.1 outline itself was not read. d3 pp.26–27 has the draft version of it.
- **[Adolph p.N]**: Adolph, Bramble, Cockburn and Pols, *Patterns for Effective Use Cases* (2002), ch.1 sample from ptgmedia.pearsoncmg.com (`web/adolph1.txt`). Cockburn is the third of four authors, so this is co-authored, not his sole voice. Only ch.1 was readable, and it gives each pattern's one-sentence role. The pattern bodies (problem, solution, forces) were **not** read. O'Reilly returned 403, and no free copy of the patlets turned up.
- **KB**: `docs/knowledge-base/cockburn-use-cases.org`. I spot-checked its page numbers against the drafts and they agree. One small slip: d3 numbers the fully dressed template "Use Case 7" (p.68), where the KB calls it "Use Case 24/7".
- **alistair.cockburn.us**: the home page has nothing on use cases today. The KB already records 404s for the template and goals pages.
- **"Rules are not process"** is **not Cockburn's**. It is Principle 2.2 of the Business Rules Group's *Business Rules Manifesto* (v2.0, 2003, ed. Ronald G. Ross), and its Article 4 is "Declarative, Not Procedural". This is secondhand: a web search confirmed it, and I did not read the manifesto PDF.

---

## Part 1. Every test Cockburn gives for where something goes

### 1.1 Use cases hold the behaviour, and only the behaviour

- They are not all of the requirements: "They don't detail external interfaces, data formats, business rules and complex formulae." [d3 p.26]
- "They are only but all of the behavioral requirements. Business rules, glossary, performance targets, process requirements, and many other things simply do not fall in the category of behavior. They need their own chapters" [d3 p.27]. **This is the master test: behaviour goes to the hub, and anything that is not behaviour goes to a spoke.**
- What a use case leaves out: "They do not contain performance requirements, business rules, user interface design, data descriptions, finite state machine behavior, priority, and probably some other information." [d3 p.146; d99 p.88]
- What use cases are for: "Use cases are for describing interactions. ... A two-tape merge operation is best described using algebraic or tabular forms, not use cases!" [d99 p.89]
- Proportions: "Perhaps 25% of the entire requirements file is suited to for describing in use case form, the other 75% will be written using other forms." [d99 p.89]
- What the other sections are for: "the use cases are there to show the system supplying value to its users, and handling the behavioral complexity of the interface. ... It is the purpose of the detailed data descriptions, finite state machines, business rules, and other sections ... to show the other requirements." [d99 p.103]
- Adolph et al. state the same split: "a use case is not good for everything; it is really only good for describing behavior. Everything that the system must do should really go into a use case, but everything else should really go into some other format." They list "Performance requirements, complex business rules, data structures, and product line descriptions" as "better captured with other requirements tools such as tables, formulas, or state machines". [Adolph p.4]

### 1.2 The requirements file outline [d3 pp.26–27]

The chapters are:

1. Purpose and scope
2. "The terms used / Glossary"
3. The use cases
4. "The technology to be used": "4b. What systems will this system interface with, with what requirements?"
5. Other requirements: "5b. Business rules", "5c. Performance", "5d. Operations, security, documentation", "5e. Use and usability", "5f. Maintenance and portability"
6. Human backup, legal, political, organizational issues

The published book keeps the point as a reminder: "Reminder 16: It's Just Chapter 3 (Where's Chapter 4?)" [pub TOC].

### 1.3 The hub links to the spokes and holds only a nickname

- The figure's spokes are Performance, UI requirements, I/O formats & protocols, Data formats and Business Rules [d3 p.28]. "The use cases act as the hub of a wheel ... and the other information acts as spokes" [d3 p.28].
- How the link works: "I/O data formats are not part of the use case, but the use case names the need for the data, and so we can hyperlink from the use case to the data description. Complex business rules do not fit neatly into the use case narrative, but again, we can link to a page containing the business rule." [d99 p.89]
- A real-project sample Cockburn reproduces does exactly this inside a step: "6b1. System assigns default adjuster (see business rule)". The use case then ends with "Business Rules:", "Data descriptions:" and "UI Links:" sections [d99 p.164, p.168]. In the same sample's rule list, item 0 is a timing question: "When does saved loss goes to System A (timelines)?" [d99 p.168]. This is a team's text, not Cockburn's own.
- Adolph's form of the link: "User provides the information on form XYZ (see attachment)." [Adolph p.4]

### 1.4 Data precision levels

- "Only put precision level 1 into the use case text. Precision Level 1: Data nickname / Precision Level 2: Data fields associated with the nickname / Precision Level 3: Field types, lengths and validations" [d3 front, Reminders].
- The 1999 draft gives the same three levels: "Information nicknames ... Field lists ... Field details & checks" [d99 p.90].
- On the third level: "The use case is not the place to do that expansion. The use case should link to that expansion." [d99 p.91]
- Teams file the third level in different places: "'Data requirements', or 'External data formats' ... 'Field definitions' ... And others put UI data details directly into the user interface requirements" [d99 p.91]. **Cockburn himself does not fix one home for field checks.**

### 1.5 Goal levels and "ask why"

- "to find a higher goal level for your goal phrase, you answer the question 'Why is the actor doing this?'" [d3 p.60]
- "Whenever you feel that perhaps the action is not moving sufficiently forward, ask the question: 'Why is this actor doing that?'" [d99 p.58]
- Pass/fail tests #22–23: "Is the goal level of the step lower than the goal level of the overall use case?" and "Are you sure the step does not describe the user interface design of the system?" [d99 p.117]
- On sub use cases: "Extract complex flows to sub use cases; merge trivial sub use cases." [d3 front, Writing Process 11]

### 1.6 The fields of the fully dressed template [d3 pp.68–69]

- "Trigger: <what starts the use case, may be time event>"
- "Precondition: <what we expect is already the state of the world>"
- "Minimal Guarantees: <how the interests are protected under all exits>"
- "Success Guarantees: <the state of the world if goal succeeds>"
- "Main Success Scenario: <... from trigger to goal delivery, and any cleanup after>"
- "Extensions: <step altered> <condition>: <action or sub-use case>"
- "Technology and Data Variations List: <put here the variations that will cause eventual bifurcation in the scenario>"
- "Related Information: <whatever your project needs ...>"

Three kinds of trigger: "the primary actor initiating an interaction with the system, the primary actor using an intermediary to initiate that interaction, or a time- or state-based initiation." [d3 p.42]

The 1999 draft also attaches information to the use case: "Use case priority, expected frequency of occurrence, performance demand, delivery date, ... can be placed at the end of the use case." [d99 p.88] Adolph names this pattern Adornments: "remove performance requirements, data formats, and ideas for the user interface from the use case text, and document them separately as Adornments" [Adolph p.22].

### 1.7 What a step is

- "There is only one style of sentence used in writing action steps ...: a sentence in the present tense, with an active verb in the active voice, describing an actor successfully achieving a goal that moves the process forward." [d99 p.122]
- An action is one of three sorts: "An interaction between two actors ... A validation, to protect the interests of one of the stakeholders ... An internal state change" [d3 p.41].
- Validate, don't check: "'Verifies' / 'validates' / 'ensures' / 'establishes' are good ... 'Checks' is not. ... Let the presence of the word 'if' trigger your thinking." [d99 p.59]
- Business rules come into the use case through validations: "The business rules get documented because the system must enforce them on behalf of the stakeholders." [d3 p.53]
- Timing is optional in a step: "'As soon as the user has ..., the system will ...'. Feel free to put in the timing, but don't feel obliged to." [d99 p.60] The repetition idiom is "Do steps x-y until condition" [d99 p.60].

### 1.8 UI does not go in steps

- "During requirements, we are not interested in the dialog description. ... It is probably not really a requirement, it is probably just how the writer imagines the most obvious user interface design to look." [d99 p.59]
- The published reminder is "Reminder 7: Keep the GUI Out" [pub TOC].
- Adolph: "The user interface design details are not usually requirements; they are usually design choices." [Adolph p.3] TechnologyNeutral is the step-level pattern for this [Adolph p.23].

### 1.9 No if statements

- "a strong stylistic suggestion is, 'Don't write "if" statements in your scenario'." [d99 p.69]
- "Put alternative behaviors in the extensions, rather than in 'if' statements." [d99 p.117]
- Guarantees are the one place an "if" is allowed: "Sometimes these will take the form of 'if' or 'only if' statements ... 'The account was only debited if the cash was successfully dispensed.'" [d99 p.133]

### 1.10 What makes a good extension condition

- Extensions are numbered by the step that detects the condition: "The numbers in the extensions refer to the step numbers ... at which each different situation gets detected" [d3 p.16]. The guideline reads "Guideline 11: The condition says what was detected." [d3 TOC]
- "Include all that the system can detect and must handle." [d3 front, Writing Process 9]
- Pass/fail tests #26–27: "Can and must the system detect it?" and "Must the system handle it?" [d99 p.117]
- Rationalizing the list [d99 pp.73–74]:
  - "Include only failures you can detect."
  - "Include internal failures that have an effect that reaches the outside world. ... Power failure is another."
  - "Consider timeouts"
  - "Include any condition that requires the system to do something to protect an interest of a stakeholder. Exclude any condition that does not require the system to react."
  - "Will you require the system to test for the failure of this?"
- Brainstorm list items include "Inaction by the primary actor (timeouts)" and "Critical performance failures of the SuD that you must detect." [d99 p.72]
- Every extension has an end: "Each will ends back in the MSS, at a separate success exit, or in failure." [d3 front, Writing Process 10]
- Glossary definition: "Scenario extension. A scenario fragment that starts upon a particular condition in another scenario. The extension condition names the circumstances under which the different behavior occurs." [d3 p.235]
- Adolph: DetectableConditions are conditions "detectable to the system under discussion" [Adolph p.23]. "When a single event can interrupt the flow of a use case multiple times, then the writers should document those InterruptsAsExtensions." "If a given alternative begins to dominate the use case, then you should consider a PromotedAlternative, promoting that alternative to an extension use case." [Adolph p.23]

### 1.11 Technology and data variations

- "What is happening is the same, but how it is done might vary. ... Write these into the Technology and Data Variations List ..., not in the Extensions section." [d3 p.65]
- "If you find yourself putting conditions and action steps there, then you are using the section incorrectly." [d99 p.79]
- "The difference might only be in the data format and technology of the interface." [d99 p.80]
- Pass/fail test #28: "Are you sure this is not an ordinary behavioral extension" [d99 p.117]

### 1.12 What Cockburn does **not** give

- **No test separating a business rule from a glossary entry.** The outline only puts them in different chapters [d3 pp.26–27].
- **No test separating field validations (data) from business rules.** He puts "validations" at data precision level 3 [d3 front], and leaves where to file them to the team [d99 p.91].
- **Nothing on architectural decisions.** The nearest material: requirements are written black-box and white-box use cases document design [d99 p.88 section]; UI details are design choices [d99 p.59]. Chapter 4, "The technology to be used", is about technology *requirements*, not decisions.
- **No message catalog.** Exact refusal wording is UI or I/O by his outline. This is my inference.

---

## Part 2. The flow

The flow rests on one principle that is Cockburn's. Everything that is not behaviour leaves the use case and leaves a nickname behind [d3 p.27; d3 front "Only put precision level 1 into the use case text"; d99 p.89]. So the flow strips the spokes first, and whatever is left is behaviour, which goes to the hub. Inside the hub, his own pass/fail order decides: an extension is ruled out before a variation (test #28 asks whether a variation is really an extension), and a condition is ruled out before a step (no if statements).

### Step 0: split the sentence (Cockburn's method, my wording)

Rewrite the sentence until every piece has the one sentence form [d99 p.122], or is plainly not behaviour. Split at:

- each condition word ("if", "when", "unless", "once"). An "if" becomes a validating step plus an extension [d99 p.59, p.69];
- each "and" joining two actions;
- each detail past data precision level 1, meaning fields, types, ranges and spelling [d3 front];
- each number with a unit (time, rate, size);
- each reason clause ("so", "because");
- each UI movement [d99 p.59].

Each removed piece leaves a nickname or a "(see …)" in the text it came from [d99 p.89, p.168; Adolph p.4].

A timing phrase without a number ("before the next cycle", "as soon as") is **not** split off. It stays with its step [d99 p.60, Guideline 8].

Then each piece runs through the questions below, and the first yes is its home.

| # | Question (yes → home) | Cockburn's basis | Why it sits here | Whose |
|---|---|---|---|---|
| 1 | Is it something no actor outside the system could observe: how the inside is built, or why it was built that way? → **architectural decision** | requirements are black-box; white-box is for design [d99 p.88]; UI detail "is probably not really a requirement" [d99 p.59] | A design detail can take the shape of every later home (a format, a timeout, a rule). Only the black-box question separates it, so it must come first. | synthesis (Cockburn has no ADR) |
| 2 | Is it what a person sees or operates at the boundary: a screen, a control, the wording shown? → **UI** | "Keep the GUI out" [pub TOC]; "semantics, not dialog" [d99 p.59]; spoke "UI requirements" [d3 p.28] | This is the first not-behaviour spoke. It comes before I/O, because questions 2 and 3 split boundary forms by who reads them. | Cockburn's spoke; the order is mine |
| 3 | Is it the encoding of data crossing the boundary to or from another system or a file: a syntax, a protocol? → **I/O format** | outline 4b [d3 p.27]; spoke "I/O formats & protocols" [d3 p.28]; "External data formats" [d99 p.91] | It comes before data, because data says what values are valid and I/O says how they are spelled. Both appear in "is a number, written N". | Cockburn's spoke; the split from data is mine |
| 4 | Does it carry a number with a unit of time, rate or volume that bounds the system? → **performance** | outline 5c [d3 p.27]; "performance demand" [d99 p.88] | It comes before rule and data, so that a time bound is never filed as a rule or a field check. Missing a bound the system detects becomes a separate extension piece (Q9). | Cockburn's spoke; the order is mine |
| 5 | Does it give the fields of a nicknamed piece of data, or one field's type, length or valid range, on its own? → **data description** | precision levels 2–3, "Field types, lengths and validations" [d3 front; d99 pp.90–91] | It comes before glossary and rule. A check on one field is data by Cockburn's levels, and only a check that relates several facts is a rule (Q7). | Cockburn's levels; the "on its own" line is mine |
| 6 | Does it say what a word means, with no value, no actor and no occasion? → **glossary** | outline ch.2 "The terms used / Glossary"; glossary "simply do[es] not fall in the category of behavior" [d3 pp.26–27] | Questions 2–5 have already removed every value-bearing "X is Y", so what is left of the "X is Y" pieces is meaning. | Cockburn's spoke; the test is mine |
| 7 | Does it state, in general and with no actor and no occasion, what must hold or what value results: a constraint, a policy, a formula, a table of cases? → **business rule** | "Complex business rules do not fit neatly into the use case narrative" [d99 p.89]; "algebraic or tabular forms" [d99 p.89]; rules enforced through validations [d3 p.53]; "Declarative, Not Procedural" [BR Manifesto Art. 4, secondhand] | This is the last spoke. Anything with an actor or an occasion has failed it and goes to the hub. That one test replaces the "rules are not process" tie-break. | synthesis |
| 8 | Does it name what starts the use case (a request, a time, a state reached) before any step has run? → **trigger** | "what starts the use case, may be time event" [d3 p.68]; three triggers [d3 p.42] | Behaviour from here on. A trigger sits before step 1, so it is tested before anything keyed to a step. | Cockburn's |
| 9 | Does it name a condition the system detects at a step (or a range of steps, or `*`) that the system must handle by doing something other than the main path? Or is it that handling? → **extension** | test #26 "Can and must the system detect it?", #27 "Must the system handle it?" [d99 p.117]; Guideline 11 [d3 TOC]; "Don't write 'if' statements" [d99 p.69]; InterruptsAsExtensions [Adolph p.23] | Conditions must leave before steps (no ifs). This includes refusals, timeouts and internal failures that reach the outside [d99 pp.72–74]. An occasion that happens on the *typical* path is not an extension; it goes to Q11 as step timing. | Cockburn's |
| 10 | Does it say the same step is done in different ways (technology or data), with what is done unchanged? → **variation** | [d3 p.65]; test #28 "Are you sure this is not an ordinary behavioral extension" [d99 p.117] | Cockburn's own order: variation is what is left after the extension test. | Cockburn's |
| 11 | Is it an actor achieving a goal that moves the process forward (an interaction, a validation or a state change), at a level found by asking "why"? → **main success step** | one sentence form [d99 p.122]; three sorts of action [d3 p.41]; ask why [d3 p.60]; validate, not check [d99 p.59]; optional timing [d99 p.60] | This is the remainder of behaviour. Any timing phrase without a number rides along with it. | Cockburn's |
| 12 | None of the above → **signal** (see below) | | | |

A note on Q8 versus Q11 for an occasion ("when X happens"). Ask why. If the answer is the enclosing use case's goal, the occasion is step timing (Q11). It becomes the trigger of a use case of its own only when the flow it starts is complex enough to extract [d3 front, Writing Process 11; PromotedAlternative, Adolph p.23]. That is a level decision for the record keeper, not a tie-break.

### When a piece fits nowhere

It is always a signal, of one of four things:

1. **Something is missing from the sentence.** It has no subject ("leaving out the subjects of sentences", [d3 p.149]), no occasion, or an extension with no ending ("Each will end back in the MSS, at a separate success exit, or in failure" [d3 front]). The gap is reported. Nothing is filed.
2. **It is not a requirement.** The system cannot detect the condition or need not react to it ("Include only failures you can detect", "Exclude any condition that does not require the system to react" [d99 pp.73–74]). Drop it or question it.
3. **It belongs to a section Cockburn names that the list of homes lacks.** These are minimal and success guarantees, preconditions, stakeholders & interests [d3 p.68]; finite state machine behaviour and priority [d3 p.146]; and operations, security, usability, maintenance, legal and human backup [d3 p.27]. The **guarantees gap is real**: sentence 5 below hits it, and sentence 1 nearly does.
4. **A use case form does not fit the content.** This is the two-tape merge: "best described using algebraic or tabular forms" [d99 p.89]. It usually means the piece is a rule (Q7) whose statement has not yet been made declarative.

---

## Part 3. The five sentences

The paths list only the question that says yes. Every earlier question said no.

### 1. "When a checkpoint is reached, Stone checks every interlock due there, and holds the job before the next cycle if one has breached."

**Step 0** splits the sentence into these pieces:

- (a) "When a checkpoint is reached", an occasion;
- (b) "Stone checks every interlock due there", which becomes "Stone validates the interlocks due at the checkpoint" ("validate, not check");
- (c) "due there", a selection the sentence names but never defines;
- (d) "if one has breached", a condition;
- (e) "holds the job before the next cycle", the handling. "Before the next cycle" has no number, so it stays with the handling [d99 p.60].

The paths:

- (a): Q8 says no, because the job's use case is already running. Q9 says no, because every job reaches its checkpoints, so this is the typical path and not a deviation. **Q11, step timing**: "At each checkpoint, Stone validates the interlocks due there", with the repetition idiom "Steps 3–4 repeat until the job ends" [d99 p.60].
  - It is extracted as the **trigger** of its own subfunction use case only if the record keeper raises it by Writing Process 11.
- (b): **Q11, main success step** (a validation [d3 p.41]).
- (c): no home from this sentence. The step keeps the nickname "interlocks due at the checkpoint", and what makes an interlock due goes behind a link.
  - It is a **business rule** (Q7) if being due is decided from other facts.
  - It is a **data description** (Q5) if each interlock simply lists its checkpoints.
  - The sentence does not say which, so this is an open question for the record keeper.
- (d): **Q9, extension condition** keyed to step (b): "4a. An interlock due at the checkpoint has breached:". "Breached" needs a **glossary** meaning (Q6); the sentence gives none.
- (e): **Q9, extension handling**: "4a1. Stone holds the job before the next cycle starts."
  - Signal 1: no ending is given (rejoin, separate exit or failure).
  - Signal 3, nearly: "no cycle runs after a breach is detected" reads like a minimal guarantee [d3 p.68], for which the list has no home.

### 2. "If the book is reserved, then the library shall refuse the renewal with MSG-4."

**Step 0** splits it into: (a) "the book is reserved", the condition; (b) "the library refuses the renewal", the handling; (c) "with MSG-4", the exact text.

- (a): Q7 says no, because the sentence has an actor and an occasion; the declarative "a reserved book cannot be renewed" would be a rule. **Q9, extension condition** "2a. The book is reserved:", detected by the step "Library validates that the loan is renewable".
- (b): **Q9, extension handling**: "2a1. Library refuses the renewal; the use case ends in failure."
- (c): the wording a person reads. **Q2, UI** by Cockburn's spokes; in this project it is the message catalog.
  - If the wording is read by a program rather than a person, it is Q3, I/O format.
  - The list of homes has no message catalog. I take UI to stand in for it.

### 3. "A max rework is a number of zero or more, written #:max-rework N."

**Step 0** splits it into: (a) "A max rework" (the term); (b) "is a number of zero or more"; (c) "written #:max-rework N".

- (b): **Q5, data description** (precision level 3, "Field types, lengths and validations").
- (c): **Q3, I/O format** (the syntax of an input file).
- (a): **Q6, glossary**, but the sentence gives no meaning. Signal 1: the term has a type and a syntax but no definition.

### 4. "Stone shall wait up to 2 seconds for published events to reach subscribers."

**Step 0** splits it into: (a) "Stone waits for published events to reach subscribers"; (b) "up to 2 seconds".

- (a): Q1 turns on whether the subscribers are outside Stone.
  - If they are internal components, it is an **architectural decision**: the pub/sub mechanism.
  - If they are external actors, ask why "wait". The step becomes "Stone delivers outstanding events to subscribers before <occasion>" (**Q11**). Signal 1: the occasion is missing.
- (b): **Q4, performance**.
- Missing: what happens when 2 s pass with events undelivered. That would be **Q9, an extension** ("Consider timeouts" [d99 p.74]). Signal 1.

### 5. "Stone records the journal as one JSON line per entry, so a crash loses at most the last line."

**Step 0** splits it into: (a) "Stone records each entry in the journal"; (b) "as one JSON line per entry"; (c) "so…", which holds two things: a reason for (b), and a promise to stakeholders.

- (a): **Q11, main success step** (a state change on behalf of a stakeholder [d3 p.41]).
- (b): Q1 turns on who reads the journal.
  - If only Stone reads it, it is an **architectural decision**.
  - If users or tools read it, it is **Q3, I/O format**.
- (c), the reason: **Q1, architectural decision** (the consequence of the choice in (b)).
- (c), the promise "after a crash, every entry but the one being written survives": Cockburn would write a minimal guarantee [d3 p.68], or "*a. Stone crashes:" as an internal failure that reaches the outside [d99 p.74].
  - With the list as it is, it goes to **Q9, a `*a` extension** (on restart, Stone discards a partial last line).
  - Signal 3: the list has no guarantee home.

---

## Findings to carry back

1. A fixed order replaces both tie-breaks. Split first, using the timing rule from Step 0. Strip spokes from the most specific to the least. Then test trigger, extension, variation and step, in that order. The order of spokes and hub is Cockburn's; the order among the spokes is mine.
2. The mixed-timing tie-break becomes three things:
   - Step 0's split: a numeric bound goes to performance, and a non-numeric timing stays with its step [d99 p.60];
   - Q9's test that an occasion on the typical path is step timing, not an extension;
   - Q7's test that a rule has no actor and no occasion.
3. "Rules are not process" is the Business Rules Manifesto, not Cockburn (secondhand). Q7's no-actor, no-occasion test does its job.
4. The list of homes lacks Cockburn's guarantees, preconditions and stakeholders & interests [d3 p.68], and his finite-state-machine spoke [d3 p.146]. Sentences 1 and 5 hit the guarantees gap.
5. Cockburn leaves open whether field validations belong with data or with UI [d99 p.91]. Q5 settles it in favour of data, which is my choice.
