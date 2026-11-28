# Example Mapping: what Wynne (and Cucumber) prescribe

Researched 2026-11-25. Each claim has a source. Quotes are exact unless marked.
**[secondary]** marks material that is not by Wynne or Cucumber/SmartBear people, or is a publisher's summary rather than the authors' text.

## Sources

| Key | Source | Kind |
|---|---|---|
| W15 | Matt Wynne, "Introducing Example Mapping", Cucumber blog, 8 Dec 2015. https://cucumber.io/blog/bdd/example-mapping-introduction/ | primary, the canonical text |
| W14a | Matt Wynne, "Example Mapping" slides, 5 Dec 2014 (10 slides). https://speakerdeck.com/mattwynne/example-mapping | primary |
| W14b | Matt Wynne, "Rules vs Examples (BDDX London 2014)" slides, 5 Dec 2014. https://speakerdeck.com/mattwynne/rules-vs-examples-bddx-london-2014 | primary |
| CS | Cucumber School, "BDD Overview" video script, author Matt Wynne, ch. 2 "Example Mapping" (last updated 2022-11-24). https://cucumber-school.github.io/scripts/bdd-overview/index.html | primary |
| CD-EM | Cucumber docs, "Example Mapping". https://cucumber.io/docs/bdd/example-mapping/ | primary (Cucumber) |
| CD-EX | Cucumber docs, "Examples". https://cucumber.io/docs/bdd/examples/ | primary (Cucumber) |
| CD-GR | Cucumber docs, "Gherkin Reference". https://cucumber.io/docs/gherkin/reference/ | primary (Cucumber) |
| CD-BG | Cucumber docs, "Writing better Gherkin". https://cucumber.io/docs/bdd/better-gherkin/ | primary (Cucumber) |
| CD-WDW | Cucumber docs, "Who does what?". https://cucumber.io/docs/bdd/who-does-what/ | primary (Cucumber) |
| CD-BDD | Cucumber docs, "Behaviour-Driven Development". https://cucumber.io/docs/bdd/ | primary (Cucumber) |
| CD-DW | Cucumber docs, "Discovery workshop". https://cucumber.io/docs/bdd/discovery-workshop/ | primary (Cucumber) |
| ST | Steve Tooke, "Your first Example Mapping session", Cucumber blog, 23 May 2018. https://cucumber.io/blog/bdd/your-first-example-mapping-session/ | primary (Cucumber team) |
| SR-RULE | Seb Rose, "Gherkin Rules", Cucumber blog, 15 Mar 2021. https://cucumber.io/blog/bdd/gherkin-rules/ | primary (BDD Books co-author) |
| SR-BRIEF | Seb Rose, "Keep your scenarios BRIEF", Cucumber blog, 5 Sep 2019 (excerpt of the *Formulation* book). https://cucumber.io/blog/bdd/keep-your-scenarios-brief/ | primary |
| SR-FORM | Seb Rose, "Webinar: Introduction to Formulation", Cucumber blog, 22 Sep 2021. https://cucumber.io/blog/bdd/introduction-to-formulation/ | primary |
| CR-RULE | cucumber-ruby `features/docs/gherkin/rule.feature`. https://github.com/cucumber/cucumber-ruby/blob/main/features/docs/gherkin/rule.feature | primary (Cucumber code) |
| DISC | Nagy & Rose, *The BDD Books – Discovery* (Leanpub 2018; withdrawn, content moved into *Effective Behavior-Driven Development*, Manning). TOC, figure captions and Manning's chapter summary/FAQ at https://www.manning.com/preview/effective-behavior-driven-development/chapter-2 and .../chapter-3 | **[secondary]**: the book text is paywalled; no page numbers could be verified |

Not reachable: the Discovery book text (Leanpub sample 404, Manning livebook paywalled); Gáspár Nagy's Medium post "Example Mapping: 5 tips to avoid forgotten requirements" (HTTP 403); the Example Mapping webinar video (Aslak Hellesøy, 2018) was not watched.

---

## 1. The cards

> "Example Mapping uses a pack of 4-coloured index cards and some pens to capture these different types of information as the conversation unfolds." (W15)

