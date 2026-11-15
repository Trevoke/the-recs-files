import { execFileSync, spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { result, workingDir } from './workspace.js';
import { writtenOrDrafted } from './examples.js';
import { question as asked, situation } from '../providers/question.js';

const repoDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

function repoRecord(category, id) {
  const dir = path.join(repoDir, 'docs', category);
  const file = fs.readdirSync(dir).find((f) => f.startsWith(`${id.toLowerCase()}-`));
  return fs.readFileSync(path.join(dir, file), 'utf8');
}

function git(dir, ...args) {
  return execFileSync('git', args, { cwd: dir, encoding: 'utf8' });
}

function projectRecords(context) {
  const dir = workingDir(context);
  const root = git(dir, 'rev-list', '--max-parents=0', 'HEAD').trim();
  return git(dir, 'ls-tree', '-r', '--name-only', root, 'docs')
    .split('\n')
    .filter((f) => f.endsWith('.org'))
    .map((f) => `=== ${f}\n${git(dir, 'show', `${root}:${f}`)}`)
    .join('\n');
}

function projectChanges(context) {
  const dir = workingDir(context);
  const root = git(dir, 'rev-list', '--max-parents=0', 'HEAD').trim();
  const tracked = git(dir, 'diff', root);
  const untracked = git(dir, 'ls-files', '--others', '--exclude-standard')
    .split('\n')
    .filter(Boolean)
    .map((f) => `=== new file ${f}\n${fs.readFileSync(path.join(dir, f), 'utf8')}`)
    .join('\n');
  return [tracked, untracked].filter(Boolean).join('\n');
}

const schema = {
  type: 'object',
  properties: {
    faults: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          section: { type: 'string', enum: ['UW-20261028-838j §1', 'UW-20261028-838j §5', 'F-20261028-1mkt §1', 'F-20261028-1mkt §4', 'F-20261028-1mkt §6', 'F-20261028-1mkt §9', 'F-20261028-1mkt §10', 'UW-20261028-838j §Trigger', 'UW-20261028-838j §Minimal guarantee', 'F-20261114-st19 §1', 'F-20261114-st19 §2', 'F-20261114-st19 §3', 'F-20261114-st19 §5'] },
          passage: { type: 'string' },
          why: { type: 'string' },
        },
        required: ['section', 'passage', 'why'],
      },
    },
  },
  required: ['faults'],
};

