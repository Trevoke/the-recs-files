# A use case

```org
* ?renew Renew a loan
:PROPERTIES:
:KIND: UC
:CITES: EX-12 from 3b
:USES: EX-36 from 1; EX-19 from 1
:CALLS: EX-52 from 2
:END:
** Primary actor
Borrower

** Scope
The library

** Level
User goal

** Trigger
A borrower wants to keep a book past its due date.

** Stakeholders and interests
- i1. Borrower – wants to keep a book they are still reading.

** Main success scenario
1. The [[EX-19][borrower]] asks the desk to renew a [[EX-36][loan]].
2. The desk [[EX-52][finds the loan]].
3. The desk moves the loan's due date.

** Extensions
3a. Another borrower has reserved the book:
    3a1. The desk refuses the renewal; the use case fails.
3b. The loan was renewed twice already:
    3b1. The desk refuses the renewal; the use case fails.

** Business rules
- 3b: [[EX-12]]
```

Why each part is there:

- An edge that a step or extension holds names it after "from"; one without "from" is held by the use case as a whole. An edge two of them hold is written twice, whole: `:CITES: EX-12 from 3a; EX-12 from 3b`.
- The title is the primary actor's goal: a use case is organised around the goal of one primary actor, and a reader finds it by that goal.
- Scope says what system it is about; Level how high its goal sits: Summary, User goal, or Subfunction for behaviour two or more use cases share and call.
- A Subfunction holds no Stakeholders and interests, Trigger, Minimal guarantee or Success guarantee.
- Stakeholders and interests says who wants something of the use case, and what: at least one interest in every use case but a Subfunction. Each serves the vision, so that the use case, and each record it leads to, is there for the vision: the borrower's, above, serves that library's need to know which books it can lend today, and from when.
- The main success scenario is the path where nothing goes wrong; each extension is keyed to the step where things go otherwise, and says where the work goes next.
- Each step that calls a use case links it with the words the step says, so the step reads as a sentence.
- Business rules names the rules each step keeps, by citation; the rule's text stays in its own record.
- The sections come in the form's order, and a step or extension under the one it belongs to, indented four spaces to each level, because recs-db reads each by its heading and its key.
