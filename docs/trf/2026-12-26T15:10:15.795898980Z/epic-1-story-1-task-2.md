---
carried-out: 1de38bd83759cb45bbc7222f3151dfa6cf9e4d94
---
It fixes what the reification review of user story 1 found. Every command is run in bash from the root of the worktree, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. Never start, stop or restart the live service on port 4790. Publish nothing: no tag in this repository, no push, no release, no upload, and no workflow started on GitHub. The commands are

       plan=docs/trf/2026-12-26T15:10:15.795898980Z/epic-1-story-1-task-2.md
       mkdir -p $P
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

1. The check, before the change, for `BR-242: Code is written only after a failing test of it`, `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` and `ADR-212 §Consequences: Have GitHub build and make each release when its tag is pushed`; from inferences 384 to 386. It runs the steps of the job `release` that ask GitHub or git something, on a repository it makes in $P, with a `gh` that stands for GitHub's program. Write $P/try.py, `sed -n '/^1\. /,/^2\. /p' $plan | sed -n '/^       import os/,$p' | sed -n 's/^       //p' >$P/try.py`, and run `python3 $P/try.py $P`, which needs python3 with its yaml module. It says "NO:" five times: of the two answers that are not of a release or of none, of the two tags that were moved, and of the skills.

       import os, subprocess, sys, tempfile, yaml
       jobs = yaml.safe_load(open('.github/workflows/package.yml'))['jobs']
       steps = jobs['release']['steps']
       T = tempfile.mkdtemp(dir=sys.argv[1])
       def is_(said, true): print('yes:' if true else 'NO:', said)
       def git(*args): return subprocess.run(['git', '-c', 'user.name=Ola', '-c', 'user.email=ola@example.org', '-C', T + '/origin', *args], check=True, capture_output=True, text=True).stdout.strip()
       os.makedirs(T + '/bin'); os.makedirs(T + '/origin')
       open(T + '/bin/gh', 'w').write('#!/bin/sh\necho "$*" >>"$SAID"\n[ "$1" = api ] || exit 0\n[ -n "$ANSWER" ] || exit 0\necho "gh: $ANSWER" >&2\nexit 1\n')
       os.chmod(T + '/bin/gh', 0o755)
       def run(some, where, **env):
           said = tempfile.mkstemp(dir=T)[1]; out = ''
           for step in some:
               done = subprocess.run(['bash', '-e', '-c', step['run']], cwd=where, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                                     env=dict(os.environ, PATH=T + '/bin:' + os.environ['PATH'], SAID=said, GH_REPO='a/b', RUNNER_TEMP=T, **env))
               out += done.stdout
               if done.returncode: return False, out, open(said).read()
           return True, out, open(said).read()
       first = lambda answer: run(steps[:1], T, TAG='v9.9.9', ANSWER=answer)
       well, out, _ = first('Not Found (HTTP 404)')
       is_('no release: the run goes on', well)
       well, out, _ = first('')
       is_('a release: the run fails, and says that it is already there', not well and 'already there' in out)
       for answer in ('HTTP 503', 'error connecting to api.github.com'):
           well, out, _ = first(answer)
           is_(f'"{answer}": the run fails at once, and quotes it', not well and '::error::' in out and answer in out)
       git('init', '-q'); git('commit', '-q', '--allow-empty', '-m', 'A'); git('tag', 'v9.9.9'); git('tag', '-a', '-m', 'a', 'v9.9.8')
       built = git('rev-parse', 'HEAD')
       git('commit', '-q', '--allow-empty', '-m', 'B')
       last = [n for n, step in enumerate(steps) if 'build-release.sh' in step.get('run', '')][0] + 1
       def release(tag, name):
           subprocess.run(['git', '-c', 'advice.detachedHead=false', 'clone', '-q', '--depth', '1', '--branch', tag, 'file://' + T + '/origin', T + '/' + name], check=True)
           if name.startswith('moved'): git('tag', '-f', *(['-a', '-m', 'b'] if tag == 'v9.9.8' else []), tag)
           return run(steps[last:], T + '/' + name, TAG=tag, ANSWER='', GITHUB_SHA=built)
       for tag in ('v9.9.9', 'v9.9.8'):
           well, out, said = release(tag, 'still-' + tag)
           is_(f'{tag} marks what was built: its release is made', well and 'release create ' + tag in said)
       for tag in ('v9.9.9', 'v9.9.8'):
           well, out, said = release(tag, 'moved-' + tag)
           is_(f'{tag} was moved: no release is made, and the run says why', not well and 'release create' not in said and '::error::' in out and built in out)
       source = [step['with'].get('ref') for step in jobs['package']['steps'] if step.get('with', {}).get('path') == 'source']
       is_('a pushed tag: the skills are of the commit the run was started for', source == ["${{ github.event_name == 'push' && github.sha || env.TAG }}"])

