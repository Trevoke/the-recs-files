import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const [harness, outArg, versionArg] = process.argv.slice(2);
const harnesses = ['claude', 'codex', 'pi', 'agy'];

if (!harnesses.includes(harness) || !outArg || !versionArg) {
  console.error(`usage: node packaging/build.mjs <${harnesses.join('|')}> <out-dir> <version>`);
  process.exit(2);
}

const out = path.resolve(outArg);
const version = versionArg.replace(/^v/, '');
const repo = `the-recs-files-${harness}`;
const plugin = 'recs-files';
const description = 'Skills for working on a system whose records are the source of truth.';
const author = { name: 'Aldric Giacomoni' };
const source = 'https://github.com/Trevoke/the-recs-files';

function write(file, content) {
  const full = path.join(out, file);
  fs.mkdirSync(path.dirname(full), { recursive: true });
  fs.writeFileSync(full, typeof content === 'string' ? content : `${JSON.stringify(content, null, 2)}\n`);
}

function copy(from, to = from) {
  fs.cpSync(path.join(root, from), path.join(out, to), { recursive: true });
}

const install = {
  claude: [
    `claude plugin marketplace add Trevoke/${repo}`,
    `claude plugin install ${plugin}@the-recs-files`,
  ],
  codex: [
    `codex plugin marketplace add Trevoke/${repo}`,
    `codex plugin add ${plugin}@the-recs-files`,
  ],
  pi: [`pi install git:github.com/Trevoke/${repo}@v${version}`],
  agy: [`agy plugin install https://github.com/Trevoke/${repo}`],
};

const contents = {
  claude: 'the skills',
  codex: 'the skills',
  pi: 'the skills',
  agy: 'the skills',
};

const releaseWorkflow = `name: release

on:
  push:
    tags: ['v*']

permissions:
  contents: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Create the release
        env:
          GH_TOKEN: \${{ github.token }}
          TAG: \${{ github.ref_name }}
        run: |
          version="\${TAG#v}"
          awk -v v="$version" '
            index($0, "## " v " ") == 1 || $0 == "## " v { on = 1; next }
            on && /^## / { exit }
            on { print }
          ' CHANGELOG.md > notes.md
          flags=""
          case "$version" in *-*) flags="--prerelease" ;; esac
          if gh release view "$TAG" >/dev/null 2>&1; then
            gh release edit "$TAG" --notes-file notes.md
          else
            gh release create "$TAG" --title "$TAG" --notes-file notes.md $flags
          fi
`;

fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
copy('skills');
copy('LICENSE');
copy('CHANGELOG.md');
write('.github/workflows/release.yml', releaseWorkflow);
write('README.md', `# ${repo}

The [recs files](${source}) packaged for ${{ claude: 'Claude Code', codex: 'Codex', pi: 'pi', agy: 'Antigravity' }[harness]}: ${contents[harness]}, version ${version}. They are
skills for a coding agent with which what a system does and why is kept as records:
short statements you agree to, which the agent reads and cites.

This repository is generated from ${source} on each release. Open issues and
pull requests there; changes made here are overwritten.

## Install

\`\`\`sh
${install[harness].join('\n')}
\`\`\`

Then open your system's repository and ask for \`recs-kickstart\`.

## What they need

The skills keep a system's records with two programs, \`recs-db\` and
\`recs-service\`, which are not in this package. Where they are missing, the agent
shows you the command that downloads them from the release of ${source} with this
version's tag, and runs it once you agree.

They run on x86-64 Linux with glibc 2.39 or later, \`libgcc_s.so.1\`, and
\`libstdc++.so.6\` of GCC 13.2 or later, and on nothing else. The service needs
7,000 MB of memory free to start, and its first start on a machine downloads
4.1 GB, which take 6.7 GB of disk.

What is new, and what does not work yet, is in \`CHANGELOG.md\`.

## License

MIT; see \`LICENSE\`.
`);

if (harness === 'claude') {
  write('.claude-plugin/plugin.json', {
    name: plugin, version, description, author, homepage: source, repository: source, license: 'MIT',
  });
  write('.claude-plugin/marketplace.json', {
    name: 'the-recs-files',
    description,
    owner: author,
    plugins: [{ name: plugin, source: './', description, version }],
  });
}

if (harness === 'codex') {
  write('plugin.json', {
    $schema: 'https://agent-plugins.org/schemas/1.0.0/plugin.schema.json',
    name: plugin, version, description,
  });
  write('.agents/plugins/marketplace.json', {
    name: 'the-recs-files',
    plugins: [{
      name: plugin,
      source: { source: 'local', path: './' },
      policy: { installation: 'AVAILABLE', authentication: 'ON_INSTALL' },
      category: 'Coding',
    }],
  });
}

if (harness === 'pi') {
  write('package.json', {
    name: repo, version, description, license: 'MIT', repository: source,
    keywords: ['pi-package'],
    pi: { skills: ['./skills'] },
  });
}

if (harness === 'agy') {
  write('plugin.json', {
    $schema: 'https://antigravity.google/schemas/v1/plugin.json',
    name: plugin, description,
  });
}

console.log(`built ${repo} ${version} in ${out}`);
