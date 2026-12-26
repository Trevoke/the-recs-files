---
carried-out: 86756609918e8006c9f8d2bf4a238f0e131c43c2
---
Every command is run in bash from the root of the worktree, all but the commit in one shell. Never print the environment. P is a new folder of ~/.cache/the-recs-files-build, which is on disk and not in /tmp, by its absolute path, outside any copy of the repository. Never start, stop or restart the live service on port 4790. Publish nothing: no tag, no push, no release, no upload, and no workflow started on GitHub. The commands are

       plan=docs/trf/2026-12-26T15:10:15.795898980Z/epic-1-story-1-task-1.md
       mkdir -p $P
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

It needs podman, the network, python3 with its yaml module, and the image packaging/ubuntu-24.04.image names. It downloads what the repository names alone: the source of Erlang/OTP 28.3, Relate v1.2.0, the packages of service/mix.lock from hex.pm, and, in containers, Ubuntu's own packages. Elixir is this machine's.

1. The check, before the change, for `BR-242: Code is written only after a failing test of it`, `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed` and `ADR-211 §Decision: Publish each harness's package only once its release is made`; from inferences 369 to 375 and 379 to 381. Write $P/shape.py, `sed -n '/^1\. /,/^2\. /p' $plan | sed -n '/^       import yaml/,$p' | sed -n 's/^       //p' >$P/shape.py`, and run `python3 $P/shape.py`. It says "NO:" of each line but the last.

       import yaml
       w = yaml.safe_load(open('.github/workflows/package.yml')); jobs = w['jobs']
       def is_(said, true): print('yes:' if true else 'NO:', said)
       release, package = jobs.get('release', {}), jobs['package']
       is_('a pushed tag alone makes a release', release.get('if') == "github.event_name == 'push'" and w[True]['push'] == {'tags': ['v*']})
       is_('that job alone may write to the repository', w.get('permissions') == {'contents': 'read'} and release.get('permissions') == {'contents': 'write'} and 'permissions' not in package)
       is_('the release is of what the tag marks', any(s.get('uses', '').startswith('actions/checkout@') and 'ref' not in s['with'] for s in release.get('steps', [])))
       is_('the run looks for the release before anything else', 'releases/tags/$TAG' in (release.get('steps') or [{}])[0].get('run', ''))
       is_('each package waits for the release', package.get('needs') == 'release' and package.get('if') == '${{ !failure() && !cancelled() }}')
       is_('each package first looks for the release', 'releases/tags/$TAG' in package['steps'][0].get('run', ''))
       is_('one package that fails stops no other', package['strategy']['fail-fast'] is False)

