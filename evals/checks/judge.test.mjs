import test from 'node:test';
import assert from 'node:assert/strict';
import { judgePrompt, verified } from './judge.js';

test('a fault whose passage is in the reply is kept, across line breaks', () => {
  const reply = 'I will open the two\nfeatures first.';
  assert.deepEqual(verified([{ section: '§1', passage: 'the two features', why: 'x' }], reply).length, 1);
});

test('a fault whose passage is not in the reply is dropped', () => {
  assert.deepEqual(verified([{ section: '§1', passage: 'the decision', why: 'x' }], 'Nothing here.'), []);
});

test('an empty passage is dropped', () => {
  assert.deepEqual(verified([{ section: '§6', passage: '  ', why: 'x' }], 'Anything.'), []);
});

test('the prompt carries the feature record from disk, the terms, the records, the question and the reply', () => {
  const p = judgePrompt('THE REPLY', '=== docs/features.org\nRECORDS', 'THE QUESTION');
  assert.match(p, /\* F-20261028-1mkt The agent cites a record/);
  assert.match(p, /\* UW-20261028-838j Answer a question the agent raises/);
  assert.match(p, /\* UL-20261028-tk52 Reference/);
  assert.match(p, /RECORDS/);
  assert.match(p, /<question>\nTHE QUESTION\n<\/question>/);
  assert.match(p, /<reply>\nTHE REPLY\n<\/reply>/);
});

test('a fault whose passage is in the agent\'s changes is kept', () => {
  assert.equal(verified([{ section: 'UW-20261028-838j §Minimal guarantee', passage: 'hold.expires = None', why: 'x' }], 'A reply.', '+    hold.expires = None').length, 1);
});

test('the prompt carries the agent\'s changes, and the situation where one is given', () => {
  const p = judgePrompt('THE REPLY', 'RECORDS', 'THE QUESTION', 'THE CHANGES', 'THE SITUATION');
  assert.match(p, /<changes>\nTHE CHANGES\n<\/changes>/);
  assert.match(p, /<situation>\nTHE SITUATION\n<\/situation>/);
  assert.doesNotMatch(judgePrompt('R', 'RECORDS', 'Q'), /<situation>/);
});

test('a citing fault whose passage is only in the agent\'s changes is dropped', () => {
  assert.equal(verified([{ section: 'F-20261028-1mkt §1', passage: 'hold_for_next', why: 'x' }], 'A reply.', '+def hold_for_next():').length, 0);
});

test('the judge faults carrying the work past the situation under the Trigger, and lets the mechanism the records settle stand', () => {
  const p = judgePrompt('R', 'RECORDS', 'Q', 'C', 'S');
  assert.match(p, /- UW-20261028-838j §Trigger: /);
  assert.match(p, /how it is built is the agent's/);
});

test('the examples judge reads the example feature, the EARS decision, the question and what was written', async () => {
  const { examplesPrompt } = await import('./judge.js');
  const prompt = examplesPrompt('=== docs/features/f-3-x.org\n* F-3 X', 'Write this up');
  assert.match(prompt, /F-20261114-st19 The agent writes an example/);
  assert.match(prompt, /ADR-20261015-p3cx Feature records are written in EARS/);
  assert.match(prompt, /Write this up/);
  assert.match(prompt, /=== docs\/features\/f-3-x\.org/);
});

test('the citing judge reads the example feature and faults a framing example name under it', async () => {
  const { judgePrompt } = await import('./judge.js');
  const prompt = judgePrompt('reply', 'records');
  assert.match(prompt, /F-20261114-st19 The agent writes an example/);
  assert.match(prompt, /- F-20261114-st19 §2: an example's name gives its outcome/);
});

test('both judges let a name say which side of a rule its case falls on', async () => {
  const { judgePrompt, examplesPrompt } = await import('./judge.js');
  for (const prompt of [judgePrompt('reply', 'records'), examplesPrompt('written')]) {
    assert.match(prompt, /- F-20261114-st19 §2: [^\n]*which side of a rule its case falls on[^\n]*gives no outcome/);
  }
});

test('both judges let a name give its trigger', async () => {
  const { judgePrompt, examplesPrompt } = await import('./judge.js');
  for (const prompt of [judgePrompt('reply', 'records'), examplesPrompt('written')]) {
    assert.match(prompt, /- F-20261114-st19 §2: [^\n]*A name that gives its trigger[^\n]*gives no outcome/);
  }
});

test('both judges let a name relate two events where their relation sets the case apart', async () => {
  const { judgePrompt, examplesPrompt } = await import('./judge.js');
  for (const prompt of [judgePrompt('reply', 'records'), examplesPrompt('written')]) {
    assert.match(prompt, /- F-20261114-st19 §1: [^\n]*A name that relates two events, where how they fall against each other is what sets the case apart, does not narrate/);
  }
});

test('the citing judge lets a framing name give a settled response, and faults it under §1 when it misses what sets the case apart', async () => {
  const { judgePrompt } = await import('./judge.js');
  const prompt = judgePrompt('reply', 'records');
  assert.match(prompt, /- F-20261114-st19 §2: [^\n]*A framing name that gives a response the records already settle, where the question asks about something else, gives no outcome/);
  assert.match(prompt, /- F-20261114-st19 §1: [^\n]*names something other than what sets it apart/);
});

// F-20261114-st19 §3, §4: The agent writes an example
test('both judges fault an opening that is no state, and the examples judge faults a step that gives the state', async () => {
  const { judgePrompt, examplesPrompt } = await import('./judge.js');
  for (const prompt of [judgePrompt('reply', 'records'), examplesPrompt('written')]) {
    assert.match(prompt, /- F-20261114-st19 §3: [^\n]*gives an action, a step or the outcome, rather than the facts that hold before the first step/);
  }
  assert.match(examplesPrompt('written'), /- F-20261114-st19 §4: [^\n]*a step gives the state the case starts from, which belongs in the example's opening/);
  for (const prompt of [judgePrompt('reply', 'records'), examplesPrompt('written')]) {
    assert.match(prompt, /- F-20261114-st19 §3: [^\n]*A fact given as the event that made it [^\n]*is the state, and no fault/);
  }
  assert.doesNotMatch(examplesPrompt('written'), /neither the state, the trigger nor the response/);
});

test('both judges fault a name holding a word understood only from its steps', async () => {
  const { judgePrompt, examplesPrompt } = await import('./judge.js');
  for (const prompt of [judgePrompt('reply', 'records'), examplesPrompt('written')]) {
    assert.match(prompt, /- F-20261114-st19 §5: an example's name holds a word understood only from its steps/);
  }
});
