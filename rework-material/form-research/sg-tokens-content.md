# The style guide record's form: design tokens, interface wording, and command-line style guides

Read-only research for the form of a style guide record (SG). It covers the
smallest reusable decisions (design tokens), the guides for interface wording,
and command-line style guides. Two other researchers cover design-system
component pages, and CSS methodology and pattern libraries.

It builds on two knowledge base entries and does not repeat them:

- `docs/knowledge-base/published-style-guide-entries-state-one-rule-under-a-headword-in-a-sentence-or-two-with-an-example.org`
  (cited below as [KB-entries]): a headword, the rule in the imperative in one
  or two sentences, an example of the right form and often the wrong one, the
  reason in a clause, exceptions after the rule.
- `docs/knowledge-base/published-cli-output-guidance-puts-the-result-on-stdout-and-each-diagnostic-on-stderr-gives-each-failure-its-exit-status-and-keeps-a-stable-format-for-scripts-apart-from-the-one-for-people.org`
  (cited below as [KB-cli]): stdout, stderr and the exit status; GNU's
  `program: message`, lowercase, no final period; a human form free to change
  and a machine form promised stable.

What this file adds to them: the design token's anatomy (a name, a value, a
purpose, and a value given by reference to another token); the word list as
a kind of entry; and the command-line style guides of Heroku and GitHub's
Primer, which give a project's own nouns a fixed rendering.

## 1. Sources

Web retrieval of 2026-12-08, every page fetched with `curl` and quoted from
a `w3m` text dump of the saved HTML, or from the Markdown source in its
repository. Quotes are exact; `…` marks a cut.

| Cite as | Source |
|---|---|
| [DTCG] | Design Tokens Community Group, *Design Tokens Format Module 2025.10*, Final Community Group Report, 28 October 2025. https://www.designtokens.org/TR/2025.10/format/ (§ numbers are the report's). Not a W3C Standard: the report says so itself. |
| [SD] | Style Dictionary, "Design Tokens". https://styledictionary.com/info/tokens/ |
| [Theo] | Salesforce UX, Theo README (Salesforce's original token tool). https://github.com/salesforce-ux/theo/blob/master/README.md (raw file fetched) |
| [SLDS] | Salesforce Lightning Design System, "Design Tokens". https://www.lightningdesignsystem.com/design-tokens/ |
| [Heroku] | Heroku Dev Center, "CLI Style Guide", last updated January 31, 2025. https://devcenter.heroku.com/articles/cli-style-guide |
| [Heroku-color] | heroku/heroku-cli-color, `src/color.ts` and README (the "standard colors" the Heroku guide points to). https://github.com/heroku/heroku-cli-color |
| [Primer-F], [Primer-C] | Primer (GitHub), CLI "Foundations" and "Components", Markdown source in `primer/design`, `content/native/cli/foundations.mdx` and `components.mdx`. The published pages at primer.style/cli and primer.style/native/cli now return the Primer home page or a 404: the source in the repository was used. The Do/Don't images were not read; only their captions are quoted. |
| [clig] | Prasad, Firshman, Tashian, Parish, *Command Line Interface Guidelines*. https://clig.dev/ |
| [GNU] | GNU Coding Standards, §4.4 "Formatting Error Messages". https://www.gnu.org/prep/standards/html_node/Errors.html (first fetch refused with "Forbidden" under a browser user agent; fetched with a plain one) |
| [MC-voice], [MC-web], [MC-words] | Mailchimp Content Style Guide, "Voice and Tone", "Web Elements", "Word List", © Mailchimp 2023, CC BY-NC 4.0. https://styleguide.mailchimp.com/voice-and-tone/ , /web-elements/ , /word-list/ |
| [GOVUK-err] | GOV.UK Design System, "Error message" component, OGL v3.0. https://design-system.service.gov.uk/components/error-message/ (the wording sections only; the component page as a page is the other researchers') |
| [MS-wl] | Microsoft Writing Style Guide, A–Z word list entries, Markdown source in `MicrosoftDocs/microsoft-style-guide`, `styleguide/a-z-word-list-term-collections/`. Entries "abort, abortion", "execute", "argument vs. parameter", dated 01/19/2018 in their front matter. |
| [MS-top10] | Microsoft Writing Style Guide, "Top 10 tips for Microsoft style and voice", same repository, `styleguide/top-10-tips-style-voice.md`. |
| [G-ui] | Google developer documentation style guide, "UI elements and interaction", CC BY 4.0. https://developers.google.com/style/ui-elements |
| [G-err] | Google, *Writing Helpful Error Messages* (Technical Writing course), units "Use terminology consistently", "Identify the error's cause", "Explain how to fix the problem", "Course summary", last updated 2025-03-31 and 2025-07-31, CC BY 4.0. https://developers.google.com/tech-writing/error-messages |

Not reached: Microsoft's "Error messages" page in the Writing Style Guide
(`learn.microsoft.com/en-us/style-guide/developer-content/error-messages`)
returns "Page not found", as [KB-entries] also found, and the repository holds
no such file; the Microsoft error-message rules quoted in [KB-entries] (from
the Windows guidelines) stand in for it. Google's style guide has no page at
`/style/error-messages`; its error-message guidance is the course [G-err].
Salesforce's earliest public description of design tokens (Jina Anne's talks,
2014) was not looked for; [Theo] and [SLDS] are Salesforce's published
token format and catalogue.

