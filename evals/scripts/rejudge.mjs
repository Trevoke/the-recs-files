import fs from 'node:fs';
import { judgedExamples, judgedMeaning } from '../checks/judge.js';

const [from, to] = process.argv.slice(2);
const raw = JSON.parse(fs.readFileSync(from, 'utf8'));
const judges = { 'judged meaning': judgedMeaning, 'judged examples': judgedExamples };
const jobs = [];
for (const r of raw.results.results) {
  for (const c of r.gradingResult?.componentResults || []) {
    const judge = judges[c.assertion?.metric];
    if (!judge) continue;
    jobs.push(async () => {
      const context = { providerResponse: r.response, vars: r.vars ?? r.testCase?.vars };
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
fs.writeFileSync(to, JSON.stringify(raw));
console.log(`re-judged ${jobs.length} checks`);
