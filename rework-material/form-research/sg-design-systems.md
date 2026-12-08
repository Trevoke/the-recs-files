# The form of a style guide record, from design systems' component pages

Research for the record keeper on the form of a style guide record (SG),
from one angle: how published design systems write the page for one
reusable interface element. Two other studies cover CSS methodology and
pattern libraries, and design tokens and content style guides. Nothing here
is decided. Section 6 is a candidate.

This builds on three knowledge base entries and does not repeat them:

- `published-style-guide-entries-state-one-rule-under-a-headword-in-a-sentence-or-two-with-an-example.org`
  (one rule under a headword, imperative, with Recommended and Not
  recommended). It quotes the "How it works" wording rule of GOV.UK's
  Button; this study reads the whole Button page and five other systems.
- `design-system-decision-records-borrow-the-adr-form-and-point-at-components-not-use-cases.org`
  (decisions about a design system are ADRs that point at components).
- `cockburns-ui-spoke-holds-the-user-interface-design-that-satisfies-the-use-cases.org`
  (Cockburn says nothing on style guides).

Where this study disagrees with the first entry, it says so in section 3.

## 1. Sources

All read 2026-12-08. Each page was fetched with `curl` and quoted from a
`w3m -dump` text conversion of the saved HTML, exactly, except where noted.
A list item is shown with a leading dash. Analysis under a quote is this
study's.

| Cite | Source | URL | Note |
|---|---|---|---|
| [GOV.UK Button] | GOV.UK Design System, "Button", OGL v3.0 | https://design-system.service.gov.uk/components/button/ | |
| [GOV.UK Error message] | same, "Error message" | https://design-system.service.gov.uk/components/error-message/ | |
| [GOV.UK Notification banner] | same, "Notification banner" | https://design-system.service.gov.uk/components/notification-banner/ | |
| [GOV.UK Summary list] | same, "Summary list" | https://design-system.service.gov.uk/components/summary-list/ | |
| [GOV.UK Components] | same, "Components" overview | https://design-system.service.gov.uk/components/ | |
| [GOV.UK Patterns] | same, "Patterns" overview | https://design-system.service.gov.uk/patterns/ | |
| [GOV.UK Check answers] | same, "Check answers" pattern | https://design-system.service.gov.uk/patterns/check-answers/ | |
| [USWDS Alert] | U.S. Web Design System, "Alert" | https://designsystem.digital.gov/components/alert/ | |
| [USWDS Button] | same, "Button" | https://designsystem.digital.gov/components/button/ | |
| [USWDS Components] | same, "Components" overview | https://designsystem.digital.gov/components/overview/ | |
| [USWDS Patterns] | same, "Patterns" overview | https://designsystem.digital.gov/patterns/ | |
| [Carbon Notification] | IBM Carbon, "Notification", Usage tab, © IBM 2026 | https://carbondesignsystem.com/components/notification/usage/ | Images not read; their captions are quoted |
| [Carbon Tag] | same, "Tag", Usage tab | https://carbondesignsystem.com/components/tag/usage/ | |
| [Polaris Banner] | Shopify Polaris, "Banner", source `polaris.shopify.com/content/components/feedback-indicators/banner.mdx` | https://raw.githubusercontent.com/Shopify/polaris/main/polaris.shopify.com/content/components/feedback-indicators/banner.mdx | The site address (polaris-react.shopify.com) now redirects to shopify.dev, which shows no component guidance. Read from the page's source file in Shopify's public repository, not from a rendered page |
| [Atlassian Section message] | Atlassian Design System, "Section message", Usage | https://atlassian.design/components/section-message/usage | |
| [Atlassian Lozenge] | same, "Lozenge", Usage | https://atlassian.design/components/lozenge/usage | |
| [Material Snackbar 2019] | Material Design, "Snackbars", Wayback Machine snapshot of 2019-06-05 | https://web.archive.org/web/20190605061234/https://material.io/design/components/snackbars.html | Material 2 as it stood in 2019, not the current page. Videos and images not read |

Not reached:

- Material Design 3 (`m3.material.io/components/snackbar/guidelines`) and
  Material 2 (`m2.material.io/components/snackbars`) return only "This
  website requires JavaScript." Wayback snapshots of 2020 and 2021 are
  the same script shell. Only the 2019 static page was read.
- Polaris's current guidance on shopify.dev was not read; the
  `polaris-react.shopify.com` addresses redirect to a Shopify developer
  index.
- Each system's code, props and specification tabs were not read, except
  where the usage page quotes them.

Nothing here is secondhand.

## 2. What the sources give

### GOV.UK Button: a name, an example, when to use it, how it works, then one heading per variant

The page opens with a rendered example and its code ("Save and continue"),
then:

> When to use this component
>
> Use the button component to help users carry out an action like starting an application or saving their information.
>
> How it works
>
> Write button text in sentence case, describing the action it performs. For example:
>
> - ‘Start now’ at the start of your service
> - ‘Sign in’ to an account a user has already created
> - ‘Continue’ when the service does not save a user’s information
> - ‘Save and continue’ when the service does save a user’s information
> [...]
>
> Align the primary action button to the left edge of your form.
> [GOV.UK Button]

Then a heading per variant, each with when to use it and its example:

> Default buttons
>
> Use a default button for the main call to action on a page.
>
> Avoid using multiple default buttons on a single page. Having more than one main call to action reduces their impact, and makes it harder for users to know what to do next.
> [GOV.UK Button]

