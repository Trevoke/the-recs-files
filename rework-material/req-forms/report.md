# Requirement forms around Cockburn use cases (subagent report, condensed and saved by the main session)

Researched 2026-11-25. UNVERIFIED marks are the subagent's.

## Headlines
1. **Cockburn gave no form for business rules, performance or I/O formats; he gave only placement.** They sit outside the steps, on linked pages. Data descriptions are the exception: three levels of precision, with only the nickname in the step [D3 p.3; D99 p.90–91].
2. **A step names a rule and never restates it.** Examples: "see business rules" [D99 p.56]; McBreen's "Customer Invoicing Rule applies" [D99 p.103]. Enforcing a rule is a validation step ("System validates…") [D99 p.59, p.45].
3. **Patterns for Effective Use Cases (2002) has 31 patterns.** The pattern **Adornments** moves performance requirements, data formats, UI ideas and business or validation rules into fields outside the scenario text [PEUC ch1 p.22; https://ptgmedia.pearsoncmg.com/images/0201721848/samplechapter/adolphch01.pdf]. No pattern governs how a rule is written.
   - The patterns, by group:
     - team: SmallWritingTeam, ParticipatingAudience, BalancedTeam;
     - process: BreadthBeforeDepth, SpiralDevelopment, MultipleForms, TwoTierReview, QuittingTime, WritersLicense;
     - editing: RedistributeTheWealth, MergeDroplets, CleanHouse;
     - set: SharedClearVision, VisibleBoundary, ClearCastOfCharacters, UserValuedTransactions, EverUnfoldingStory;
     - use case: CompleteSingleGoal, VerbPhraseName, ScenarioPlusFragments, ExhaustiveAlternatives, Adornments, PreciseAndReadable;
     - steps: DetectableConditions, LeveledSteps, ActorIntentAccomplished, ForwardProgress, TechnologyNeutral;
     - relationships: CommonSubBehavior, InterruptsAsExtensions, PromotedAlternative, CapturedAbstraction.
4. **Use-Case 2.0** [https://claug19.github.io/IT-Books/Books/Software%20Engineering/Use-Case%202.0.pdf]:
   - A slice is one or more stories, references to flows, references to test cases, and an estimate (p.19). It holds no requirement text of its own.
   - "The test cases are the most important part of a use case's description" (p.4).
   - Business rules go in Supporting Information, as "business rule catalogues" (p.42–43).
5. **Cockburn on BDD or Gherkin: nothing found.**
   - McBreen in Cockburn's draft: "At least 1 test case is needed for every extension" [D99 p.103–104].
   - Ken Pugh maps Given/When/Then to precondition, main course and postcondition, with extensions as separate scenarios (https://www.acceptancetestdrivendevelopment.com/Requirement%20Driven%20Development.htm).
6. **Gherkin's `Rule:`** is "one business rule", and each example illustrates one rule only (https://cucumber.io/docs/gherkin/reference/; https://cucumber.io/blog/bdd/gherkin-rules/).
7. **EARS** (https://alistairmavin.com/ears/) gently constrains "shall" text, with temporal clause order. Its limits: formulae, decision tables and state machines fit some requirements better. Kiro uses it as directly testable (https://kiro.dev/docs/specs/feature-specs/).
8. **Business rules as their own artifact:**
   - Business Rules Manifesto: "Rules are not process", declarative, built on terms (https://www.businessrulesgroup.org/brmanifesto.htm).
   - RuleSpeak: one "must" or "only" per rule; "if" marks a condition and "when" a point in time; published as SBVR Annex H (https://www.brcommunity.com/articles.php?id=b472).
   - DMN decision tables, for rules that are tabular.
9. **Messages:** no explicit home in Cockburn or Volere. The nearest are the UI and I/O-format spokes, and Volere's 10 and 11d. Placing messages there is inference.

## EARS pattern → Cockburn home (the subagent's analysis, not sourced)
- **Ubiquitous** → a business rule, a level-3 data description, or performance.
- **When** → a step; stating it separately duplicates the scenario.
- **If-then** → an extension (DetectableConditions), with the text going to the UI or I/O spoke.
- **While** → a business rule, or an `*a` extension or precondition.
- **Where** → a variation, or a rule parameter.
- **Complex** → split into a step or extension plus the rule it cites.

**Net:** the feature record repeats the use case in its When and If-then sentences, and holds the rule, data and variation spokes in the others.

## Blocked or unread
- the 2023 Jacobson–Cockburn ACM Queue article "Use Cases are Essential" (403);
- O'Reilly;
- the full text of Mavin's papers;
- alistair.cockburn.us;
- the published WEUC chapter 16;
- Pugh's PDF conversion.
