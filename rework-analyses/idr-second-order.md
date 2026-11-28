# Interface decision records: first- and second-order effects

(Subagent report, 2026-11-27, saved by the main session; condensed. Tags: [Cockburn], [Nygard], [rework], [prior art]; untagged = inference.)

## Per product
| Product | UI holds | IDR holds | Where it blurs |
|---|---|---|---|
| Emacs package | per step: command and key, buffer layout, transient menu, exact prompt/echo text, completion for a field cluster | Elisp key-binding conventions; faces inherit, theme decides colour; read-only views derive from special-mode; error text per manual; completing-read, framework left to user | most visual design is a decision to defer to an outside standard; "use transient" is also a dependency (ADR); UI shrinks to keys, layout, wording |
| Web app | views per step, screen flow, field clusters, control per step, refusal wording, snapshots | tokens (constraint, not values), component library use, error-message writing, density, dark mode, accessibility level | accessibility is a requirement with fit criterion, lands in IDR by elimination; component library is ADR and IDR |
| CLI tool | per step: --help text, human output layout, prompts, stderr refusal wording | option conventions (POSIX/GNU, clig.dev), colour only on tty / NO_COLOR, data stdout / messages stderr, error wording | flags and output have human and script readers; exit codes and --json are IO; triage order (UI before IO) decides, not nature |
| Recs files | per step of UW-20261028-838j: reply shape (card frame, options), refusal wording | how every reply is written: speak the UL (ADR-20261015-q54w), cite by title, one situation at a time, define by defining; most of AGENTS.md "How to talk to the record keeper" | conversation is the domain; "cite by title" is IDR, BR and part of q54w at once |

The split holds where a team designs screens (web); thins where the platform owns the look (Emacs); merges with IO where a person and a script read one surface (CLI); merges with BR where presentation is the product (recs files).

## First-order effects
- FO1 UI records narrow to step-linked design; a style rule is no longer UI.
- FO2 New category in Nygard form: prefix, form check write rule, projection/query, triage question, skill text.
- FO3 What a person sees has two homes, chosen by scope; interface trade-offs get a form, UI records still have none.
- FO4 Some UI tests assert an IDR (no trailing period, NO_COLOR, cite by title).
- FO5 IDR→governed relation must be represented: listed edges or stated scope.
- FO6 IDRs reusable across products.
- FO7 Platform conventions become IDRs deferring to an outside standard.

## Second-order effects
1. Adopting projects' AGENTS.md become copies nothing updates (FO2 + AGENTS.md keeps "how to talk"; ADR-20261015-v56a keeps recs files apart from projects).
2. IDRs become the place for reasons (FO3 + no reason line): one-step IDRs multiply; split drifts to "argued about or not".
3. A scope takes in new records unchecked (FO5; kind 1): new log buffer binds g, conflicts with special-mode IDR unseen unless context gathers IDRs by scope.
4. One style change forces many supersessions (FO1): "error:" → "stone:" prefix falsifies every UI record with refusal wording.
5. The test rule must widen to "UI record or IDR" (FO4), else copies.
6. IDRs gain examples and turn into BRs (FO2 + only BRs have examples; examples followed more than rules [prior art]); IDR changes reach no BR example in step 3.
7. Sharing IDRs needs one database and copies interests per product (FO6 + vision reach).
8. Deferring to an outside standard loses its premise silently (FO7; kind 7); guard: KB entry pinning version.
9. A CLI keeps IO, UI and IDR records for one flag; keeper folds into IO.
10. Kickstart drafts UI before any IDR exists, style inline, then superseding all (kind 2); drafting IDRs first reverses Cockburn's order [Cockburn d99 p.87].

## Nygard's form
Gains: Context/Consequences hold trade-offs; Status fits. Strains: pictures and Good/Bad pairs; granularity (one per rule = boilerplate, one per guide breaks SRP); no numbered items for §-citation; fit criteria and deferrals aren't "We will…". Nygard's significance test already names "interfaces", so IDR is a carve-out from ADR.

## Placement cases that misplace
1. Every IDR passes "would it change if presented differently?" → second test needed: names the steps (UI) vs states a scope (IDR).
2. An IDR is observable, so Q1 (ADR) never catches it; IDR question must precede Q2.
3. UI library choice: ADR or IDR.
4. "Follow Emacs key-binding conventions": IDR that defers + KB entry.
5. Wording partly fixed by an IDR is split across two records.
6. One-step choice with a reason written as IDR to keep the reason.
7. CLI flags, exit codes, stdout/stderr: triage order decides.
8. Accessibility level lands in IDR by elimination.
9. Recs-files citation form: IDR by scope, BR by form and content, partly ADR q54w.
10. Token values are realization unless committed.

## Open questions
1. Is an IDR's reach a stated scope evaluated as a query, edges from UI records, or both?
2. Does the rule become "no failing UI test without the UI record or IDR it asserts"?
3. May an IDR carry examples, and what tells it from a BR?
4. One-step choice with a reason: UI without reason, or one-step IDR?
5. Platform convention = IDR deferring to outside standard + KB entry pinning version?
6. UI library choice: ADR, IDR or both?
7. Accessibility level: IDR, a quality requirement elsewhere, or own category?
8. Do shared IDRs require one records database?
9. How does a shared IDR reach the vision when products' visions differ?
10. Does "How to talk to the record keeper" become IDRs, AGENTS.md rendered from them?
11. How does a superseded recs-files IDR reach adopting projects' AGENTS.md?
12. Are UI records falsified by a superseded wording IDR superseded in the same change?
13. Platform IDRs drafted before the first UI record, or last with ADRs?
14. CLI flag: UI, IO, or IO cited by UI?
15. Does ADR-20261015-q54w move to an IDR?
16. Where does the IDR question sit in the triage order?
17. How is one rule inside an IDR cited?
