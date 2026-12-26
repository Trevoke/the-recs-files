---
carried-out: false
---
Every command is run in bash from the root of the worktree, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. Never start, stop or restart the live service on port 4790. Publish nothing: no tag, no push, no release and no upload. The commands are

       plan=docs/trf/2026-12-26T16:04:07.290241907Z/epic-1-story-2-task-1.md
       mkdir -p $P/download
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

The task changes README.md alone, so it writes no test, from `BR-242 §2: Code is written only after a failing test of it`.

1. The release, for `ADR-207 §Decision: Ship the binaries as files of a release on GitHub`; from inference 366. The newest release holds the three files, and its text says which machines they are for:

       curl -fsS https://api.github.com/repos/Trevoke/the-recs-files/releases | jq -r '.[0] | .tag_name, .body, (.assets[] | .name + " " + .browser_download_url)'

   It prints its tag, a text that names linux-amd64, glibc 2.39 or later and libgcc_s.so.1, and a line for each of recs-db-linux-amd64, recs-service-linux-amd64 and SHA256SUMS. Where it prints anything less, or the release is in another repository, stop here, change nothing, and say so.
2. The text, for `UC-252 §var 3, §1a, §3a: Download the binaries of recs-db and the service`, `IO-195 §program, §platform, §checksum: The files of a release of the recs files` and `ADR-207 §Consequences: Ship the binaries as files of a release on GitHub`; from inferences 366 to 368. `difference 2 | git apply` has README.md say, under Installing, which machines the binaries are for, where to download them, how to validate the checksum of each, what to do where one is wrong, and how to put both in place.

       diff --git a/README.md b/README.md
       index 083c87d8864913f87708de4dcb3ca339cea02dcf..eba752fdaa44d94f06c1e8d763ef18ba0a40e523 100644
       --- a/README.md
       +++ b/README.md
       @@ -181,6 +181,25 @@ tag publishes them, once the release of that tag is made:
        Elsewhere, copy (or link) `skills/recs-*` into a directory the harness reads
        skills from. Then open a project and ask for `recs-kickstart`.
        
       +The skills need two programs, recs-db and the service, which come apart from
       +them, for x86-64 Linux with glibc 2.39 or later and `libgcc_s.so.1`; no other
       +machine is served. To put them on yours by hand:
       +
       +1. Download `recs-db-linux-amd64`, `recs-service-linux-amd64` and `SHA256SUMS`,
       +   all three of the newest release at
       +   https://github.com/Trevoke/the-recs-files/releases, into one new folder.
       +2. In that folder, run `sha256sum --check SHA256SUMS`. It says `OK` of each
       +   binary that is as the release holds it. Where it does not say so of both, put
       +   neither in place, and download them again.
       +3. Put both in a folder on your `PATH`, such as `~/.local/bin`, by their
       +   programs alone:
       +
       +   ```sh
       +   mkdir -p ~/.local/bin
       +   install -m 755 recs-db-linux-amd64 ~/.local/bin/recs-db
       +   install -m 755 recs-service-linux-amd64 ~/.local/bin/recs-service
       +   ```
       +
        ## Other directories
        
        - `rework.org`: the record keeper's rulings for the ongoing rework.

3. Do what the text says, for `BR-241: Work is reported done only on checks run after its last change`, with $P/bin in place of ~/.local/bin. In $P/download, `curl -fsSLO` each of the three addresses step 1 printed. Then `LC_ALL=C sha256sum --check SHA256SUMS` says OK of each binary; and, the commands of the text's third step run so, `stat -c '%a %n' $P/bin/*` prints 755 for recs-db and for recs-service. Run neither: checks 12 and 13 of epic-1-checks.md of docs/trf/2026-12-26T14:19:29.410978807Z/ run them in a network and a home of their own, on these files.
4. `git status --short` names README.md, and nothing else. Delete P, by its name, in a command of its own. Commit README.md with this message above the attribution lines your session gives you:

       README.md: a person with no agent downloads the binaries of a release, validates them and puts them in place (UC-252, IO-195, ADR-207)
