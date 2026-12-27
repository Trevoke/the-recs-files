# Lean checking and search by meaning, laid out to be started

Lines are of rework.org at 1300d8be. "Run" means run on 2026-12-27 for this draft, in a throwaway
folder, with the Lean already on this machine; nothing was installed. "Not run" is said where it holds.
Ruled 2026-12-27, (b), line 263: both are part of finishing the rework and come before the release.

# Part 1. Lean checking

## 1.1 Decided already

| Decision | Line | Standing record |
|---|---|---|
| A data description's Lean lives in its record alone; checking writes it to a throwaway place | 134 | None says where it is written |
| A data description change whose Lean does not compile is refused, by a write rule of the service | 135, 262 | No business rule. `ADR-169 §Decision: Hold the write rules in the records service` says where such a rule is held |
| The refusal names each data description that rests on the changed one and no longer compiles | 134, 262 | None |
| That same list is given when the agent finds what a proposal changes | 262 | None; `UC-244: Find what a proposal changes` has no such step |
| A draft is shown to the record keeper only once it compiles | 134 | `UC-156 §2b, §2b1, §var 2b: Draft a record in its category's form` |
| The record keeper may also compile on their side, the agent helping | 135 | `UC-156 §var 2b: Draft a record in its category's form` |
| Lean 4 is the form of every system's data descriptions | 139 | `IO-165: The text of a data description` |
| Docstrings carry the reading; each invariant is a field | 137 | `IO-165: The text of a data description` |
| The import lines are composed from the IMPORTS edges, never written by hand | 216 | `IO-165: The text of a data description`, which gives the Lean file |
| recs-db has a `check compile` | 145 | None |
| The service runs one Lean version, pinned by its release | 262, 272, 315 | None |

The ruling that the service fetches Lean at its first start (272) was reopened in part: Relate has since gone
inside the service's binary, and line 1213 says that Lean "is not settled by it". That is question 1 below.

## 1.2 Record changes owed by rulings

1. A business rule: a data description change whose Lean does not compile is refused, with the ones resting on
   it that no longer compile named. Cited from `UC-243: Send a proposal`, `UC-268: Agree to a proposal`
   and `UC-156: Draft a record in its category's form`.
2. An architectural decision: the service runs one Lean, pinned by its release (how it gets there: question 1).
3. A successor of `UC-244: Find what a proposal changes`, giving the data descriptions that no longer compile.
4. `check compile`: the use case that calls it, and a UI record of its reply (what it is for: question 2).
5. In the knowledge base: an entry on Lean 4 (line 139); there is none.
6. If Lean goes inside the binary: successors of `ADR-209: Carry Relate inside the service's binary` or a
   decision beside it, and of `IO-195 §program: The files of a release of the recs files`.

## 1.3 Undecided

For the record keeper, in order:

1. **How Lean reaches the machine the service runs on.** It decides the size of the download, whether a first
   start can fail, and what epic 2 is.
   - (a) Inside the service's binary, as Relate is. The binary grows from about 22 MB (the study's estimate) to
     about 170 to 215 MB, and takes about 650 MB more on disk. No start needs the network.
   - (b) Downloaded at the first start, as ruled on 2026-11-27: Lean's own archive is 661 MB, 3.3 GB on disk.
     A first start with no network fails.
   - (c) Downloaded when the first data description is proposed: a system with none never pays for it, but a
     proposal can then fail for want of the network.
   - Recommended: (a). It keeps "no start of the service needs the network", which `ADR-209 §Consequences:
     Carry Relate inside the service's binary` says.
2. **What happens to a standing data description that a later release's Lean no longer compiles.**
   (a) the service starts, and `check compile` names it for the record keeper to supersede; (b) the service
   refuses to start. Recommended: (a); a standing record is what was agreed to, and only the record keeper
   changes it. It also says what `check compile` is for, since `check form` already runs every write rule.

For the drafter, told to the record keeper:

- An invariant left unproved with `sorry` is refused. Lean only warns and ends 0 (run); line 134 asks that a
  draft be "well formed and provable". With warnings made errors it ends 1 (run).
- What the refusal says of each failure: the record, and Lean's own message, which `UI-106: The reply that says
  why a write rule refused a record change` has a place for ("what the rule found").
- Lean's limits on time and memory, the temporary folder, and which data descriptions are compiled: the changed
  ones and those that import them, at any distance.
- Which Lean version: 4.37.1 is the latest release (2026-12-17); the eight compile on it and on 4.36.0 (run).

To be logged, not asked (security waits): Lean runs `#eval` as it compiles, and one that wrote a file did so
(run). recs-db does not check that the block holds one type and nothing else.