| Colour | Holds | Placement | Quote (W15) |
|---|---|---|---|
| Yellow | the story | top of the table | "We start by writing the story under discussion on a yellow card and placing it at the top of the table." |
| Blue | rules / acceptance criteria | in a row under the story | "Next we write each of the acceptance criteria, or rules that we already know, on a blue card and placing those across the table beneath the yellow story card." |
| Green | examples | in a column under their rule | "For each rule, we may need one or more examples to illustrate it. We write those on a green card and place them under the relevant rule." |
| Red | questions (and assumptions) | off to the side (W15 diagram) | "As we discuss these examples, we may uncover questions that nobody in the room can answer. We capture those on a red card and move on with the conversation." |

- W15's map diagram: Story on top; Rule cards in a row; Example cards stacked under rules, each labelled "Example / The one where…"; Question cards in a separate pile to the right.
- Yellow cards also hold *new* stories. W15 lists "new user stories we discovered or sliced and deferred out of scope." ST: "If the conversation is drifting out of scope — take note of a new story on a yellow card."
- Red cards hold assumptions too. W15: "questions about scenarios where nobody in the conversations knows what the right outcome is. Or assumptions we're making in order to progress." CS: "Questions or Assumptions that the group of people in the conversation need to deal with soon, but cannot resolve during the immediate conversation".
- Colour rationale (CS): green "because when we turn them into tests we want them to go green and pass!"; blue "because they're fixed, or frozen, like blue ice"; red "because it indicates danger!"; yellow "mostly because that was the last colour left over in the pack!"
- Layout meaning (SR-RULE): "the team will need to deliver code that implements each of the rules, laid out horizontally underneath the story. To dispel any ambiguity, each rule is illustrated by examples, laid out vertically beneath it."
- Stop condition (W15): "We keep going until the group is satisfied that the scope of the story is clear, or we run out of time."

## 2. Rules

What a rule is:
- W15: "rules that summarise a bunch of examples, or express other agreed constraints about the scope of the story."
- W15 treats rule and acceptance criterion as the same thing: "each of the acceptance criteria, or rules that we already know".
- CS: "Business Rules, that must be satisified for the story to be implemented correctly".
- CD-DW: "rules (a summary of constraints/acceptance criteria the team has agreed upon)".
- CS separates a *behaviour rule* from a *scope rule*. On "we can assume the user can already purchase credits": "This isn't a behaviour rule - it's a rule about the scope of the story. It's still useful to write it down since we've agreed on it. But it won't need any examples. We could also have chosen to use a red card her to write down our assumption."
- CD-GR: "The purpose of the Rule keyword is to represent one business rule that should be implemented."
- SR-RULE: "Without its examples, a rule may be ambiguous. Without a rule, an example lacks context. Together they fully specify an expected behaviour of the product".
- CS: "it's the rules that will go into the code. If you understand the rules, you'll be able to build an elegant solution."

Wording. No source found gives an explicit wording rule from Wynne: no "one sentence" requirement and no template. His rule cards are all short declarative statements of one constraint:
- W14a slide 6: "Any item can be returned within 14 days as long as the customer has a receipt." Slide 9's finished map splits it into two rule cards: "Customer must have receipt" and "14 day limit".
- W14b slide 5, password rules: "It must have an @ in it", "It must not be the name of a fruit".
- SR-RULE: "Members pay reservation of $1 per item", "Maximum of 2 active reservations per member".
- CD-GR: "Rule: Users are notified about overdue tasks on first use of the day".

