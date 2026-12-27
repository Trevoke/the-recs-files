---
carried-out: 452111d8492adc35d7a0d23de007f940f8bae9de
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-7.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Say system for project in README.md, CONTRIBUTING.md and packaging/build.mjs, for `UL-118: System`: `block 1 >$P/words.py; python3 $P/words.py; grep -nE '\bprojects?\b' README.md CONTRIBUTING.md packaging/build.mjs` gives one line, of CONTRIBUTING.md: the project beside which a run of the evals is kept, which waits with the evals. No line says realization but the name of the folder workflows/skills-realization/, which waits too. The script may be run again after a merge that brings other text into these files.

       import re
       def words(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(re.sub(r'(?<!beside its\n)\bproject(s?)\b', r'system\1', text))
       words('README.md', ('A project keeps **records**: short statements of what its system does and', 'A system keeps **records**: short statements of what it does and'), ('Then open a project and ask for', "Then open your system's repository and ask for"))
       words('CONTRIBUTING.md', ('no project\nvocabulary', "no system's\nvocabulary"), ('project facts live in each project\'s AGENTS.md', "a system's facts live in its own AGENTS.md"), ("inherits the project's skill list", "inherits the repository's skill list"))
       words('packaging/build.mjs', ('Then open a project and ask for', "Then open your system's repository and ask for"))

2. See the sentences the words stand in: `git diff --word-diff README.md CONTRIBUTING.md packaging/build.mjs` reads as English, and `node packaging/build.mjs claude $P/package v0.0.0` builds the package, whose README.md says "Then open your system's repository and ask for `recs-kickstart`."

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add README.md CONTRIBUTING.md packaging/build.mjs
       git commit -q -m "README, CONTRIBUTING and the packages say system, not project (UL-118)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 7 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
