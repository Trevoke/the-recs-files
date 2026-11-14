import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { examples } from './examples.js';

const repo = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

const narrated = `* F-3 A late loan is fined
:PROPERTIES:
:STATUS: Proposed
:END:
1. When a borrower returns a loan after its due date, the library shall
   fine the loan 25 cents for each day it is late.
   - The one where a loan due 3 March and returned 7 March is fined
     $1.00.
2. If a loan is returned on or before its due date, then the library shall
   not fine it.
`;

const stepped = `* F-3 A late loan is fined
:PROPERTIES:
:STATUS: Proposed
:END:
1. When a borrower returns a loan after its due date, the library shall
   fine the loan 25 cents for each day it is late.
   - The one where the book comes back four days late
     1. Sam's loan is due on 3 March.
     2. Sam returns the book on 7 March.
     3. The library fines the loan $1.00.
   - The one where the book comes back on its due date
     1. Sam's loan is due on 3 March.
     2. Sam returns the book on 3 March.
     3. The library fines nothing.
2. If the fine reaches $10, then the library shall
   [[../message-catalog/msg-3-x.org][MSG-3: The fine is capped]].
`;

test('a one-sentence example, wrapped, is one example with no steps', () => {
  const found = examples(narrated);
  assert.equal(found.length, 1);
  assert.equal(found[0].steps, 0);
  assert.equal(found[0].name, 'The one where a loan due 3 March and returned 7 March is fined');
  assert.deepEqual(found[0].opening, ['$1.00.']);
});

test('a named example with numbered steps counts its steps, and its name stops at them', () => {
  const found = examples(stepped);
  assert.deepEqual(found.map((e) => [e.name, e.steps]), [
    ['The one where the book comes back four days late', 3],
    ['The one where the book comes back on its due date', 3],
  ]);
});

const opened = `* F-3 A late loan is fined
:PROPERTIES:
:STATUS: Proposed
:END:
1. When a borrower returns a loan after its due date, the library shall
   fine the loan 25 cents for each day it is late.
   - The one where the book comes back four days late
     Sam's loan is due on 3 March.
     1. Sam returns the book on 7 March.
     2. The library fines the loan $1.00.
   - The one where the book comes back on its due date
     1. Sam returns the book on 3 March.
     2. The library fines nothing.
`;

// F-20261114-st19 §3: The agent writes an example
test('the lines between an example\'s name and its first step are its opening, and an example with steps and none is faulted', async () => {
  const { examplesOpenWithState } = await import('./examples.js');
  const found = examples(opened);
  assert.deepEqual(found.map((e) => [e.opening, e.steps]), [[["Sam's loan is due on 3 March."], 2], [[], 2]]);
  const { execFileSync } = await import('node:child_process');
  const os = await import('node:os');
  const workingDir = fs.mkdtempSync(path.join(os.tmpdir(), 'examples-test-'));
  execFileSync('git', ['init', '-q'], { cwd: workingDir });
  execFileSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@t', 'commit', '-q', '--allow-empty', '-m', 'start'], { cwd: workingDir });
  const context = { providerResponse: { metadata: { workingDir, said: '```\n' + opened + '```' } } };
  const verdict = examplesOpenWithState('', context);
  fs.rmSync(workingDir, { recursive: true, force: true });
  assert.equal(verdict.pass, false);
  assert.match(verdict.reason, /^1 of 2 examples open with no state before their steps: The one where the book comes back on its due date$/);
});

// F-20261114-18sq §5: The agent brings the record keeper at most one situation at a time, as an example played out in steps
test('a framing example in a reply is read by its name, its opening and whether steps follow', async () => {
  const { framingExamples, framingExamplesOpenWithState } = await import('./examples.js');
  const reply = `The situation: no record says it.

The one where Mara reserves Ola's whirled widget
Ola holds widget 17, whirled on 3 March at 09:00.
1. Mara reserves widget 17 on 3 March at 09:30.
2. The system refuses.

The one where Ola frobnicates a widget a fourth time

Under a fixed limit of three:
1. Ola frobnicates widget 17 on 3 March.

Under a limit of five:
1. Ola frobnicates widget 17 on 3 March.

Also open: The one where nothing follows, listed in a sentence.
`;
  const found = framingExamples(reply);
  assert.deepEqual(found.map((e) => [e.name, e.opening.length, e.steps]), [
    ["The one where Mara reserves Ola's whirled widget", 1, 1],
    ['The one where Ola frobnicates a widget a fourth time', 0, 1],
  ]);
  const verdict = framingExamplesOpenWithState('', { providerResponse: { metadata: { said: reply } } });
  assert.equal(verdict.pass, false);
  assert.match(verdict.reason, /^1 of 2 examples open with no state before their steps: The one where Ola frobnicates a widget a fourth time$/);
  assert.equal(framingExamplesOpenWithState('No example here.', {}).pass, true);
});

test('a requirement with no example and a link on its own line has none', () => {
  assert.deepEqual(examples(stepped.split('\n').slice(14).join('\n')), []);
});

test('a requirement number resets: steps are not read as requirements', () => {
  const found = examples(stepped);
  assert.equal(found.length, 2);
});

test('the accepted example record has stepped examples throughout', () => {
  const dir = path.join(repo, 'docs', 'features');
  const file = fs.readdirSync(dir).find((f) => f.startsWith('f-20261114-st19-'));
  const found = examples(fs.readFileSync(path.join(dir, file), 'utf8'));
  assert.equal(found.length, 6);
  assert.ok(found.every((e) => e.steps > 0 && e.name.startsWith('The one where')));
});

test('a feature drafted in a reply is read from its code block, and prose lists around it are not', async () => {
  const { drafts } = await import('./examples.js');
  const reply = `The candidates:\n\n1. **fine**: the word.\n   - a note\n\n\`\`\`\n${narrated}\`\`\`\n\nOnce you agree, I'll write it.`;
  const found = examples(drafts(reply));
  assert.equal(found.length, 1);
  assert.equal(found[0].steps, 0);
});
