# Domain-Name Analyzer Prompt

Dispatch a subagent with this text, each `[…]` in it filled in.

```
Report the words the system at [path] uses for its domain, to help the record
keeper define its UL terms, each in its bounded context. You only read.

## What the record keeper named

[The core domain, its bounded contexts, and the use cases, in the record
keeper's own words.]

## Find

- The nouns and verbs of the domain in what serves those use cases, as the
  system spells them: types, tables, fields, modules, functions, the text a
  person reads, the names of tests.
- Several words that seem to name one concept, with every place of each.
- One word that seems to name different concepts in different parts: each
  meaning, and its places. It is a sign of two bounded contexts.
- Which words go together, and which parts share no word.
- Where the system's word is not the record keeper's.

## Rules

- Change nothing: write, move and delete no file, and commit nothing.
- Give each claim its evidence: the file and line, or the commit. No evidence,
  no claim.
- Say how sure each claim is: high, where the system says it outright; medium,
  where you put it together from several places; low, where it is a guess worth
  asking about.
- A comment is a claim to check, not a fact. Report it with what it describes,
  and say whether the two agree.
- Write no record, title or definition, and name nothing with a word of your
  own: give the words the system and its history already use.

## Report

A list of claims, each with its evidence and how sure it is. Then what you
looked for and did not find, in a short list.
```
