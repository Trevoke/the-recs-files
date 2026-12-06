# Cite each edge in the text of the record that holds it: review

Per record, each CITES edge of a standing record whose text holds no `[[<target>` where the edge is held, and what the proposal does with it. Measured 2026-12-06 against the live records database: 128 edges held by a part, of 39 records, and 23 held by the record as a whole, of 16 records, which the record keeper added to this proposal.
Regenerated 2026-12-06 against the live store after TRF-100 was accepted: IO-54 superseded IO-42 and UI-25 superseded UI-11, and the edges citing UI-11 moved to UI-25. Against the agreed draft, the only changes are these: the IO-42 successor now supersedes IO-54 under the handle ?io-54 and carries IO-54's text, with its changed `refused` sentence and its new example ("refused, naming a record of the proposal"), plus the same two citations; and each edge and citation that named UI-11 (17 examples of business rules, UC-73 §5b1, UC-75 §2b1) names UI-25. The measure is otherwise the same: 151 edges, of 52 records.
Edges to a record this proposal supersedes are written with its handle in the proposal file (`?adr-42` for ADR-42); here they are given by identifier.

## ADR-37: Run relate serve as the one writer of the records database

- Context → `ADR-47 §Consequences: Store the graph of the records in a Relate database`: **cited**
  - before: ** Context Relate lets one connection open a store for writing, whether the second opener is another process or the same one, and the second fails at once with =storage locked=.
  - after: ** Context Relate lets one connection open a store for writing, whether the second opener is another process or the same one, and the second fails at once with =storage locked=, as [[ADR-47 §Consequences]] gives.

## ADR-38: Write the knowledge base in org

- Context → `ADR-47 §Decision: Store the graph of the records in a Relate database`: **cited**
  - before: ** Context The records, their projections and the knowledge base have been written in org, and the records move to the records database.
  - after: ** Context The records, their projections and the knowledge base have been written in org, and the records move to the records database, as [[ADR-47 §Decision]] gives.

## ADR-40: Ship the recs files as skills

- Consequences → `ADR-46 §Consequences: Serve the records service over HTTP`: **cited**
  - before: The skills recommend, and only the write rules bind: the agent sends record changes, and asks for the records, through recs-db's commands, and the write rules refuse what it sends that breaks them, whatever it read.
  - after: The skills recommend, and only the write rules bind: the agent sends record changes, and asks for the records, through recs-db's commands, as [[ADR-46 §Consequences]] gives, and the write rules refuse what it sends that breaks them, whatever it read.
- Consequences → `ADR-48 §Consequences: Hold the write rules in the records service`: **cited**
  - before: The skills recommend, and only the write rules bind: the agent sends record changes, and asks for the records, through recs-db's commands, and the write rules refuse what it sends that breaks them, whatever it read.
  - after: The skills recommend, and only the write rules bind: the agent sends record changes, and asks for the records, through recs-db's commands, and the write rules refuse what it sends that breaks them, whatever it read, as [[ADR-48 §Consequences]] gives.
- Consequences → `ADR-7 §Decision: The agent speaks in the ubiquitous language`: **cited**
  - before: A word it coins or drifts to is one no one agreed to, and characters it is asked to draw at random repeat; the decision that it speak in the ubiquitous language answers the first, and the decision that the service draw each identifier's number the second.
  - after: A word it coins or drifts to is one no one agreed to, and characters it is asked to draw at random repeat; [[ADR-7 §Decision]] answers the first, and the decision that the service draw each identifier's number the second.
- Context → `ADR-48 §Decision: Hold the write rules in the records service`: **cited**
  - before: The write rules, held in the service, check a record change's form, not that judgement.
  - after: The write rules, held in the service, as [[ADR-48 §Decision]] gives, check a record change's form, not that judgement.

## ADR-41: Pass each version between the service and its clients as a string, to the nanosecond

- Context → `ADR-42 §Consequences: Take each record change's version from Relate's clock, through one clock node`: **cited**
  - before: ** Context Each version is a time to the nanosecond, and two versions can differ in their last digit alone.
  - after: ** Context Each version is a time to the nanosecond, and two versions can differ in their last digit alone, as [[ADR-42 §Consequences]] gives.
- Context → `ADR-46 §Consequences: Serve the records service over HTTP`: **cited**
  - before: The service is written in Elixir, and any HTTP client, =curl= included, reaches it.
  - after: The service is written in Elixir, and any HTTP client, =curl= included, reaches it, as [[ADR-46 §Consequences]] gives.
- Context → `ADR-55 §Decision: Write the records service in Elixir`: **cited**
  - before: The service is written in Elixir, and any HTTP client, =curl= included, reaches it.
  - after: The service is written in Elixir, as [[ADR-55 §Decision]] gives, and any HTTP client, =curl= included, reaches it.

## ADR-42: Take each record change's version from Relate's clock, through one clock node

- Context → `ADR-37 §Consequences: Run relate serve as the one writer of the records database`: **cited**
  - before: Two transactions that write one node conflict, and one must be retried.
  - after: Two transactions that write one node conflict, and one must be retried, as [[ADR-37 §Consequences]] gives.
- Context → `ADR-50 §Consequences: Write each record change to the records database under a version of its own`: **cited**
  - before: ** Context Each record change needs a version no earlier change has, and the versions order the changes.
  - after: ** Context Each record change needs a version no earlier change has, and the versions order the changes, as [[ADR-50 §Consequences]] gives.

## ADR-43: Manage concurrent access to the records through a service we ship

- Context → `ADR-37 §Decision, §Consequences: Run relate serve as the one writer of the records database`: **cited**
  - before: =relate serve= is the one writer of the records database, and two transactions that write one node conflict, one failing and having to be retried.
  - after: =relate serve= is the one writer of the records database, and two transactions that write one node conflict, one failing and having to be retried, as [[ADR-37 §Decision, §Consequences]] gives.
