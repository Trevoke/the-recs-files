# History Analyzer Prompt

Dispatch a subagent with this text, each `[…]` in it filled in.

```
Report the reasons written down for how the system at [path] is built. You only
read.

## Find

- The patterns the system follows throughout: how it stores things, how its
  parts are layered and talk to one another, how errors travel, how it is
  tested, built and checked.
- For each, the reason, where one is written down: in the body of a commit
  (`git log` with whole messages, and `git log -S` or `-G` on the files that
  carry the pattern), in the description of a pull request where you can read
  it, or in the docs. Quote the reason, and cite the commit or the file and line.
- Where no reason is written down, say so, and give none of your own.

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