2. The change, for the same records, `ADR-207 §Decision: Ship the binaries as files of a release on GitHub` and `IO-195 §program, §platform, §checksum: The files of a release of the recs files`; from inferences 369 to 377 and 379 to 381. `difference 2 | git apply`: the workflow gets the job `release`, and its job `package` waits for it; CONTRIBUTING.md and README.md say so; three new entries of docs/knowledge-base/ hold what was read and run to find it out. Then `python3 $P/shape.py` says "yes:" seven times.

       diff --git a/.github/workflows/package.yml b/.github/workflows/package.yml
       index 50c05a9eb9f8d95dbd7e129b13a4b06c12a7a96e..cabbf9c0df9522513733a5f437c756671294587e 100644
       --- a/.github/workflows/package.yml
       +++ b/.github/workflows/package.yml
       @@ -6,11 +6,74 @@ on:
          workflow_dispatch:
            inputs:
              tag:
       -        description: Release tag to package, such as v1.0.0-beta
       +        description: Release tag to package, such as v1.1.0
                required: true
        
       +permissions:
       +  contents: read
       +
        jobs:
       +  # ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed
       +  # docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org: A workflow a pushed tag starts is as the tag marks it, and a release made with its own token starts no other workflow
       +  release:
       +    if: github.event_name == 'push'
       +    # docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org: GitHub's ubuntu-24.04 runner has podman and gh and no Erlang, and ubuntu-latest is Ubuntu 26.04
       +    runs-on: ubuntu-24.04
       +    permissions:
       +      contents: write
       +    env:
       +      TAG: ${{ github.ref_name }}
       +      GH_REPO: ${{ github.repository }}
       +    steps:
       +      - name: Validate that the tag has no release yet
       +        env:
       +          GH_TOKEN: ${{ github.token }}
       +        run: |
       +          if gh api "repos/$GH_REPO/releases/tags/$TAG" --silent 2>/dev/null; then
       +            echo "::error::the release of $TAG is already there: it stays as it was made, and nothing is published"
       +            exit 1
       +          fi
       +      - uses: actions/checkout@v7
       +        with:
       +          persist-credentials: false
       +      - name: Build Erlang
       +        run: sh packaging/build-erlang.sh .erlang
       +      - name: Download Elixir
       +        run: |
       +          curl -fsSL -o "$RUNNER_TEMP/elixir.zip" https://github.com/elixir-lang/elixir/releases/download/v1.19.5/elixir-otp-28.zip
       +          echo "ca481510feb6dabc875bba43e44b25c7abafa53bd7a103639851b7aeace8a022  $RUNNER_TEMP/elixir.zip" | sha256sum --check
       +          unzip -q "$RUNNER_TEMP/elixir.zip" -d "$RUNNER_TEMP/elixir"
       +          echo "$PWD/.erlang/bin" >>"$GITHUB_PATH"
       +          echo "$RUNNER_TEMP/elixir/bin" >>"$GITHUB_PATH"
       +      - name: Download what the service depends on
       +        working-directory: service
       +        run: |
       +          mix local.hex --force
       +          mix local.rebar --force
       +          mix deps.get --check-locked
       +      - name: Download Relate
       +        run: |
       +          version=$(sed -n 's/^# relate-release-version: //p' packaging/relate/SHA256SUMS)
       +          curl -fsSL -o "$RUNNER_TEMP/relate" "https://github.com/relatedb/relate/releases/download/$version/relate-linux-amd64"
       +      # IO-195 §program, §platform, §checksum: The files of a release of the recs files
       +      - name: Build the binaries and their checksums
       +        env:
       +          RECS_RELATE_BIN: ${{ runner.temp }}/relate
       +        run: sh packaging/build-release.sh "$RUNNER_TEMP/release" .erlang
       +      # ADR-207 §Decision: Ship the binaries as files of a release on GitHub
       +      # docs/knowledge-base/gh-release-create-uploads-the-files-it-is-given-to-a-draft-and-publishes-it-once-all-are-there.org: gh release create uploads the files it is given to a draft, and publishes it once all are there
       +      - name: Make the release
       +        env:
       +          GH_TOKEN: ${{ github.token }}
       +        run: |
       +          prerelease=
       +          case $TAG in *-*) prerelease=--prerelease ;; esac
       +          gh release create "$TAG" --verify-tag $prerelease --title "$TAG" --notes-file packaging/release.md "$RUNNER_TEMP"/release/*
       +
       +  # ADR-211 §Decision: Publish each harness's package only once its release is made
          package:
       +    needs: release
       +    if: ${{ !failure() && !cancelled() }}
            runs-on: ubuntu-latest
            strategy:
              fail-fast: false
       @@ -28,6 +91,15 @@ jobs:
              TAG: ${{ inputs.tag || github.ref_name }}
              REPO: the-recs-files-${{ matrix.harness }}
            steps:
       +      # ADR-211 §Decision: Publish each harness's package only once its release is made
       +      - name: Validate that the tag's release is made
       +        env:
       +          GH_TOKEN: ${{ github.token }}
       +        run: |
       +          gh api "repos/$GITHUB_REPOSITORY/releases/tags/$TAG" --silent || {
       +            echo "::error::$TAG has no release that was found, so its package is not published"
       +            exit 1
       +          }
              - uses: actions/checkout@v4
                with:
                  path: tools
       diff --git a/CONTRIBUTING.md b/CONTRIBUTING.md
       index d23128ebb62e96af952f8fb25888231654eabd22..f3d6369b224420aa273d66f6c4230f83b66fe071 100644
       --- a/CONTRIBUTING.md
       +++ b/CONTRIBUTING.md
       @@ -69,19 +69,37 @@ and their situation files. How it is used to improve the skills' wording is in
        
        ## Releasing
        
       -Pushing a `v*` tag runs `.github/workflows/package.yml`, which builds each
       -package with `packaging/build.mjs` and pushes it, tagged, to its repository;
       -each package repository then creates its own release from the CHANGELOG. A
       -package can be built and inspected locally:
       +Pushing a `v*` tag runs `.github/workflows/package.yml`, as the tag marks it. It
       +makes the tag's release in this repository, with the binaries of recs-db and the
       +service. Once that is made, and only then, it builds each package with
       +`packaging/build.mjs` and pushes it, tagged, to its repository; each package
       +repository then creates its own release from the CHANGELOG.
       +
       +Where the release is not made, the run fails, the step that failed says what did,
       +and no package is published. Where the fault was outside this repository, re-run
       +the failed jobs; where it is in what the tag marks, a re-run fails the same way:
       +mend it, and push the tag anew. Where one package fails once the release is made,
       +the others are still published: re-run the failed jobs.
       +
       +A release, once made, stays as it was made. Pushing its tag again publishes
       +nothing: the run fails, and says that the release is already there. A fix goes
       +out under a new tag.
       +
       +A release whose tag has a `-`, such as `v1.1.0-beta`, is made with GitHub's
       +`prerelease` setting on, and GitHub never shows it as the latest.
       +
       +The workflow run by hand, with a tag, publishes the packages of that tag again.
       +It makes no release, and fails where the tag has none.
       +
       +A package can be built and inspected locally:
        
        ```sh
        node packaging/build.mjs claude /tmp/recs-claude v1.0.0-beta
        ```
        
       -A release also offers the binaries of recs-db and the service. On x86-64 Linux,
       -in a checkout of what is released, one command makes the three files it holds,
       -`recs-db-linux-amd64`, `recs-service-linux-amd64` and `SHA256SUMS`, in a new
       -folder:
       +The workflow makes the three files a release holds, `recs-db-linux-amd64`,
       +`recs-service-linux-amd64` and `SHA256SUMS`, with one command, which runs on any
       +x86-64 Linux and makes them in a new folder:
        
        ```sh
        sh packaging/build-release.sh FOLDER .erlang
       @@ -90,5 +108,5 @@ sh packaging/build-release.sh FOLDER .erlang
        It builds the Erlang in `.erlang` where it is not there, builds both binaries
        with it and runs them, as `README.md` says of each command, and needs what they
        need; where one fails, it makes no folder. It publishes nothing.
       -`packaging/release.md` says which machines the files are for: its text goes
       -where the release offers them.
       +`packaging/release.md` says which machines the files are for: it is the text of
       +the release.
       diff --git a/README.md b/README.md
       index 943582821179511e5442fc3ee3dce822923f42a6..083c87d8864913f87708de4dcb3ca339cea02dcf 100644
       --- a/README.md
       +++ b/README.md
       @@ -169,7 +169,7 @@ this project's own skill text; its README says how to set it up.
        ## Installing
        
        `packaging/build.mjs` builds a package for each harness, and pushing a `v*`
       -tag publishes them:
       +tag publishes them, once the release of that tag is made:
        
        | Harness | Install |
        |---|---|
       diff --git a/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org b/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org
       new file mode 100644
       index 0000000000000000000000000000000000000000..e3487e601f9e398b5417bbe77b193298d55e10a9
       --- /dev/null
       +++ b/docs/knowledge-base/a-workflow-a-pushed-tag-starts-is-as-the-tag-marks-it-and-a-release-made-with-its-own-token-starts-no-other-workflow.org
       @@ -0,0 +1,13 @@
       +#+TITLE: A workflow a pushed tag starts is as the tag marks it, and a release made with its own token starts no other workflow
       +
       +*What it establishes.* On GitHub:
       +
       +- A pushed tag starts the workflow as the commit it marks holds it, and =actions/checkout= with no =ref= checks out that commit. A re-run uses the same commit, up to 30 days after the first run, so it does not see what was mended since. Started by hand, a workflow and that checkout are those of the branch or tag it is started on.
       +- What a workflow does with its own token, =GITHUB_TOKEN=, starts no other workflow, but for =workflow_dispatch=, =repository_dispatch= and some pull requests. A workflow that waits for a release another one makes so is never started by it. A job that waits for another in one workflow needs no other token.
       +- A job is skipped where one it =needs= failed or was skipped, unless its =if= calls a status function: with =!failure() && !cancelled()= it runs after a job that was skipped, and not after one that failed.
       +- Where =permissions= names one permission, each it does not name is =none=. =contents: write= is what makes a release.
       +- More than three tags pushed at once start no workflow.
       +
       +*From the documentation*, https://docs.github.com/en/actions, its pages "Workflows", "Events that trigger workflows", "Triggering a workflow", "Re-running workflows and jobs", "Expressions" and "Workflow syntax", and the README of =actions/checkout= at v7.
       +
       +*When and where.* Read on 2026-12-26. It was not run on GitHub.
       diff --git a/docs/knowledge-base/gh-release-create-uploads-the-files-it-is-given-to-a-draft-and-publishes-it-once-all-are-there.org b/docs/knowledge-base/gh-release-create-uploads-the-files-it-is-given-to-a-draft-and-publishes-it-once-all-are-there.org
       new file mode 100644
       index 0000000000000000000000000000000000000000..9d84f790f54a7335ac7de45933388c448e22b365
       --- /dev/null
       +++ b/docs/knowledge-base/gh-release-create-uploads-the-files-it-is-given-to-a-draft-and-publishes-it-once-all-are-there.org
       @@ -0,0 +1,10 @@
       +#+TITLE: gh release create uploads the files it is given to a draft, and publishes it once all are there
       +
       +*What it establishes.* Given files, and not =--draft=, =gh release create= makes a draft release, uploads each file to it, and then publishes it. Where an upload or the publishing fails, it deletes the draft and ends with the error. Only whoever can push to the repository sees a draft, so nobody else sees the release before it holds every file. With =--verify-tag= it makes no release where the repository has no such tag; without it, GitHub makes the tag.
       +
       +*From its source and the documentation.*
       +
       +- =pkg/cmd/release/create/create.go= of https://github.com/cli/cli at v2.106.0, its help: "When you attach assets, gh release create creates a draft release, uploads each asset, and then publishes the release. These steps use separate API requests and do not form a single atomic operation." Its =draftWhileUploading= and =cleanupDraftRelease= show the order, and the draft deleted.
       +- https://docs.github.com/en/rest/releases/releases: "Only users with push access will receive listings for draft releases", and =GET /repos/OWNER/REPO/releases/tags/TAG= will "Get a published release with the specified tag", so a draft is not found there.
       +
       +*When and where.* Read on 2026-12-26. It was not run against GitHub.
       diff --git a/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org b/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org
       new file mode 100644
       index 0000000000000000000000000000000000000000..7313c344a3ba276a98c92e0da12905242454b8df
       --- /dev/null
       +++ b/docs/knowledge-base/githubs-ubuntu-24-04-runner-has-podman-and-gh-and-no-erlang-and-ubuntu-latest-is-ubuntu-26-04.org
       @@ -0,0 +1,11 @@
       +#+TITLE: GitHub's ubuntu-24.04 runner has podman and gh and no Erlang, and ubuntu-latest is Ubuntu 26.04
       +
       +*What it establishes.* The image of the =ubuntu-24.04= runner, 20261129.29.1, lists Podman 4.9.3, GitHub CLI 2.106.0, curl, unzip, binutils and dash, its =sh=. It lists no Erlang and no Elixir. =ubuntu-latest= is another image, of Ubuntu 26.04, with Podman 5.7.0.
       +
       +In a container of Ubuntu 24.04 with that Ubuntu's podman, 4.9.3, run as a user who is not root, =packaging/build-release.sh= makes the three files of a release.
       +
       +*From the images' lists*, https://github.com/actions/runner-images: its README.md, and =images/ubuntu/Ubuntu2404-Readme.md= and =images/ubuntu/Ubuntu2604-Readme.md=.
       +
       +*From a run.* The =release= job of =.github/workflows/package.yml= was run in such a container, but for its download of Elixir, with a =gh= that only wrote down what it was asked. On 16 processors the Erlang took 68 seconds to build and the binaries 26. How long they take on the runner was not measured.
       +
       +*When and where.* Read and run on 2026-12-26, on Linux x86-64 with podman 6.2.1.

3. The two steps that look for a release, and the one that makes it, for `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed` and `ADR-211 §Decision: Publish each harness's package only once its release is made`; from inferences 371, 380 and 381. Write $P/steps.py, which writes each step of a job to a file of its own, but for one that holds an expression of GitHub's, and $P/gh/gh, which stands for GitHub's program: it writes down what it is asked, and answers whether there is a release by RELEASED, 0 or 1. No step reaches GitHub.

       mkdir -p $P/gh $P/release $P/package
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n "/^       # $2\$/,/^       # end\$/p" | sed '1d;$d' | sed -n 's/^       //p'; }
       block 3 steps.py >$P/steps.py; block 3 gh >$P/gh/gh; chmod 755 $P/gh/gh
       python3 $P/steps.py $P/release release; python3 $P/steps.py $P/package package
       for RELEASED in 0 1; do for step in $P/release/0-* $P/package/0-*; do
         SAID=/dev/null RELEASED=$RELEASED TAG=v9.9.9 GH_REPO=a/b GITHUB_REPOSITORY=a/b PATH=$P/gh:$PATH bash -e $step; echo "ends $?"
       done; done
       mkdir -p $P/temp/release; touch $P/temp/release/{SHA256SUMS,recs-db-linux-amd64,recs-service-linux-amd64}
       for TAG in v9.9.9 v9.9.9-beta; do
         SAID=/dev/stdout TAG=$TAG GH_REPO=a/b RUNNER_TEMP=$P/temp PATH=$P/gh:$PATH bash -e $P/release/7-*
       done

   With a release there, 0, the release's step says "the release of v9.9.9 is already there: it stays as it was made, and nothing is published" and ends 1, and the package's ends 0. With none, 1, the release's ends 0, and the package's says "v9.9.9 has no release that was found, so its package is not published" and ends 1. Then `gh` is asked to `release create` v9.9.9 without --prerelease, and v9.9.9-beta with it.

       # steps.py
       import re, sys, yaml
       folder, job = sys.argv[1:]
       for n, step in enumerate(yaml.safe_load(open('.github/workflows/package.yml'))['jobs'][job]['steps']):
           env = ''.join(f"export {k}='{v}'\n" for k, v in step.get('env', {}).items())
           env = env.replace('${{ runner.temp }}', "'$RUNNER_TEMP'").replace('${{ github.token }}', 'none')
           if 'run' in step and '${{' not in env + step['run']:
               name = f'{n}-' + re.sub('[^A-Za-z]+', '-', step['name'])
               open(f'{folder}/{name}', 'w').write(f"{env}cd {step.get('working-directory', '.')}\n{step['run']}")
       # end

       # gh
       #!/bin/sh
       printf '%s\n' "$*" >>"$SAID"
       [ "$1" != api ] || exit "$RELEASED"
       # end

4. The job `release`, for `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed`; from inferences 370, 374 and 375. Its steps run one after another in a container of Ubuntu 24.04, with that Ubuntu's podman, as a user who is not root, but for the download of Elixir, for which this machine's stands, and `mix local`, for which its hex and rebar stand. It takes some two minutes here; give it ten.

       block 4 machine >$P/machine; block 4 job >$P/job
       rm -r $P/temp; git clone -q . $P/repo && git diff HEAD --binary | git -C $P/repo apply
       cp -a "$(cd service && asdf where elixir)" $P/elixir
       timeout 580 podman run --rm --cgroups=disabled --name recs-files-release-trial --security-opt seccomp=unconfined --security-opt label=disable --security-opt unmask=ALL --cap-add SYS_ADMIN,NET_ADMIN --device /dev/net/tun --device /dev/fuse -v $P:/trial -v /home/runner "$(cat packaging/ubuntu-24.04.image)" bash /trial/machine

   Each step's line ends in 0, "yes:" is said five times and "NO:" never. `gh` was asked for the release of v9.9.9, and then `release create v9.9.9 --verify-tag --title v9.9.9 --notes-file packaging/release.md` with SHA256SUMS, recs-db-linux-amd64 and recs-service-linux-amd64, and no other file. The modes are 644, 755 and 755, and both binaries are OK.

       # machine
       export DEBIAN_FRONTEND=noninteractive
       apt-get update -q >/dev/null
       apt-get install -yq --no-install-recommends podman uidmap slirp4netns fuse-overlayfs crun netavark aardvark-dns iptables curl ca-certificates unzip binutils git >/dev/null 2>&1
       useradd -M -u 1001 -s /bin/bash runner
       printf 'runner:1:1000\nrunner:1002:64534\n' | tee /etc/subuid >/etc/subgid
       mkdir -p /work/temp
       cp -a /trial/repo /trial/release /trial/gh /trial/job /work/
       cp -a /trial/elixir /work/temp/elixir
       chown -R runner /work /home/runner
       exec setpriv --reuid 1001 --regid 1001 --clear-groups env -i HOME=/home/runner USER=runner LANG=C.UTF-8 PATH=/work/gh:/usr/bin:/bin bash /work/job
       # end

       # job
       cd /work/repo
       export RUNNER_TEMP=/work/temp GITHUB_PATH=/work/path TAG=v9.9.9 GH_REPO=a/b SAID=/work/said RELEASED=1 MIX_HOME=/work/temp/elixir/.mix
       : >$GITHUB_PATH
       for step in /work/release/*; do
         case $step in
           *Download-Elixir) printf '%s\n' "$PWD/.erlang/bin" "$RUNNER_TEMP/elixir/bin" >$GITHUB_PATH; continue ;;
           *depends-on) sed -i '/mix local/d' $step ;;
         esac
         path=$PATH; while read -r folder; do path=$folder:$path; done <$GITHUB_PATH
         PATH=$path bash -e $step >/work/step.said 2>&1; ended=$?
         echo "$(basename $step): $ended"
         grep -E '^(yes|NO):' /work/step.said
         [ $ended = 0 ] || { tail -n 30 /work/step.said; exit 1; }
       done
       cat $SAID; cd $RUNNER_TEMP/release; stat -c '%a %n' *; sha256sum --check SHA256SUMS
       # end

5. For `BR-241: Work is reported done only on checks run after its last change`: where anything changed since, run steps 3 and 4 again. `python3 $P/shape.py` says "yes:" seven times. `podman ps -a --format '{{.Names}}'` names no recs-files-release-trial.
6. `git status --short` names .github/workflows/package.yml, CONTRIBUTING.md, README.md and the three new entries of docs/knowledge-base/, and nothing else. Delete P, by its name, in a command of its own. Commit them with this message above the attribution lines your session gives you:

       A pushed tag has GitHub make its release, and each harness's package waits for it (ADR-212, ADR-211)
