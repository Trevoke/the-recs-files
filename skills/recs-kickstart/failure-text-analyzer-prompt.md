# Failure-Text Analyzer Prompt

Dispatch a subagent with this text, each `[…]` in it filled in.

```
Report the text the system at [path] gives a person when it refuses something or
something goes wrong. You only read.

## What the record keeper named

[The use cases, in the record keeper's own words.]

## Find

- Every text a person is shown on a refusal or a failure in those use cases,
  character for character: errors, messages of a check, what a command prints as
  it ends, the body of an error reply.
- For each: where it is given, what condition gives it, and at which step of
  which use case; which tests assert it, and whether they assert all of it.
- Text put together as the system runs: its fixed words, and what fills the
  rest.
- Who each text seems to speak to, such as a borrower or whoever runs the
  system, and why you think so.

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
