# The style guide record's form: what the CSS methodologies and pattern libraries give

Research for the form of a style guide record (SG), from the CSS methodology
and pattern-library tradition. Read-only. A candidate, for the record keeper to
decide. Builds on two knowledge base entries:

- `Published style guide entries state one rule under a headword, in a sentence or two, with an example`:
  it gives the content-rule entry (headword, imperative rule, Recommended /
  Not recommended). This file does not redo it.
- `Design system decision records borrow the ADR form and point at components, not use cases`:
  it shows why the decision about a component is not where the component
  lives. This file looks at the component's own documentation instead.

What this file adds: how one reusable element is documented in the CSS
tradition, how elements compose into larger ones, and how the larger one names
the smaller ones. That last question is the one the content style guides do not
answer, and it is the one this project's edges answer.

## 1. Sources

All fetched 2026-12-08 with `curl`, converted to text with `w3m -dump`, and
quoted exactly from that conversion. Copies are in the session scratchpad, not
in the repository.

- [BEM-QS] BEM, "Quick start", https://en.bem.info/methodology/quick-start/
- [BEM-KC] BEM, "Key concepts", https://en.bem.info/methodology/key-concepts/
- [BEM-DEPS] BEM, "DEPS specification", https://en.bem.info/technologies/classic/deps-spec/
- [SMACSS-3] Snook, "Categorizing CSS Rules", http://smacss.com/book/categorizing/
- [SMACSS-6] Snook, "Module Rules", http://smacss.com/book/type-module/
- [SMACSS-7] Snook, "State Rules", http://smacss.com/book/type-state/
  (the site says "SMACSS was written in 2011. This site remains for archival and educational purposes.")
- [OOCSS] Sullivan, OOCSS wiki home, https://github.com/stubbornella/oocss/wiki
- [AD-2] Frost, *Atomic Design*, chapter 2, https://atomicdesign.bradfrost.com/chapter-2/
- [AD-3] Frost, *Atomic Design*, chapter 3 (Pattern Lab, lineage), https://atomicdesign.bradfrost.com/chapter-3/
- [PL-DOC] Pattern Lab, "Documenting Patterns", https://patternlab.io/docs/documenting-patterns/
- [PL-INC] Pattern Lab, "Including Patterns", https://patternlab.io/docs/including-patterns/
- [PL-PSEUDO] Pattern Lab, "Using Pseudo-Patterns", https://patternlab.io/docs/using-pseudo-patterns/
- [PL-STATE] Pattern Lab, "Using Pattern States", https://patternlab.io/docs/using-pattern-states/
- [KSS] Neath, KSS spec, https://raw.githubusercontent.com/kneath/kss/master/SPEC.md
- [KSS-NODE] kss-node's annotated spec, https://raw.githubusercontent.com/kss-node/kss/spec/SPEC.md
- [SB-CSF] Storybook, "Component Story Format (CSF)", docs version 11, CSF 4, https://storybook.js.org/docs/api/csf
- [SB-STORY] Storybook, "What's a story?", https://storybook.js.org/docs/get-started/whats-a-story
- [SB-MULTI] Storybook, "Stories for multiple components", https://storybook.js.org/docs/writing-stories/stories-for-multiple-components
- [SB-ARGS] Storybook, "Args", https://storybook.js.org/docs/writing-stories/args
- [SB-AUTO] Storybook, "Autodocs", https://storybook.js.org/docs/writing-docs/autodocs