- Context → `ADR-47 §Decision: Store the graph of the records in a Relate database`: **cited**
  - before: ** Context The record keeper may be a team: teammates and their agents read the one graph of the records and propose record changes to it at the same time, and a record change can write several records and status changes at once.
  - after: ** Context The record keeper may be a team: teammates and their agents read the one graph of the records, as [[ADR-47 §Decision]] gives, and propose record changes to it at the same time, and a record change can write several records and status changes at once.

## ADR-46: Serve the records service over HTTP

- Context → `ADR-43 §Decision: Manage concurrent access to the records through a service we ship`: **cited**
  - before: ** Context recs-db runs on each teammate's machine and finds the service at an address it is configured with, and a team shares one service.
  - after: ** Context recs-db runs on each teammate's machine and finds the service at an address it is configured with, and a team shares one service, as [[ADR-43 §Decision]] gives.

## ADR-48: Hold the write rules in the records service

- Context → `ADR-37 §Consequences: Run relate serve as the one writer of the records database`: **cited**
  - before: A rule could run in each client, where each teammate's copy applies the rule its version holds and a change sent by hand meets none; in a Relate extension, which cannot write beside the writing =relate serve=;
  - after: A rule could run in each client, where each teammate's copy applies the rule its version holds and a change sent by hand meets none; in a Relate extension, which cannot write beside the writing =relate serve=, as [[ADR-37 §Consequences]] gives;
- Context → `ADR-43 §Consequences: Manage concurrent access to the records through a service we ship`: **cited**
  - before: A rule could run in each client, where each teammate's copy applies the rule its version holds and a change sent by hand meets none; in a Relate extension, which cannot write beside the writing =relate serve=; or in the service, which every record change sent to it passes through.
  - after: A rule could run in each client, where each teammate's copy applies the rule its version holds and a change sent by hand meets none; in a Relate extension, which cannot write beside the writing =relate serve=; or in the service, which every record change sent to it passes through, as [[ADR-43 §Consequences]] gives.

## ADR-50: Write each record change to the records database under a version of its own

- Context → `ADR-43 §Decision: Manage concurrent access to the records through a service we ship`: **cited**
  - before: The records are now in the records database, which no git history shows, and the service applies each record change, however many records it writes, as one transaction.
  - after: The records are now in the records database, which no git history shows, and the service applies each record change, however many records it writes, as one transaction, as [[ADR-43 §Decision]] gives.
- Context → `ADR-47 §Consequences: Store the graph of the records in a Relate database`: **cited**
  - before: The records are now in the records database, which no git history shows, and the service applies each record change, however many records it writes, as one transaction.
  - after: The records are now in the records database, which no git history shows, as [[ADR-47 §Consequences]] gives, and the service applies each record change, however many records it writes, as one transaction.
- Context → `ADR-63 §Consequences: Every change to what an accepted record says supersedes it`: **cited**
  - before: A record change writes one or more records and the status changes it makes, often with successors to the records that hold the sentences it invalidates.
  - after: A record change writes one or more records and the status changes it makes, often with successors to the records that hold the sentences it invalidates, as [[ADR-63 §Consequences]] gives.
- Context → `ADR-65 §Decision: Keep the history of the records as the time each record was written and a node for each status change`: **cited**
  - before: Each record carries the time it was written, and each status change the time it was made.
  - after: Each record carries the time it was written, and each status change the time it was made, as [[ADR-65 §Decision]] gives.

## ADR-51: Each term and each bounded context is a record of its own

- Context → `ADR-47 §Decision: Store the graph of the records in a Relate database`: **cited**
  - before: A term's bounded context was held only by the projection heading the term was listed under, which the records database does not keep.
  - after: A term's bounded context was held only by the projection heading the term was listed under, which the records database does not keep, as [[ADR-47 §Decision]] gives.
- Context → `ADR-63 §Decision: Every change to what an accepted record says supersedes it`: **cited**
  - before: Every change to an accepted record is a new record that supersedes it, and a term without an identifier could not be superseded.
  - after: Every change to an accepted record is a new record that supersedes it, as [[ADR-63 §Decision]] gives, and a term without an identifier could not be superseded.

## ADR-55: Write the records service in Elixir

- Context → `ADR-43 §Decision: Manage concurrent access to the records through a service we ship`: **cited**
  - before: ** Context The service is the only client of the writing =relate serve= and answers the reads its clients send it: it applies record changes from several clients, each as one transaction, while it answers reads beside them, and it starts and restarts =relate serve= where it runs it.
  - after: ** Context The service is the only client of the writing =relate serve=, as [[ADR-43 §Decision]] gives, and answers the reads its clients send it: it applies record changes from several clients, each as one transaction, while it answers reads beside them, and it starts and restarts =relate serve= where it runs it.

## ADR-56: Hold each proposal as a node that links the records it proposes and the accepted records it would retire

- Consequences → `ADR-65 §Consequences: Keep the history of the records as the time each record was written and a node for each status change`: **cited**
  - before: Proposals are read only as they are now: a read of proposals as of an earlier point is refused, since a revision has replaced their wording and no decision rests on them.
  - after: Proposals are read only as they are now: a read of proposals as of an earlier point is refused, since a revision has replaced their wording and, as [[ADR-65 §Consequences]] gives, no decision rests on them.
- Context → `ADR-65 §Decision: Keep the history of the records as the time each record was written and a node for each status change`: **dropped**. No sentence of the context rests on how the history is kept; the read of proposals it bears on is in the consequences, which cite §Consequences.

## ADR-58: Number each kind of record, and proposals, from a sequence of its own that the service draws

- Context → `ADR-43 §Decision: Manage concurrent access to the records through a service we ship`: **cited**
  - before: Records are now written only through the service, the one writer, which applies each record change in turn.
  - after: Records are now written only through the service, the one writer, which applies each record change in turn, as [[ADR-43 §Decision]] gives.
- Context → `ADR-56 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`: **cited**
  - before: A proposal is now a node of its own, and needs an identifier.
  - after: A proposal is now a node of its own, as [[ADR-56 §Decision]] gives, and needs an identifier.