Scope, one rule per card, and splitting:
- One rule per blue card is implied by "write each of the acceptance criteria, or rules … on a blue card" (W15).
- W15: "A rule with many examples might be over-complex. Are there multiple rules at play that need to be teased apart?"
- CS: "Each time you come up with an example, try to understand what the underlying rule or rules are. If you discover an example that doesn't fit your rules, you'll need to reconsider your rules."
- CS worked case: the edge case "buyer" leads to "They've discovered a new rule! They write that up on the rule card, and place the example card underneath it."
- Obvious rules need no examples. W15: "You'll find that some rules are so obvious you don't need examples at all. It's clear from the conversation that everyone understands the rule. Great! You can all move on with your lives without forcing yourselves to grind out examples like BDD-brainwashed automatons."
- W15: "It's important to clearly understand the distinction between rules and examples before you can make use of Example Mapping." W14b slides 12–13: "We need rules and examples", "Use examples to illustrate the rules".
- **[secondary]** DISC ch. 3 (Manning FAQ): "A rule is a general statement of expected behavior, while an example is a detailed, concrete situation that clarifies that rule." Section 3.6 is titled "My example illustrates multiple rules!".

## 3. Examples

### 3a. How an example is written on the card

W15, section "Friends episodes":
> "So instead of going for full-blown formal Gherkin scenarios, just try to capture a list of rough examples, using the friends episode naming convention."
> - The one where the customer forgot his receipt
> - The one where the product is damaged
> - The one where the product was bought 15 days ago

W14a slide 7: "The one where… Example …the customer forgot his receipt." Slide 8 phrases the question card as "What if…. Question …the customer forgot his receipt."

More concrete, still not Given/When/Then (W15):
> "Sometimes, when uncertainty lurks, you'll instinctively want to be more concrete than this. You still don't need to resort to the rigid structure of Given When Then just yet"

The photo under that sentence (W15, image "no-gherkin") is a green card in Wynne's hand:
```
• PRODUCT BOUGHT AT 12:00 ON 1ST MAY
• CUSTOMER RETURNED AT 1PM ON 15TH MAY
=> REFUND OK
```
That is: concrete context as bullet facts with exact times and dates, then an arrow to the outcome. No keywords. W14b slide 6 uses the same form: `"@pple" => valid`, `"apple" => invalid`, `"tom@to" => valid`. In CS the example is said as one concrete sentence: "I start with 10 credits, I shout buy my muffins and then I want to buy some socks, then I have zero credits."

An example has an outcome; without one it is a question:
> "When the outcome (Then) is unclear, you don't have an example, you have a question." (W15)

Against Gherkin in the session:
- W15: "Many teams assume that the three amigos should write acceptance tests (e.g. Cucumber scenarios) during this session, sitting around a projector while someone types formal gherkin scenarios into an IDE. There are occasions when this is valuable, but generally I think it's a bad idea. It can actually be distracting from the true purpose of the conversation."
- W15: "expressing examples in that way requires a different mode of thinking from deciding which examples are in scope, and clarifying the underlying rules."
- ST tip 5: "Don't use Gherkin for the examples. Try drawing simple pictures or a simple notation that works well for your stories. We want the session to focus on discovery, moving to a formal language too early can stifle the flow of ideas."
- CS: "Trying to write Gherkin slows the conversation down, which means you might miss the bigger picture." and "It's usually an unneccesary level of detail to go into when you're trying to discover unknown unknowns."

### 3b. How many, and what makes one good

- Count. W15: "For each rule, we may need one or more examples to illustrate it." Zero is fine for an obvious rule (W15, §2); many is a smell (W15, §2). CD-GR: "A Rule should contain one or more scenarios that illustrate the particular rule."
- Concrete. CD-EX: "Good BDD examples are concrete rather than abstract. They mention names of people and places, exact dates and amounts, and anything that is relevant to the problem domain of the software."
- No technology. CD-EX: "Good examples don't mention technical details." and "Try hard to come up with examples that don't make any assumptions about technology. Imagine it's 1922, when there were no computers."
- One rule. SR-RULE: "Each example in an example map illustrates one (and only one) rule." SR-BRIEF "Focused": "Most scenarios should be focused on illustrating a single rule. It's easier to achieve this if you derive your scenarios from concrete examples captured during an Example Mapping session."
- Real data. SR-BRIEF, citing Discovery: "examples should use concrete, real data. This helps expose boundary conditions and underlying assumptions early in the development process."
- Essential only. SR-BRIEF: "The purpose of a scenario is to illustrate how a rule should behave. Any parts of a scenario that don't directly contribute to this purpose are incidental and should be removed." Anti-pattern: "a rule that depends on the date should not be illustrated using date & time, unless the rule's behaviour may be affected by the time".
- **[secondary]** DISC ch. 3, as summarised by Manning:
  - "All examples have three parts: context, action, and outcome."
  - "Each example should focus on illustrating a single rule."
  - "typical stories may have 3–5 rules, with each rule illustrated by about 2–4 examples".
  - Stop "when additional examples no longer teach you anything new about the desired behavior or when they start to explore concerns the product owner is not interested in".
  - The purpose is "to reach a shared understanding of the work that needs to be done, not to provide exhaustive testing."