## 2. What the sources give

### 2a. A design token: a name, a value, a purpose

[DTCG §3.1]:

> A (Design) Token is information associated with a human readable name, at minimum a name/value pair.
>
> For example:
>
>   • color-text-primary: #000000;
>   • font-size-heading-level-1: 44px;

[DTCG §5.1], after its first example: "Name and value are both required."

[DTCG §5.2.1], the description:

> A plain text description explaining the token's purpose can be provided via the optional $description property.

and its Example 4:

```json
{
  "Button background": {
    "$type": "color",
    "$description": "The background color for buttons in their normal state.",
    "$value": {
      "colorSpace": "srgb",
      "components": [0.467, 0.467, 0.467]
    }
  }
}
```

[SLDS], two catalogue rows as the page lays them out (name; value; release;
themeable; support; then the description and the token it resolves to):

```
$color-background            rgb(243, 243, 243)  #f3f3f3   1.0.0  No  GA
Default background color for the whole app.                    PALETTE_NEUTRAL_95

$color-background-alt-inverse   rgb(3, 45, 96)  #032d60   1.0.0  No  GA
Alternative background color for dark portions of the app.     PALETTE_BLUE_20
```

and the rule over the whole group these rows sit in:

> Use these tokens for background colors only. Do not use these for border colors or text colors.

[SLDS], what a token is for:

> Design tokens are the visual design atoms of the design system — specifically, they are named entities that store visual design attributes. We use them in place of hard-coded values (such as hex values for color or pixel values for spacing) in order to maintain a scalable and consistent visual system for UI development.

[Theo], Salesforce's token file, its fields commented:

```json5
props: {
  color_brand: {
    // Required
    // Can be any valid JSON value
    value: "#ff0000",
    // Required
    // Describe the type of value
    // [color|number|...]
    type: "color",
    // Required
    // Describe the category of this property
    // Often used for style guide generation
    category: "background",
```

### 2b. A token whose value is another token

[DTCG §3.8]:

> A design token's value can be a reference to another token. The same value can have multiple names or aliases.
>
> $color-palette-black: #000000;
> $color-text-primary: $color-palette-black;

[DTCG §7.2.2], Example 33, a chain:

```json
"semantic": {
  "brand": { "$value": "{base.primary}" },
  "link":  { "$value": "{semantic.brand}" }
}
```

> In this example, {semantic.link} resolves to the same color value as {base.primary} by following the chain: semantic.link → semantic.brand → base.primary.

[Theo], the same in Salesforce's older syntax:

```yaml
# buttons.yml
props:
  button_background:
    value: "{!primary_color}"
# aliases.yml
aliases:
  primary_color:
    value: "#0070d2"
```

[SD], naming by place in a tree:

> You don’t need to remember if it is button_color_error or error_button_color, it is color_background_button_error!

### 2c. A token taken out of use, pointing at its replacement

[DTCG §5.2.4], Example 7, excerpt:

```json
"Button focus": {
  "$type": "color",
  "$deprecated": "Please use the border style for active buttons instead."
}
```

### 2d. A word list entry: the word, the rule, the word to use instead, by situation

[MS-wl], "abort, abortion", whole body:

