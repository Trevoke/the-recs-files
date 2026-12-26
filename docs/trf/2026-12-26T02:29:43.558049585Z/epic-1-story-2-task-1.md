---
carried-out: f6e88d89dfca6f666162488eb86c76081642c1de
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries. Nothing is started, and no test is run: only comments change.

1. `git grep -o 'UC-242' -- service | wc -l` gives 90. They cite the use case that `UC-249: Start the records service` supersedes, and each section carries there what it carried, from inference 321.
2. Move each, with its sections:

       git grep -l 'UC-242' -- service | xargs sed -i 's/UC-242\( §[^:]*\)\?: Start the records service/UC-249\1: Start the records service/'

3. `git grep -c 'UC-242' -- service` prints nothing, `git grep -o 'UC-249' -- service | wc -l` gives 90, and `git diff --stat | tail -1` gives 10 files changed, 90 insertions(+), 90 deletions(-). `git diff -U0 -- service | grep '^[-+] ' | sed 's/UC-242/UC-249/; s/^.//' | sort | uniq -c | awk '$1 % 2' | wc -l` gives 0: nothing but the identifier changed.
4. `git status --short` names ten files, all under service/, and nothing else. Commit them, each staged by its name, with this message above the attribution lines your session gives you:

       service: its citations of the start of the records service are of the use case that stands (UC-249)