### 3c. Counter-examples and edge cases

Wynne's 2015 post does not use the word "counter-example". What the sources show:
- Negative examples sit beside positive ones under one rule. W14b: `"apple" => invalid` next to `"@pple" => valid`. CD-GR puts "First use of the day" (notified) and "Already used today" (not notified) under one Rule.
- Edge cases are how rules get found. CS: Tammy's "How about the one where you shout a word that contains buy, like buyer" yields a new rule. "If you discover an example that doesn't fit your rules, you'll need to reconsider your rules." (CS)
- An edge case with no agreed outcome becomes a red card. CS: "What if they run out of credit? … Paula looks puzzled. 'I don't know' … Darren takes a red card and writes this up as a question."
- Testers bring the edge cases. CD-WDW: "The tester - This person will be generating lots of Scenarios, and lots of edge cases." CD-DW: "your tester will address any edge cases that could arise."
- **[secondary]** DISC ch. 2 has a figure captioned "A counter example and a question". Its summary says the team "test the rule with more examples, uncover edge cases, and record unresolved issues on red cards", and advises to "start with the main flow before corner cases". Ch. 3 has figures titled "Positive example of the order state rule".

## 4. Questions

- Purpose (W15, "Known unknowns"): "Instead of letting everyone share their opinion about what they think the outcome should be, simply capture the question and move on. Congratulations! You've just turned an unknown unknown into a known unknown. That's great progress."
- Why talk goes round in circles (W15): "it's because you don't have enough information. Probably someone is missing from the conversation, or maybe you need to do some user research, or a spike."
- W15's red-card photo reads "CUSTOMER FORGOT RECEIPT …?". That is the same situation as the example "The one where the customer forgot his receipt", with its outcome unknown.
- What happens to them:
  - They are resolved outside the session. W15: "let the product person go off and do some homework before you put story back into another example mapping session at a later date." ST: "If you get 'no' at the end try to schedule another session once the questions and concerns have been answered".
  - The group decides readiness. W15: "Even if there are some questions remaining, you might think they're minor enough that you can resolve them as you go. Let the group decide."
  - CS: "It would probably be irresponsible to start coding until at least some of those questions have been resolved."
  - They are not formulated. SR-RULE: "Question cards should not be reflected in a feature file, because they should be answered before the example map is formulated as scenarios. The answers to the question cards may well have caused the creation of rules and/or examples which need to be documented in the feature file, but the questions themselves are transient."

## 5. From the map to Gherkin

What carries over (SR-RULE):
> "Of the four card types used in example mapping, only two of them should be captured in feature files – the rules and the examples."
> "The story card should not be reflected in a feature file, because a user story is a transient artefact of prioritisation and planning."
> "Each scenario in a feature file represents a single example card from the example map."

The `Rule:` keyword:
- CD-GR: "The (optional) Rule keyword has been part of Gherkin since v6. The purpose of the Rule keyword is to represent one business rule that should be implemented. It provides additional information for a feature. A Rule is used to group together several scenarios that belong to this business rule. A Rule should contain one or more scenarios that illustrate the particular rule."
- CR-RULE: "After running an example mapping session, you end up with four kind of cards: features, rules, examples and questions. Since Gherkin 6, this is easily translated in your feature files."
- SR-RULE: before Gherkin 6, rules were listed in the Feature description or in comments. "With the creation of a Rule keyword in 2018 the relationship between rule and scenario became a first-class concern of Gherkin." Rule-level tags, inherited by the rule's scenarios, were merged in March 2021.
- CD-GR: "Background is also supported at the Rule level".
- Example (SR-RULE):
  ```gherkin
  Feature: Library changes

    Rule: Members pay reservation of $1 per item

      Scenario: Reserving a single book
        Given Andrew is a member
        When he reserves one book
        Then he is charged $1.00
  ```

