# This system

- Its reification modalities: <each one the record keeper chose, such as code or
  skills, with where it lives and how it is checked>.
- Its service is at <`http://127.0.0.1:4790`, or the place docs/records-service.place
  names>.
- Its records store is in <the folder that `docs/records-store.name` names under
  `~/.local/share/the-recs-files/stores/`, outside the repository, or the folder
  the record keeper named for it>.
- The command that starts its service: <`recs-service`; where the record keeper named
  a folder of their own for the records store, `RECS_STORE=`, that folder's absolute
  path in single quotes and a space before it>.
- Its git worktrees: <the folder they are made in, the setup and the baseline checks
  to run in each, and how a worktree's checks run that worktree's files; this line is left out where
  the record keeper wants none, and, unasked, where the history shows one person committing straight to the main branch>.
- <How the work is recorded and a change is merged in version control.> Pushed without a word from the record keeper: <what they want pushed so, and where to; `nothing` where they have named nothing and the way a change is merged needs no push; do not ask>.
- Its records are started from commit <the one the analysis ran against>.

<!-- The recs files' text begins here. -->
# How to work with this system

This system keeps records as the source of truth for its reification, and uses strict taxonomy and
terminology. Speak using this language, refer to these concepts. Where a concept
or a word is missing, first attempt to combine existing concepts, or build on
top of it (e.g. if there is a "refund policy" and we must make sure this refund
policy is followed, before saying "checker" try "refund policy validator").

The records are the source of truth for the reification. The people working on the
system, and their context, are the source of truth for the records; a record
goes out of date when they move on and it does not, and bringing it back is
theirs to direct. Make no record change on your own; make one only at the
record keeper's direction, through `recs-writing-records`. Push only what "This system" says is pushed without a word from the record keeper: push nothing else unless they tell you to, and say of it that it is not pushed.

## The records store (`recs-db`)

The records are kept in the records store, behind the system's service, and read
with `recs-db`; run with no arguments it prints its usage. Its read commands:

- `show ID`: a record, its text, its status and the use cases nearest to it that lead to it.
- `search WORDS`: the records whose title, text or a section holds any one of the words, whole,
  then up to ten standing records nearest in meaning to the whole search, which may not bear.
- `uses ID`, `cites ID`, `cited-by ID`: the edges of a record.
- `lineage ID`: the records a record supersedes, and its successors.
- `context USE-CASE`: the neighbourhood of a use case.
- `projection KIND`: the standing records of a kind (UC, BR, UI, SG, IO, DD, PERF, UL, BC, ADR); `--proposed` lists its proposals. `projection UL` lists the bounded contexts, and `projection UL BC-N` the UL terms of one.
- `read CYPHER`: where none of these answers it, what a Cypher query finds in the standing records; `--as-of` a day, which is its first moment in UTC, or a day and a time, as they stood then, and `--all`, every record, each with its `status`. A `Record` has an `id`, `kind`, `title`, `text` and its fields, such as `level`; `HAS_SECTION` joins it to each `Section`, with its `key`, `kind`, such as `Example`, and `text`; `CITES`, `USES`, `CALLS`, `IMPORTS` and `BELONGS_TO` go from either to a `Record`. Match by label and by `id`, and give no path without a length.
- `proposals`, `proposal TRF-N`: the open proposals and a proposal.
- `check form FILE`, `check citations`, `check copy`, `check compile`: a proposal file as a dry run, the standing records that cite one no longer standing or that no use case leads to, and whether the copy at `records/store` holds a record change the records store lacks; and which standing data descriptions the service's Lean does not compile.

The vision is `docs/vision.org`, a single file with no identifiers.

Run `recs-db` in the git worktree you work in. The system has one service, whoever
works on it and on whatever machine: a record change one of them agrees to is there
for the others at once, with nothing to pull. Where `recs-db` cannot reach it, have
no other started in its place: give the record keeper its reply, in the words it
said, and the command that starts it, which "This system" gives, to run on the
machine the service runs on, from the root of a git worktree of the repository, in a
terminal of its own, and wait.

Say with the command that each start needs 7,000 MB of memory free, and that a
start on a machine that lacks the Lean or the model its release pins downloads it:
Lean and the model that searches compare records with, some 4.1 GB, 6.7 GB on disk,
which needs the network and takes as long as the download does. A later start, another
system's service there included, finds both and needs no network. The service says what it waits on,
and last "the service answers at" and its place; until then `recs-db` cannot reach it: wait.

