# What Cockburn means by the UI spoke

Read-only research. Nothing in the repository was changed.

## Sources and how they are cited

- [d3 p.N]: *Writing Effective Use Cases*, pre-publication draft #3, 2000-02-21 (`dl/d3.txt`). Each page has a "Page N" header at the top, checked against `d3.pdf`. The draft is **abridged**. Sections 17.4 "Use Cases to UI Design" and 19.3 "Too Many User Interface Details" appear in its table of contents only, and Reminder 7 "Keep the GUI out" has no body text ("...").
- [d99 p.N]: the 1999 draft, "Page N of 204" (`dl/d99.txt`). The "Page N of 204" line is a **footer**, checked against `d99.pdf` p.1 and p.19, so text sits on the page whose footer comes *after* it. The project knowledge base uses the same numbering (its "[d99 p.89]" for the hub figure is right).
- [TR96 p.N]: "Basic Use Case Template", TR.96.03a (`dl/tr96.txt`).
- [WEUC01 index]: the index of the published 2001 book (`dl/pearson.txt`, Pearson sample pages). Its body covers ch.3 only, so I could not read the **published ch.1 requirements outline**. A UW CSE 403 lecture summarises it (secondhand, search snippet only) with an "Other" section of "development process, business rules ..., performance demands, security and documentation, usability, portability ...". No UI chapter is listed, which matches both drafts.
- [PEUC p.N]: Adolph, Bramble, **Cockburn**, Pols, *Patterns for Effective Use Cases* (2003), ch.1 sample (ptgmedia.pearsoncmg.com/images/0201721848/samplechapter/adolphch01.pdf). Cockburn co-wrote it, so **it is not his sole voice**. I could not read the Adornments pattern itself (p.133); only ch.1's account of it was available.
- [Unify slide N]: Cockburn, "Unifying User stories, Use cases, Story maps. The talk." (2024), alistaircockburn.com/Unifying us uc sm.pdf.
- [UC2.0]: Jacobson, Spence, Bittner, *Use-Case 2.0* (2011). **It does not mention Cockburn at all**, so it reports nothing about what he meant. I cite it once, as contrast.
- alistair.cockburn.us now holds only the hexagonal-architecture paper, and web.archive.org could not be fetched. Nothing came from either.

---

## 1. The spoke itself: its name and its neighbours

- The 1999 figure calls the spoke **"GUI requirements"**. Its neighbours are Performance, "I/O formats & protocols" and Business Rules. The caption reads "Use cases form the hub of requirements. The other requirements are spokes." [d99 p.89]
- The 2000 figure renames it **"UI requirements"** and adds "Data formats". Its neighbours are Performance, "I/O formats & protocols", "Data formats" and "Business Rules" [d3 p.28].
- What the hub does for the UI, according to the d3 caption: the use cases "help the design team track certain results, particularly **the design of the user interface** and system tests" [d3 p.28].
- **The requirements outline has no UI chapter.** The nearest items are "5e. Use and usability" and "4b. What systems will this system interface with, with what requirements?" [d3 p.27]. The 1999 outline is the same ("5d. Use and usability") [d99 p.19]. So the figure names a UI spoke that the outline never gives a home.
- In the 2024 talk, a use case "Does not detail the data, UI, performance, security needs." [Unify slide 7]. A later slide is headed "Decompose data, UI, performance, security: (not in the use cases)" [Unify slide 22].

## 2. What he keeps out of use cases, and why

- **The rule.** Use cases "do not contain performance requirements, business rules, **user interface design**, data descriptions, finite state machine behavior, priority" [d3 p.146; d99 p.88]. He writes "user interface **design**" here. The figure says "UI requirements".
- **Reminder card.** "Highlight the actor's intention, not the user interface details." [d3 p.ii, Reminders]. Also: "Avoid user interface descriptions." [d99 p.12]
- **Why: "semantics, not dialog".** "A dialog description makes the requirements longer, brittle, and overconstrained." He gives four reasons. It is longer to maintain. "It is probably not really a requirement, it is probably just how the writer imagines the most obvious user interface design to look." It is "brittle". And "There will be a UI designer on the project ... The description of particular movements belongs in that design task, not in the functional requirements document." [d99 p.59]
- **Example.** "we cannot write, 'User hits the FETCH button ...'". Instead: "User has the system fetch the z data from system B. ... Just how the user initiates that action is unspecified, as it should be." [d99 p.60]
- **Named as a mistake.** "The most common mistakes in writing are leaving out the subjects of sentences, making assumptions about the user interface design, and using goal levels that are too low." [d3 p.149]. Use cases that run 10 to 20 steps "include user interface details that they shouldn't" [d99 p.127]. Pass/fail test 23 asks "Are you sure the step does not describe the user interface design of the system?" [d3, pass/fail card after p.247]. The 1999 version adds "(It might, if that is the purpose of the use case)." [d99 p.117]
- **Worked fix.** "Getting the GUI out": the "after" version contains "the same basic information, but without constraining the user interface" [d99 p.143]. His method was to imagine "a completely different design ... the user would only click on a picture ... I was then able to capture the intent and remove UI dependency." [d99 p.148]
- **Endorsed by others.** "There is strong consensus not to describe the user interface in the use cases." He points to Constantine and Lockwood here [d99 p.137]. Their "essential use cases" capture "the semantics of the interface" [d99 p.60]. A correspondent he prints finds their essential form "a little too abstract" and prefers his "goal oriented and user intention form ... void any user interface speak" (a letter to Cockburn, so **secondhand**) [d99 p.197].
- **Co-authored restatement.** "references to mouse clicks, list boxes, and window design ... The user interface design details are not usually requirements; they are usually design choices. Those design choices are made later, after the use cases have been written and reviewed." [PEUC p.3]. "This is the single most critical mistake to avoid." [PEUC p.4]