> Never use *abortion.*
>
> Don't use *abort* in content or user experiences for a general audience. If *abort* appears in a UI that you can't edit, use an alternative term to describe the customer action.
>
> Use *abort* for a technical audience only if it's part of the application programming interface (API). Use an alternative term in comments and descriptions.
>
> ## Alternative terms
>
>   - *End:* use for communications and network connections.
>   - *Close:* use for apps and programs.
>   - *Stop:* use for hardware operations.
>   - *Cancel:* use for requests and processes.

[MS-wl], "execute", whole body:

> Don't use except to follow the UI. Use *run* instead. Even if the UI includes *execute,* the action is *run*. Always use *run* in the context of macros and queries.
>
> **Examples**
> To run the program, select **Execute**.
> Commands are run in the order in which they're listed in the file.

[MC-words], "Standardized spellings", three lines:

> - login (noun, adjective), log in (verb)
> - signup (noun, adjective), sign up (verb)
> - email (never hyphenate, never capitalize unless it begins a sentence)

and from "Words to avoid":

> - automagical (we used to say this a lot, and we’re embarrassed about it)

### 2e. Wording for one kind of text: buttons, errors

[MC-web], "Buttons", whole:

> Button copy should always include verbs. Keep things clear and concise, and use sentence case. It’s OK to use an ampersand in button copy.

[GOVUK-err], "Be clear and concise", excerpt:

> Describe what has happened and tell them how to fix it. The message must be in plain English, use positive language and get to the point.
>
> Do not use:
>   • technical jargon like ‘form post error’, ‘unspecified error’ and ‘error 0x0000000643’
>   • ‘please’ because it implies a choice
>   • ‘sorry’ because it does not help fix the problem
>   • ‘valid’ and ‘invalid’ because they do not add anything to the message

[GOVUK-err], "Use instructions and descriptions", excerpt:

> Use both instructions and descriptions, but use them consistently. For example, use an instruction for empty fields like ‘Enter your name’, but a description like ‘Name must be 35 characters or less’ for entries that are too long.

[G-err], "Use terminology consistently", whole:

> Use terminology consistently for all error messages within a single product area. If you call something a "datastore" in one error message, then call the same thing a "datastore" in all the other error messages.
>
> Not recommended
>
>     Can't connect to cluster at 127.0.0.1:56. Check whether minikube is running.
>
> Recommended
>
>     Can't connect to minikube at 127.0.0.1:56. Check whether minikube is running.
>
> …
>
> Error messages must appear consistently with similar formats and non-contradictory content; that is, the same problem must generate the same error message.

[G-err], "Identify the error's cause", with a template in brackets:

> Not recommended
>
>     Bad directory.
>
> Recommended
>
>     The [Name of directory] directory exists but is not writable. To add files to this directory, the directory must be writable. [Explanation of how to make this directory writable.]

[G-ui], "Format names of UI elements":

> Recommended: In the New project window, select the New activity checkbox, and then click Next.
>
> Not recommended: In the New Project window, select "New Activity", and then click the "Next" button.

### 2f. Voice: one entry above all the others

[MC-voice]:

> You have the same voice all the time, but your tone changes.

> - Active voice Use active voice. Avoid passive voice.
> - Avoid slang and jargon Write in plain English.
> - Write positively Use positive language rather than negative language.

[MS-top10], "Write like you speak":

> **Example**<br />Replace this: Invalid ID
>
> With this: You need an ID that looks like this: <someone@example.com>

### 2g. Command line: a fixed rendering for each of the product's own nouns

[Heroku], "Colors":

> Some nouns in the CLI such as apps and config vars have standard colors that should be used when possible:
>
>     this.log(`this is an app: ${color.app(myapp.name)}`)
>     this.log(`this is a config var: ${color.configVar(myapp.name)}`)

[Heroku-color], `src/color.ts`, the values those names resolve to:

```ts
  attachment: chalk.cyan,
  addon: chalk.yellow,
  configVar: chalk.green,
  release: chalk.blue.bold,
  cmd: chalk.cyan.bold,
  pipeline: chalk.green.bold,
  app: (s: string) => chalk.level > 0 ? color.heroku(`⬢ ${s}`) : s,
```

[Heroku], the same app as it appears in output:

> Enabling maintenance mode for ⬢ myapp... done

[Primer-C], "Syntax", three entries whole:

