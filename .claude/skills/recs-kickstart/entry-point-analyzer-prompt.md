# Entry-Point Analyzer Prompt

Dispatch a subagent with this text, each `[…]` in it filled in.

```
Report how the system at [path] is entered and what it does then. You only read.

## Find

- Every way a person or another system enters it: commands, routes, handlers,
  screens, jobs, public functions, and what stands for them where it is no code.
- For each: what it takes, what it gives, what it refuses, and what can be done
  next.
- The order in which a person goes through them to get what they came for, as
  far as the system shows it.
- Every "when", at the step it belongs to, split in three: the occasion, such
  as a request, a schedule or an event; what the occasion covers; and any bound
  on it, such as a number of days or of tries.
- Work in progress: branches, flags, unfinished parts, notes of what is to be
  done.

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