> Warning buttons
>
> Warning buttons are designed to make users think carefully before they use them. They only work if used very sparingly. Most services should not need one.
> [...]
> Only use warning buttons for actions with serious destructive consequences that cannot be easily undone by a user. For example, permanently deleting an account.
> [...]
> Do not only rely on the red colour of a warning button to communicate the serious nature of the action. This is because not all users will be able to see the colour or will understand what it
> signifies. Make sure the context and button text make clear what will happen if the user selects it.
> [GOV.UK Button]

A state, written as a variant:

> Disabled buttons
>
> Disabled buttons have poor contrast and can confuse some users, so avoid them if possible.
>
> Only use disabled buttons if research shows it makes the user interface easier to understand.
> [GOV.UK Button]

A behaviour, with its reason:

> Stop users from accidentally sending information more than once
> [...]
> If you are working in production and research shows that users are frequently sending information twice, you can configure the button to ignore the second click.
> [GOV.UK Button]

The page ends with "Research on this component" ("Testing on GOV.UK has
shown that using green as the colour of start buttons improved
click-through rates."), a "Recent changes" table by release, and "Help
improve this component".

- Variants and states share one shape: a heading, when to use it, a
  rendered example.
- Accessibility has no section of its own. It sits inside the variant it
  concerns ("Do not only rely on the red colour…").
- The wording examples each name a situation by kind ("at the start of
  your service", "on a Check answers page"), never a particular page.

### GOV.UK Error message: when not to use, with what to use instead

> When to use this component
>
> Show an error message next to the field and in the Error summary component when there is a validation error.
>
> Use standard messages for different components.
>
> When not to use this component
>
> Do not use error messages to tell a user that they are not eligible or do not have permission to do something. Or to tell them about a lack of capacity or other problem the user cannot fix - because
> the problem is with the service rather than with the information the user has provided.
>
> Instead, take the user to a page that explains the problem (for example, telling them why they’re not eligible) and provides useful information about what to do next.
> [GOV.UK Error message]

"How it works" gives placement and behaviour ("put the message in red after
the question text and hint text"; "Do not clear any form fields when
showing the Error message component"), then the accessibility mechanism:

> To help screen reader users, the error message component includes a hidden ‘Error:’ before the error message. These users will hear, for example, “Error: The date your passport was issued must be in
> the past”.
> [GOV.UK Error message]

Then five wording headings: "Match up error messages to labels", "Be clear
and concise", "Be consistent", "Be specific", "Use instructions and
descriptions". One of them:

> Do not use:
>
> - technical jargon like ‘form post error’, ‘unspecified error’ and ‘error 0x0000000643’
> - words like ‘forbidden’, ‘illegal’, ‘you forgot’ and ‘prohibited’
> - ‘please’ because it implies a choice
> - ‘sorry’ because it does not help fix the problem
> - ‘valid’ and ‘invalid’ because they do not add anything to the message
> - humourous, informal language like ‘oops’
> [GOV.UK Error message]

And it hands the exact words to the places that use the element:

> Use template messages for common errors on:
>
> - Addresses pattern
> - Character count component
> - Checkboxes component
> - Date input component
> [...]
> [GOV.UK Error message]

- The component gives the rules for any error message's words. The exact
  words for each field live on the page of the component or pattern that
  uses it. This is the split rework.org draws between a style guide record
  and a UI record.
- "When not to use" names the situation and what to do instead.

### GOV.UK Notification banner: when not to use, against the other components

> When not to use this component
>
> Use notification banners sparingly. There’s evidence that people often miss them, and using them too often is likely to make this problem worse.
>
> If the information is directly relevant to the thing the user is doing on that page, put the information in the main page content instead. Use an Inset text component or Warning text component if it
> needs to stand out.
>
> Do not:
>
> - use a notification banner to tell the user about validation errors - use an Error message component and Error summary component instead
> - show a notification banner and an Error summary component on the same page - just show the error summary
> [GOV.UK Notification banner]

Its accessibility rules sit under the variant they concern, each tied to a
WCAG criterion:

> - use headings like ‘Success’ - so that you’re not relying on colour alone to convey meaning – to meet WCAG 2.2 success criterion 1.4.1 Use of colour
> - use the same heading for green notification banners within the same service - so that you’re identifying components that work in the same way consistently – this is to meet WCAG 2.2 success
>   criterion 3.2.4 Consistent identification
> [GOV.UK Notification banner]

### GOV.UK Summary list: the one page that names where it is used

> When not to use this component
>
> The summary list uses the description list (<dl>) HTML element, so only use it to present information that has a key and at least one value.
>
> Do not use it for tabular data or a simple list of information or tasks, like a Task list component. For those use a <table>, <ul> or <ol>.
>
> How it works
>
> Each row of a summary list is made up of a:
>
> - ‘key’ that’s a description or label of a piece of information, like “Name”
> - ‘value’ which is the piece of information itself, such as “John Smith”
> [GOV.UK Summary list]

Under "Research on this component":

> This component was developed and tested by the Government Digital Service as part of the check answers pattern.
>
> The Department for Education contributed the summary card. It’s being used in some of their services, such as:
>
> - Apply for teacher training, used by the general public
> - Register trainee teachers, used by people that work for training providers
> [GOV.UK Summary list]

- Of all the pages read, this is the only one that names services that use
  the element. It names them as research evidence, not as a maintained
  list.

### GOV.UK: components, patterns and pages are three kinds of page

> Components are reusable parts of a user interface. Using pre-built, core elements allows government teams to build consistent services.
>
> You can also use the individual components in different patterns and contexts. For example, you can use the Text input component to ask for an email address, a National Insurance number or someone’s
> name.
> [GOV.UK Components]

> Patterns are best practice design solutions for specific user-focused tasks and page types.
> [...]
> Patterns often use one or more components and explain how to adapt them to the context.
> [GOV.UK Patterns]

The patterns index has three groups: "Ask users for…" (Addresses, Dates,
Names…), "Help users to…" (Check answers, Create accounts, Recover from
validation errors…) and "Pages" (Confirmation pages, Page not found pages,
Question pages…) [GOV.UK Patterns]. A pattern page has "When to use this
pattern" and "How it works", and it places components and gives their exact
words:

> make sure the ‘submit’ button clearly shows the action it performs – for example, ‘Change your tax details’ or ‘Send your claim form’
> [GOV.UK Check answers]

- A component page says how the element is built and what its words follow.
  A pattern or page says which elements a task's page uses and what they
  say. The pattern points at the component; the component mentions the
  pattern only as an example of use ("to summarise a user’s responses at
  the end of a form like the Check answers pattern" [GOV.UK Summary list]).
- "Help users to…" names a user's goal. It is the nearest a design system
  comes to a use case. Its page is the nearest to a UI record.

### USWDS Alert: a one-line definition, when to use, when to consider something else, usability, accessibility, variants

> Alert
>
> An alert keeps users informed of important and sometimes time-sensitive changes.
>
> Passed WCAG 2.1 AA
> [USWDS Alert]

> When to use the alert component
>
> - System status messages. An alert may be a notification that keeps people informed of the status of the system and may or may not require the user to respond. Such notifications may be errors,
>   warnings, and general updates.
> - Validation messages. An alert may be a validation message that informs a user they just took an action that needs to be corrected or a confirmation that a task was completed successfully.
>
> When to consider something else
>
> - Long forms. On long forms, always include in-line validation in addition to any error messages that appear at the top of the form.
> - Destructive actions. If an action will result in destroying a user’s work (for example, deleting an application) use a more intrusive pattern, such as a confirmation modal dialogue, to allow the
>   user to confirm that this action is what they want.
> [USWDS Alert]

> Usability guidance
>
> - Create short and clear alert titles. The alert heading should include the alert type and can provide more about the alert, but shouldn’t include more than one line of text. Add any additional
>   alert details in the body text of the alert.
> [...]
> - Be polite. Be polite in error messages — don’t blame the user.
> [USWDS Alert]

> Accessibility guidance
> [...]
> - Start the alert’s text with a word describing the alert type. Specify the type of alert in the first word of its text. Depending on the type of alert component (informative, warning, etc.), that
>   text may be set as heading or body copy. Users should be able to understand the purpose of the alert without relying solely on its color or the shape of its icon.
> - Use the appropriate alert type.
>     - Informative: Non-critical information, such as status. [...]
>     - Warning: Potentially critical information that might impact the experience or require action.
>     - Success: Information that indicates an action was successful.
>     - Error: Information that indicates an action failed.
>     - Emergency: Critical, high-priority information that will impact the experience and might require immediate action.
> [USWDS Alert]

A variants table (".usa-alert--error  Display an error status alert.",
".usa-alert--slim  Display a slimmer version of the alert.", …), an
accessibility test status ("9 tests … Passed: 3 … Conditional: 6"), and a
"Latest updates" table by date close the page. The Button page has the same
headings; its "When to consider something else" is "Linking between a
site’s pages. Use regular links instead." [USWDS Button].

- Every bullet opens with a bold-face headword, then the rule. Each bullet
  is an entry of the shape the first knowledge base entry describes, and the
  component page is a gathering of them.
- USWDS's accessibility rule is the one this project needs most for plain
  text: the type is said in a word, not carried by colour or icon alone.

### Carbon Notification: variants, a lettered anatomy, a status table, content per element of the anatomy

> Notifications are messages that communicate information to the user. The four variants of notifications are toast, inline, actionable, and callout.
> [Carbon Notification]

> When to use
>
> Use notifications to inform users of updates or changes to system status. Communicating with users and providing immediate feedback are important for building trust. While notifications are an
> effective method of communicating with users, they are disruptive and should be used sparingly.
>
> For more context on when to use each notification variant, including modals, refer to the notifications pattern.
> [Carbon Notification]

> Anatomy
> [...]
> 1. Inline
>
> A. Icon
> B. Title
> C. Body content
> D. Close button
> [...]
> 4. Callout
>
> A. Icon
> B. Title
> C. Body content
> F. Link
> [Carbon Notification]

A status table gives each status its usage, colour, icon and the variants
it applies to:

> Error  Inform users of an error or critical failure and optionally block the user from proceeding until the issue has been resolved  Red  error filled  Inline, Toast, Actionable
> [Carbon Notification]

"Content" then gives the wording rules for each element of the anatomy:

> Title
>
> - The title should be short and descriptive, explaining the most important piece of information. For error messages, tell users what stopped or can’t be done in the title, for example “Server
>   instance unavailable”.
> - Don’t use a period to end a title.
> [...]
> Body content
>
> - Be concise; limit the content to one or two short sentences.
> - Don’t repeat or paraphrase the title.
> - Explain how to resolve the issue by including any troubleshooting actions or next steps. This is what IBM Style calls the “user action”. User actions are mandatory for error messages.
> [Carbon Notification]

Each variant then has its own "Formatting", "Sizing", "Placement" and
"Dismissal"; "Universal behaviors" gives mouse, keyboard and screen reader
interactions; the page ends:

> Related
>
> - Modal component
> - Notifications pattern
> - Inline link
> - Button
> - Form
> [Carbon Notification]

- The anatomy names each element once, with a letter. Content rules then
  hang off those names. The anatomy is what makes element-by-element
  wording rules possible.
- "Don’t use a period to end a title." is the rule rework.org gives as its
  example of a style guide rule ("no message ends in a period"), here held
  by one element of one component, not by every message.
- Carbon, like GOV.UK, keeps a pattern apart from the component and points
  from the component to it.

### Carbon Tag: when not to use, and states as a table

> When not to use
>
> - Do not use tags as links that direct you to an entirely different page or launch you from a current experience to a separate tab
> - Avoid using tags with multiple functions to prevent confusion and reduce accidental clicks
> [Carbon Tag]

> States
>
> The four tag variants have different states:
>
> - Read-only tags: enabled, disabled, and skeleton
> - Dismissible tags and operational tags: enabled, hover, focus, on click, disabled, and skeleton
> - Selectable tags: enabled, hover, focus, selected, disabled, and skeleton
> [...]
> Enabled  When a tag is live but a user is not directly interacting with it. This is commonly referred to as the default or normal state of the component.
> [...]
> Disabled When a user is not allowed to interact with the tag due to either permissions, dependencies, or pre-requisites.
> [Carbon Tag]

- Carbon alone of the six gives states a section of their own, separate from
  variants. A variant is chosen by the screen. A state is what the element
  shows as the condition around it changes.

### Polaris Banner: each example with when to use it, placement, content with Do and Don't, related components, accessibility

The page's front matter gives each example a title and a when-to-use line:

> - fileName: banner-critical.tsx
>   title: Critical
>   description: Use to communicate problems that have to be resolved immediately for merchants to complete a task. For example, you will show this banner for orders with high fraud risk. Seeing these banners can be stressful for merchants so be cautious about using them.
> [Polaris Banner]

The body:

> Informs merchants about important changes or persistent conditions. Use this component if you need to communicate to merchants in a prominent way. Banners are placed at the top of the page or section they apply to, and below the page or section header.
> [Polaris Banner]

> ## Best practices
>
> Banners should:
>
> - Be used thoughtfully and sparingly for only the most important information.
> - Not be used to call attention to what a merchant needs to do in the UI instead of making the action clear in the UI itself.
> - Not be the primary entry point to information or actions merchants need on a regular basis.
> [Polaris Banner]

Content guidelines are given by element (Title, Body content, Button and
links, Secondary body content), each with a Do and a Don't:

> ### Body content
>
> Body content should:
>
> - Be concise: keep content to 1 to 2 sentences where possible
> [...]
> - Avoid repeating the heading
> - Explain how to resolve the issue, particularly for warning and critical banners
>
> #### Do
>
> Your online store has a maximum of 20 themes. Delete unused themes to add more.
>
> #### Don’t
>
> You have reached your theme limit. Your online store has reached its maximum of 20 themes. To add more themes, delete themes you’re no longer using.
> [Polaris Banner]

> - Action-led: buttons should always lead with a strong verb that encourages action. To provide enough context to merchants use the \{verb\}+\{noun\} format on buttons except in the case of common actions like Save, Close, Cancel, or OK.
> [Polaris Banner]

> ## Related components
>
> - To inform merchants about a new feature or opportunity, [use callout cards](https://polaris.shopify.com/components/callout-card)
> - To group similar concepts together in the interface, [use a card](https://polaris.shopify.com/components/layout-and-structure/card)
> [Polaris Banner]

- "Related components" is "when not to use" turned around: each item names
  a situation and the other element for it.
- The Do and Don't are whole texts a writer copies, as in the first
  knowledge base entry. The wording has a slot template ("{verb}+{noun}").
- Polaris's accessibility section says what the element does for assistive
  technology (`role=”alert”` for critical and warning), not what the writer
  must do. That is code, not a rule for a writer.

### Atlassian Section message: usage, a numbered anatomy, accessibility, content guidelines, related

> Section message
>
> A section message is used to alert users to a particular section of the screen.
> [...]
> Use section messages let people know when:
>
> - taking a particular action may have potentially destructive consequences.
> - they need to take action to keep moving through an experience.
> - there are connectivity or authentication issues.
>
> Parts
> [...]
> 1. Icon and background color: These colors are set to the default that matches the message type. For example, warning messages are yellow with an exclamation point icon.
> 2. Title (optional): Titles should clearly indicate the purpose of the message.
> 3. Description: Describe the issue and any action the person needs to take to resolve it, if applicable. The message area will grow along with the length of the description but should be as succinct
>    as possible.
> 4. Actions (optional): One or more links that enable people to act on the section message content.
>
> Accessibility
>
> - Don't rely on color alone to convey the severity of the message. Ensure that the accompanying text clearly explains when the message is a warning or error.
> - For warning and error messages, always try to avoid dead ends and provide people with information on how to proceed to resolve the issue.
> [...]
> Content guidelines
>
> - Titles should clearly describe the issue or reason for the message.
> - Description text should be clear, concise, empathetic, and informative.
> - Use active verbs to guide people on any actions they need to take.
> - Avoid blame and accept if something is our fault. For example, "we're having trouble connecting" rather than "you're having connection issues."
> [...]
> Related
>
> - For messages with information affecting the whole site, use a banner.
> - For messages that appear after an event takes place, use a flag.
> - For smaller contextual messages about a specific part of the UI, use an inline message.
> [Atlassian Section message]

- The shortest full entry read: about 250 words, every section present.
- Each element of the anatomy says whether it is optional and what it holds
  in one line. That is the form of a field list in a data description.

### Atlassian Lozenge: Do and Don't pairs, and an element that does nothing of its own

> Use lozenges for important labels that need to be easily noticed — like workflow status (e.g. On track, In progress, Completed), system state (e.g. Live, Active, On, Disabled), priority (High, P1,
> Urgent), permissions (Locked, Read only, Private) and promotional labels (Premium, New, Try).
> [Atlassian Lozenge]

> Use lozenge when the label communicates a meaningful attribute.
>
> Lozenges should be used to indicate an important label that affects prioritization, action, interpretation or product understanding. They have higher visual prominence than a tag which should be used
> instead when the label is just descriptive metadata that helps classify, group, or filter information.
> [...]
> Do
>
> Use lozenges for workflow status, system state, priority, permissions, or promotional labels.
>
> Don’t
>
> Don't use lozenges for descriptive metadata that only classifies or categorizes — use a tag instead.
> [Atlassian Lozenge]

> Use lozenge dropdown trigger when interactivity is required
>
> Lozenges are non-interactive. If you require a lozenge that opens a dropdown menu, for example an inline status switcher, use a lozenge dropdown trigger.
> [...]
> Don’t add custom functionality to the lozenge.
> [Atlassian Lozenge]

- Each best practice is a heading in the imperative, a sentence or two, and
  a Do and Don't pair: the headword-rule-example shape, repeated within one
  component.
- "Lozenges are non-interactive" and "Don’t add custom functionality"
  match rework.org's "a component does nothing of its own". Here a design
  system says the same thing about one of its elements.

### Material Snackbar (2019): usage, principles, a when-to-use table against its neighbours, numbered anatomy with Do, Don't and Caution, behaviour, placement

> Usage
>
> Snackbars inform users of a process that an app has performed or will perform. They appear temporarily, towards the bottom of the screen. They shouldn’t interrupt the user experience, and they don’t
> require user input to disappear.
>
> Frequency
>
> Only one snackbar may be displayed at a time.
> [Material Snackbar 2019]

> When to use
>
> Snackbars communicate messages that are minimally interruptive and don’t require user action.
>
> Component Priority                   User action
> Snackbar  Low priority               Optional: Snackbars disappear automatically
> Banner    Prominent, medium priority Optional: Banners remain until dismissed by the user, or if the state that caused the banner is resolved
> Dialog    Highest priority           Required: Dialogs block app usage until the user takes a dialog action or exits the dialog (if available)
> [Material Snackbar 2019]

> Anatomy
>
> 1. Text label
> 2. Container
> 3. Action (optional)
> [...]
> Text labels are short, clear updates on processes that have been performed.
> [...]
> Don’t.
> Don’t place icons in snackbars. If your message needs an icon, consider using an alert.
> [Material Snackbar 2019]

> Action
>
> Snackbars can display a single text button that lets users take action on a process performed by the app. Snackbars shouldn’t be the only way to access a core use case, to make an app usable.
> [...]
> Caution.
> A dismiss action is unnecessary, as snackbar disappears on their own by default.
> [Material Snackbar 2019]

> Snackbars appear without warning, and don't require user interaction. They automatically disappear from the screen after a minimum of four seconds, and a maximum of ten seconds.
> [Material Snackbar 2019]

- The when-to-use table sets three neighbouring elements side by side on
  the two things that choose between them. It is "when not to use" for all
  three at once.
- "Caution" is a third label between Do and Don't: allowed, with a
  condition.
- "Shouldn’t be the only way to access a core use case" is the only line
  read in which a component page names a use case. It names use cases to
  keep the element from carrying one.
- The four-to-ten-second timing is behaviour the element has on every
  screen. Section 4 asks where this belongs.

## 3. What the examples share

Present on each page read (Y: a section of its own; i: inside another
section; -: absent):

| Section | GOV.UK | USWDS | Carbon | Polaris | Atlassian | Material 2019 |
|---|---|---|---|---|---|---|
| Name, then one sentence: what it is and what it is for | Y | Y | Y | Y | Y | Y |
| Rendered example at the top | Y | Y | Y | Y | Y | Y |
| When to use | Y | Y | Y | i (lede, per example) | Y (Usage) | Y |
| When not to use, with what instead | Y (Error message, Notification banner, Summary list; Button has none) | Y ("When to consider something else") | Y (Tag) / i (Related) | i (Best practices, Related components) | i (Don't, Related) | i (table, Don't) |
| Anatomy: each element of it, named, optional or not | i (prose; Summary list's key and value) | - | Y (lettered) | - | Y (numbered) | Y (numbered) |
| Variants | Y (a heading each) | Y (table) | Y (table) | Y (per example) | i | - |
| States | i (disabled, as a variant) | - | Y (table, Tag) | - | - | - |
| Wording rules | Y (in How it works; Error message's own headings) | Y (Usability guidance) | Y (Content, per element) | Y (Content guidelines, per element) | Y | i (per element) |
| Do and Don't, whole texts | i (inline "for example") | - | - | Y | Y | Y (with Caution) |
| Placement | i | - | Y | Y | - | Y |
| Behaviour (dismissal, timing, double click) | Y | - | Y | - | - | Y |
| Accessibility | i (under the variant) | Y | Y (tab) | Y | Y | - |
| Related elements | i (in When not to use) | - | Y | Y | Y | i (table) |
| Research behind it | Y | i (test status) | - | - | - | - |
| Change history | Y | Y | - (Changelog tab not read) | - | Y (tab) | - |
| Code, props, tokens | Y | Y | Y (tab) | Y | Y (tab) | - |
| The screens that use it | - (Summary list names services under Research) | - | - | - | - | - |

What each section holds:

- *Name and one sentence.* The name is the element's word ("Alert",
  "Lozenge"). The sentence is a definition, genus first ("An alert keeps
  users informed…", "A section message is used to alert users to a
  particular section of the screen."). All six have it, so all six treat it
  as required.
- *When to use.* The situations, by kind, never by page: "System status
  messages", "at the start of your service". All six.
- *When not to use.* The situations that look like this element's and are
  not, each with the element to use instead. GOV.UK and USWDS give it a
  heading; Atlassian and Polaris spread it across Don'ts and Related;
  Material sets neighbours in a table. In every system, the "instead" names
  another element of the same system.
- *Anatomy.* The elements, in order, each named, marked optional or not,
  with one line on what it holds. Three systems number them. Where the
  anatomy is named, wording rules hang off it ("Title … Don’t use a period
  to end a title").
- *Variants.* What the screen chooses: which kind of the element it places
  (error, warning, success; default, secondary, warning). Each variant has
  when to use it and its example.
- *States.* What the element shows as conditions change around it. Only
  Carbon separates states from variants. GOV.UK treats "disabled" as a
  variant.
- *Wording.* Rules for the words of each element of the anatomy, as
  imperatives with examples and, often, wrong forms. This is where the
  component page and the first knowledge base entry meet.
- *Accessibility.* Two kinds of rule are mixed: what the writer must do
  ("Start the alert’s text with a word describing the alert type", "Don't
  rely on color alone") and what the code does (`role="alert"`). Only the
  first kind is for a writer.
- *Related.* Other elements by name. Every system's component page points at
  other components and at patterns. None points at the screens that use it,
  except GOV.UK's Summary list, which names services as research evidence.
- *Research, change history, code.* Each system's own records of how the
  element came to be and how it is built.

Where they disagree:

- *One rule or a family.* The first knowledge base entry finds "one rule
  under a headword". A component page is a family of such rules under one
  headword, often thirty or more, grouped by element of the anatomy and by
  variant. The two are not in conflict: the entry's "Dates" also gathers a
  family. But a style guide record modelled on a component page holds many
  rules, and `UL-1: Record` (Record management) calls a record "a short
  statement of one truth about a system". Section 7 asks which way the
  record keeper wants.
- *Where accessibility sits.* GOV.UK puts it inside the variant; USWDS,
  Polaris and Atlassian give it a section; Carbon gives it a tab.
- *Where "when not to use" sits.* A section (GOV.UK, USWDS, Carbon Tag) or
  spread across Don't and Related (Polaris, Atlassian, Material).
- *Do and Don't.* Polaris, Atlassian and Material pair whole texts;
  GOV.UK and USWDS give rules with inline examples; Carbon gives rules only
  on the usage tab.

How they separate a reusable element from a whole screen:

- GOV.UK has three kinds of page. Components are "reusable parts of a user
  interface". Patterns are "solutions for specific user-focused tasks and
  page types" and "use one or more components and explain how to adapt
  them to the context". Pages ("Confirmation pages", "Page not found pages")
  are a group of patterns. USWDS likewise has components, patterns ("for
  common user interactions") and templates; Carbon points from Notification
  to a "Notifications pattern".
- The direction of the pointer is always from the larger to the smaller: a
  pattern names its components and their words; a component names a
  pattern only as an example of use. This matches `BR-66: A record has
  edges only to its own category and the categories its category points to`
  (§Rule), where a user interface points to style guides and a style guide
  points only to terms. Which screens use an element is the reverse edge,
  which `recs-db cited-by` already gives, and no design system writes it
  into the component's text either.
- The component gives the rules for the words; the pattern or page gives the
  words. GOV.UK's Error message gives "Be specific" and "Use instructions and
  descriptions", and hands the exact messages to "template messages for
  common errors on" each component and pattern that uses it.

## 4. What a style guide record is for, and what it keeps out

For: one reusable element that screens are made with, or one rule every
screen of a kind follows (rework.org, "Placement between UI and SG",
2026-11-27): how it is built from its elements, when to use it and when
not, its variants, the rules for its words, and an example of the right and
the wrong form.

Keeps out, each to the kind of record that holds it:

- *What the element does* (a button submits; a toast dismisses itself; a
  double click is ignored). rework.org, 2026-11-27: "a component does
  nothing of its own; what it does is behaviour, and lives in a use case".
  Atlassian's "Lozenges are non-interactive" agrees. The sources disagree
  among themselves: GOV.UK, Carbon and Material put behaviour on the
  component page. Section 7 asks about behaviour the element has on every
  screen, such as Material's four-to-ten-second timing.
- *Which screen shows it, and its exact words there.* A UI record. GOV.UK's
  Button examples ("‘Sign in’ to an account a user has already created") are
  a wording rule's examples, not a screen's words; the words on a given
  screen are the UI record's, as the Check answers pattern gives
  ‘Send your claim form’.
- *The screens that use it.* No text at all: the edges from UI records,
  read with `cited-by`. No design system keeps this list on the component's
  page as a maintained section.
- *What the data shown is.* A data description. Summary list's "key" and
  "value" are the element's anatomy, not the data in them.
- *A rule the system holds about the domain* (an error is shown when an
  answer is invalid). A business rule; the element gives how the error
  looks and reads.
- *A machine-readable form of the element* (the `--json` form of a listing).
  An I/O format. `BR-66 §Rule` gives a style guide no edge to an I/O
  format, so the style guide record cannot cite it; section 7 asks.
- *Why it was chosen, and the research behind it.* Not a decision record
  (rework.org, "No interface decision records"). A reason fits in one clause
  of the rule, as in the first knowledge base entry ("because not all users
  click").
- *Change history.* `recs-db lineage` and the successors in the store.
- *Code, props, tokens.* The reification. Tokens are the subject of the
  other study.
- *What the element's name means.* A term, in its bounded context. "Citation"
  is already `UL-80: Citation` (Record management), and `SG-2` gives its
  form.

## 5. This project's standing style guide records

`./recs-db projection SG` lists three, all accepted 2026-12-07 by TRF-118;
`--proposed` lists none.

- `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`
- `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`

`UI-38: The reply that brings the record keeper a question` cites all
three; `SG-3` cites `SG-2`. Each cites only terms besides, in double
brackets, as `BR-66 §Rule` allows.

The shape they share, unwritten:

1. A title that is a sentence, its subject the element ("A question card",
   "A citation", "A reply"), saying the rule it most holds.
2. A body that opens in the imperative ("Present", "Write", "In a reply to
   the record keeper:").
3. Where the element has elements of its own, an ordered list of them with
   what each holds: `SG-1` lists the name, the "Rule:" line, "Given",
   "When" and "Then", in order. This is an anatomy, written as Atlassian
   writes "Parts".
4. Further rules in a paragraph ("Give only what the rule turns on…").
5. A variant inside a rule, where there is one: `SG-1`'s options labelled
   (a) and (b); `SG-2`'s term given with its bounded context.
6. "Recommended:" and "Not recommended:" blocks of whole texts, invented on
   the prefix EX.
7. In `SG-1` only, one line on why each wrong form is wrong ("The first
   gives its outcome in its name; the second is not understood without the
   card."). `SG-3` gives the reason inside each wrong line ("as the reply's
   first reference to the record").

Against section 3:

- All three have the name and the rule. None has a "when to use" of its
  own; `SG-1` and `SG-3` fold it into their opening ("the example the
  record keeper decides from", "In a reply to the record keeper"). `SG-2`
  applies everywhere and needs none.
- None has a "when not to use". `SG-1` could: a question about what a term
  means has no card (`UI-38` says so, "Where the question is about what a
  term means, the reply goes from there to the question").
- `SG-1` has an anatomy; `SG-2` has one inline (record name, sections,
  backticks, one line); `SG-3` is a usage rule with no anatomy.
- None has states or accessibility. For text read in a terminal or by an
  agent, accessibility reduces to one rule the sources share: say the kind
  of message in words, not in colour or position alone (USWDS, Atlassian,
  GOV.UK's warning button).
- All three follow the Do and Don't of Polaris, Atlassian and Material
  better than any of those follow it themselves: each wrong form is a whole
  text a writer would plausibly produce.
- Their title states a rule, where a design system's is a headword
  ("Button"). This follows `UL-1: Record`'s "a title that states its
  substance"; a headword alone would not. The headword survives as the
  title's subject.
- Each element's name is a term or close to one: "citation" is
  `UL-80: Citation` (Record management); "question card" and "reply" are no
  term. A design system's component name is its most stable word; here it
  is either a term or an unrecorded word.
- None is a visual or structural element in the design-system sense
  (button, banner). `SG-2` and `SG-3` are content rules of the kind the
  first knowledge base entry studied; `SG-1` is a component page in
  miniature.

How the anatomy carries over to command-line output. `recs-db` already
prints recurring elements that more than one command shows, and no style
guide record holds them yet:

- *A record line*: `SG-1: A question card illustrates …`, shown by
  `projection`, `search`, `lineage`, `uses`, `cites` and `cited-by`.
  Anatomy: identifier, ": ", title; optional indent (under "Supersedes:" in
  `lineage`); optional trailing parenthesis, a status ("(Superseded)") or
  sections ("(at 1, 2)" in `search`); optional leading edge word ("uses",
  "cites"). Its variants are those optional pieces; when not to use: where a
  whole record is shown, use `show`'s heading form instead.
- *A refusal line*: `No record XX-999`, printed on stdout with exit status
  1. Anatomy: what was not found or refused, and the value given. Wording:
  no final period. But the empty listing of `proposals` prints
  `No open proposals.` with one. An SG record would settle that, as Carbon's
  "Don’t use a period to end a title" settles it for one element.
- *A citation*: `SG-2` already gives it, with an anatomy and variants.

States carry over as the conditions an output element shows differently
under: an empty listing, a terminal against a pipe, the default form against
`--json`. Accessibility carries over as "say the status in a word"
(`(Superseded)`, not colour). Placement carries over as order and stream
(stdout or stderr; first line or last). Exit status and stream are what the
command-line knowledge base entry (`published-cli-output-guidance-…`) puts
in each UI record; whether a style guide record holds them for an element
every command shows is in section 7.

## 6. A candidate form

A candidate, for the record keeper to decide. It keeps the standing
records' shape (section 5) and adds the sections every design system has
(section 3). The order is the order a writer fills it.

1. **Title.** A sentence: the element by its name, as subject, and the rule
   it most holds. Required. Why: `UL-1: Record` asks a title to state the
   substance; the name keeps the design system's headword.
2. **Opening.** What the element is, in one sentence, then when to use it,
   in the imperative ("Use a … where …"). Required. Why: all six systems
   open this way.
3. **Not for.** Each situation that looks like this element's and is not,
   one to a line, each with what to use instead, by its citation where it is
   another style guide record. Required where a neighbouring element exists;
   otherwise omitted. Why: four systems give it; the other two spread it
   across Don'ts.
4. **Anatomy.** Each element of it, in the order shown, one to a line:
   its name, "(optional)" where it is, what it holds and the rule for its
   words. Required where the element has more than one; omitted otherwise.
   Why: wording rules hang off named elements (Carbon, Polaris, Atlassian;
   `SG-1`).
5. **Variants.** Each kind of the element a screen may choose, with when to
   use it and how it differs. Optional.
6. **States.** What the element shows under each condition around it
   (empty, piped, `--json`), where that differs. Optional.
7. **Rules for the whole element.** Rules that bind no single element of the
   anatomy, each in the imperative, its reason in a clause where it has one.
   Accessibility rules go here, as rules for the writer, never for the code.
   Optional.
8. **Recommended:** one or more whole texts, invented, on a made-up prefix.
   Required.
9. **Not recommended:** the wrong forms a writer would plausibly produce,
   each whole, then one line on what makes each wrong. Required.

Kept out: behaviour, the screens that use it, a screen's exact words, the
data shown, the machine-readable form, research, history and code (section
4).

### Example 1: a listing line, for an invented library command line

```
X-8: A loan line gives the book, the borrower and the due date, on one line, in that order

A loan line shows one [[X-40][loan]] where a command lists loans. Use it
wherever a listing shows more than one loan.

Not for:
- a single loan a command has just changed: the command's own reply says what changed
- a loan shown with its renewals: [[X-9][X-9: A loan's history lists each renewal under the loan line]] gives it

Anatomy:
- the book's shelf mark, then ": ";
- the book's title, as the catalogue holds it;
- " (", the borrower's card number, ")";
- " due ", the due date, as day, month and year, "4 June 2027";
- (optional) " overdue", where the due date has passed.

Say overdue in the word, never by colour alone. Give no final period.

Recommended:

    QA76.9: Refactoring (card 1047) due 4 June 2027
    QA76.6: Dune (card 2210) due 1 March 2027 overdue

Not recommended:

    QA76.9  Refactoring  1047  2027-06-04
    Dune is due back on 1 March 2027.

The first drops the words that say which value is which; the second leaves
out the shelf mark and ends in a period.
```

### Example 2: a refusal line

```
X-12: A refusal line names what was refused, the value given and why, with no final period

A refusal line tells the borrower that a command did nothing, where the
cause is something they gave. Use it as the only line of a refused command.

Not for:
- a fault in the system that the borrower cannot fix: the command's reply says the library is unavailable, and names no value of theirs

Anatomy:
- the command's name, then ": ";
- what was refused, as a noun, "renewal";
- the value given, as the borrower gave it;
- " refused: ", then the reason, in the [[X-40][loan]]'s words.

Begin in lower case. Give no final period. Never say "please", "sorry" or
"invalid", which say nothing of the cause.

Recommended:

    shelf: renewal of QA76.9 refused: renewed three times already

Not recommended:

    Error: invalid request.
    shelf: Sorry, we could not renew this book. Please try again.

The first names neither the value nor the cause; the second apologises,
asks for a retry that will fail again, and ends in a period.
```

The refusal line's exit status and stream are left out of the example on
purpose; section 7 asks where they go.

## 7. Open questions

1. Does a style guide record hold one element with the whole family of its
   rules, as a design system's component page does, or one rule, as
   `UL-1: Record` (Record management) reads ("one truth")?
2. Must an element's name be a term in its bounded context before a style
   guide record names it, as "citation" is and "question card" is not?
3. Is "when not to use" a required section where a neighbouring element
   exists, or folded into "Not recommended"?
4. Does behaviour an element has on every screen, such as a fixed display
   time, belong in the style guide record, or in each use case that shows
   it?
5. Does the stream and exit status of an output element every command shows,
   such as a refusal line, belong in its style guide record or in each UI
   record that uses it?
6. Should a style guide record be able to cite the I/O format of its
   machine-readable form, which `BR-66 §Rule` does not allow today?
7. Is accessibility a required section for a project whose interface is
   text, or one rule ("say the status in a word") in the whole-element
   rules?
8. What word does the project want for the reusable element itself, which
   design systems call a "component" and rework.org calls a "building
   block", given that no term holds it?
9. Should the form ask that a style guide record be cited by at least one UI
   record before it is accepted, since rework.org says "a record with no use
   case that needs it has no reason to exist"?