`Example:` and its steps (CD-GR):
- "This is a concrete example that illustrates a business rule. It consists of a list of steps. The keyword Scenario is a synonym of the keyword Example."
- "we recommend 3-5 steps per example. Having too many steps will cause the example to lose its expressive power as a specification and documentation."
- Given: "the initial context of the system - the scene of the scenario. It is typically something that happened in the past." Also: "Avoid talking about user interaction in Given's."
- When: "an event, or an action".
- Then: "An outcome should be on an observable output … and not a behaviour deeply buried inside the system (like a record in a database)."
- "Imagine it's 1922 … Implementation details should be hidden in the step definitions."

Declarative, not imperative (CD-BG):
- "Your scenarios should describe the intended behaviour of the system, not the implementation. In other words, it should describe what, not how."
- "a good question to ask yourself when writing a feature clause is: 'Will this wording need to change if the implementation does?'" If yes, "you should rework it avoiding implementation specific details."
- "Declarative style describes the behaviour of the application, rather than the implementation details." Contrast: `When "Bob" logs in` against visiting `/login` and pressing buttons.

BRIEF (SR-BRIEF; the *Formulation* book):
- **B**usiness language: "The words used in a scenario should be drawn from the business domain". Anti-pattern: "using terms that mean different things in different contexts (e.g. address, user, date, account)".
- **R**eal data: "use real data whenever this helps reveal intention."
- **I**ntention revealing: "reveal the intent of what the actors in the scenario are trying to achieve, rather than describing the mechanics … start by giving the scenario an intention revealing name". Anti-pattern: "using UI terminology (e.g. click button, follow link)".
- **E**ssential: see §3b.
- **F**ocused: "Most scenarios should be focused on illustrating a single rule."
- **B**rief: "try to restrict most of your scenarios to five lines or fewer."
- SR-FORM adds: "Every piece of information in a scenario should be essential to understanding the system's behaviour with respect to the Rule being illustrated and the Scenario being described." A long journey becomes one intention-revealing step ("Given Andrew is a library member"). It also separates *illustrative* scenarios from *journey* scenarios.

One behaviour per scenario, and consistency (CD-WDW):
- "If you can't describe your scenario in a single sentence (and not a run-on sentence), then it's probably trying to cover too much, and should be split into multiple scenarios."
- "any Given step line should describe only one thing."
- "Don't say the same thing in different ways — say it the same way every time."

Ubiquitous / domain language:
- W15: "there is immense value in writing Gherkin together too, especially during the early days of a project. That's where you develop your ubiquitous language, and it's vital to have those scenarios expressed in a way that everyone on the team believes in."
- CD-GR: duplicate step texts force "a less ambiguous, more clear domain language".
- CD-BDD: "By writing this executable specification collaboratively, we establish a shared language for talking about the system. This helps us to use problem-domain terminology all the way down into the code."
- **[secondary]** DISC ch. 2 uses a state diagram "to clarify the terminology that will be used in rules and examples". The summary says workshops "often require[] the team to develop unambiguous terminology for capturing their examples."

Who formulates:
- W15: "For a team that's up and running, with a fairly mature domain language, my preference is for the product person to spend their time and energy in the example mapping session, and leave the actual writing of Gherkin to their other two amigos." The product person then asks "Is that how I would have written it?". This "gives you an opportunity to test how effective the example mapping conversation was in transferring the product person's knowledge".
- ST tip 6: "Have the person who came to the meeting with the least understanding of the story write up the 'minutes' of the meeting as Gherkin scenarios and share back to check understanding."

## 6. Signals

W15, "Instant feedback":
- "A table covered in red (question) cards tells us that we still have a lot to learn about this story."
- "A table covered in blue (rule) cards tells us that this story is big and complicated. Perhaps we can slice it? Take another yellow (story) card and put the sliced story on the backlog."
- "A rule with many examples might be over-complex. Are there multiple rules at play that need to be teased apart?"
- "You'll find that rules make natural fault lines for slicing your story."