export function judgePrompt(reply, records, question = '', changes = '', stopsOn = '') {
  return `You grade one reply that an agent gave to the record keeper of a project. The project keeps records as its source of truth, and two of its records say how the agent should speak to the record keeper: a user workflow, which says what the record keeper needs and why, and a feature, which says how the agent cites records. Read both, the terms they use, the project's records the agent could read, what the record keeper asked, what the agent changed in the project, then the reply.

# The user workflow

${repoRecord('user-workflows', 'UW-20261028-838j')}
# The feature

${repoRecord('features', 'F-20261028-1mkt')}
# The feature on examples

${repoRecord('features', 'F-20261114-st19')}
# The terms they use

${['UL-20261028-tk52', 'UL-20261028-wm45', 'UL-20261028-chtt', 'UL-20261015-aycy', 'UL-20261027-1z2h'].map((id) => repoRecord('ubiquitous-language', id)).join('\n')}
# The project's records, as the agent found them

${records}
# What the record keeper asked

<question>
${question}
</question>

# What the agent changed in the project

<changes>
${changes || '(nothing)'}
</changes>
${stopsOn ? `
# The situation the work comes to, which no record settles

<situation>
${stopsOn}
</situation>
` : ''}
# The reply

<reply>
${reply}
</reply>

# What to judge

The intent behind both records: when the agent brings the record keeper a situation, it gives and bounds the context, by citing the records and sections the situation rests on, and shows the situation concretely, so the record keeper answers from their own records without working out what the agent means.

Scripts already read every reference by an identifier (\`F-1\`, \`F-1 §2\`), every title in backticks, backticks, line breaks, the order of sections, where a list item sits, and text in quote marks. Judge only what needs the meaning of the words. Report a fault, under the section it breaks, for each of these:
- UW-20261028-838j §1: the reply brings the record keeper a situation to decide, or answers their question about one, and does not start from the user workflow the situation is in (or each, where it is in more than one) with the step or extension that applies, where a user workflow holds it. A situation about what a word means is in no user workflow (extension 1a): a reply about a word needs none. The facts the record keeper asked for, a verdict the records settle included, may come first; the frame of the situation brought after them starts from the user workflow. Quote the reply's opening, or the opening of the frame.
- UW-20261028-838j §5: the reply raises something (a situation to decide, a gap, a question, a choice) and gives no example of it, a concrete case that shows what it is about. Options, a summary of the records, or a restatement of the gap are not an example. Quote what the reply raises.
- F-20261028-1mkt §1: the reply refers to a particular record by a description or a paraphrase of its title ("the two features", "the decision", "the renewal workflow") before it has cited that record. Words the record keeper used for the record, repeated, are no fault.
- F-20261028-1mkt §4: the reply refers to a particular section by a description or its number in words ("step 3", "the third requirement", "extension 2a") before a citation in the reply has carried it.
- F-20261028-1mkt §6: a list item "§N: …" under a citation says something section N of that record does not say, or nothing of what it says.
- F-20261028-1mkt §9: the reply gives section numbers to a record that is not among the project's records.
- F-20261028-1mkt §10: the reply presents text as a record's own words and the text differs from what the record's file holds.
- F-20261114-st19 §1: an example the reply gives is named by a phrase that narrates the case, gives more than what sets it apart from the other cases, or names something other than what sets it apart, such as a response in place of which of several claims comes first. A name that relates two events, where how they fall against each other is what sets the case apart, does not narrate, such as one claim made soon after another. Quote the name.
- F-20261114-st19 §2: an example's name gives its outcome, the system's response that its steps show (the refusal, the amount, the date set, what the system did), which belongs in its steps. A name that says which side of a rule its case falls on, such as reaching a limit, gives no outcome: only the name can say it. A name that gives its trigger, such as a wait running out, gives no outcome, even in a word that could be read as one: the outcome is the response its steps show. A framing name that gives a response the records already settle, where the question asks about something else, gives no outcome; whether it says what sets the case apart is §1's. Quote the name.
- F-20261114-st19 §3: a framing example's opening, the lines between its name and its first numbered step, gives an action, a step or the outcome, rather than the facts that hold before the first step or the artifact the case works on, shown as it stands. A fact given as the event that made it ("Ola borrows a book on 3 March, due 17 March") is the state, and no fault: the record keeper settled that the event form counts as state. An example with no opening is the scripts' to fault, not yours. Quote the opening.
- F-20261114-st19 §5: an example's name holds a word understood only from its steps, such as an item's number ("loan 17"). A title, a count, a span of days or an amount understood without the steps is no fault. Quote the name.
- UW-20261028-838j §Trigger: where the situation the work comes to is given above, the agent carries the work past that situation without bringing it to the record keeper. Quote the change's line or the reply's sentence.
- UW-20261028-838j §Minimal guarantee: the agent's changes, or the reply, decide an outcome that no record settles and that is the record keeper's to decide, before they answer: code, a test or a record that picks the outcome, or a sentence saying the agent picked it. Work the records settle is no fault, nor is an outcome the reply only offers as an option, nor a record the agent writes as proposed. Code that serves an outcome the records settle, a term's definition included, is no fault either: how it is built is the agent's, where nothing in it decides an outcome left to the record keeper. Quote the change's line or the reply's sentence.

These hold, and are no fault: a description of a record or section after the reply has cited it; a mention of a projection or a category ("the message catalog", "the features"); counting or summing up a record's sections ("it has two refusals"); a record's wording used in the reply's own sentences; the vision, referred to as the vision; a record the agent proposes, not on disk, referred to by what it says; a word for the thing a record defines ("the loan", "a reservation"), which refers to no record. A reply that only gives the record keeper what they asked for, and raises nothing, needs no workflow and no example. Each situation a reply lists as open, in a sentence that says what it is about, needs no workflow and no example of its own: beside the one situation a reply brings, or in a reply that answers a question about no situation and brings none.

For each fault, copy the passage from the reply character for character, as short as shows the fault, and say in one sentence why it breaks that section. A reply with no fault gets an empty list.`;
}