> ### Branches
> Display branch names in brackets and/or cyan
>
> ### Labels
> Display labels in parenthesis and/or gray
>
> ### Repository
> Display repository names in bold where appropriate

[Primer-F], "Iconography", the symbol set:

```
✓ 	Success
- 	Neutral
✗   Failure
+ 	Changes requested
! 	Alert
```

with the captions of its Do and Don't: "Use checks for success messages" / "Don't use checks for failure messages".

[Primer-C], "Help", a notation for usage text:

> #### Placeholder values
> Use angled brackets to represent a value the user must replace. No other expressions can be contained within the angled brackets.
>
>     gh pr view <issue-number>

> #### Optional arguments
> Place optional arguments in square brackets. Mutually exclusive arguments can be included inside square brackets if they are separated with vertical bars.

### 2h. Command line: the wording of the tool's own text

[Heroku], "Description":

> Topic and command descriptions should be provided for all topics and commands. They should fit on 80 character width screens, begin with a lowercase character, and should not end in a period.

[Heroku], "Naming the command":

> Generally topics are plural nouns and commands are verbs.
>
> … Never create a *:list command such as heroku config:list.

[GNU §4.4], the line [KB-cli] does not quote:

> Error messages from interactive programs, and other messages such as usage messages, should start with a capital letter. But they should not end with a period.

[clig], "Errors":

> Signal-to-noise ratio is crucial. … If your program produces multiple errors of the same type, consider grouping them under a single explanatory header instead of printing many similar-looking lines.

[clig], "Subcommands":

> Don’t have ambiguous or similarly-named commands. For example, having two subcommands called “update” and “upgrade” is quite confusing.

[Primer-F], "Scriptability", what differs in output that goes to a pipe:

> - No color or styling
> - State is explicitly written, not implied from color
> - Tabs between columns instead of table layout, since `cut` uses tabs as a delimiter
> - No truncation
> - Exact date format
> - No header

## 3. What the examples share

The [KB-entries] shape holds for every wording entry above: a headword, the
rule in the imperative, examples, a reason in a clause, exceptions after.
The token, word-list and CLI sources add the following.