## 3. Requirement or design? Where screens, layouts and style guides go

His position is that **UI design follows from the use cases and satisfies them**. The spoke's label says "requirements", but he describes what goes in it as design, and he keeps the two in one place.

- **UI design comes after the use cases.** "you have on staff someone with the assignment ... to invent pleasant-to-use user interfaces. They will read the use cases and invent a presentation that preserves the steps of the use case while minimizing the effort required of the user. **Their UI design will satisfy the requirements given by the use cases.**" [d99 p.100, "Use cases to UI"]
- The order of work: "We document the system's functional requirements (mostly free of user interface design)" [d99 p.87]. Then "We invent a user interface and internal system design to meet the functional requirements, sometimes we co-invent both" [d99 p.87]. "In rare cases, we document the user interface ... with use cases" [d99 p.88].
- **Screens go in UI design, and the use case links to them.** "It is therefore, not the place of the use case to describe the UI design. It is, however, very often beneficial to paste a snapshot of the designed GUI into the use case, at the bottom ... Also beneficial, is to create what looks like a finite state machine, showing the screen flow, how the different screens link to each other." [d99 p.100]. The sample template carries a "UI Links:" field next to "Business Rules:" and "Data descriptions:" [d99 p.164–165].
- **Sketches made by usage experts are not requirements.** Forms that writers draw while pretending to type into a screen: "Pay attention that these forms are not interpreted as requirements, but rather as indications of how the usage experts view their task." [d99 p.100]. The co-authored patterns book differs slightly. It attaches a form as an Adornment: "User provides the information on form XYZ (see attachment)." [PEUC p.4]
- **UI requirements and UI design share one document.** Some teams "put UI data details directly into the **user interface requirements and design document**." [d99 p.91]. Reviews treat UI design as a separate artifact: a technical reviewer checks the use case has enough detail "(excluding the data descriptions and UI design)", and "UI designers" sit in the group review [d99 p.185].
- **What feeds UI design.** User characteristics, for example "able to use a touch-screen display, but not expected to operate a GUI with subtlety" and "May want to customize UI." [d99 p.32]. "This information will inform the user interface design." [d99 p.131]
- **Screen layout as a field report (secondhand, Kraus 1996, reprinted by Cockburn).** Use cases "describe how the system is used, not how the physical screens look", and the sessions "were kept separate from physical screen layout discussions" [d99 p.186].
- **Precision.** The published index has "Precision ... user interface (UI) design, 178" and "User interface (UI) design from use cases, 177–178" [WEUC01 index]. The text of those pages was not available to me.
- **Style guides and CSS: Cockburn says nothing.** I found no mention of a style guide, visual style or control appearance in any source. Placing them is an inference: they are UI design, at the far end of "how the screens look", and they trace to no single step.
- **Contrast, not Cockburn.** Use-Case 2.0 has UI designers using "use-case realizations (in the form of storyboards) to explore the impact of the use cases on the user interface" [UC2.0, "use-case realizations"]. It is the same direction (UI design is derived from the use cases), but it is Jacobson's framing.

## 4. Messages and error texts: UI or I/O formats?

- **Cockburn never says where the exact text of a message goes.** In a step a message stays an intent, for example "The system notifies the Student and the use case ends." [Unify slide 20, sample use case].
- What he does say about the edges:
  - Machine interfaces belong to secondary actors and protocols: "We collect secondary actors to identify the external interfaces the system will use, and **the protocol that crosses that interface**." [d99 p.29]. For such interfaces, "a command-response protocol is documented in text, instead" of use cases [d99 p.36].
  - The template names only the channel: "Channel to primary actor: <e.g. interactive, static files, database>" and "Channel to Secondary Actors: <e.g. interactive, static, file, database, timeout>" [TR96 p.2].
  - "I/O data formats are not part of the use case, but the use case names the need for the data, and so we can hyperlink from the use case to the data description" [d99 p.89].
