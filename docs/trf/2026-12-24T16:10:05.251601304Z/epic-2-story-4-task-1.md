---
carried-out: 655c18a7892e762972d13bcdd7320cde28bf9b9e
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all in one shell. Never print the environment. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-4-task-1.md
       files="README.md CONTRIBUTING.md workflows/skills-realization/README.md"
       said() { grep -niE 'realiz' $files; }
       cited() { grep -noE '`[A-Z]+-[0-9][^`]*: [^`]*`' $files; }
       recs() { (cd /home/stag/src/workbench/recs-files-relatedb/recs_db && ./recs-db "$@"); }

1. Find the places, for `UC-240 §1: Reify a change in the system's reification modalities`:

       git diff --stat fc77352 -- $files
       said | wc -l
       cited

   The first gives nothing: the files are as this plan was written on. Where it gives anything, stop and say so. The second gives 14. The third gives 7 lines: README.md 116 twice, 117 twice, CONTRIBUTING.md 24, and workflows/skills-realization/README.md 5 and 24.
2. Change 8 lines and take 2 out, for `UL-137: Reification` (Record reification), `UC-188: Change the standing records`, `ADR-177 §Decision, §Consequences: Keep the evals' questions in a repository of their own`, `ADR-180 §Decision: Store the graph of the records in a Relate database`, `BR-250: The records store is kept outside the repository by default` and `DD-54: Category`; from inferences 156 and 211 to 216. Of the lines of workflows/skills-realization/README.md that say realization or realize, line 3 changes; 4, 5, 6, 11, 12 and 14 are what it says of the superseded UW-20261015-nkb5, and 1, 35 and 46 the folder's name, and stay. `git apply` takes the difference once the 7 spaces before each line are gone:

       difference() { sed -n '/^       diff --git/,/^3\. /p' $plan | sed -n 's/^       //p'; }
       difference | git apply

   The difference:

       diff --git a/CONTRIBUTING.md b/CONTRIBUTING.md
       index fb3ed260..7d075120 100644
       --- a/CONTRIBUTING.md
       +++ b/CONTRIBUTING.md
       @@ -1,6 +1,6 @@
        # Contributing
        
       -This project keeps its own records under `docs/`, and `AGENTS.md` says how to
       +This project's own records are in its records store; `AGENTS.md` says how to
        work with them. The skills under `skills/` stay generic: no project
        vocabulary, branch name, file name or tool command is baked into one, and
        project facts live in each project's AGENTS.md. A language may appear in an
       @@ -21,7 +21,7 @@ report of its own run is not evidence.
        
        Each case's question is kept in `the-recs-files-evals`, checked out beside
        this repository, and read from the directory `RECS_EVALS_QUESTIONS` names
       -(`ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`);
       +(`ADR-177 §Decision, §Consequences: Keep the evals' questions in a repository of their own`);
        a run fails without it.
        
        ```sh
       diff --git a/README.md b/README.md
       index 67e7515b..d5419b69 100644
       --- a/README.md
       +++ b/README.md
       @@ -15,8 +15,8 @@ keeper, the person or team whose job is to manage a project's records.
        
        A project keeps **records**: short statements of what its system does and
        why, each about one thing, with an identifier and a title that states its
       -substance. The records are the source of truth for the **realization**. In
       -this project the realization is skill text: the `recs-*` skills under
       +substance. The records are the source of truth for the **reification**. In
       +this project the reification is skill text: the `recs-*` skills under
        `skills/`, checked by the evals under `evals/`. The record keepers are the
        source of truth for the records: a record changes only at their direction.
        
       @@ -42,8 +42,6 @@ are the hub; most other categories are spokes that a use case's steps cite.
        | UL | Ubiquitous language: what a term means (Evans) |
        | BC | Bounded context |
        | ADR | Architectural decision: a pattern the codebase follows, and why (Nygard) |
       -| F | Feature (EARS): being retired |
       -| UW | User workflow: being converted to use cases |
        
        The sources of these forms are in `docs/knowledge-base/`. To see what stands
        now:
       @@ -115,7 +113,7 @@ A record change is a proposal, numbered `TRF-n`. In outline:
        The records that govern this are the use cases, starting from
        `UC-188: Change the standing records`, with `UC-193: Create a proposal`,
        `UC-236: Send a proposal` and `UC-194: Agree to a proposal`. Read them with
       -`./recs-db show`; each names the business rules its steps rest on.
       +`./recs-db show`; a use case whose steps rest on business rules names them.
        
        ## The skills
        
       @@ -129,7 +127,7 @@ The records that govern this are the use cases, starting from
          `recs-systematic-debugging`, `recs-reviewing-code`, `recs-reification-checks`,
          `recs-receiving-code-review`, `recs-using-git-worktrees`,
          `recs-finishing-a-development-branch`: the
       -  development flow, from brainstorming to a realization of the records.
       +  development flow, from brainstorming to a reification of the records.
        
        The skills are generic: a project's own facts live in its AGENTS.md.
        
       diff --git a/workflows/skills-realization/README.md b/workflows/skills-realization/README.md
       index a76c4fe1..fe665033 100644
       --- a/workflows/skills-realization/README.md
       +++ b/workflows/skills-realization/README.md
       @@ -1,6 +1,6 @@
        # Skills realization
        
       -The flow for a change to this project's own realization: the `recs-*` skills
       +The flow for a change to this project's own reification: the `recs-*` skills
        under `skills/`, checked by the evals under `evals/`. It realizes
        `UW-20261015-nkb5: Realize a change to the system` with skill text as the
        realization modality, one skill to a step:
       @@ -21,7 +21,7 @@ record sections, and never the eval's questions, replies or runs; it runs
        under leash with `leash/write-skill-text.sh`, never as a subagent, so that
        leash refuses it every read of `the-recs-files-evals` and of the history of
        `evals/cases/`
       -(`ADR-20261029-cfj8: Keep the evals' questions in a repository of their own, beside the project`);
       +(`ADR-177 §Decision: Keep the evals' questions in a repository of their own`);
        the eval case or check changes first and is seen to fail on the current
        text; a decision no record holds is raised as a record change and never
        written on the agent's own.