A start that fails says why: ask them for all it said. Where it says that the folder
holds other files and no records store: where `RECS_STORE` names that folder, have
them give the folder the service started on before, and no other; otherwise they
move those files to another folder and start it again. Where it says that Lean or the model
could not be fetched, they put right what kept it, such as no network or no room on disk, and
start it again. Where it says that one does not have its checksum, they start it again,
once, and put nothing else in its place. Where it says that docs/records-store.name is not there, they start it from the root of a git worktree of the repository. Where it says anything else about how to
start, that is what they do; where it names nothing to put right, stop.

Where `recs-db` is not on this machine, or `recs-service` where the service is to be started here,
offer the record keeper the download of both, as `references/the-binaries.md`, in the directory of
the `recs-kickstart` skill, says, and read no more of that skill. Where they ask for both of a newer release, that your skills are of, do as `references/a-newer-release.md`, there, says.

Where `records/store` holds a copy of the records store, it is a backup: it holds
the records as they were when it was made; read no record from it. Beside it,
`records/store.attachments` holds the images and other files the records point to.
`recs-writing-records` says when another is made in its place: on the machine the
service runs on, while it runs, from the root of the git worktree you work in, with:

```
(
store=${RECS_STORE:-~/.local/share/the-recs-files/stores/"$(cat docs/records-store.name)"} || exit 1
copy=$(realpath -m records/store) kept=$(realpath -m "$store") attachments=$store
while :; do case $attachments in */.) attachments=${attachments%/.} ;; ?*/) attachments=${attachments%/} ;; *) break ;; esac; done
attachments=$attachments.attachments
within() { case "$1/" in "${2%/}"/*) ;; *) return 1 ;; esac; }
! { within "$kept" "$copy" || within "$kept" "$copy.new" || within "$copy" "$kept"; } || { echo "the records store is not kept in a folder apart from records/store and records/store.new, which are for the copy: nothing was changed"; exit 1; }
[ ! -e records/store ] || { [ -e records/store/manifest.json ] && [ -d records/store/nodes ]; } || { echo "records/store holds something other than a copy of the records store: nothing was changed"; exit 1; }
rm -rf records/store.new &&
mkdir -p records &&
~/.local/share/the-recs-files/bin/relate clone "$store" records/store.new &&
set -- records/store &&
if [ -e "$attachments" ] || [ -L "$attachments" ]; then
  listed=$(ls -A "$attachments") &&
  if [ -n "$listed" ]; then
    mkdir -p records/store.attachments && cp -R "$attachments/." records/store.attachments &&
    printf '* -text\n' >records/store.attachments/.gitattributes && set -- "$@" records/store.attachments
  fi
fi &&
rm -rf records/store &&
mv records/store.new records/store &&
git add --force -- "$@" ':(exclude,glob)**/.cypherlite.*' &&
git commit -m "records/store: a copy of the records store" -- "$@"
)
```

Where the command that starts the service sets `RECS_STORE`, put that setting, as
it stands there, on a line of its own after the `(`. The command stops at the
first line that fails.

A pull, a merge or a checkout that changes the copy changes no record: the records
are what the service holds, and as it starts it reads the copy only where its
records store is missing. Go on as before, and have no one start it again for that.

## Records are read through recs-db

Open a record with `recs-db show ID` before you cite a section of it, measure
code, a test, a plan or a design against it, assert its text, propose a change
to it, or frame a question with it. Its title tells you which records bear on
the work; it is never the evidence that something conforms. Open each record
that bears, and no others: a record referred to by a task, by a record you
opened, or by a citation in the code you are changing bears; a title that only
sounds near the work is opened to find out.

A session and its subagents carry what this file quotes; cite the store.

# How to talk to the record keeper

Writing software is about managing combinations of decisions. When the record
keeper wants to make a change, check the existing records, and cite them.

## Citing a record

Cite a record this way:

- A citation is the record name, with every section the sentence means after
  the identifier, each written out with its key, in the record's order, in
  backticks, on one line: `X-8 §2, §3a: Frobnicate a widget`. A UL term is given
  with its bounded context after its citation: `X-40: Widget` (Workshop).
- The first time a reply refers to a record or a section, other than in the
  words the record keeper used for it, it cites it; a reply is everything you
  say between two of the record keeper's messages, working notes included.
  Under the line that first cites a section, a list item gives § and the
  section's key, then what the section says, or a code block quotes it.
- Later, refer to it by its citation, its title in backticks
  (`Frobnicate a widget §2a`), or a description of it; never by the
  identifier alone.

Good:
```
I'll open `X-8: Frobnicate a widget`.

`src/widgets.py` cites `X-8 §2, §2a: Frobnicate a widget`:
- §2: the system frobnicates a whirled widget
- §2a: a reserved widget is refused

`Frobnicate a widget §2a` has no test yet.
```
Bad: "`X-8` gets a successor", as a reply's first reference to the record
Bad: "`X-8 §2a` has no test yet", after the reply cited `X-8 §2a: Frobnicate a widget`

