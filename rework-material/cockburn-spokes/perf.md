# What Cockburn's performance spoke covers

## Sources and citation keys

- [d3 p.N]: *Writing Effective Use Cases*, pre-publication draft #3 (2000.02.21), `dl/d3.txt`. Page numbers come from the "Page N - ..." running headers and the page-number footers, which were checked against each other.
- [d99 p.N]: the 1999 draft, `dl/d99.txt`. "Page N of 204" is a footer, so text after "Page 19 of 204" is on p.20. This matches the `[pN]` tags in `d99.p.txt`.
- [TR96 p.N]: Cockburn, "Basic Use Case Template", HaT TR.96.03a v2 (1998-10-26), `dl/tr96.txt`. Page numbers come from its "Page -N-" footers. This source was not on the list I was given. It is Cockburn's own template, the one the knowledge base already cites, and it is the only source of mine that has the field "Performance Target".
- [PEUC p.N]: Adolph, Bramble, Cockburn, Pols, *Patterns for Effective Use Cases* (2002), ch.1. This is the publisher's sample chapter (ptgmedia.pearsoncmg.com/images/0201721848/samplechapter/adolphch01.pdf), which I fetched and converted to text. Cockburn is a co-author, so this source is **not purely his own words**.
- [KB]: `docs/knowledge-base/cockburn-use-cases.org`. It already holds the hub-and-spoke quotes. Nothing below contradicts it.

What I could not get:
- **The text of the Adornments pattern itself (PEUC p.133/147).** The O'Reilly page returned 403. I have only ch.1's summaries of it.
- **The published 2001 book's ch.1 outline.** The Pearson sample PDF had no extractable outline. The outline below is draft #3's. One course deck reproduces the published book's ch.5 as "Other Requirements" starting with "5a Development process", and that much agrees with draft #3. This is secondhand.

## 1. What Cockburn says about performance

### 1a. The requirements outline: a bare heading with no definition

The outline lists "5c. Performance" under "Chapter 5. Other various requirements", between "5b. Business rules" and "5d. Operations, security, documentation" [d3 p.27]. It gives no sub-questions and no definition. Other items do get questions: 5a has Q1–Q6, and Chapter 6 has its own. The outline is cut down from the Robertsons' template: "I adapted it from the template that Suzanne Robertson and the Atlantic Systems Guild published ... I cut it down to the following form" [d3 p.26].

Secondhand, from my own knowledge, not fetched: the Volere template's Performance Requirements section covers speed, precision, reliability and **capacity**, including volumes. Cockburn kept the heading and dropped that breakdown, so the outline alone does not say how broad he meant it to be.

The paragraph after the outline: "Business rules, glossary, performance targets, process requirements, and many other things simply do not fall in the category of behavior. They need their own chapters" [d3 p.27; same wording at d99 p.20].

### 1b. The template field: a per-use-case duration

- "Performance Target: <the amount of time this use case should take>" and "Frequency: <how often it is expected to happen>" [TR96 p.2]. Both sit under RELATED INFORMATION, which TR96 marks "(optional)" [TR96 p.2].
- Worked example, "Buy Goods": "Performance Target: 5 minutes for order, 45 days until paid" / "Frequency: 200/day" [TR96 p.4].
- When to fill it in: "When you are ready to work on your estimations, fill in: Performance Target" [TR96 p.8]. Frequency goes in on the first pass, with Priority [TR96 p.8].
- Later drafts rename the field "Response time":
  - "Priority Release Due Response time Rate of use / Top Rel. 1.0 5 minutes for order, 45 days until paid 200/day" [d99 p.171].
  - "Response time - various / Freq of use - 3/day" [d3 p.23; d99 p.24].
- A real insurance sample, written by a contributor rather than Cockburn (so secondhand), has "Frequency of occurrence: Every claim is evaluated, this can happen several times a day" [d99 p.163]. The template in that sample set has a bare "Frequency of occurrence:" field [d99 p.192].
- Draft #3's own template reduces all of this to "Related Information <whatever your project needs for additional information>" [d3 p.68–69].

### 1c. Performance is always keyed to a use case

- "the names of use cases provide a terrific framework on which to hang many other project details, such as priority, teaming, release dates, status, performance requirements and interface channels" [d99 p.20].
- "Use case priority, expected frequency of occurrence, performance demand, delivery date ... can be placed at the end of the use case" [d99 p.88].
- In the spreadsheet with one row per use case, "With the use case name in the leftmost column", one column is "performance requirement" [d99 p.88–89].
- The planning table says "you can put other sorts of information in other, similar, tables: performance requirement, external interfaces used" [d99 p.137].
- The hub figure: "Use cases connect many other requirements details" [d3 p.28]; "Use cases form the hub of requirements. The other requirements are spokes" [d99 p.89].

### 1d. Performance is kept out of the step text

- "They do not contain performance requirements, business rules, user interface design, data descriptions, finite state machine behavior, priority" [d3 p.146].
- "remove performance requirements, data formats, and ideas for the user interface from the use case text, and document them separately as Adornments" [PEUC p.22, co-authored].
- "Performance requirements, complex business rules, data structures, and product line descriptions are all valuable, but better captured with other requirements tools such as tables, formulas, or state machines—or placed in another section of the requirements document" [PEUC p.4, co-authored].

### 1e. Timeouts appear as behaviour, not as performance