## 1.4 What is there and what is missing

There:
- Eight standing data descriptions. **All eight compile**, imports composed from their edges: 0.8 to 0.9 s one
  after another, about 0.1 s each (run, 4.37.1; the first run on 4.36.0 took 2.2 s). None has to be changed.
- A missing or renamed import fails in the data description that rests on it, by name and line (run).
- `import «DD-63»` works as a module name. A handle does not (the 2026-12-03 dry run, on Lake), but the service
  draws identifiers inside the change, before the write rules run (writer.ex).
- recs-db reads the block and its invariants (record_text.ex, form "DD").
- The service's write rules are Cypher files alone (rules.ex); `RecsService.Writer` runs them in the change's transaction.

Missing: any call of Lean in service/ or recs_db/; a write rule that is not Cypher; the import lines written;
`check compile`; Lean in packaging/.

Size of Lean 4.37.1 for x86-64 Linux:

| What | On disk | Packed |
|---|---|---|
| Lean's own release archive | 3.3 GB | 661 MB |
| Only what these data descriptions need: `lean`, its shared libraries, the `Init` library | 652 MB | 148 MB zstd, 193 MB gzip |

The eight compile with the second alone (run). Leaving out its `.olean.server` files breaks it (run).
packaging/build-binary.sh packs with gzip; zstd would save about 45 MB and needs a way to unpack it.
Lean asks for glibc 2.25 or later, less than Relate's 2.39. It is Apache-2.0; its notices would be carried along.
The cut holds no `Std`, so a data description that imports a library would not compile; `IO-165: The text of a
data description` allows no import but another data description.

## 1.5 Epics

1. **A record change whose Lean does not compile is refused** (medium). Records 1 to 3 of 1.2; the Lean files
   written, compiled and read back; the refusal in the service's answer and recs-db's reply; the dry run. Run
   from a Lean named by a setting, as Relate is today, so it does not wait for question 1's answer.
2. **Lean comes with the service** (medium; by question 1). The pin with its checksum, packaging, licenses,
   the unpacking, the release workflow, the container test.
3. **`check compile`** and the entry on Lean 4 (small; by question 2), and the skills' text.

Absorbs these boxes: 134, 135, 139, 145, 216, 262, 272, 315.

# Part 2. Search by meaning

## 2.1 Decided already

| Decision | Line | Standing record |
|---|---|---|
| The edges come first; search by meaning narrows the rest, and finds records a change may bear on where the term is not used | 166 | None |
| It brings candidates; what is related is the record keeper's to say | 213 | In part: `UC-244 §2, §3: Find what a proposal changes`, the agent vets the list |
| The earlier Python recs-db's choices are no starting point | 264 | None needed |
| The model is F2LLM-v2-1.7B, unquantized | 265 | None |
| It runs in the service's own process, through Bumblebee with Nx on EXLA | 266 | `ADR-170 §Context, §Consequences: Write the records service in Elixir` |
| The model is pinned by the service's release | 264 | `ADR-170 §Context: Write the records service in Elixir` says so in passing |
| The model is fetched on the first start | 264 | None; it goes against `ADR-209 §Consequences: Carry Relate inside the service's binary`, "no start of the service needs the network" |
| Linux first, macOS second, Windows not needed | 267 | `ADR-170 §Context, §Consequences: Write the records service in Elixir` |
| Making the vectors again when the pin changes: later | 264 | None |
| Helping the agent judge whether words say a term: later | 210 | None |

## 2.2 Record changes owed by rulings

1. An architectural decision: the model, and why that one. `ADR-170: Write the records service in Elixir` names none.
2. A successor of `UC-244: Find what a proposal changes`: its step 2 gives what a search by words finds.
3. What search finds and how it is shown: `BR-248: A search finds each record holding any one of its words, whole`
   and `UI-118: The reply that lists the records a search finds` say words alone. Both wait for question 2.
4. The first start's download, its replies and its failure, in `UC-265: Start the records service` and
   `UI-152: The reply the service gives when a start fails`. Waits for question 1.

The records have no word for this kind of search. "Search by meaning" is this draft's description, not a term
(candidate, if one is wanted).

## 2.3 Undecided

For the record keeper, in order:

1. **What the service does where the model is not there**: no network, no room, or a machine too weak for it.
   (a) it refuses to start; (b) it starts, search finds by words, and the reply says that it looked by words alone.
   Recommended: (b). The records are what the service is for, and the weights are 3.4 GB.