2. The change, for `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed`, `ADR-212 §Consequences: Have GitHub build and make each release when its tag is pushed`, `ADR-211 §Decision: Publish each harness's package only once its release is made` and `IO-195 §platform: The files of a release of the recs files`; from inferences 384 to 387. `difference 2 | git apply`: the job `release` goes on only where GitHub says that the tag has no release, and makes one only while the tag marks what was built; the job `package`, in a run a pushed tag started, takes the skills from the commit that run was started for; CONTRIBUTING.md says which machines the command runs on, and what becomes of a tag moved while its run builds; and two entries of docs/knowledge-base/ say what stood in for what, and what was found out here. Then `python3 $P/try.py $P` says "yes:" nine times, and "NO:" never.

       diff --git a/.github/workflows/package.yml b/.github/workflows/package.yml
       index cabbf9c0df9522513733a5f437c756671294587e..f5424caa0388a8e9f619b4d35038199df1a45c5b 100644
       --- a/.github/workflows/package.yml
       +++ b/.github/workflows/package.yml
       @@ -29,10 +29,14 @@ jobs:
                env:
                  GH_TOKEN: ${{ github.token }}
                run: |
       -          if gh api "repos/$GH_REPO/releases/tags/$TAG" --silent 2>/dev/null; then
       +          if said=$(gh api "repos/$GH_REPO/releases/tags/$TAG" --silent 2>&1); then
                    echo "::error::the release of $TAG is already there: it stays as it was made, and nothing is published"
                    exit 1
                  fi
       +          case $said in
       +            *"(HTTP 404)"*) ;;
       +            *) echo "::error::GitHub did not say whether $TAG has its release, so none is made: $said"; exit 1 ;;
       +          esac
              - uses: actions/checkout@v7
                with:
                  persist-credentials: false
       @@ -60,6 +64,15 @@ jobs:
                env:
                  RECS_RELATE_BIN: ${{ runner.temp }}/relate
                run: sh packaging/build-release.sh "$RUNNER_TEMP/release" .erlang
       +      # ADR-212 §Consequences: Have GitHub build and make each release when its tag is pushed
       +      - name: Validate that the tag still marks what was built
       +        run: |
       +          git fetch --quiet --depth 1 origin "refs/tags/$TAG"
       +          marks=$(git rev-parse "FETCH_HEAD^{commit}")
       +          [ "$marks" = "$GITHUB_SHA" ] || {
       +            echo "::error::the tag $TAG was moved: it marks $marks now, and this run built $GITHUB_SHA, so it makes no release"
       +            exit 1
       +          }
              # ADR-207 §Decision: Ship the binaries as files of a release on GitHub
              # docs/knowledge-base/gh-release-create-uploads-the-files-it-is-given-to-a-draft-and-publishes-it-once-all-are-there.org: gh release create uploads the files it is given to a draft, and publishes it once all are there
              - name: Make the release
       @@ -103,9 +116,10 @@ jobs:
              - uses: actions/checkout@v4
                with:
                  path: tools
       +      # ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed
              - uses: actions/checkout@v4
                with:
       -          ref: ${{ env.TAG }}
       +          ref: ${{ github.event_name == 'push' && github.sha || env.TAG }}
                  path: source
              - uses: actions/setup-node@v4
                with:
       diff --git a/CONTRIBUTING.md b/CONTRIBUTING.md
       index f3d6369b224420aa273d66f6c4230f83b66fe071..c7704cbf88d881f8560d0374cf18c8722abce12a 100644
       --- a/CONTRIBUTING.md
       +++ b/CONTRIBUTING.md
       @@ -81,6 +81,9 @@ the failed jobs; where it is in what the tag marks, a re-run fails the same way:
        mend it, and push the tag anew. Where one package fails once the release is made,
        the others are still published: re-run the failed jobs.
        
       +A tag moved and pushed again while its first run still builds has its release
       +made by the second run: the first fails, and says that the tag was moved.
       +
        A release, once made, stays as it was made. Pushing its tag again publishes
        nothing: the run fails, and says that the release is already there. A fix goes
        out under a new tag.
       @@ -98,8 +101,8 @@ node packaging/build.mjs claude /tmp/recs-claude v1.0.0-beta
        ```
        
        The workflow makes the three files a release holds, `recs-db-linux-amd64`,
       -`recs-service-linux-amd64` and `SHA256SUMS`, with one command, which runs on any
       -x86-64 Linux and makes them in a new folder:
       +`recs-service-linux-amd64` and `SHA256SUMS`, with one command, which runs on
       +x86-64 Linux with glibc 2.38 or later and makes them in a new folder:
        
        ```sh
        sh packaging/build-release.sh FOLDER .erlang
       diff --git a/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org b/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org
       index e3487e601f9e398b5417bbe77b193298d55e10a9..647b41bbc2770e8b71cdb79d2c81c1c2aa6b6ce1 100644
       --- a/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org
       +++ b/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org
       @@ -3,6 +3,7 @@
        *What it establishes.* On GitHub:
        
        - A pushed tag starts the workflow as the commit it marks holds it, and =actions/checkout= with no =ref= checks out that commit. A re-run uses the same commit, up to 30 days after the first run, so it does not see what was mended since. Started by hand, a workflow and that checkout are those of the branch or tag it is started on.
       +- Where the tag was moved since the run started, =actions/checkout= with no =ref= fails at v7, "The ref may have been updated after the workflow was triggered", and at v4 checks out the commit the run was started for, which =github.sha= names, also for an annotated tag.
        - What a workflow does with its own token, =GITHUB_TOKEN=, starts no other workflow, but for =workflow_dispatch=, =repository_dispatch= and some pull requests. A workflow that waits for a release another one makes so is never started by it. A job that waits for another in one workflow needs no other token.
        - A job is skipped where one it =needs= failed or was skipped, unless its =if= calls a status function: with =!failure() && !cancelled()= it runs after a job that was skipped, and not after one that failed.
        - Where =permissions= names one permission, each it does not name is =none=. =contents: write= is what makes a release.
       @@ -10,4 +11,23 @@
        
        *From the documentation*, https://docs.github.com/en/actions, its pages "Workflows", "Events that trigger workflows", "Triggering a workflow", "Re-running workflows and jobs", "Expressions" and "Workflow syntax", and the README of =actions/checkout= at v7.
        
       -*When and where.* Read on 2026-12-26. It was not run on GitHub.
       +What =actions/checkout= does with a moved tag is in its =src/ref-helper.ts= and =src/git-source-provider.ts=, at v7 and v4.
       +
       +*From a run.* The commit an annotated tag marks is had by git. GitHub's address for it, with the tag as =tags/TAG=, found none, where =refs/tags/TAG= did.
       +
       +#+begin_src sh
       +R=Trevoke/the-recs-files
       +for tag in tags/v1.0.0-beta refs/tags/v1.0.0-beta; do
       +  curl -s https://api.github.com/repos/$R/commits/$tag | grep -m1 -oE '"(sha|message)": *"[^"]*"'
       +done
       +git fetch -q --depth 1 https://github.com/$R.git refs/tags/v1.0.0-beta && git rev-parse FETCH_HEAD 'FETCH_HEAD^{commit}'
       +#+end_src
       +
       +#+begin_example
       +"message": "No commit found for SHA: tags/v1.0.0-beta"
       +"sha": "2bc748f528e96a8139ac65eea4e2d99f7e40c2cb"
       +eb3bb70fd7a3b825468b463a3d3b032e5674033d
       +2bc748f528e96a8139ac65eea4e2d99f7e40c2cb
       +#+end_example
       +
       +*When and where.* Read and run on 2026-12-26. The workflow itself was not run on GitHub.
       diff --git a/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org b/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org
       index 7313c344a3ba276a98c92e0da12905242454b8df..c50067b5fac47a2c6a8c5afb178e4c169902ec9f 100644
       --- a/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org
       +++ b/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org
       @@ -6,6 +6,6 @@ In a container of Ubuntu 24.04 with that Ubuntu's podman, 4.9.3, run as a user w
        
        *From the images' lists*, https://github.com/actions/runner-images: its README.md, and =images/ubuntu/Ubuntu2404-Readme.md= and =images/ubuntu/Ubuntu2604-Readme.md=.
        
       -*From a run.* The =release= job of =.github/workflows/package.yml= was run in such a container, but for its download of Elixir, with a =gh= that only wrote down what it was asked. On 16 processors the Erlang took 68 seconds to build and the binaries 26. How long they take on the runner was not measured.
       +*From a run.* The =release= job of =.github/workflows/package.yml= was run in such a container, step by step and not by GitHub. A clone stood in for its checkout, this machine's Elixir, hex and rebar for its download of Elixir, =mix local.hex= and =mix local.rebar=, and for =gh= a program that only wrote down what it was asked. On 16 processors the Erlang took 68 seconds to build and the binaries 26. How long they take on the runner was not measured.
        
        *When and where.* Read and run on 2026-12-26, on Linux x86-64 with podman 6.2.1.

3. For `BR-241: Work is reported done only on checks run after its last change`: run every check of epic-1-story-1-checks.md in this folder, and of ../2026-12-26T14:19:29.410978807Z/epic-1-story-1-checks.md, as each says, after the last change, committed in a clone in $P where a check needs a commit. Each is found so.
4. `git status --short` names .github/workflows/package.yml, CONTRIBUTING.md and two entries of docs/knowledge-base/, and nothing else. Delete P, by its name, in a command of its own, and each folder a set-up made. Commit them with this message above the attribution lines your session gives you:

       A release is made only while its tag marks what was built, and only where GitHub says there is none (ADR-212)