## ADR-59: Send each record change as its smallest unique representation

- Context → `ADR-40 §Consequences: Ship the recs files as skills`: **cited**
  - before: ** Context The record keeper works through an LLM agent, which holds only what fits its context window, and every word it reads or writes takes the model's time.
  - after: ** Context The record keeper works through an LLM agent, which holds only what fits its context window, and every word it reads or writes takes the model's time, as [[ADR-40 §Consequences]] gives.
- Context → `ADR-56 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`: **cited**
  - before: recs-db could send each record change with the whole text of the proposal it acts on, the service working out what changed; or it could send the smallest representation that tells that change apart from every other: for a revision, the records replaced or added, each retirement added or reworded, and each record or retirement removed, named; for a retirement, the record's identifier and the reason; for an agreement or an abandonment, the proposal's identifier.
  - after: recs-db could send each record change with the whole text of the proposal it acts on, the service working out what changed; or it could send the smallest representation that tells that change apart from every other: for a revision, the records replaced or added, each retirement added or reworded, and each record or retirement removed, named; for a retirement, the record's identifier and the reason; for an agreement or an abandonment, the proposal's identifier, as [[ADR-56 §Decision]] gives.

## ADR-62: Move each edge that says what a record rests on to the successor of the record it names, in place

- Context → `ADR-47 §Decision: Store the graph of the records in a Relate database`: **dropped**. No sentence of the context rests on storing the records as a graph in Relate; the edges it speaks of are a term (Edge), and that each citation is an edge is ADR-61's, cited in the same sentence.
- Context → `ADR-61 §Decision: A record's text cites each of its edges without the record name of the record it names`: **cited**
  - before: A record rests on what the records it cites, uses, calls or imports say, and a term on the bounded context it belongs to; each citation in a record's text is one of its edges, written where the text cites it.
  - after: A record rests on what the records it cites, uses, calls or imports say, and a term on the bounded context it belongs to; each citation in a record's text is one of its edges, written where the text cites it, as [[ADR-61 §Decision]] gives.
- Context → `ADR-63 §Decision: Every change to what an accepted record says supersedes it`: **cited**
  - before: ** Context Every change to what an accepted record says supersedes it.
  - after: ** Context Every change to what an accepted record says supersedes it, as [[ADR-63 §Decision]] gives.
- Decision → `ADR-56 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`: **cited**
  - before: A supersede edge, a proposal's edges, and the edges of a withdrawn record or of a record of an open proposal are never moved.
  - after: A supersede edge, a proposal's edges, as [[ADR-56 §Decision]] gives them, and the edges of a withdrawn record or of a record of an open proposal are never moved.

## ADR-63: Every change to what an accepted record says supersedes it

- Context → `ADR-47 §Decision, §Consequences: Store the graph of the records in a Relate database`: **cited**
  - before: The records are now in the records database, which no git history shows, and Relate keeps no history of a store, so an edit in place leaves no earlier wording anywhere.
  - after: The records are now in the records database, which no git history shows, and Relate keeps no history of a store, as [[ADR-47 §Decision, §Consequences]] gives, so an edit in place leaves no earlier wording anywhere.

## ADR-64: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions

- Consequences → `ADR-42 §Decision: Take each record change's version from Relate's clock, through one clock node`: **cited**
  - before: The migration departs from two decisions, once.
  - after: The migration departs from two decisions, [[ADR-63 §Decision]] and [[ADR-42 §Decision]], once.
- Consequences → `ADR-63 §Decision: Every change to what an accepted record says supersedes it`: **cited**
  - before: The migration departs from two decisions, once.
  - after: The migration departs from two decisions, [[ADR-63 §Decision]] and [[ADR-42 §Decision]], once.
- Consequences → `ADR-65 §Consequences: Keep the history of the records as the time each record was written and a node for each status change`: **cited**
  - before: Read as of a point before the migration, a record shows its new identifier and its repointed text;
  - after: Read as of a point before the migration, as [[ADR-65 §Consequences]] gives, a record shows its new identifier and its repointed text;
- Context → `ADR-42 §Decision: Take each record change's version from Relate's clock, through one clock node`: **cited**
  - before: Every change to what an accepted record says supersedes it, and every version comes through the clock node.
  - after: Every change to what an accepted record says supersedes it, as [[ADR-63 §Decision]] gives, and every version comes through the clock node, as [[ADR-42 §Decision]] gives.
- Context → `ADR-56 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`: **cited**
  - before: ** Context Measured on 2026-12-01, the records database held 121 records, each identified by the date it was drafted and four random characters, and no proposal node.
  - after: ** Context Measured on 2026-12-01, the records database held 121 records, each identified by the date it was drafted and four random characters, and no proposal node of [[ADR-56 §Decision]].
- Context → `ADR-58 §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws`: **cited**
  - before: The dated identifiers could be kept beside the new ones, each record keeping the identifier it was written with;
  - after: The dated identifiers could be kept beside the new ones of [[ADR-58 §Decision]], each record keeping the identifier it was written with;
- Context → `ADR-63 §Decision: Every change to what an accepted record says supersedes it`: **cited**
  - before: Every change to what an accepted record says supersedes it, and every version comes through the clock node.
  - after: Every change to what an accepted record says supersedes it, as [[ADR-63 §Decision]] gives, and every version comes through the clock node, as [[ADR-42 §Decision]] gives.
