---
carried-out: dfcb7d691a917dcb27715dfe0ee3e94832a9f64a
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-images, on the branch trf-2026-12-27-images, once trf-2026-12-27-search-model is merged into congruence and congruence into this branch, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T20:00:17.571217205Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The skill, its templates and its examples, with the rows of the map, for `BR-292: Each interest of a use case serves the vision`, `UC-307 §2f, §2f1: Draft a record in its category's form` and `IO-228: The text of a business rule`: `grep -rc 'serves the vision' skills/recs-writing-records` gives 0 for every file; then `block 1 >$P/text.py; python3 $P/text.py` says nothing. A row whose lines moved is moved with them.

       import csv,difflib,io,sys
       MAP='docs/reification-skills-map.csv'
       def edit(f,swaps,rows):
           old=open(f).read();new=old
           for a,b in swaps:
               assert new.count(a)==1,(f,a[:70],new.count(a));new=new.replace(a,b)
           open(f,'w').write(new)
           o,n=old.split('\n'),new.split('\n');at={}
           for tag,i,j,k,l in difflib.SequenceMatcher(None,o,n,False).get_opcodes():
               for x in range(i,j): at[x+1]=min(k+x-i,l-1)+1
           def line(t):
               found=[i+1 for i,x in enumerate(n) if x.startswith(t)];assert len(found)==1,(f,t,found);return found[0]
           kept=list(csv.reader(open(MAP)))
           for r in kept[1:]:
               if r[2]==f: r[3],r[4]=str(at[int(r[3])]),str(at[int(r[4])])
           for rec,sec,a,b in rows:
               r=[rec,sec,f,str(line(a)),str(line(b or a))]
               if r in kept: continue
               before=[i for i,x in enumerate(kept) if x[2]==f and int(x[3])<=int(r[3])]
               kept.insert(before[-1]+1,r)
           out=io.StringIO();csv.writer(out,lineterminator='\n').writerows(kept);open(MAP,'w').write(out.getvalue())

       W='skills/recs-writing-records/'
       SUB='   - Behaviour that two or more use cases share is a use case of its own, of level Subfunction, that each calls.\n'
       WEIGH="   - **Each interest of a use case serves the vision.** Weigh each against `docs/vision.org`: what the stakeholder wants is part of what its one sentence promises, or of a need it says the system meets. Where one is not, even one the record keeper gave you, stop and propose nothing: ask them whether the interest goes or the vision changes. A Subfunction holds no interest, and serves those of the use cases that call it.\n"
       edit(W+'SKILL.md',[(SUB,SUB+WEIGH)],[('UC-307','2f','   - **Each interest',''),('UC-307','2f1','   - **Each interest',''),('BR-292','','   - **Each interest','')])
       edit(W+'assets/use-case.org',[('- i1. <stakeholder> – <what they want>\n','- i1. <stakeholder> – wants <what they want of it, which serves the vision>\n')],[('BR-292','','- i1. <stakeholder>','')])
       LEVEL='- A Subfunction holds no Stakeholders and interests, Trigger, Minimal guarantee or Success guarantee.\n'
       edit(W+'references/use-case.md',[
        ('A borrower wants to keep a book past its due date.\n','A borrower wants to keep a book past its due date.\n\n** Stakeholders and interests\n- i1. Borrower – wants to keep a book they are still reading.\n'),
        (LEVEL,LEVEL+'- Stakeholders and interests says who wants something of the use case, and what: at least one interest in every use case but a Subfunction. Each serves the vision, so that the use case, and each record it leads to, is there for the vision.\n')],
        [('BR-292','','- Stakeholders and interests says','')])
       edit(W+'assets/business-rule.org',[
        ('Given <what holds>\nWhen <what happens>\nThen <what follows, holding or breaking the rule>\n','Given <the state it starts from>\nWhen <the one thing an actor or the system does>\nThen <what the system or an actor then does, or what then holds>\n'),
        ('Given <what holds>\nWhen <what happens>\nThen <what follows>\n','Given <the state it starts from>\nWhen <the one thing an actor or the system does>\nThen <what the system or an actor then does, or what then holds>\n')],[])
       CARRY='played out in Given, When and Then.\n'
       edit(W+'references/business-rule.md',[(CARRY,CARRY+'- Given says the state the example starts from; When, the one thing an actor or the system does, and which of them does it; Then, what the system or an actor then does, or what then holds. When and Then are in the present tense, and each says what is done with the verb of the term for it, where the ubiquitous language has one: "renews", for a renewal. What was done before belongs in Given.\n')],
        [('IO-228','','- Given says','')])

2. See what changed: `grep -rl 'serves the vision' skills/recs-writing-records | sort` names SKILL.md, assets/use-case.org and references/use-case.md; `sort docs/reification-skills-map.csv | uniq -d` says nothing; and `block 2 >$P/rows.py; python3 $P/rows.py` says six rows, each with the opening of the line it names, which holds what its record says.

       import csv
       for r in csv.reader(open('docs/reification-skills-map.csv')):
           if r[0] in ('BR-292', 'IO-228') or r[:2] in (['UC-307', '2f'], ['UC-307', '2f1']):
               print(*r, '|', open(r[2]).read().split('\n')[int(r[3]) - 1][:60])

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add skills/recs-writing-records docs/reification-skills-map.csv
       git commit -q -m "skills: the agent asks where an interest serves nothing in the vision, and an example says one thing done, by whom (BR-292, UC-307, IO-228)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: interests and examples, epic 1, user story 1, task 2 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