Could not reach: Pattern Lab's own "pattern lineage" page
(https://patternlab.io/docs/pattern-lineage/) returned a 404 page. Lineage is
quoted from Frost [AD-3] instead, so it is secondhand as to Pattern Lab's
current behaviour. The images in [AD-2] and [AD-3] (the search form molecule,
the header organism, the lineage panel) were not seen; their captions are
quoted.

## 2. What the sources give

### KSS: one element, one comment block

The KSS spec's own example documents one button [KSS]:

```css
/*
A button suitable for giving stars to someone.

:hover             - Subtle hover highlight.
.stars-given       - A highlight indicating you've already given a star.
.stars-given:hover - Subtle hover highlight on top of stars-given styling.
.disabled          - Dims the button to indicate it cannot be used.

Styleguide 2.1.3.
*/
```

> Each KSS documentation block consists of three parts: a description of what
> the element does or looks like, a list of modifier classes or pseudo-classes
> and how they modify the element, and a reference to the element's position
> in the styleguide. [KSS]

> You should document a rule declaration when the rule can accurately describe
> a visual UI element in the styleguide. Each element should have one
> documentation block describing that particular UI element's various states.
> [KSS]

> A good description gives guidance toward the application of elements the
> CSS rules style. [KSS]

Status is a word in front of the description:

```scss
// Experimental: An alternative signup button styling used in AB Test #195.
// Deprecated: Styling for legacy wikis. We'll drop support for these wikis on
// July 13, 2007.
```

> **Deprecated** indicates that the rule is slated for removal. [...] This
> description should explain what developers should do when encountering this
> style. [KSS]

kss-node adds a heading and a sample, with a slot for each modifier
[KSS-NODE]:

```scss
// Button
//
// Buttons can and should be clicked.
//
// Markup:
// <button class="button {{modifier_class}}">Button</button>
//
// :hover - Highlight the button when hovered.
//
// Styleguide 1.1
```

and makes two of its six items required: "a heading *(required)*" and "a
reference to the style's position in the style guide *(required)*"
[KSS-NODE].

KSS has no way for one element's block to name another element. Its only
structure is the hierarchy of reference numbers: "documentation for 2.1
applies to documentation for 2.1.3" [KSS].

### BEM: an element that is reusable, and what it may not do

> Block: A functionally independent page component that can be reused. [...]
> The block name describes its purpose ("What is it?" — menu or button), not
> its state ("What does it look like?" — red or big). [BEM-QS]

```html
<!-- Correct. The `error` block is semantically meaningful -->
<div class="error"></div>
<!-- Incorrect. It describes the appearance -->
<div class="red-text"></div>
```

> The block shouldn't influence its environment, meaning you shouldn't set the
> external geometry (margin) or positioning for the block. [...] This ensures
> the necessary independence for reusing blocks or moving them from place to
> place. [BEM-QS]

> Element: A composite part of a block that can't be used separately from it.
> [BEM-QS]

> Create a block: If a section of code might be reused and it doesn't depend
> on other page components being implemented. Create an element: If a section
> of code can't be used separately without the parent entity (the block).
> [BEM-QS]

> A modifier can't be used alone. [...] A modifier should change the
> appearance, behavior, or state of the entity, not replace it. [BEM-QS]

> Mix: [...] Create semantically new UI components based on existing ones.
> [BEM-QS]

Composition, as a tree of names [BEM-KC]:

```
header
    logo
    search-form
        input
        button
    lang-switcher
        lang-switcher__item
            lang-switcher__link
```

And composition as a declared dependency, one entity naming the others it
needs [BEM-DEPS]:

```
/* b1 → b2 */ — block b1is dependent on block b2 (shouldDeps)
/* b1 ⇒ b2 */ — block b1 is dependent on block b2 (mustDeps)
```

> The shouldDeps field defines dependencies that can be included in any order.
> [...] The mustDeps field specifies dependencies that are added to the build
> results before the code of the BEM entity where these dependencies are
> declared. [BEM-DEPS]

### SMACSS: kinds of rule, and a variation is its own module

> There are five types of categories: Base, Layout, Module, State, Theme
> [SMACSS-3]

> Base rules are the defaults. [...] Essentially, a base style says that
> wherever this element is on the page, it should look like this. [SMACSS-3]

> Modules are the reusable, modular parts of our design. They are the
> callouts, the sidebar sections, the product lists and so on. [SMACSS-3]

> Each Module should be designed to exist as a standalone component. In doing
> so, the page will be more flexible. If done right, Modules can easily be
> moved to different parts of the layout without breaking. [SMACSS-6]

On a module that looks different in one place:

> Try to avoid conditional styling based on location. If you are changing the
> look of a module for usage elsewhere on the page or site, sub-class the
> module instead. [SMACSS-6]

```html
<div class="pod pod-constrained">...</div>
<div class="pod pod-callout">...</div>
```

> Modules that are a variation on another module should also use the base
> module name as a prefix. [SMACSS-3]

On state, as against a variation:

> Sub-module styles are applied to an element at render time and then are
> never changed again. State styles, however, are applied to elements to
> indicate a change in state while the page is still running on the client
> machine. [SMACSS-7]

And the closing advice on naming: "Have a convention, document it, and stick to
it." [SMACSS-3]

### OOCSS: the object, and location independence

> Basically, a CSS "object" is a repeating visual pattern, that can be
> abstracted into an independent snippet of HTML, CSS, and possibly
> JavaScript. That object can then be reused throughout a site. [OOCSS]

> the media object describes a content block containing a fixed-size media
> element (e.g. image or video) along with other variable-size content (e.g.
> text). Another example is the module object, which describes a generic
> content block with a required body area and optional header and footer
> areas. [OOCSS]

> Separate container and content. Essentially, this means "rarely use
> location-dependent styles". An object should look the same no matter where
> you put it. [OOCSS]

### Atomic Design: levels of composition

> Atoms are UI elements that can't be broken down any further and serve as
> the elemental building blocks of an interface. Molecules are collections of
> atoms that form relatively simple UI components. Organisms are relatively
> complex components that form discrete sections of an interface. Templates
> place components within a layout and demonstrate the design's underlying
> content structure. Pages apply real content to templates and articulate
> variations to demonstrate the final UI and test the resilience of the design
> system. [AD-2]

One molecule, and what it is built from:

> a form label, search input, and button can join together to create a search
> form molecule. [...] When combined, these abstract atoms suddenly have
> purpose. The label atom now defines the input atom. Clicking the button atom
> now submits the form. The result is a simple, portable, reusable component
> that can be dropped in anywhere search functionality is needed. [AD-2]

> Creating simple components helps UI designers and developers adhere to the
> single responsibility principle [...] Burdening a single pattern with too
> much complexity makes software unwieldy. [AD-2]

One organism, the same molecule repeated:

> The product grid organism can be employed anywhere a group of products needs
> to be displayed, from category listings to search results to related
> products. [AD-2]

Frost does not hold the level names fixed: "The issue with terms like
components and modules is that a sense of hierarchy can't be deduced from the
names alone" [AD-2], and GE renamed them "Principles", "Basics", "Components",
"Templates", "Features", and "Applications" [AD-2].

### Pattern Lab: the include is the edge, lineage reads it both ways

A composed pattern names each pattern it is built from by an include [AD-3]:

```
<header role="banner">
    {{> atoms-logo }}
    {{> molecules-primary-nav }}
    {{> molecules-search }}
</header>
```

> Pattern Lab can display what patterns make up any given component, and also
> show where those patterns are employed in the design system. [AD-3]

> we have a molecule pattern called media-block, which contains an image,
> headline, text, and a group of buttons. Looking at the pattern's lineage, we
> can see it contains a pattern called atoms-square, [...] as well as
> molecules-button-bar [...]. We can also see where exactly this pattern gets
> used: the media-block-list organism. [AD-3]

> Let's say we wanted to make changes to a particular pattern, [...] we'd
> immediately know which patterns and templates would need to be retested
> [...]. The lineage feature also helps point out redundant and underused
> patterns [AD-3]

A pattern's documentation is a Markdown file beside it [PL-DOC]:

```
---
title: Title for my pattern
---
This is a *Markdown* description of my pattern.
```

A variant is a file of its own that names its base by its file name, and
cannot itself be included [PL-PSEUDO]:

> patternName~pseudo-pattern-name.json [...] The patternName tells Pattern Lab
> which existing pattern it should use when rendering the pseudo-pattern.

> By default, pseudo-patterns cannot be used as pattern includes. [PL-PSEUDO]

A composed pattern's status is no better than its least finished included pattern
[PL-STATE]:

> Any pattern that includes a pattern partial that has a lower pattern state
> will inherit that state.

### Storybook: a component's stories, and a composite's stories built from its children's

> A story captures the rendered state of a UI component. Developers write
> multiple stories per component that describe all the "interesting" states a
> component can support. [SB-STORY]

One component, one story [SB-CSF]:

```ts
const meta = preview.meta({
  component: Button,
});

export const Primary = meta.story({
  args: {
    primary: true,
    label: 'Button',
  },
});
```

A composite, its story built from a child's story [SB-ARGS]:

```ts
//👇 Imports all Header stories
import * as HeaderStories from './Header.stories';

const meta = preview.meta({
  component: Page,
});

export const LoggedIn = meta.story({
  args: {
    ...HeaderStories.LoggedIn.input.args,
  },
});
```

> Composite components often pass their arguments unchanged to their child
> components, and similarly, their stories can be compositions of their child
> components stories. [SB-ARGS]

A child that is never used alone is declared on the parent [SB-MULTI]:

```ts
const meta = preview.meta({
  component: List,
  subcomponents: { ListItem }, //👈 Adds the ListItem component as a subcomponent
});
```

> This is especially useful when the child component is not meant to be used
> on its own, but only as part of the parent component. [SB-MULTI]

The docs page is generated in a fixed order [SB-AUTO]:

> 1. A header with the component's metadata retrieved by the Title, Subtitle,
>    and Description Doc Blocks. 2. The first story defined in the file via
>    the Primary Doc Block [...] 3. An interactive table with all the relevant
>    args and argTypes [...] 4. An overview of the remaining stories via the
>    Stories Doc Block.

Storybook layers settings that override one another: "Annotations defined at
the story level will override or merge with those defined at the meta level,
which override or merge with those defined at the preview level" [SB-CSF].

## 3. What the examples share

The sections a documented element has:

| Section | KSS | BEM | SMACSS | Atomic / Pattern Lab | Storybook | Required? |
|---|---|---|---|---|---|---|
| Name, saying what it is for, not how it looks | heading (kss-node, required) | block name: "What is it?", not "red" | module name | pattern name, `title` | `component`, story name | All require it |
| Description: what it is and where to use it | description, "guidance toward the application" | — | — | `.md` description | Description block | KSS optional; Pattern Lab optional |
| What it is built from | none | the BEM tree; DEPS `shouldDeps` / `mustDeps` | "Modules can sometimes sit within other Modules" | includes; lineage "contains" | imported child stories; `subcomponents` | Composition is in the code everywhere; only DEPS declares it as data |
| Where it is used | none | none | none | lineage "used in" | none | Derived, never written by hand |
| States and variations | modifiers list, one line each | modifiers, never alone | sub-module; state apart | pseudo-pattern, a file of its own | one story per state | KSS lists them inside; SMACSS and Pattern Lab make a variation its own thing |
| Sample, with slots | `Markup:` with `{{modifier_class}}` | HTML example, correct and incorrect | HTML example | Mustache template, `{{ headline }}` | story args | Pattern Lab and Storybook cannot run without it |
| Status | `Experimental:`, `Deprecated:` | — | — | `state: inreview`, inherited from what it includes | — | Optional |
| Position in a hierarchy | `Styleguide 2.1.3` (required) | — | five kinds | five levels | title path | KSS requires it; Frost lets each team rename it |

Where the sources agree:

- **An element is reusable because it is independent of where it is put.** BEM:
  a block "shouldn't influence its environment"; SMACSS: "moved to different
  parts of the layout without breaking"; OOCSS: "should look the same no
  matter where you put it". Each says the same thing three ways: the element's
  rule says nothing of its container.
- **The name says what the element is for.** BEM's `error` over `red-text`.
- **A composed element names the elements it is built from, by name, in its own
  definition.** Pattern Lab's include, BEM's DEPS, Storybook's import. The
  smaller element never names the larger one; "where used" is computed
  (Pattern Lab lineage).
- **A sample shows it, with slots for what varies.** kss-node's
  `{{modifier_class}}`, Pattern Lab's `{{ headline }}`, Storybook's args.

Where they disagree:

- **Variations inside or apart.** KSS lists modifiers inside the element's one
  block ("one documentation block describing that particular UI element's
  various states"). SMACSS sub-classes a module into a named variation and
  says "avoid conditional styling based on location"; Pattern Lab makes a
  variant a file of its own, named after its base. BEM sits between: a
  modifier is its own named entity, but "can't be used alone".
- **Override.** Storybook lets a story override its component's settings, and
  its component override the global ones. SMACSS warns that overriding by
  location leads to specificity fights; OOCSS's "separate container and
  content" exists to avoid the override.
- **Levels.** KSS numbers its hierarchy and requires the number; Atomic Design
  names five levels; Frost and GE agree the names are the team's to choose;
  BEM has only block and element.
- **Composition written once or twice.** In Pattern Lab the include is the only
  place the edge is written. In BEM the tree is in the markup and again in
  DEPS.

## 4. What a style guide record is for, and what it keeps out

From this tradition, and the rulings in `rework.org` "No interface decision
records", 2026-11-27:

- **For:** one element that screens are made with, stated so it can be placed in
  any screen unchanged: its layout, its wording with slots, the elements it is
  built from. And the rules every message follows (SMACSS's base rules: "wherever
  this element is on the page, it should look like this").
- **Out, to a UI record:** a screen, or the reply at a step. Atomic's templates
  and pages are screens in this project's sense. What sits inside a modal where
  the user has a reason to act is a screen too (`rework.org`).
- **Out, to a use case:** what the element does. Frost's molecule "submits the
  form"; in this project that is behaviour, and the use case holds it
  (`rework.org`: "a component does nothing of its own").
- **Out, to the store:** where the element is used. Lineage's "used in" is
  `recs-db cited-by`; writing it in the text would restate an edge.
- **Out, to the store:** status. KSS's `Deprecated:` and Pattern Lab's
  `state:` are a record's status and its successor (`recs-db lineage`).
  Pattern Lab's cascade, a composite no better than its least finished included pattern,
  is close to what the write rules already hold for a proposal's records.
- **Out, to an ADR or nowhere:** why the element looks as it does, beyond one
  clause. The decision-record entry shows design systems keep that in ADRs.
- **Out, to a data description:** the shape of the value a slot holds. Note
  that `BR-66: A record has edges only to its own category and the categories its category points to`
  lets a style guide record point only to terms and to other style guide
  records:
  - §Rule: "a style guide, a performance requirement and an architectural decision to terms"

  So a style guide record cannot cite the data description whose field fills
  its slot; the UI record that places it does.

On a command line: the elements the record keeper named carry over directly.

| CSS idea | CLI output element |
|---|---|
| base rule (SMACSS) | "no message ends in a period"; `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` |
| atom | a citation; a record name in plain text; a refusal line such as recs-db's `No record NOPE-1` |
| molecule | an entry line of a listing (`BR-81: … (at 4)` in `recs-db search`); the question card |
| organism, same molecule repeated (Frost's product grid) | a record listing: one entry line to a line, its order, what it says when empty |
| template / page | the reply to one command: a UI record |
| modifier / sub-module | a listing entry marked as proposed; a citation in plain text where backticks do not render |
| slot (`{{ headline }}`) | the `[bracketed]` slot in a UI record's `Say '…'` |
| location independence | the element's record says nothing of which command prints it |

## 5. This project's standing style guide records, measured against 3

`./recs-db projection SG` lists three, all accepted 2026-12-07 by TRF-118. None
is proposed.

- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`

The shape they share, written nowhere (the uw-9 notes say so, L35, L121):

1. A title that is the rule as a sentence. A headword in the knowledge base
   entry's sense, but a whole sentence.
2. The rule in the imperative: one paragraph (SG-2), or a lead line and a list
   in order (SG-1, SG-3). Terms in double brackets.
3. Where the element is built from another, a sentence citing it: SG-3 says
   "Each citation is written as [[SG-2]…] gives." This is the Pattern Lab
   include, and the only SG to SG edge that stands.
4. `Recommended:`, then one or more indented samples, on the invented `EX`
   prefix.
5. `Not recommended:`, then samples, each with why, either as a trailing clause
   (SG-2, SG-3: "`EX-40: Loan`, with no bounded context") or as a line after
   the block (SG-1: "The first gives its outcome in its name; …").

Against the sources:

- **They are named for purpose, as BEM asks.** "A question card", "A citation".
- **SG-2 and SG-3 are base rules; SG-1 is a molecule.** The projection holds
  both kinds with no mark between them, as `rework.org` placed them
  ("components" and "the rules that apply to every message"). SMACSS keeps them
  apart; the knowledge base entry's form fits the base rule and not the
  component.
- **No sample with slots.** SG-1 gives a filled sample only. The UI records
  carry slots (`Say '[citation of the step]'`); the SG records do not. kss-node
  and Pattern Lab both show the element with its slots.
- **No variations.** The plain-text record name in `UI-35: The reply recs-db gives when a proposal is revised`
  and `UI-36: The reply that lists the open proposals, each by its source record`
  ("Each record name in it is written in plain text, as TRF-7: Define a quote
  is.") is a variation of the citation element in SMACSS's sense, with no
  style guide record of its own.
- **Composition is mostly restated, not cited.** Of the eight UI records, only
  `UI-38: The reply that brings the record keeper a question` cites the style
  guide records (SG-1, SG-2, SG-3). `UI-31`, `UI-33`, `UI-34` and `UI-37` say
  "Each citation in it is written as `EX-1 §2: A loan is renewed at most
  twice` is." where Pattern Lab would include and `rework.org` would cite
  ("Cite, never restate"). The uw-9 notes, L121, list this as open. `UI-32`
  says nothing of how its citations are written.
- **"Where used" is already there.** `recs-db cited-by SG-2` gives SG-3 and
  UI-38: Pattern Lab's lineage, with nothing to write.

## 6. A candidate form

Candidate only; the record keeper decides. It keeps the shape SG-1 to SG-3
already share, and adds from the pattern libraries the two things they lack:
a sample with its slots, and the sentence naming each element it is built from.

Sections, in the order a writer fills them:

1. **Title** (required). What the element is and the rule it follows, as a
   sentence, named for its purpose and never its look (BEM). It names no
   command and no screen (OOCSS: location independence).
2. **Rule** (required). The rule in the imperative: one paragraph, or a lead
   line and a list in order where the element has ordered pieces. It says how
   the element is laid out and worded, and nothing of what it does or where it
   is put.
3. **Built from** (where it is built from other elements). One sentence for each
   style guide record it is built from, citing it: "Each [piece] in it is
   written as [citation] gives." This is the edge; the smaller record never
   names the larger. Where the record varies another, it opens with that
   citation instead, and says only what differs (SMACSS sub-module, Pattern
   Lab pseudo-pattern, `rework.org` "No override").
4. **Form** (where the wording varies). The element's wording with a slot in
   square brackets for each thing that varies, as UI records' `Say '…'` and
   Microsoft's templates do. A base rule has none.
5. **Recommended:** (required). One or more filled samples, indented, on
   invented prefixes, each showing a whole element a writer can copy.
6. **Not recommended:** (required where a wrong form is likely). Samples, each
   with why in a trailing clause.

What stays out: where the element is used (`cited-by`), status (the store),
the reason beyond a clause (an ADR), what the element does (a use case).

### Worked example 1: an element with no pieces of its own

```
X-4: A loan line gives the book's title, its borrower and its due date, on one line

Write a [[X-40][loan]] as one line: the book's title in double quotes, the
borrower's name, and the due date, in that order, separated by two spaces. Give
the date as day and month, and the year only when it is not this year. End the
line with no period.

Form:

    "[title]"  [borrower]  due [date]

Recommended:

    "Dune"  Ola  due 20 March

Not recommended:

    Dune, Ola, 2026-03-20., with the title unquoted, the date as digits and a final period
    Ola has "Dune" until 20 March, which puts the borrower first and reads as a sentence
```

### Worked example 2: an element built from another, and a variation

```
X-5: A loan listing gives one loan line to a loan, the soonest due first, and says when there are none

List [[X-40][loans]] one to a line, the soonest due first, and two loans due the
same day by title. Where there is no loan, give one line in its place.

Each loan in it is written as [[X-4][X-4: A loan line gives the book's title, its borrower and its due date, on one line]] gives.

Form:

    [loan line]
    ...
    No loans

Recommended:

    "Dune"  Ola  due 20 March
    "Emma"  Kai  due 22 March

Not recommended:

    Loans:
    "Dune"  Ola  due 20 March, with a heading line the listing does not need
```

```
X-6: An overdue loan line is a loan line marked overdue after its due date

Write an overdue [[X-40][loan]] as [[X-4][X-4: A loan line gives the book's title, its borrower and its due date, on one line]]
gives, with "overdue" after the due date in place of "due".

Form:

    "[title]"  [borrower]  overdue [date]

Recommended:

    "Dune"  Ola  overdue 20 March

Not recommended:

    "Dune"  Ola  due 20 March (OVERDUE!), with the mark after the date, in capitals, and an exclamation mark
```

The UI record for the reply to an invented `lend list` command would cite
`X-5: A loan listing gives one loan line to a loan, the soonest due first, and says when there are none`
and `X-6: An overdue loan line is a loan line marked overdue after its due date`,
and cite the data description of a loan; `recs-db cited-by X-4` would then show
X-5, X-6 and nothing else, which is Pattern Lab's lineage. Whether X-5 should
also cite X-6 (a listing that holds overdue loans) is the question of where a
variation is chosen: in the element, or in the screen. The sources split:
Storybook and Pattern Lab choose in the page; KSS shows every modifier inside
the element.

## 7. Open questions

1. Are the rules every message follows (SG-2, SG-3) and the elements screens are built with (SG-1) one form, or two forms in one projection?
2. Does a style guide record carry its wording with slots in a `Form:` section, as the UI records' `Say '…'` lines do?
3. Is "Each [piece] in it is written as [citation] gives." the one sentence by which a style guide record names an element it is built from?
4. Does a variation open by citing the record it varies from, and say only what differs?
5. Which project word names a style guide record that varies another, since "variation" is used in `rework.org` but is no term?
6. Is an element's level (base rule, element, listing) left to its edges, or written in the record, as KSS's reference and Atomic's level names are?
7. Should UI-31, UI-33, UI-34 and UI-37 cite `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` in place of their restated example?
8. Is the plain-text record name of UI-35 and UI-36 a style guide record of its own?
9. Is it right that a style guide record cannot cite the data description whose field fills its slot, as `BR-66: A record has edges only to its own category and the categories its category points to` now holds?