- One of the failures to brainstorm is "Inaction by the primary actor (timeouts)" [d99 p.72].
- "Consider timeouts, in particular. What happens if the primary actor walks away, or the secondary actor never replies?" [d99 p.74].
- TR96 lists "timeout" as a kind of "Channel to Secondary Actors: <e.g. interactive, static, file, database, timeout>" [TR96 p.2].
- The sample "UC CC1: Serialize access to a resource" and the use cases after it put an internal waiting timeout and holding timeout into the use case. They appear as behaviour, "A Process may specify the maximum amount of time which it is willing to wait for access ... the Process is notified of the error" [d99 p.181], and as an extension, "2a Waiting Timer expires: 2a1. Signal Service Client that requested access could not be granted" [d99 p.184]. Who sets the value is a variation: "The Lock waiting timeout can be specified by • The Service Client • A Resource Locking Policy • A global default value" [d99 p.184].
  - **Secondhand as to authorship:** "I had nothing at all to do with the writing of these use cases ... I have left their text intact" [d99 p.180–181]. Cockburn published it as a good sample but did not write it.

### 1f. Where things the actor never sees go

Cockburn never discusses an internal queue length or an internal timeout as a performance requirement. What follows is the nearest he comes:

- Black box: "Internal actors are carefully not mentioned. This makes good sense when we use the use cases to name requirements for a system that has not yet been designed" [d3 p.55].
- Design is documented as design, with white-box use cases. One of the two common uses is "Using the use case form to document the design of a system" [d99 p.88].
- Design choices are not requirements: "The user interface design details are not usually requirements; they are usually design choices" [PEUC p.3, co-authored]. That is said of the UI, not of performance.
- Technology constraints have their own chapter: "4a. What technology requirements are there for this system?" [d3 p.27].
- In his interview notes: "non-functional requirements? AA: need to deal with them also, separately" [d99 p.198].

## 2. Answers

**Is the spoke limited to what the actor experiences?** Nearly, but the anchor is the use case and not "experience". Every performance item Cockburn gives is a measure of **a use case as a whole**: "the amount of time this use case should take" and "how often it is expected to happen" [TR96 p.2], hung on the use case name [d99 p.20, p.88–89].

That is broader than what the user sees on screen, in two ways:
- "45 days until paid" [TR96 p.4] is a business-process duration of the goal.
- Frequency ("200/day") is a load the system must carry. The user does not experience it.

It is also narrower than "any duration, rate or capacity". Each measure belongs to the delivery of a goal, not to a part of the system.

**Does it cover internal capacities, such as a queue length or an internal timeout?** Nothing he wrote puts one there. This is an argument from silence, plus his habit of keying performance to use cases. Where timeouts do appear, they are behaviour: extension conditions [d99 p.72, p.74] and, in the sample he published, steps, extensions and variations of a use case [d99 p.181–184]. They are not the Performance Target.

**Where does he put the ones the user never sees?** He does not say directly. His framework points to two places:
- **Behaviour (the use case or its extensions)**, where the system has to react when the limit is hit. Example: "Waiting Timer expires: Signal ...".
- **Design**, where no stakeholder requires the number. The use cases are black-box requirements "for a system that has not yet been designed" [d3 p.55], and design is documented separately, for example as white-box use cases [d99 p.88].

Where a technology limit is imposed from outside, ch.4 "The technology to be used" is the outline's slot for it [d3 p.27]. I found no passage that calls these "architecture" or "constraints".

## 3. The three Stone cases

1. **A device call broken by an interruption has five seconds to end.** This is an extension: the condition is the interruption, and the handling is that the call ends. The five seconds is the timeout inside that handling. It is the Resource Lock pattern ("Waiting Timer expires: ..."), so it is not the use case's Performance Target.
   - It would belong to the spoke only as the time the use case takes to deliver its goal to the primary actor.
   - One exception: if the five seconds is how long the interrupting actor waits to get control back, it is a response time the actor sees, and it could be written as a Performance Target for that use case. Whether it is depends on Stone's records, which I did not read.
2. **At the end of a release, Stone waits up to two seconds for published events to reach subscribers.** This is an internal bound on a flush. Cockburn would ask the extension question: "What happens if the secondary actor never replies?" [d99 p.74]. So it is behaviour (what the release does when two seconds pass) with a design parameter. It is not the performance spoke. The subscriber never sees the two seconds.
3. **A subscriber is offered no more events while 1024 wait for it.** This is an internal capacity. The system stops offering events, which is behaviour with a threshold. The value 1024 is a design or technology choice unless a stakeholder demands it. It is not the performance spoke by any measure Cockburn gives. Our draft test ("a capacity, with a measure") would wrongly admit it.

## 4. Verdict

**The record keeper's reading holds in part.**

- **Where it holds:** it is right that Cockburn's performance spoke is not every duration, rate or capacity with a measure. Our draft test is too broad, and it would admit all three Stone cases.
- **Where it misses, in two ways:**
  - Cockburn's anchor is **the use case**, meaning the time to deliver its goal. That reaches past what the user experiences on screen ("45 days until paid").
  - He includes **frequency of occurrence**, a load figure the user never experiences.

Internal timeouts and capacities are not performance in his terms. They are extension behaviour, with their values left to design or technology. That last step is my inference: he never names the case explicitly.

**Proposed test for the performance spoke, in Cockburn's terms:**

> A performance requirement gives, for one use case, a measured target for how long that use case may take to deliver its goal or how often it is expected to occur.

This is Performance Target ("the amount of time this use case should take") plus Frequency ("how often it is expected to happen") [TR96 p.2].