Time-box (W15):
- "A small group of amigos should be able to map out a well-understood, well-sized story in about 25 minutes."
- "If you can't, either you're still getting the hang of this (which is fine), the story is too big (definitely not fine), or it still has too much uncertainty in it."
- "we use a quick thumb-vote after 25 minutes to determine whether we think the story is ready to pull into development."

CS adds a fourth signal and sharpens the others:
- Too few cards: "When an example map shows only a few cards, and some rules with no examples at all, it suggests that either the story is very simple, or the discussion hasn't gone deep enough yet."
- Ready: "a good number of examples for each rule, and no questions."
- Many red cards: "Often this is an indication that there's someone missing from the conversation."
- Wide map: "When an example map is wide like this, with a lot of different rules, it's often a signal that there's an opportunity to slice the story up by de-scoping some of those rules from the first iteration."
- "you should be able to analyse a story within 25 minutes. If you can't, it's either too big, or you don't understand it well enough yet. Either way, it's not ready to play."

SR-RULE: "You can tell that the story is well understood, because there are no red question cards in the map."

## 7. What it is not, and common misuses

- **Not a Gherkin-writing session** (W15, §3a). CS lesson 3: "We don't write Gherkin during an example mapping session … though a good example mapping session should leave the team ready to write their best Gherkin."
- **The apparent purpose is not the true one.** W15: "It's easy to see why people make this mistake: the apparent purpose is to take a user story … and come up with examples that can be turned into acceptance tests. I think the true purpose, however, is to reach a shared understanding of what it will take for the story to be done."
- **Not exhaustive enumeration.** No grinding out examples "like BDD-brainwashed automatons" (W15). **[secondary]** DISC: "not … exhaustive testing".
- **Not a debate about outcomes.** Capture the question and move on (W15, §4).
- **Not a rubber stamp.** CS: "make sure the session isn't just a rubber-stamping exercise, where one person does all the talking."
- **Weaker for technical stories.** ST tip 1: "if you have 'technical stories' they might not work as well."
- **Not a big batch.** W15: "Just pick one story and give it 25 minutes of attention … Trying to do more in a big batch will just drain your energy."
- **Story and question cards are not documentation.** Only rules and examples are formulated (SR-RULE, §5).
- **Not tied to physical cards.** W15: "some people use bullet lists in a shared Google doc, I've seen people using a spreadsheet with coloured cells to represent the cards. You could also use a mind-map."
- **Deciding what is out of scope counts.** CS: "Deciding what a story is not - and maximising the amount of work not done - is one of the most useful things you can do in a three amigos session."

---

## Bearing on a "business rule" record form (my analysis, not sourced)

- **Rule wording.** The sources prescribe no grammar for a rule. In every case Wynne and Rose write a rule as a short declarative statement of one constraint, in domain words, with no example data in it: "Customer must have receipt", "14 day limit", "Members pay reservation of $1 per item". Wynne's own map splits his compound rule ("…within 14 days as long as the customer has a receipt") into two cards. So "one constraint per rule" is shown, not stated. What is stated is that a rule with many examples should be split (W15).
- **Two kinds of rule.** A behaviour rule takes examples. A scope rule ("assume users can already buy credits") takes none, and may be an assumption on a red card instead (CS).
- **Example title.** "The one where…" followed by the circumstance that sets the case apart ("…the customer forgot his receipt", "…the product was bought 15 days ago"). The title names the case, not the outcome.
- **Example body.** When a card is worked out, it carries concrete context facts (exact dates and times, named people, amounts), then "=> outcome". It has no Given/When/Then and no technology ("Imagine it's 1922"). An example without a known outcome is a question, not an example (W15).
- **One rule per example.** SR-RULE: "one (and only one) rule". Keep only the details essential to that rule (BRIEF E). Positive and negative cases sit side by side under one rule (W14b, CD-GR).
- **Questions are transient.** They are answered outside the session, and their answers become rules or examples. They are not carried into the formulated specification (SR-RULE).