2. **What the person who searches sees.** (a) one search, which gives the records holding the words first and then
   those near in meaning, told apart; (b) a way of asking for it apart. A search by meaning always finds something,
   so "No standing record holds …" would no longer be the end of a reply under (a). Recommended: (a).
   Decide box 829 (results grouped by category) with it: it is the same reply.
3. **Whether the vectors are kept in the records store.** That store is copied into the repository after each
   accepted proposal, and git keeps every copy. (a) in the records store, searched by Relate; (b) beside it, made again
   from the records whenever they are missing. The store's copy is 2.4 MB today. One vector for each of the 1,406
   records is about 11.5 MB, and one for each of the 7,351 sections about 60 MB more (reckoned: 2,048 numbers
   of 4 bytes). What git has kept cannot be taken back. Recommended: (b).

For the drafter, told to the record keeper: what gets a vector (left open at 264; the whole record to start with, as the longest is
9,355 characters and the model takes 40,960 tokens); the instruction given with a query; how many records are
listed; when a new record's vector is made (after the change is written, so a record change never waits for it).

**The choice of model may come back.** It was chosen for 5 GB of graphics memory on this machine. Speed with no
graphics card was not measured. If it is too slow there, that is a new question; it is not one yet.

## 2.4 What is there and what is missing

There:
- Relate 1.2.0 has vector indexes, up to 4,096 dimensions, cosine or euclidean, searched by an exact scan: 37 ms
  for 4,000 vectors of 4,096. It makes no vectors. A vector of the wrong length is written and never found
  (knowledge base, "Relate 1.2.0 stores and searches vectors by exact scan and computes none").
- A Qwen3 embedding model of 0.6B ran from Elixir through Bumblebee 0.8.0 and EXLA 1.0.0 with no graphics card:
  about 0.42 s for three short texts (knowledge base, "Bumblebee and Ortex both run Qwen3-Embedding from Elixir and
  give the same vector").
- F2LLM-v2-1.7B took 4.4 GiB of graphics memory and did 25 records a second in PyTorch (knowledge base, "Twelve of
  thirteen embedding models measured fit in 5 GB of VRAM, and none leads every ranking test"). At that speed the
  1,406 records take about a minute.
- The search by words: two full-text indexes (schema.ex) and `search` in reads.ex.

Looked up on 2026-12-27:
- The model's weights are one file of 3,441,183,720 bytes on Hugging Face, Apache-2.0, at c5650fe0. GitHub takes
  no release file of 2 GiB or more, so the weights cannot go in a release as one file, nor inside the binary.
- XLA's own library, 0.12.0, for x86-64 Linux: 157 MB packed without graphics card support, 298 MB (CUDA 13) or
  349 MB (CUDA 12) with it. One of them goes into the service's binary, so its size grows by about that much.
- Bumblebee 0.8.0, Nx 1.1.0 and EXLA 1.1.0 are the latest; the runs above were on EXLA 1.0.0.

Not run by anyone yet: F2LLM-v2-1.7B on Bumblebee; any model on EXLA with a graphics card; this model without
one; EXLA inside a binary made by `mix release` and packaging/build-binary.sh; whether a build with CUDA support starts on a machine that has none.

Missing: everything in service/ and recs_db/; no dependency on Nx, EXLA or Bumblebee in service/mix.exs.

## 2.5 Epics

1. **Measure before building** (small to medium; no record change). The four things not run, on this machine and with
   no graphics card, each into the knowledge base. It may bring back the model or the packaging.
2. **The service has the model** (large; by question 1 and epic 1). Download, checksum, place on disk, start,
   replies, the library in the binary, the release.
3. **Each record has its vector** (medium; by question 3), made for the records there and for each new one.
4. **Search finds by meaning** (medium; by question 2). The successors of 2.2, recs-db's reply, `UC-244: Find what a proposal
   changes`, the skills' text.

Absorbs box 264; and box 829, if it is decided with question 2. It leaves 210 and the box on spelling alike ("Straße") for later, as ruled.
It may ease box 824 (a command that goes up from a record to its use cases), but does not do it: that one follows edges.

# Which first

**Lean first.** It is the smaller, all of it but the packaging was tried here and works, and no standing record has to change
for it. Its first epic waits for no answer. It also settles how a large pinned part reaches a machine, which search needs next.
Epic 1 of search, the measuring, touches no file that Lean's work does and can go on beside it: its results are the
one thing here that could change a ruling, so they are worth having early.

The release then waits longest for search: it is the larger, and its epic 2 is the one with the most unknowns.