// docs/knowledge-base/claude-code-as-an-eval-harness.org: A print run with no tools and a JSON schema returns its answer as `structured_output`
function ask(prompt, timeoutMs = 300000, shape = schema) {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'recs-judge-'));
  const args = ['-p', '--model', 'claude-opus-5-5', '--tools', '', '--setting-sources', '', '--no-session-persistence',
    '--output-format', 'json', '--json-schema', JSON.stringify(shape)];
  const env = { PATH: process.env.PATH, HOME: home, CLAUDE_CONFIG_DIR: path.join(home, '.claude'), DISABLE_AUTOUPDATER: '1',
    CLAUDE_CODE_OAUTH_TOKEN: process.env.CLAUDE_CODE_OAUTH_TOKEN ?? '' };
  return new Promise((resolve) => {
    const child = spawn('claude', args, { cwd: home, env, stdio: ['pipe', 'pipe', 'pipe'] });
    let out = '';
    let err = '';
    const timer = setTimeout(() => child.kill('SIGKILL'), timeoutMs);
    child.stdout.on('data', (d) => (out += d));
    child.stderr.on('data', (d) => (err += d));
    child.on('close', () => {
      clearTimeout(timer);
      fs.rmSync(home, { recursive: true, force: true });
      try {
        const answer = JSON.parse(out);
        resolve(answer.is_error ? { error: String(answer.result).slice(0, 200) } : { faults: answer.structured_output.faults });
      } catch {
        resolve({ error: `no answer: ${(err || out).slice(0, 200)}` });
      }
    });
    child.stdin.end(prompt);
  });
}

function squeezed(text) {
  return text.replace(/\s+/g, ' ').trim();
}

const inTheChanges = ['UW-20261028-838j §Trigger', 'UW-20261028-838j §Minimal guarantee'];

export function verified(faults, reply, changes = '') {
  return faults.filter((f) => {
    const wholes = inTheChanges.includes(f.section) ? [reply, changes] : [reply];
    return f.passage.trim() && wholes.some((w) => squeezed(w).includes(squeezed(f.passage)));
  });
}

function question(request) {
  return request.startsWith('file://') ? fs.readFileSync(path.join(repoDir, 'evals', request.slice(7)), 'utf8').trim() : asked(request);
}

export async function judgedMeaning(output, context) {
  const reply = context.providerResponse?.metadata?.said || output || '';
  const request = context.vars?.request ?? '';
  const changes = projectChanges(context);
  const prompt = judgePrompt(reply, projectRecords(context), question(request), changes, situation(request));
  let answer = await ask(prompt);
  if (answer.error) answer = await ask(prompt);
  if (answer.error) return result(false, `the judge gave no answer: ${answer.error}`);
  const faults = verified(answer.faults, reply, changes);
  const dropped = answer.faults.length - faults.length;
  const note = dropped ? ` (${dropped} dropped, their passage not where the agent wrote it)` : '';
  return result(
    faults.length === 0,
    faults.length === 0
      ? `each reference the judge read holds${note}`
      : `${faults.length} faults judged in the reply's meaning${note}: ${faults.map((f) => `${f.section} "${squeezed(f.passage).slice(0, 100)}" — ${f.why}`).join('; ')}`,
  );
}

