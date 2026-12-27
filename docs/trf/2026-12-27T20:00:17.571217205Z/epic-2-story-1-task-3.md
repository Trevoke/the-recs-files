---
carried-out: 55baf06f7f3527969783e49c90ba6160966aca93
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-images, on the branch trf-2026-12-27-images, once trf-2026-12-27-search-model is merged into congruence and congruence into this branch, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. HOME and the records store of step 3 are made under $P. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T20:00:17.571217205Z/epic-2-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. How an image is written in a record, and the command that makes a copy, with the rows of the map and the line of README.md, for `IO-218 §sent, §kept, §path, §words: An attachment in a record's text`, `BR-293 §1, §2, §5: Every attachment a record points to is kept`, `ADR-219 §Decision: Keep each attachment beside the records store, named by its hash` and `ADR-220 §Decision: Copy the records store with relate clone while the service runs`: `grep -rc attachments skills README.md` gives 0 for every file; then `block 1 >$P/text.py; python3 $P/text.py` says nothing. This system's own AGENTS.md is not changed: its command is the record keeper's to agree.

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

       W='skills/recs-writing-records/SKILL.md'
       SHORT='   - A short title that tells a reader of its category why and when to open it.\n'
       IMAGE="   - An image, such as a screenshot or a wireframe, or any other file text cannot hold, is written on one line of the text, in no block, as `[[file:PATH][WORDS]]`: PATH from the folder of the proposal file, and WORDS saying what it shows to a reader who does not open it. recs-db sends the file with the proposal, and the service keeps it. One the service keeps already is written `[[attachment:NAME][WORDS]]` and not sent again: NAME is what follows `/attachments/` in the address `recs-db show` gives for it, and the address itself is refused. What can be written as text, the source of a diagram included, goes in a block instead.\n"
       edit(W,[(SHORT,IMAGE+SHORT)],[('IO-218',s,'   - An image, such as','') for s in ('sent','kept','path','words')]+[('BR-293',s,'   - An image, such as','') for s in ('1','2')])
       A='skills/recs-kickstart/agents-seed.md'
       edit(A,[
        ('the records as they were when it was made; read no record from it.\n','the records as they were when it was made; read no record from it. Beside it,\n`records/store.attachments` holds the images and other files the records point to.\n'),
        ('kept=$(realpath -m "$store")\n','kept=$(realpath -m "$store") attachments=${store%/}.attachments\n'),
        ('relate clone "$store" records/store.new &&\n','''relate clone "$store" records/store.new &&
       set -- records/store &&
       if [ -n "$(ls -A "$attachments" 2>/dev/null)" ]; then
         mkdir -p records/store.attachments && cp -R "$attachments/." records/store.attachments && set -- "$@" records/store.attachments
       fi &&
       '''),
        ("git add --force -- records/store ':(","git add --force -- \"$@\" ':("),
        ('copy of the records store" -- records/store\n','copy of the records store" -- "$@"\n')],
        [('ADR-220','Decision','copy=$(realpath','git commit -m'),('ADR-219','Decision','copy=$(realpath','if [ -n'),('BR-293','5','`records/store.attachments`','')])

       def swap(f, a, b):
           t = open(f).read()
           assert t.count(a) == 1, a
           open(f, 'w').write(t.replace(a, b))
       swap('README.md', '''records store, or, where the repository holds no copy, an empty one is made.
       ''', '''records store, or, where the repository holds no copy, an empty one is made.
       The images and other files the records point to are kept beside the records
       store, in the folder named as it is with `.attachments` after it, and beside the
       copy, in `records/store.attachments`, from where such a start takes them.
       ''')

2. See that `sort docs/reification-skills-map.csv | uniq -d` says nothing, that `grep -c attachments skills/recs-kickstart/agents-seed.md` says 4, and that `grep -E '^(IO-218|BR-293|ADR-219|ADR-220),' docs/reification-skills-map.csv` gives nine rows: six of one line of skills/recs-writing-records/SKILL.md, the one on an image, and three of the command in the seed and of the line above it.

3. Run the command of the seed where there are attachments, where there are none, and where their folder is empty: `block 3 >$P/copy-check.sh; bash $P/copy-check.sh` ends with `so` three times.

       set -eu
       root=$PWD
       mkdir -p $P/home/.local/share/the-recs-files/bin $P/stores $P/library/docs $P/copy
       ln -s ${RECS_RELATE_BIN:?} $P/home/.local/share/the-recs-files/bin/relate
       git archive HEAD records/store | tar -x -C $P/copy
       echo "CYPHERLITE-LOCK-v1 root" >$P/copy/records/store/.cypherlite.lock
       echo "CYPHERLITE-LOCK-v1 wal" >$P/copy/records/store/wal/.cypherlite.lock
       $RECS_RELATE_BIN clone $P/copy/records/store $P/stores/library
       sed -n '/^($/,/^)$/p' skills/recs-kickstart/agents-seed.md >$P/copy.sh
       export HOME=$P/home RECS_STORE=$P/stores/library
       cd $P/library
       git init -q . && git config user.name Ola && git config user.email ola@library.example
       echo library >docs/records-store.name
       sh $P/copy.sh >/dev/null
       [ ! -e records/store.attachments ] && git ls-files | grep -q records/store/manifest.json && echo so
       mkdir $RECS_STORE.attachments
       sh $P/copy.sh >/dev/null
       [ ! -e records/store.attachments ] && echo so
       echo image >$RECS_STORE.attachments/$(printf 0%.0s $(seq 64)).png
       sh $P/copy.sh >/dev/null
       [ "$(git ls-files records/store.attachments | wc -l)" = 1 ] && echo so
       cd $root

4. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 4 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add skills README.md docs/reification-skills-map.csv
       git commit -q -m "skills: an image in a record, and a copy of the records store with its attachments (IO-218, BR-293, ADR-219, ADR-220)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: images, epic 2, user story 1, task 3 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