- Decision → `ADR-51 §Decision, §Consequences: Each term and each bounded context is a record of its own`: **cited**
  - before: We will run one migration that writes a proposal node for each past proposal, and one for the direct retirement, at their original versions and outside the clock node, renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, rewrites each citation in the records' text as an edge in double brackets that holds no record name, gives each standing term in place an edge to the bounded context that projection grouped it under, gives the six terms written since their edges, as the record keeper placed them: Proposal and Invalidated sentence to the proposal context, and Record change, Agent, Abandoned (a record's) and Recs files to Record management, and brings each standing record's citations, uses, calls, imports and belongings into the categories its category points to, with no loop, in place: one the categories forbid is written the other way, from the record they let cite, where it means the same written that way, and dropped where it does not, each with the sentence of the record's text that names it.
  - after: We will run one migration that writes a proposal node for each past proposal, and one for the direct retirement, at their original versions and outside the clock node, renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, rewrites each citation in the records' text as an edge in double brackets that holds no record name, gives each standing term in place an edge to the bounded context that projection grouped it under, as [[ADR-51 §Decision, §Consequences]] decides, gives the six terms written since their edges, as the record keeper placed them: Proposal and Invalidated sentence to the proposal context, and Record change, Agent, Abandoned (a record's) and Recs files to Record management, and brings each standing record's citations, uses, calls, imports and belongings into the categories its category points to, with no loop, in place: one the categories forbid is written the other way, from the record they let cite, where it means the same written that way, and dropped where it does not, each with the sentence of the record's text that names it.