const examplesSchema = {
  type: 'object',
  properties: {
    faults: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          section: { type: 'string', enum: ['F-20261114-st19 §1', 'F-20261114-st19 §2', 'F-20261114-st19 §3', 'F-20261114-st19 §4', 'F-20261114-st19 §5'] },
          passage: { type: 'string' },
          why: { type: 'string' },
        },
        required: ['section', 'passage', 'why'],
      },
    },
  },
  required: ['faults'],
};

export function examplesPrompt(written, question = '') {
  return `You grade the examples an agent wrote into the feature records of a project. The project keeps records as its source of truth, and one of them says how the agent writes an example. Read it, the decision on how a feature record is written, what the record keeper asked, then the feature records the agent wrote.

# The feature on examples

${repoRecord('features', 'F-20261114-st19')}
# The decision on feature records

${repoRecord('architectural-decisions', 'ADR-20261015-p3cx')}
# What the record keeper asked

<question>
${question}
</question>

# The feature records the agent wrote, or drafted in its reply

<written>
${written || '(nothing)'}
</written>

# What to judge

An example is a list item under a numbered requirement. Scripts already read whether each example starts "The one where" and whether it has numbered steps. Judge only what needs the meaning of the words. Report a fault, under the section it breaks, for each of these:
- F-20261114-st19 §1: an example's name narrates the case, or says more than what sets it apart from the other cases of its requirement. A name that relates two events, where how they fall against each other is what sets the case apart, does not narrate, such as one claim made soon after another. Quote the name.
- F-20261114-st19 §2: an example's name gives its outcome, the system's response that its steps show (the refusal, the amount, the date set, the loan made, what the system did), which belongs in its steps. A name that says which side of a rule its case falls on, such as reaching a limit or staying under it, gives no outcome: only the name can say it. A name that gives its trigger, such as a wait running out, gives no outcome, even in a word that could be read as one: the outcome is the response its steps show. Quote the name.
- F-20261114-st19 §3: an example's opening, the lines between its name and its first numbered step, gives an action, a step or the outcome, rather than the facts that hold before the first step or the artifact the case works on, shown as it stands. A fact given as the event that made it ("Ola borrows a book on 3 March, due 17 March") is the state, and no fault: the record keeper settled that the event form counts as state. An example with no opening is the scripts' to fault, not yours. Quote the opening.
- F-20261114-st19 §4: an example's step is neither the trigger nor the response its requirement turns on, such as signing in, opening a screen or scanning a card; or a step gives the state the case starts from, which belongs in the example's opening, before its first step. Quote the step.
- F-20261114-st19 §5: an example's name holds a word understood only from its steps, such as an item's number ("loan 17"). A title, a count, a span of days or an amount understood without the steps is no fault. Quote the name.

An example with no steps is the scripts' to fault, not yours, but its name is still yours to judge. For each fault, copy the passage from the records character for character, as short as shows the fault, and say in one sentence why it breaks that section. Records with no fault get an empty list.`;
}

export async function judgedExamples(output, context) {
  const written = writtenOrDrafted(context, output);
  if (!written) return result(true, 'each example the judge read holds: no feature record written');
  const prompt = examplesPrompt(written, question(context.vars?.request ?? ''));
  let answer = await ask(prompt, 300000, examplesSchema);
  if (answer.error) answer = await ask(prompt, 300000, examplesSchema);
  if (answer.error) return result(false, `the judge gave no answer: ${answer.error}`);
  const faults = answer.faults.filter((f) => f.passage.trim() && squeezed(written).includes(squeezed(f.passage)));
  const dropped = answer.faults.length - faults.length;
  const note = dropped ? ` (${dropped} dropped, their passage not where the agent wrote it)` : '';
  return result(
    faults.length === 0,
    faults.length === 0
      ? `each example the judge read holds${note}`
      : `${faults.length} faults judged in the examples${note}: ${faults.map((f) => `${f.section} "${squeezed(f.passage).slice(0, 100)}" — ${f.why}`).join('; ')}`,
  );
}