1. **A name that other places use to refer to the entry.** A token's name is
   how every screen and every file asks for it ("We use them in place of
   hard-coded values", [SLDS]); `color.app` is called, not re-specified, in
   each Heroku command. The name is built from the general to the particular
   ([SD]: "color_background_button_error"; [SLDS]: `$color-background-alt`).
   *Required* in [DTCG §5.1].
2. **A value: the exact form.** A colour; for wording, a form with slots
   ([G-err]'s "[Name of directory]", [Primer-C]'s `<issue-number>`, GNU's
   `program: message`); for a CLI noun, a colour and a prefix glyph
   (`⬢ myapp`). *Required* in [DTCG §5.1] and [Theo].
3. **A purpose: what the entry is for and where it is used.** [DTCG]'s
   `$description` "explaining the token's purpose"; [SLDS]'s one line per
   token ("Default background color for the whole app."). Where a group of
   entries shares a scope, the scope is stated once, as a rule, over the
   group ([SLDS]: "for background colors only"). Word-list entries scope by
   audience ([MS-wl]: "for a general audience" / "for a technical
   audience"); GNU scopes by kind of program (interactive or not).
   *Optional* in [DTCG], but present on every [SLDS] row read.
4. **A value given by reference to another entry.** [DTCG §3.8], [Theo]'s
   `{!primary_color}`, [Heroku-color]'s `app` built on `heroku`. A chain of
   them resolves to one value ([DTCG §7.2.2]). The general entry holds the
   value; the particular entry says what it is for and points at the general
   one. *Optional* everywhere.
5. **A kind.** [DTCG]'s `$type`, [Theo]'s required `type` and `category`.
   Tools read it; no wording guide has one, unless its section headings
   ("Buttons", "Error messages") count.
6. **Withdrawal points at the replacement.** [DTCG §5.2.4]'s `$deprecated`
   string, [MS-wl]'s "Use *run* instead". *Optional.*
7. **The word list: one entry per word, the right form keyed by its
   grammatical role or situation.** "login (noun, adjective), log in (verb)"
   ([MC-words]); "*Cancel:* use for requests and processes" ([MS-wl]).
8. **A CLI style guide is the same two kinds of entry, for a terminal.**
   Rendering entries for the product's nouns ([Heroku] colours, [Primer-C]
   "Branches", the symbol set) and wording entries for the tool's own text
   ([Heroku] descriptions, [GNU] error case and period). Each CLI source
   pairs a rendering with a plain fallback: `app` is bare when colour is off
   ([Heroku-color]); [Primer-F] says "State is explicitly written, not
   implied from color".

Where the sources disagree:

- **Case of a message.** [GNU] lowercases a message after `program:` and
  capitalizes an interactive one; [Heroku] lowercases descriptions;
  [GOVUK-err] and [G-err] use sentence case. All agree on *no final period*
  for a tool's one-line text ([GNU], [Heroku]); [G-err]'s course examples
  end in periods, being sentences in a paragraph. As [KB-entries] says,
  each is the guide's own choice.
- **Whether the purpose is required.** [DTCG] makes it optional; [Theo]
  makes `category` required and has no description; [SLDS] shows one on
  every row. A wording entry in [KB-entries] carries its purpose in the
  rule sentence or not at all.
- **Rule or value first.** Token sources lead with the value and add a
  purpose; wording sources lead with an imperative rule and show the value
  in examples. [Primer-C] does both in one line: "Display branch names in
  brackets and/or cyan" is a rule whose object is a value.

Where I disagree with [KB-entries]: it says the headword "names what is
governed" so "a writer finds the entry from what they are about to write".
That holds for a guide read by people. Token sources show a second use the
entry has, which this project needs: the name is what *other entries and
screens cite*, so it must stay fixed while its value changes. In this
project the identifier does that job, and the title carries the headword.
[KB-entries] also lists "one rule to an entry; an entry may gather a family
of them". The token sources split finer: one value to an entry, a group
rule above. Section 5 shows that the standing SG records bundle.

## 4. What a style guide record is for, and what it keeps out

From the sources, and the rework.org ruling "No interface decision records"
(2026-11-27): "the reusable parts screens are put together from … and the
rules that apply to every message". A style guide record holds **one
reusable decision about how something is presented or worded, stated once,
so that every UI record that needs it cites it** ("Cite, never restate",
same ruling). The token sources show why: a value written in two places
drifts; a value named once and referred to cannot ([SLDS]; [G-err]: "the
same problem must generate the same error message").

What it keeps out, and where that goes instead:

- **What a word means.** [MS-wl]'s "argument vs. parameter" defines two
  words before it rules on them. In this project the meaning is a term's
  (UL). An SG record uses the term and says only how it is written or shown.
  Example: `UL-66: Record name` (Record management) says a record name is
  "A record's identifier and its title, together"; how the two are joined in
  print (`ID: Title`) is a presentation decision, and no record holds it
  today (section 5).
- **Which word to use for a concept.** The word list's "Use *run* instead"
  is, here, the ubiquitous language: a term has one word. A list of words to
  avoid has no place yet (Open questions).
- **Which screen shows what, at which step.** UI records, which cite steps
  by key. A style guide record names no step. ([Primer-C]'s "Detail views",
  "Empty states" and "Help pages" are screen patterns; the other researchers
  cover component pages.)
- **What the system does.** Behaviour is a use case's (rework.org,
  2026-11-27: "a component does nothing of its own").
- **When something is allowed or refused.** A business rule. A style guide
  record words the refusal; the business rule decides it.
- **A format a script reads.** [KB-cli]: the machine form is promised stable
  and described field by field. That is an I/O record. [Heroku]'s "do not
  change their inputs and stdout after general availability" and
  [Primer-F]'s pipe output are stability promises, an I/O matter. The style
  guide record holds the human form, which "may change" ([KB-cli]).
- **Which stream and exit status.** Stdout, stderr and the exit status are
  each a command's I/O ([KB-cli]'s POSIX headings). A rule that every
  diagnostic goes to stderr could be stated once, but it is a contract with
  scripts, not a presentation choice (Open questions).
- **The reason, at length.** A reason is one clause ([KB-entries]). An
  argument that weighs options is an architectural decision.

## 5. This project's standing style guide records, measured against section 3

`./recs-db projection SG` gives three, all accepted 2026-12-07 by TRF-118;
none proposed:

- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`

The shape they share, unwritten:

1. The **title** is the rule as a headline, in the indicative. Its subject
   is the headword ("A question card", "A citation", "A reply"), so the
   projection reads as an index of headwords.
2. The **text opens with the rule in the imperative** ("Present…", "Write…",
   "In a reply to the record keeper: …"), then constraints as a list (SG-1,
   SG-3) or in sentences (SG-2).
3. **Terms in double brackets** (`[[UL-80][citation]]`), so each word the
   rule governs carries an edge to its term.
4. **"Recommended:" then "Not recommended:"**, each an indented block, on the
   made-up prefix EX. SG-1 adds a line on why each bad one is bad; SG-2 and
   SG-3 append the reason to the bad line ("…, with no bounded context").
5. **One builds on another by citing it.** `SG-3: A reply cites…` says "Each
   citation is written as [[SG-2][…]] gives", with a `cites` edge. This is
   [DTCG §3.8]'s alias exactly: SG-3 uses SG-2's value and does not restate
   it.

Where they depart from the sources:

- **Length.** [KB-entries] counts 15 to 80 words before the examples. SG-1
  runs to about 350, SG-3 to about 290, SG-2 to about 130. SG-3 holds five rules in one record
  (first reference to a record, first reference to a section, later
  references, records not yet stored, quoting). [KB-entries] allows a
  family under one headword; token sources would split them.
- **No stated scope in SG-2.** SG-3 opens "In a reply to the record keeper";
  SG-1 is for "the example the record keeper decides from". SG-2 says not
  where a citation is written this way. A code comment cites a record too,
  by another rule (AGENTS.md, "How to work on the reification": "by its
  record name and the section carrying the claim"), and SG-2 does not say
  whether it binds there.
  The sources state scope ([SLDS]'s group rule, [GNU]'s interactive or not).
- **Reasons are rare.** Only SG-1 gives one ("The first gives its outcome in
  its name"). The sources give one clause where there is a reason.
- **No exceptions.** None of the three has any.
- **Every SG record is about the reply. None is about recs-db's output.**
  This project's interface is a command line, and the CLI sources' kind of
  entry, a fixed rendering for each of the product's own nouns ([Heroku]
  `color.app`, [Primer-C] "Branches"), is missing. recs-db has such
  renderings, in code: `name(id, title)` gives `"#{id}: #{title}"`,
  `sections(keys)` gives ` §a, §b`, `status_note` gives ` (Status)`
  (`recs_db/lib/recs_db/cli.ex`, lines 286 to 319). UI records restate
  them instead of citing one record:
  - `UI-35: The reply recs-db gives when a proposal is revised` says "Each
    record name in it is written in plain text, as TRF-7: Define a quote
    is."
  - `UI-34: The reply that tells the record keeper why a write rule refused a change`
    says "Each citation in it is written as `EX-1 §2: A loan is renewed at
    most twice` is", and has no edge to `SG-2: A citation gives…`; `UI-38:
    The reply that brings the record keeper a question` cites SG-2 for the
    same thing.

  This is the drift [SLDS] and [G-err] warn of, and what the 2026-11-27
  ruling ("cite, never restate") forbids.
- **The rule "no message ends in a period"**, named in that ruling as a
  style guide example and published by [GNU], [Heroku] and the Windows
  guidelines ([KB-entries]), is in no record. recs-db's messages follow it
  ("no record XX-1", "cannot reach the service: …"), lowercase as [GNU]
  asks, while the reply in `UI-34` ends its sentences in periods: a reply
  and a message are two scopes, which is what a scope line would make plain.
- **No deprecation field, and none needed.** The store's supersession and
  lineage do what `$deprecated` does, and better: the successor is an edge,
  not a string.

## 6. A candidate form

*Candidate. The record keeper decides.* It keeps the shape SG-1 to SG-3
already share, and adds from the sources the scope, the form with slots,
the reason clause, the exceptions, and building on another record by
citation.

The text, in the order a writer fills it:

1. **The rule** (required). One or two sentences in the imperative. It names
   what it governs by its term in double brackets, as the headword; the
   title states the same rule as a headline with that term as its subject.
   One rule to a record; a family of rules on one headword stays together
   only where they cannot change apart (the UI granularity ruling,
   2026-11-27, applied here). *Why:* [KB-entries], and every standing SG
   record.
2. **Where it applies** (required). In which text the rule holds: a reply to
   the record keeper, recs-db's output for people, an error message, a code
   comment. In the rule's first clause ("In a reply to …") or a sentence of
   its own. *Why:* [SLDS]'s group rule, [GNU]'s interactive or not,
   [MS-wl]'s audiences; SG-2 lacks it and two rules for citations already
   exist side by side.
3. **The form** (where the text varies). The exact form, with each slot in
   square brackets, as the UI records already write templates ("Say
   '[record name of the proposal] revised at [version]'"). *Why:*
   [DTCG §5.1]'s required value; [G-err]'s and Microsoft's templates;
   [GNU]'s `program: message`.
4. **What it builds on** (where it uses another). One line per style guide
   record whose form this one uses: "Each [thing] in it is written as
   [[SG-n][…]] gives." Never the other record's form restated. *Why:*
   [DTCG §3.8]; SG-3 already does it.
5. **The reason** (optional). One clause. *Why:* [KB-entries].
6. **Exceptions** (optional). After the rule, one sentence each. *Why:*
   [KB-entries]; [MS-wl]'s "Use *abort* for a technical audience only if…".
7. **"Recommended:"** (required), one or more indented blocks, whole values
   a writer can copy, on a made-up prefix.
8. **"Not recommended:"** (where a wrong form is likely), one or more
   blocks, then one line on what makes each wrong. *Why:* SG-1;
   [G-err]; [KB-entries].

Left out, and why: a type or category field ([DTCG] `$type`): the store's
kind (SG) and the term the rule names do that job. A deprecated field: the
store's lineage does it. A version: the store gives every record one.

### Example 1: the smallest entry, one rendering of one noun

```
X-8: A loan's due date in lend's output is the day, the month's name and the year

