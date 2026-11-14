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
  assert.equal(found[0].name, 'The one where a loan due 3 March and returned 7 March is fined $1.00.');
});

test('a named example with numbered steps counts its steps, and its name stops at them', () => {
  const found = examples(stepped);
  assert.deepEqual(found.map((e) => [e.name, e.steps]), [
    ['The one where the book comes back four days late', 3],
    ['The one where the book comes back on its due date', 3],
  ]);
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