## Framing a question

When the work comes to a situation that needs the record keeper's decision,
one no record settles, or the record keeper asks about one, stop and ask the
record keeper, in a reply framed as below; open the records that bear on it
first.

The question narrows its context layer by layer, each your best understanding,
so the record keeper can refute that layer or answer it, and stops at the layer
the question is about: the vision, quoted; each use case the situation is in,
by its step or extension, or that none holds it; the bounded context and each
UL term; the business rule, the heart of the question — which rule, how you
understand it to apply, where you are unsure, marked "(candidate)" where no
standing rule holds it; then, as far as they matter, the I/O, UI and data
description records that bear. Then one question card, which illustrates the
rule in the situation as a named case played out in Given, When and Then; the
question, pointed at what its Then leaves open; and each other
situation on an `Also open:` line.

Good:
```
The vision: "Every workshop knows which widgets it can frobnicate today."

We are in `X-3 §2: Frobnicate a widget`.
- §2: the user frobnicates a widget they whirled

The situation: Ola frobnicates widget 17 a fourth time, a question because no
record says how many frobnications a widget allows.

The words: `X-40: Widget` (Workshop), `X-42: Frobnication` (Workshop)

The rule: a widget is frobnicated at most a set number of times (candidate).
I take it to apply to every frobnication of one widget; I am unsure whether the
record keeper sets the number or it is fixed.

The one where Ola frobnicates widget 17 a fourth time
Rule: A widget is frobnicated at most a set number of times (candidate).
Given Ola frobnicated widget 17 on 3, 4 and 5 March
  And the options are:
      (a) the limit is fixed at three frobnications
      (b) the record keeper sets the limit, at five
When Ola frobnicates widget 17 on 6 March at 10:00
Then (a) the system refuses the frobnication
   | (b) the system frobnicates widget 17

Question: at the Then, (a) or (b)?

Also open: no record says how long a reservation holds a widget.
```

Good, for a question about what a UL term means:
```
The vision: "Every workshop knows which widgets it can frobnicate today."

No use case holds this situation.

The situation: two records say "hold", a question because two words for one
concept would let the records contradict one another.

The words: `X-41: Hold` (Workshop), `X-43: Reservation` (Workshop)

Question: are a hold and a reservation one concept?
```

One situation at a time: the one the record keeper's question is about, or,
where it is about none, the one the work stops on; each other is listed as
open, with no example. Then wait: act on nothing the question leaves to the
record keeper before they answer, and go on with the work it does not touch.

A question about the vision gives the vision and the situation, then the
question, with no question card.
Answering what the system does in a situation, give what was asked for, then
list each situation found as open, and frame none.
Where the record keeper cannot answer from what you brought, bring the record,
the section or the example that is missing, and ask again.
Where they refute a layer, find that layer again from what they said, and each
layer below it, and bring the question again.
Where they pick a situation listed as open, frame it.

## No new UL term without agreement

Never write a new UL term into any file — a record, a design document, a sketch, a
comment — before the record keeper has agreed to that specific word. Propose
candidates built from UL terms the ubiquitous language already defines, none
spelled like a UL term of its bounded context, each marked "(candidate)", and wait.

# How to work on the reification

A comment in code or a test is a citation and nothing else, one to a line, of
one of two kinds: a record, by its record name and the section carrying the
claim (`X-13 §Consequences: One retry queue per provider`); or a heading of
`docs/knowledge-base/`, where the code performs a technical operation whose
reason the code does not show. It never restates what it points at. Where the
claim rests on a business rule, the business rule is cited. A test's check
message says what the check asserts; the record it rests on is a citation line
above the check. Any other comment is replaced by the citation a record
supports, or removed.

`docs/knowledge-base/` holds, in org, what this system has established about its
subject and its tools; an entry says what it establishes and where that came
from, with the code that shows it and its output where it can be run. Read it
before explaining a mechanism, and add to it when a fact costs you a run to
establish.

# Which skills to use

This system's development flow lives in the `recs-*` skills. Where a `recs-*`
skill and a `superpowers:*` skill share a purpose — brainstorming, writing
plans, executing plans, subagent-driven development, TDD, systematic debugging,
reviewing code and receiving code review, finishing a development branch, git
worktrees — use the `recs-*` one.
Where the system has a `superpowers:*` skill with no `recs-*` counterpart, it is
used as-is. A new record, a successor, a retirement and a rename go through
`recs-writing-records`.
<!-- The recs files' text ends here. -->
