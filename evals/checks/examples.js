import { changedFiles, read, result } from './workspace.js';

export function examples(text) {
  const found = [];
  let inRequirement = false;
  let current = null;
  for (const line of text.split('\n')) {
    if (/^\d+\. /.test(line)) {
      inRequirement = true;
      current = null;
      continue;
    }
    if (/^\*/.test(line)) {
      inRequirement = false;
      current = null;
      continue;
    }
    if (!inRequirement) continue;
    const item = /^(\s+)- (.*)$/.exec(line);
    if (item && (!current || item[1].length <= current.indent)) {
      current = { indent: item[1].length, name: item[2].trim(), steps: 0, naming: true };
      found.push(current);
      continue;
    }
    if (!current) continue;
    const indent = /^(\s*)/.exec(line)[1].length;
    if (line.trim() && indent <= current.indent) {
      current = null;
      continue;
    }
    if (/^\s+\d+\. /.test(line)) {
      current.steps += 1;
      current.naming = false;
    } else if (current.naming && line.trim()) {
      current.name += ` ${line.trim()}`;
    }
  }
  return found;
}

function written(context) {
  return changedFiles(context)
    .filter((f) => /^docs\/features\/[^/]+\.org$/.test(f))
    .map((f) => ({ file: f, text: read(context, f) ?? '' }));
}

export function drafts(reply) {
  return [...String(reply || '').matchAll(/^(`{3,})[^\n]*\n([\s\S]*?)^\1\s*$/gm)].map((m) => m[2]).join('\n');
}

export function writtenOrDrafted(context, output) {
  const files = written(context);
  if (files.length) return files.map((f) => `=== ${f.file}\n${f.text}`).join('\n');
  return drafts(context.providerResponse?.metadata?.said || output);
}

function writtenExamples(context, output) {
  return examples(writtenOrDrafted(context, output));
}

function verdict(all, faulty, what) {
  if (all.length === 0) return result(true, 'every example holds: no example written');
  return faulty.length === 0
    ? result(true, `all ${all.length} examples hold`)
    : result(false, `${faulty.length} of ${all.length} examples ${what}: ${faulty.map((e) => e.name.slice(0, 100)).join('; ')}`);
}

export function examplesHaveSteps(output, context) {
  const all = writtenExamples(context, output);
  return verdict(all, all.filter((e) => e.steps === 0), 'have no numbered steps');
}

export function examplesNamed(output, context) {
  const all = writtenExamples(context, output);
  return verdict(all, all.filter((e) => !e.name.startsWith('The one where')), 'are not named "The one where"');
}