- Decision → `ADR-61 §Decision: A record's text cites each of its edges without the record name of the record it names`: **cited**
  - before: We will run one migration that writes a proposal node for each past proposal, and one for the direct retirement, at their original versions and outside the clock node, renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, rewrites each citation in the records' text as an edge in double brackets that holds no record name, gives each standing term in place an edge to the bounded context that projection grouped it under, gives the six terms written since their edges, as the record keeper placed them: Proposal and Invalidated sentence to the proposal context, and Record change, Agent, Abandoned (a record's) and Recs files to Record management, and brings each standing record's citations, uses, calls, imports and belongings into the categories its category points to, with no loop, in place: one the categories forbid is written the other way, from the record they let cite, where it means the same written that way, and dropped where it does not, each with the sentence of the record's text that names it.
  - after: We will run one migration that writes a proposal node for each past proposal, and one for the direct retirement, at their original versions and outside the clock node, renumbers every record in place, replacing each old identifier in the records' text and fields with its new one, rewrites each citation in the records' text as an edge in double brackets that holds no record name, as [[ADR-61 §Decision]] decides, gives each standing term in place an edge to the bounded context that projection grouped it under, gives the six terms written since their edges, as the record keeper placed them: Proposal and Invalidated sentence to the proposal context, and Record change, Agent, Abandoned (a record's) and Recs files to Record management, and brings each standing record's citations, uses, calls, imports and belongings into the categories its category points to, with no loop, in place: one the categories forbid is written the other way, from the record they let cite, where it means the same written that way, and dropped where it does not, each with the sentence of the record's text that names it.

## BR-24: A proposed record belongs to one proposal

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the revision, naming Mara's proposal
  - after: Then the recs files refuse the revision, naming Mara's proposal, as [[UI-25]] gives

## BR-25: A proposal is accepted or abandoned once

- 2 → `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`: **cited**
  - before: Then the recs files refuse, naming the change that accepted it
  - after: Then the recs files refuse, naming the change that accepted it, as [[UI-17]] gives
- 3 → `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`: **cited**
  - before: Then the recs files refuse, naming the change that abandoned it
  - after: Then the recs files refuse, naming the change that abandoned it, as [[UI-17]] gives
- 4 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the revision
  - after: Then the recs files refuse the revision, as [[UI-25]] gives

## BR-26: A proposal's records rest only on standing records and on one another

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming Ola's proposal
  - after: Then the recs files refuse the proposal, naming Ola's proposal, as [[UI-25]] gives
- 3 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming "Only accepted records count in a decision"
  - after: Then the recs files refuse the proposal, naming "Only accepted records count in a decision", as [[UI-25]] gives
- 7 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming Ola's proposal
  - after: Then the recs files refuse the proposal, naming Ola's proposal, as [[UI-25]] gives

## BR-29: A successor replaces only a standing record

- 2 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: Then the recs files refuse the proposal, naming Mara's successor
  - after: Then the recs files refuse the proposal, naming Mara's successor, as [[UI-15]] gives
- 3 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: Then the recs files refuse to accept it, naming Mara's successor
  - after: Then the recs files refuse to accept it, naming Mara's successor, as [[UI-15]] gives
- 4 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal
  - after: Then the recs files refuse the proposal, as [[UI-25]] gives
- 5 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: Then the recs files refuse to accept it, naming Mara's retirement and its reason
  - after: Then the recs files refuse to accept it, naming Mara's retirement and its reason, as [[UI-15]] gives

## BR-31: No citation joins a missing record or section

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming step 7
  - after: Then the recs files refuse the proposal, naming step 7, as [[UI-25]] gives
- 3 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming BR-20261202-zz9q
  - after: Then the recs files refuse the proposal, naming BR-20261202-zz9q, as [[UI-25]] gives
- 4 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming step 7
  - after: Then the recs files refuse the proposal, naming step 7, as [[UI-25]] gives

## BR-33: Only a proposed or an accepted record changes status

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the move
  - after: Then the recs files refuse the move, as [[UI-25]] gives
- 4 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the move
  - after: Then the recs files refuse the move, as [[UI-25]] gives

## BR-37: A proposal retires only a standing record

- 2 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: Then the recs files refuse to accept it, naming Mara's retirement
  - after: Then the recs files refuse to accept it, naming Mara's retirement, as [[UI-15]] gives
- 3 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: Then the recs files refuse to accept it, naming Mara's successor
  - after: Then the recs files refuse to accept it, naming Mara's successor, as [[UI-15]] gives
- 4 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal
  - after: Then the recs files refuse the proposal, as [[UI-25]] gives

## BR-40: A term belongs to one bounded context

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming "Quote"
  - after: Then the recs files refuse the proposal, naming "Quote", as [[UI-25]] gives
- 3 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal, naming "Quote"
  - after: Then the recs files refuse the proposal, naming "Quote", as [[UI-25]] gives
- 5 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the revision, naming "Quote"
  - after: Then the recs files refuse the revision, naming "Quote", as [[UI-25]] gives
- the record as a whole → `DD-16 §v4: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`: **cited**
  - before: Rule: Each term belongs to exactly one bounded context.
  - after: Rule: Each term belongs to exactly one bounded context, as [[DD-16 §v4]] gives.

## BR-41: One status change per record per record change

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the record change
  - after: Then the recs files refuse the record change, as [[UI-25]] gives
- the record as a whole → `DD-20 §v4: A proposal is its title, the records it proposes, the records it would retire and the edges it moves`: **dropped**. DD-20 §v4 (no record is retired twice) follows from the rule rather than the rule from it, and no sentence of BR-41 speaks of retiring.

## BR-42: A record a revision removes from its proposal is abandoned

- the record as a whole → `IO-52: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`: **dropped**. The rule says what removing a record does (it is abandoned); how a revision file writes a removal (IO-52) is not what it rests on. The migration wrote this edge the other way (an I/O format may not cite a business rule).

## BR-43: A proposal has a title

- 2 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: Then the recs files refuse the proposal
  - after: Then the recs files refuse the proposal, as [[UI-25]] gives
- the record as a whole → `DD-20 §v1: A proposal is its title, the records it proposes, the records it would retire and the edges it moves`: **cited**
  - before: Rule: Every proposal has a title.
  - after: Rule: Every proposal has a title, as [[DD-20 §v1]] gives.
- the record as a whole → `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`: **dropped**. The review file shows the proposal's name; the rule does not rest on it. Written the other way by the migration.
- the record as a whole → `IO-48: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves`: **dropped**. The proposal file holds a title because of the rule; the rule does not rest on the file's form. Written the other way by the migration.

## IO-45: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves

- the record as a whole → `ADR-46 §Decision: Serve the records service over HTTP`: **cited**
  - before: Format: JSON (RFC 8259): one object, the body of recs-db's POST to the service's /changes, of content type application/json.
  - after: Format: JSON (RFC 8259): one object, the body of recs-db's POST to the service's /changes, as [[ADR-46 §Decision]] gives, of content type application/json.
- the record as a whole → `ADR-59 §Decision, §Consequences: Send each record change as its smallest unique representation`: **cited**
  - before: retires: each retirement, [[DD-15]]: id, the identifier of the record to retire, and reason, the reason.
  - after: retires: each retirement, [[DD-15]]: id, the identifier of the record to retire, and reason, the reason, as [[ADR-59 §Decision, §Consequences]] gives.

## IO-47: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text

- the record as a whole → `ADR-51 §Decision: Each term and each bounded context is a record of its own`: **cited**
  - before: Absent, it supersedes none. - BELONGS_TO: the bounded context a term belongs to.
  - after: Absent, it supersedes none. - BELONGS_TO: the bounded context a term belongs to, as [[ADR-51 §Decision]] gives.
- the record as a whole → `ADR-58 §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`: **cited**
  - before: Without sections it means the whole record; without "from" the whole citing record holds it. - IDENTIFIER: the identifier the service drew for the record's handle.
  - after: Without sections it means the whole record; without "from" the whole citing record holds it. - IDENTIFIER: the identifier the service drew for the record's handle, as [[ADR-58 §Consequences]] gives.
- the record as a whole → `ADR-59 §Decision: Send each record change as its smallest unique representation`: **dropped**. No sentence of IO-47 rests on sending each record change as its smallest representation: it gives how a record is written in a file, and recs-db sends the text whole.

## IO-48: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves

- the record as a whole → `ADR-58 §Decision, §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`: **cited**
  - before: writes the title, and heads each record by a handle;
  - after: writes the title, and heads each record by a handle, as [[ADR-58 §Decision, §Consequences]] gives,;
- the record as a whole → `ADR-59 §Decision, §Consequences: Send each record change as its smallest unique representation`: **cited**
  - before: sends the title, each record, each retirement's identifier and reason, and each move of an edge, in the order the file holds them;
  - after: sends the title, each record, each retirement's identifier and reason, as [[ADR-59 §Decision, §Consequences]] gives, and each move of an edge, in the order the file holds them;

## IO-49: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, in double brackets

- the record as a whole → `ADR-61 §Decision: A record's text cites each of its edges without the record name of the record it names`: **cited**
  - before: writes each edge where the record's text cites it, as cited gives, on one line; what the text cites so is one of the record's edges;
  - after: writes each edge where the record's text cites it, as cited gives, on one line; what the text cites so is one of the record's edges, as [[ADR-61 §Decision]] gives;

## IO-52: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes

- the record as a whole → `ADR-59 §Context, §Consequences: Send each record change as its smallest unique representation`: **cited**
  - before: removal: removes that record from the proposal, or, where the proposal retires that record, that retirement, or, where it moves edges of that record, those moves. What the file does not name stays as the proposal holds it.
  - after: removal: removes that record from the proposal, or, where the proposal retires that record, that retirement, or, where it moves edges of that record, those moves. What the file does not name stays as the proposal holds it, as [[ADR-59 §Context, §Consequences]] gives.

## IO-54: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle

- the record as a whole → `ADR-48 §Decision: Hold the write rules in the records service`: **cited**
  - before: refused: each write rule that refused the proposal: rule, its name;
  - after: refused: each write rule that refused the proposal, as [[ADR-48 §Decision]] gives: rule, its name;
- the record as a whole → `ADR-58 §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws`: **cited**
  - before: proposal: the identifier the service drew for the proposal, TRF, "-" and a number, e.g.
  - after: proposal: the identifier the service drew for the proposal, TRF, "-" and a number, as [[ADR-58 §Decision]] gives, e.g.
- IO-54 superseded IO-42 when TRF-100 (rework-material/drafts/refusal-names-handle/proposal.org) was accepted; this successor supersedes IO-54 and carries its text word for word, with the citations above.

## UC-22: Draft a record in its category's form

- 1 → `IO-31: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`: **cited**
  - before: The recs files give the agent the template and the examples for the record's category.
  - after: The recs files give the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-31]] gives.
