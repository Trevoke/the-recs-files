import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { judgedExamples, judgedMeaning } from '../checks/judge.js';

const [from, to] = process.argv.slice(2);
const raw = JSON.parse(fs.readFileSync(from, 'utf8'));
const judges = { 'judged meaning': judgedMeaning, 'judged examples': judgedExamples };
const archives = path.join(path.dirname(from), 'projects');
const restored = [];

// docs/knowledge-base/improving-skill-text-against-an-eval.org: Run directories left in /tmp ran it out of inodes
function workingDir(i, metadata) {
  const kept = metadata?.workingDir;
  if (!kept || fs.existsSync(kept) || !fs.existsSync(archives)) return kept;
  const prefix = `${String(i + 1).padStart(2, '0')}-`;
  const file = fs.readdirSync(archives).find((f) => f.startsWith(prefix));
  if (!file) return kept;
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'recs-eval-restored-'));
  spawnSync('tar', ['-xzf', path.join(archives, file), '-C', root]);
  restored.push(root);
  return path.join(root, 'project');
}

const jobs = [];
for (const [i, r] of raw.results.results.entries()) {
  const dir = workingDir(i, r.response?.metadata);
  const providerResponse = { ...r.response, metadata: { ...r.response?.metadata, workingDir: dir } };
  for (const c of r.gradingResult?.componentResults || []) {
    const judge = judges[c.assertion?.metric];
    if (!judge) continue;
    jobs.push(async () => {
      const context = { providerResponse, vars: r.vars ?? r.testCase?.vars };
      const verdict = await judge(r.response?.output ?? '', context);
      Object.assign(c, { pass: verdict.pass, score: verdict.score, reason: verdict.reason });
    });
  }
}
let next = 0;
await Promise.all(Array.from({ length: 4 }, async () => { while (next < jobs.length) await jobs[next++](); }));
for (const r of raw.results.results) {
  const components = r.gradingResult?.componentResults || [];
  r.success = components.every((c) => c.pass);
  if (r.gradingResult) r.gradingResult.pass = r.success;
}
for (const root of restored) fs.rmSync(root, { recursive: true, force: true });
fs.writeFileSync(to, JSON.stringify(raw));
console.log(`re-judged ${jobs.length} checks`);