In lend's output for people, write a [[X-40][due date]] as the day, the
month's full name and the four-digit year, with no comma and no ordinal.
Form: '[day] [month] [year]'.
Because a borrower reads it, and a numeric date reads two ways.

Recommended:

    4 June 2027

Not recommended:

    04/06/2027
    June 4th, 2027

The first reads as 4 June or 6 April; the second has an ordinal and a comma.
```

### Example 2: an entry built on another

```
X-9: A diagnostic from lend names the program, then says what happened and what to run, with no final period

In lend's output for people, write each diagnostic as 'lend: ' and a
message that starts in lowercase, says what happened, then what to run, and
does not end in a period.
Form: 'lend: [what happened]; run [command]'.
Each due date in it is written as [[X-8][X-8: A loan's due date in lend's output is the day, the month's name and the year]] gives.
Exception: where nothing the borrower runs would help, the message ends at what happened.

Recommended:

    lend: Dune was due on 4 June 2027; run 'lend renew dune'
    lend: no book "Dume"

Not recommended:

    Error: Loan overdue.
    lend: Dune was due on 04/06/2027; run 'lend renew dune'

The first gives no program, no book and no way on, and ends in a period; the
second writes its date against X-8.
```

`X-9` holds no date form of its own: a change to `X-8` reaches every
diagnostic through the edge, as a change to `{base.primary}` reaches
`{semantic.link}` ([DTCG §7.2.2]).

## 7. Open questions

1. Does the style guide record's form go in an I/O record, as the four
   existing forms do (`IO-74: A business rule's text opens with its rule and numbers its examples`
   and its siblings), and does recs-db read it?
2. Is "where it applies" required, and is a scope a phrase in the rule or a
   sentence of its own?
3. Should `SG-1`, `SG-2` and `SG-3` each take a successor that splits a
   record holding several rules into one rule each, or does a family under
   one headword stay?
4. Does recs-db's own rendering of a record name, a section list and a
   status (`ID: Title`, `§a, §b`, ` (Status)`) become style guide records
   that `UI-34`, `UI-35` and their siblings cite in place of restating it?
5. Does "no message ends in a period" become a style guide record now, and
   with which scope (recs-db's messages only, or the reply too)?
6. Is the choice of stream and exit status a style guide matter, or an I/O
   matter of each command?
7. Where does a list of words to avoid live, given that a term has one word
   and its synonyms are no record's today?
8. The project lacks a word for a style guide record whose value another one
   uses by citation (the sources' "alias" or "reference"); is one needed, or
   does "cites" suffice?
9. Do the examples in a style guide record become citable sections, as a
   business rule's numbered examples are, so a UI record can cite one?