3. Show that the word is gone but where it is left, for `UL-137: Reification` (Record reification):

       said

   It gives 10 lines, each left as it is: README.md 134, which was 136, and workflows/skills-realization/README.md 1, 4, 5, 6, 11, 12, 14, 35 and 46.
4. Show that each citation is a record's own name and that the record stands, for `UL-129: Citation` (Record management) and `UL-133: Standing record` (Record management). It only reads, from the service at 127.0.0.1:4790:

       cited | grep -v UW-
       for id in ADR-177 UC-188 UC-193 UC-194 UC-236; do recs show $id | sed -n 1,2p; done
       recs show ADR-177 | grep -E '^Section [A-Z][a-z]+:' | cut -d: -f1

   The first gives 6 lines. The second gives the title of each as cited, and "Accepted since" of each. The third gives Section Context, Section Decision and Section Consequences.
5. Show that README.md is true of the four use cases it names under "Changing the records", for `UC-188: Change the standing records`, and that its table holds the categories there are, for `DD-54: Category`:

       for id in UC-188 UC-193 UC-236 UC-194; do echo $id $(recs show $id | grep -c '^\*\* Business rules$'); done
       diff <(sed -nE 's/^\| ([A-Z]+) \|.*/\1/p' README.md | sort) <(recs show DD-54 | sed -nE 's/^ *\/-- .*, prefix ([A-Z]+)\. -\/$/\1/p' | sort) && echo same
       grep -n 'docs/' CONTRIBUTING.md

   The first gives UC-188 0, and 1 for each of the others; the second "same", of 10 prefixes; the third the knowledge base entry of line 68 alone, as no line says that the records are under docs/.
6. Show that nothing else changed, after the last change, for `BR-241: Work is reported done only on checks run after its last change`:

       git diff --check -- $files
       git diff --shortstat -- $files
       diff <(git diff -- $files | grep -v '^index ') <(difference | grep -v '^index ') && echo same

   The first gives nothing, the second 3 files changed, 8 insertions(+), 10 deletions(-), and the third "same". No test reads these files, so no suite is run.
7. `git status --short -- $files` names the 3 files. Commit them alone, by name, `git show --shortstat` giving 3 files changed, 8 insertions(+), 10 deletions(-), with `git commit -m ... -- $files` and this message above the attribution lines your session gives you:

       README.md, CONTRIBUTING.md, workflows: reification for realization, and the standing record on the evals' questions cited

       README.md no longer says that each use case it names under "Changing the
       records" names business rules, as one names none, and lists no category that is
       none. CONTRIBUTING.md says the records are in the records store.

       UL-137: Reification
       UC-188: Change the standing records
       DD-54: Category
       BR-250: The records store is kept outside the repository by default
       ADR-180 §Decision: Store the graph of the records in a Relate database
       ADR-177 §Decision, §Consequences: Keep the evals' questions in a repository of their own