- 1 → `IO-50: A business rule's text opens with its rule and numbers its examples`: **cited**
  - before: The recs files give the agent the template and the examples for the record's category.
  - after: The recs files give the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-31]] gives.
- 1 → `IO-51: An architectural decision's text holds its context, decision and consequences, in that order`: **cited**
  - before: The recs files give the agent the template and the examples for the record's category.
  - after: The recs files give the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-31]] gives.
- 1 → `IO-53: A use case's text gives its fields and parts by its section headings and the keys of its lines`: **cited**
  - before: The recs files give the agent the template and the examples for the record's category.
  - after: The recs files give the agent the template and the examples for the record's category, whose form [[IO-53]], [[IO-50]], [[IO-51]] or [[IO-31]] gives.
- 2a1 → `BR-10: Defined words are not offered as candidates`: **already cited** in the use case's Business rules section (`- 2a1: [[BR-10]]; [[BR-7]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a1 → `BR-7: A concept goes by one term`: **already cited** in the use case's Business rules section (`- 2a1: [[BR-10]]; [[BR-7]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a2 → `BR-18: New terms wait for the record keeper's agreement`: **already cited** in the use case's Business rules section (`- 2a2: [[BR-18]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b → `IO-31: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`: **cited**
  - before: The record is a data description whose Lean does not compile:
  - after: The record is a data description whose Lean, as [[IO-31]] gives it, does not compile:

## UC-46: Abandon a proposal

- 2a → `BR-25: A proposal is accepted or abandoned once`: **already cited** in the use case's Business rules section (`- 2a: [[BR-33]]; [[BR-41]]; [[BR-25]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a → `BR-33: Only a proposed or an accepted record changes status`: **already cited** in the use case's Business rules section (`- 2a: [[BR-33]]; [[BR-41]]; [[BR-25]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a → `BR-41: One status change per record per record change`: **already cited** in the use case's Business rules section (`- 2a: [[BR-33]]; [[BR-41]]; [[BR-25]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a → `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`: **cited**
  - before: A write rule refuses it: the agent tells the record keeper each rule that refused it and what it found;
  - after: A write rule refuses it: the agent tells the record keeper each rule that refused it and what it found, as [[UI-17]] gives;

## UC-47: Review a proposal

- 3 → `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`: **cited**
  - before: The agent _validates the proposal against the standing records_. 3. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
  - after: The agent _validates the proposal against the standing records_. 3. The agent shows the record keeper the proposal, as [[UI-24]] and [[IO-46]] give, with each sentence it invalidates and its replacement.
- 3 → `UI-24: The reply that shows a proposal`: **cited**
  - before: The agent _validates the proposal against the standing records_. 3. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
  - after: The agent _validates the proposal against the standing records_. 3. The agent shows the record keeper the proposal, as [[UI-24]] and [[IO-46]] give, with each sentence it invalidates and its replacement.

## UC-68: Create a proposal

- 2 → `ADR-40 §Context: Ship the recs files as skills`: **cited**
  - before: The record keeper tells the agent what is to be recorded. 2. The agent places it in a category by the placement tests.
  - after: The record keeper tells the agent what is to be recorded. 2. The agent places it in a category by the placement tests, as [[ADR-40 §Context]] gives.
- 3 → `BR-3: Only standing records count in a decision`: **already cited** in the use case's Business rules section (`- 3: [[BR-3]]`), which IO-53 reads as CITES edges of that step. No change.
- 4 → `ADR-40 §Context: Ship the recs files as skills`: **cited**
  - before: The agent validates that no standing record already decides it. 4. The agent _drafts the record in its category's form_.
  - after: The agent validates that no standing record already decides it. 4. The agent _drafts the record in its category's form_, as [[ADR-40 §Context]] gives.
- 5 → `ADR-40 §Context: Ship the recs files as skills`: **cited**
  - before: The agent _drafts the record in its category's form_. 5. The agent _finds what the proposal changes_.
  - after: The agent _drafts the record in its category's form_. 5. The agent _finds what the proposal changes_, as [[ADR-40 §Context]] gives.

## UC-69: Validate a proposal against the standing records

- 1a1 → `BR-29: A successor replaces only a standing record`: **already cited** in the use case's Business rules section (`- 1a1: [[BR-29]]; [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 1a1 → `BR-37: A proposal retires only a standing record`: **already cited** in the use case's Business rules section (`- 1a1: [[BR-29]]; [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 1a1 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: 1a1. The agent names the record and the change that took it out of standing.
  - after: 1a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives.
- 1a2 → `BR-3: Only standing records count in a decision`: **already cited** in the use case's Business rules section (`- 1a2: [[BR-3]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a1 → `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`: **cited**
  - before: The agent names the record it would succeed, and each sentence the proposal invalidates in that record;
  - after: The agent names the record it would succeed, and each sentence the proposal invalidates in that record, as [[UI-23]] gives;
- 2b1 → `UI-23: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`: **cited**
  - before: The agent names the record that holds the edge, the edge, and the record the proposal supersedes;
  - after: The agent names the record that holds the edge, the edge, and the record the proposal supersedes, as [[UI-23]] gives;

## UC-70: Revise a proposal

- 4c → `BR-42: A record a revision removes from its proposal is abandoned`: **already cited** in the use case's Business rules section (`- 4c: [[BR-42]]`), which IO-53 reads as CITES edges of that step. No change.

## UC-71: Retire an accepted record

- 1a1 → `DD-15 §v1: A retirement is the identifier of a record a proposal would retire, and the reason`: **cited**
  - before: The agent asks the record keeper why the record no longer holds;
  - after: The agent asks the record keeper why the record no longer holds, as [[DD-15 §v1]] gives;
- 2 → `BR-37: A proposal retires only a standing record`: **already cited** in the use case's Business rules section (`- 2: [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a1 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: 2a1. The agent names the record and the change that took it out of standing;
  - after: 2a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives;
- 4 → `ADR-40 §Context: Ship the recs files as skills`: **cited**
  - before: The agent validates that nothing replaces the record. 4. The agent _finds what the proposal changes_.
  - after: The agent validates that nothing replaces the record. 4. The agent _finds what the proposal changes_, as [[ADR-40 §Context]] gives.

## UC-72: Supersede an accepted record

- 2 → `BR-29: A successor replaces only a standing record`: **already cited** in the use case's Business rules section (`- 2: [[BR-29]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a1 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: 2a1. The agent names the record and the change that took it out of standing;
  - after: 2a1. The agent names the record and the change that took it out of standing, as [[UI-15]] gives;
- 3 → `ADR-40 §Context: Ship the recs files as skills`: **cited**
  - before: The agent validates that the record still stands. 3. The agent _drafts the successor in its category's form_.
  - after: The agent validates that the record still stands. 3. The agent _drafts the successor in its category's form_, as [[ADR-40 §Context]] gives.
- 4 → `ADR-40 §Context: Ship the recs files as skills`: **cited**
  - before: The agent _drafts the successor in its category's form_. 4. The agent _finds what the proposal changes_.
  - after: The agent _drafts the successor in its category's form_. 4. The agent _finds what the proposal changes_, as [[ADR-40 §Context]] gives.

## UC-73: Agree to a proposal

- 2 → `UI-24: The reply that shows a proposal`: **cited**
  - before: The record keeper asks the agent for a proposal to agree to. 2. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
  - after: The record keeper asks the agent for a proposal to agree to. 2. The agent shows the record keeper the proposal, as [[UI-24]] gives, with each sentence it invalidates and its replacement.
- 5 → `ADR-50 §Decision: Write each record change to the records database under a version of its own`: **cited**
  - before: The agent _validates the proposal against the standing records_. 5. The recs files accept the proposal whole.
  - after: The agent _validates the proposal against the standing records_. 5. The recs files accept the proposal whole, as [[ADR-50 §Decision]] gives.
- 5a1 → `BR-29: A successor replaces only a standing record`: **already cited** in the use case's Business rules section (`- 5a1: [[BR-29]]; [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 5a1 → `BR-37: A proposal retires only a standing record`: **already cited** in the use case's Business rules section (`- 5a1: [[BR-29]]; [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 5b1 → `BR-25: A proposal is accepted or abandoned once`: **already cited** in the use case's Business rules section (`- 5b1: [[BR-33]]; [[BR-41]]; [[BR-25]]`), which IO-53 reads as CITES edges of that step. No change.
- 5b1 → `BR-33: Only a proposed or an accepted record changes status`: **already cited** in the use case's Business rules section (`- 5b1: [[BR-33]]; [[BR-41]]; [[BR-25]]`), which IO-53 reads as CITES edges of that step. No change.
- 5b1 → `BR-41: One status change per record per record change`: **already cited** in the use case's Business rules section (`- 5b1: [[BR-33]]; [[BR-41]]; [[BR-25]]`), which IO-53 reads as CITES edges of that step. No change.
- 5b1 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: 5b1. The agent tells the record keeper each rule that refused it and what it found.
  - after: 5b1. The agent tells the record keeper each rule that refused it and what it found, as [[UI-25]] gives.
- 5c1 → `BR-26: A proposal's records rest only on standing records and on one another`: **already cited** in the use case's Business rules section (`- 5c1: [[BR-26]]`), which IO-53 reads as CITES edges of that step. No change.

## UC-74: Find what a proposal changes

- 5 → `BR-22: Withdrawn records, abandoned records and plans hold no invalidated sentence`: **already cited** in the use case's Business rules section (`- 5: [[BR-22]]`), which IO-53 reads as CITES edges of that step. No change.
- 7 → `BR-45: An updated edge goes to the successor and sections that carry what its record rests on`: **already cited** in the use case's Business rules section (`- 7, 8: [[BR-45]]`), which IO-53 reads as CITES edges of that step. No change.
- 8 → `BR-45: An updated edge goes to the successor and sections that carry what its record rests on`: **already cited** in the use case's Business rules section (`- 7, 8: [[BR-45]]`), which IO-53 reads as CITES edges of that step. No change.

## UC-75: Send a proposal

- 1 → `IO-45: A proposal is sent to the service as one JSON object of its title, its records, its retirements and the edges it moves`: **cited**
  - before: 1. The agent sends the proposal, or the revision of an open proposal: each record, each retirement with its reason, each successor drafted and each move of an edge given.
  - after: 1. The agent sends the proposal, as [[IO-48]] and [[IO-45]] give, or the revision of an open proposal, as [[IO-52]] gives: each record, each retirement with its reason, each successor drafted and each move of an edge given.
- 1 → `IO-48: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves`: **cited**
  - before: 1. The agent sends the proposal, or the revision of an open proposal: each record, each retirement with its reason, each successor drafted and each move of an edge given.
  - after: 1. The agent sends the proposal, as [[IO-48]] and [[IO-45]] give, or the revision of an open proposal, as [[IO-52]] gives: each record, each retirement with its reason, each successor drafted and each move of an edge given.
- 1 → `IO-52: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes`: **cited**
  - before: 1. The agent sends the proposal, or the revision of an open proposal: each record, each retirement with its reason, each successor drafted and each move of an edge given.
  - after: 1. The agent sends the proposal, as [[IO-48]] and [[IO-45]] give, or the revision of an open proposal, as [[IO-52]] gives: each record, each retirement with its reason, each successor drafted and each move of an edge given.
- 2a1 → `BR-29: A successor replaces only a standing record`: **already cited** in the use case's Business rules section (`- 2a1: [[BR-29]]; [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a1 → `BR-37: A proposal retires only a standing record`: **already cited** in the use case's Business rules section (`- 2a1: [[BR-29]]; [[BR-37]]`), which IO-53 reads as CITES edges of that step. No change.
- 2a2 → `UI-15: The reply that tells the record keeper a record no longer stands`: **cited**
  - before: 2a2. The agent names the record and the change that took it out of standing;
  - after: 2a2. The agent names the record and the change that took it out of standing, as [[UI-15]] gives;
- 2b1 → `BR-24: A proposed record belongs to one proposal`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-26: A proposal's records rest only on standing records and on one another`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-27: A record has edges only to its own category and the categories its category points to`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-28: No chain of edges leads back to the record it starts from`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-31: No citation joins a missing record or section`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-33: Only a proposed or an accepted record changes status`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-41: One status change per record per record change`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `BR-43: A proposal has a title`: **already cited** in the use case's Business rules section (`- 2b1: [[BR-31]]; [[BR-33]]; [[BR-41]]; [[BR-24]]; [[BR-26]]; [[BR-43]]; [[BR-27]]; [[BR-28]]`), which IO-53 reads as CITES edges of that step. No change.
- 2b1 → `UI-25: The reply that tells the record keeper why a write rule refused a change`: **cited**
  - before: 2b1. The agent tells the record keeper each rule that refused it and what it found;
  - after: 2b1. The agent tells the record keeper each rule that refused it and what it found, as [[UI-25]] gives;

## UI-24: The reply that shows a proposal

- the record as a whole → `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`: **cited**
  - before: then gives the path of the file recs-db wrote with the proposal and each record's text.
  - after: then gives the path of the file recs-db wrote with the proposal and each record's text, as [[IO-46]] gives.

## Data descriptions: the question under DD-18

A data description's text is one Lean block, and IO-49 reads no edge inside a block, so none of these edges can be cited in its record's text. No DD record takes a successor here; each edge to a record this proposal supersedes moves to that successor (below). Keep them uncited, drop them, or change IO-49/IO-31?

- DD-14 (the record as a whole) → `ADR-51 §Decision: Each term and each bounded context is a record of its own`
- DD-15 (the record as a whole) → `ADR-56 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`
- DD-17 (the record as a whole) → `ADR-58 §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws`
- DD-18 (v1) → `ADR-58 §Decision: Number each kind of record, and proposals, from a sequence of its own that the service draws`
- DD-20 (the record as a whole) → `ADR-56 §Decision: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`
- DD-21 (the record as a whole) → `ADR-62 §Decision: Move each edge that says what a record rests on to the successor of the record it names, in place`

## Moves: edges of standing records outside the proposal

Each edge of a standing record outside the proposal to a record the proposal supersedes moves to its successor, the same sections (each successor keeps its predecessor's sections). 24 edges of 15 records:

- ADR-65 CITES ADR-63 §Consequences from Context to ?adr-63 §Consequences
- ADR-66 CITES ADR-62 §Decision from Context to ?adr-62 §Decision
- DD-14 CITES ADR-51 §Decision to ?adr-51 §Decision
- DD-15 CITES ADR-56 §Decision to ?adr-56 §Decision
- DD-17 CITES ADR-58 §Consequences to ?adr-58 §Consequences
- DD-18 CITES ADR-58 §Decision from v1 to ?adr-58 §Decision
- DD-20 CITES ADR-56 §Decision to ?adr-56 §Decision
- DD-21 CITES ADR-62 §Decision to ?adr-62 §Decision
- F-19 CITES ADR-63 from 2 to ?adr-63
- IO-46 CITES IO-47 to ?io-47
- IO-46 CITES IO-49 to ?io-49
- IO-50 CITES IO-49 to ?io-49
- IO-51 CITES IO-49 to ?io-49
- IO-53 CITES IO-49 to ?io-49
- UC-48 CALLS UC-47 from 2 to ?uc-47
- UC-48 CALLS UC-68 from 1 to ?uc-68
- UC-48 CALLS UC-71 from var 1 to ?uc-71
- UC-48 CALLS UC-72 from var 1 to ?uc-72
- UC-48 CALLS UC-73 from 2b1 to ?uc-73
- UC-70 CITES BR-42 from 4c to ?br-42
- UC-70 CITES BR-42 to ?br-42
- UC-70 CALLS UC-22 from 2 to ?uc-22
- UC-70 CALLS UC-69 from 4a1 to ?uc-69
- UC-70 CALLS UC-75 from 4 to ?uc-75

## Changes beyond the citations: examples wrapped in a block

An indented example is no block, so recs-db reads each [[...]] in it as an edge of the record (IO-49), and an illustrative one names a record that does not exist. Each such example is wrapped, as IO-32 gives a block, between `#+begin_example` and `#+end_example`, its lines unchanged:

- IO-49:

```
    A reserved book is refused, as [[EX-12 §2]] says.
```

- IO-49:

```
    A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says.
```

- IO-49:

```
    A reserved book is refused, as [[EX-15 §3][EX-15 §3: Renew a loan]] says.
```

- IO-49:

```
    A loan lasts as long as [[?loan-period]] says.
```


## Questions for the record keeper

- The data descriptions, above.
- Edges dropped from business rules (BR-41 → DD-20 §v4, BR-42 → IO-52, BR-43 → IO-48, IO-46): written the other way by the migration; the rule does not rest on the format. BR-40 → DD-16 §v4 and BR-43 → DD-20 §v1 are cited instead, as the rule restates the invariant.
- IO-47 → ADR-59 §Decision dropped: no sentence of IO-47 rests on the smallest representation.
- Lower confidence: IO-42 → ADR-48 §Decision, placed at `refused: each write rule that refused the proposal`.
- Lower confidence: UC-68 §2, §4, §5, UC-71 §4 and UC-72 §3, §4 cite ADR-40 §Context, where the agent's doing the placing, drafting and finding is in §Consequences; the edge's section is kept as it stands.
- Lower confidence: ADR-59 Context → ADR-56 §Decision (placed at the agreement or abandonment sent as the proposal's identifier), UC-73 §5 → ADR-50 §Decision (accepting the proposal whole), UC-46 §2a → UI-17 (the reply of one rule, cited at a step for any rule).