- **Inference (not his words).** A text shown to a **person** is part of how the system presents itself, so it is UI. A message sent to **another system** crosses an interface under a protocol, so it is "I/O formats & protocols". The same refusal can have both: its wording for a person (UI) and its code or structure for a machine (I/O format).

## 5. The edges between UI, I/O formats and data descriptions

- **Data descriptions hold what the information is.** There are three levels: "Information nicknames", "Field lists" and "Field details & checks" [d99 p.89–90; d3 p.ii]. The third level is "field types, field lengths, and field checks" [d99 p.91]. "The program designer, and the user interface designer, need to know what exactly is meant by address" [d99 p.90]. So both consume the data description.
- **The data-to-UI edge is where clustering becomes layout.** Steps that name "name, address and phone number" together are "useful information for the user interface designer ... The UI designer may design a sub-screen, or field cluster" [d99 p.90–91]. The data description records that the items travel together. The UI decides the sub-screen.
- **He tolerates overlap.** Field details live in "Data requirements", "External data formats", "Field definitions" or "the user interface requirements and design document", whichever the team chooses [d99 p.91]. "Whatever you decide ... The use case should link to that expansion." [d99 p.91]
- **I/O formats & protocols hold how information crosses to other systems.** That means formats and protocols at external interfaces [d99 p.29, p.36, p.89], under outline item "4b. What systems will this system interface with" [d3 p.27].
- Summary of the edges, as I read them:
  - data description: what a datum is and what is valid;
  - I/O format: how it is encoded across a machine interface;
  - UI: how it is shown to and taken from a person.

## 6. Proposed definition of the UI spoke (in Cockburn's terms)

> **UI requirements and design**: how the system presents itself to a human actor and takes their input over an interactive channel. This covers the screens or views and their layout, the flow between them, the controls and how they look and behave, the wording shown to the person, and the style rules that apply across them. Each is linked to the use case steps it presents. Use cases name the intent ("System notifies the Student"), and the UI spoke says how the person sees and does it.
>
> It does **not** hold:
> - what the system does or when (use cases and features);
> - what a datum is, its fields, types, lengths and checks (data descriptions);
> - how information is encoded for another system: files, APIs, events, protocols (I/O formats & protocols);
> - business rules;
> - performance.

This follows Cockburn in four ways:
- It keeps his 2000 label "UI requirements". His 1999 label "GUI requirements" was explicitly graphical, so the spoke is GUI-capable by origin.
- It holds design as well as requirement, as his "user interface requirements and design document" does [d99 p.91]. Its content is invented to "satisfy the requirements given by the use cases" [d99 p.100].
- It treats screen snapshots and screen flow as links from the use case [d99 p.100, p.165].
- It holds style rules. That is my extension: Cockburn is silent on style.

**Test:** a requirement belongs in the UI spoke if a different presentation of the same use case steps to a person, such as another screen design or a terminal instead of a browser, would change it while the use cases, the data descriptions and every machine interface stay the same.

For this project's draft: "the exact text the system shows a person" is one part of this spoke (wording shown). Cockburn's spoke is wider: it covers screens, layout, flow and, from 1999, explicitly the GUI.

## 7. The four cases

1. **The exact text of a CLI refusal message belongs in the UI spoke.** It is wording a person reads on an interactive channel. Another presentation, such as a web toast, would reword it while the use case ("the system refuses ...") and the data stay put. Where the refusal also carries a machine-readable code or exit status, that part is an I/O format (inference, §4). The project's message catalog would then be a part of the UI spoke for wording; how the two relate is for the record keeper to decide.
2. **The console's layout of a running job's totals belongs in the UI spoke.** Layout is presentation: compare "physical screen layout" [d99 p.186] and "sub-screen, or field cluster" [d99 p.91]. Two other pieces sit elsewhere. Which totals exist, and what each means, belongs in data descriptions. That the person is shown progress belongs in a use case step.
3. **A future web app's "Release" button style belongs in the UI spoke, as UI design.** It is how a control looks, and it is decided after and against the use cases [d99 p.100; PEUC p.3]. Cockburn has no word on style guides, so placing it is an inference. Whether a style rule counts as a requirement is for the record keeper to decide: the co-authored book calls such details "not usually requirements; they are usually design choices" [PEUC p.3].
4. **A JSON event published on a bus does not belong in the UI spoke. It belongs in I/O formats & protocols.** The event goes to another system across an interface under a protocol [d99 p.29, p.36]. Nothing about it changes if the human presentation changes, so it fails the test. The meaning and validity of its fields belong in data descriptions [d99 p.89–91].
