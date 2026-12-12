#!/usr/bin/env node
// Lists every project skill with the card type it belongs to, and validates
// frontmatter, YAML quoting, card-type rules, local paths, sibling links, and
// .claude/skills parity (processes/mandatory-workflow.md, "Skills follow the card type").
//
//   node scripts/skills.mjs                       every skill with its type
//   node scripts/skills.mjs --type animation      the skills an animation card may use
//   node scripts/skills.mjs --check               exit 1 when any check fails
import { readdir, readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const CARD_TYPES = ['any', 'game', 'animation', 'other'];
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const KEBAB_RE = /^[a-z0-9]+(-[a-z0-9]+)*$/;

function frontmatterOf(text) {
  return /^---\r?\n([\s\S]*?)\r?\n---/.exec(text)?.[1] ?? null;
}

// The `card-type:` line of a SKILL.md front matter, as a list of types.
export function cardTypesOf(text) {
  const front = frontmatterOf(text) || '';
  const line = /^card-type:\s*(.+)$/m.exec(front)?.[1] || '';
  return line.split(',').map(value => value.trim().toLowerCase()).filter(Boolean);
}

function unquoteScalar(raw) {
  const value = raw.trim();
  if (value.startsWith("'") && value.endsWith("'") && value.length >= 2) {
    return value.slice(1, -1).replace(/''/g, "'");
  }
  if (value.startsWith('"') && value.endsWith('"') && value.length >= 2) {
    return value.slice(1, -1).replace(/\\"/g, '"');
  }
  return value;
}

function frontmatterProblems(dirName, text, agentsDir) {
  const problems = [];
  const front = frontmatterOf(text);
  if (front === null) {
    problems.push('missing or malformed YAML frontmatter (---)');
    return problems;
  }

  const nameMatch = /^name:\s*(.+)$/m.exec(front);
  if (!nameMatch) {
    problems.push('missing name');
  } else {
    const declaredName = unquoteScalar(nameMatch[1]);
    if (!KEBAB_RE.test(declaredName)) problems.push(`name "${declaredName}" is not kebab-case`);
    if (declaredName !== dirName) problems.push(`name "${declaredName}" does not match folder "${dirName}"`);
  }

  const descLineMatch = /^description:\s*(.*)$/m.exec(front);
  if (!descLineMatch) {
    problems.push('missing description');
  } else {
    const rawDesc = descLineMatch[1].trim();
    if (!rawDesc) {
      // Check for indented continuation on subsequent lines
      const afterDesc = front.slice(descLineMatch.index + descLineMatch[0].length);
      const nextLine = /^\r?\n([ \t]+\S.*)/m.exec(afterDesc);
      if (!nextLine) problems.push('empty description');
    } else if (rawDesc.startsWith("'") && rawDesc.endsWith("'") && rawDesc.length >= 2) {
      const inner = rawDesc.slice(1, -1).replace(/''/g, '');
      if (inner.includes("'")) problems.push("unescaped single quote inside '...' description");
    } else if (rawDesc.startsWith('"') && rawDesc.endsWith('"') && rawDesc.length >= 2) {
      const inner = rawDesc.slice(1, -1).replace(/\\"/g, '');
      if (inner.includes('"')) problems.push('unescaped double quote inside "..." description');
    } else if (!['>', '>-', '|', '|-'].includes(rawDesc) && (rawDesc.startsWith("'") || rawDesc.startsWith('"'))) {
      problems.push('unclosed quoted description');
    }
  }

  const types = cardTypesOf(text);
  if (!types.length) {
    problems.push('no card-type line');
  } else {
    const invalid = types.filter(value => !CARD_TYPES.includes(value));
    if (invalid.length) problems.push(`invalid card-type ${invalid.join(', ')}`);
    if (types.includes('animation') && types.includes('other')) {
      problems.push('card-type cannot combine animation and other');
    }
  }

  if (/[A-Z]:[\\/]Users[\\/]/i.test(text)) {
    problems.push('contains local user account path');
  }

  const stripped = text.replace(/```[\s\S]*?```/g, '').replace(/`[^`]+`/g, '');
  for (const match of stripped.matchAll(/\]\(\.\.\/([a-z0-9-]+)\/SKILL\.md(?:#[^)]*)?\)/gi)) {
    const sibling = match[1];
    if (!existsSync(path.join(agentsDir, sibling, 'SKILL.md'))) {
      problems.push(`broken sibling skill link ../${sibling}/SKILL.md`);
    }
  }

  return problems;
}

export async function skillTypes(directory = path.join(root, '.agents/skills')) {
  const names = (await readdir(directory, { withFileTypes: true })).filter(entry => entry.isDirectory()).map(entry => entry.name).sort();
  const skills = [];
  for (const name of names) {
    const text = await readFile(path.join(directory, name, 'SKILL.md'), 'utf8').catch(() => '');
    skills.push({ name, types: text ? cardTypesOf(text) : [], hasSkill: !!text, text });
  }
  return skills;
}

// The skills a card of this type may use: its own type and `any`.
export const usableFor = (skills, type) => skills.filter(skill => skill.types.includes('any') || skill.types.includes(type));

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const args = process.argv.slice(2);
  const type = args.includes('--type') ? args[args.indexOf('--type') + 1] : null;
  const agentsDir = path.join(root, '.agents/skills');
  const claudeDir = path.join(root, '.claude/skills');
  const skills = await skillTypes(agentsDir);

  if (args.includes('--check')) {
    const issues = [];
    for (const skill of skills) {
      if (!skill.hasSkill) {
        issues.push(`${skill.name}: no SKILL.md`);
        continue;
      }
      for (const problem of frontmatterProblems(skill.name, skill.text, agentsDir)) {
        issues.push(`${skill.name}: ${problem}`);
      }
    }
    if (existsSync(claudeDir)) {
      const agentSet = new Set(skills.map(s => s.name));
      const claudeNames = (await readdir(claudeDir, { withFileTypes: true })).filter(e => e.isDirectory()).map(e => e.name).sort();
      for (const name of claudeNames) {
        if (!agentSet.has(name)) issues.push(`${name}: orphan directory in .claude/skills not present in .agents/skills`);
      }
    }
    for (const issue of issues) console.error(issue);
    console.log(`${skills.length} skills checked, ${issues.length} problem(s) found.`);
    process.exit(issues.length ? 1 : 0);
  }

  const bad = skills.filter(skill => !skill.hasSkill || !skill.types.length || skill.types.some(value => !CARD_TYPES.includes(value)));
  if (type && !CARD_TYPES.includes(type)) { console.error(`Use one of: ${CARD_TYPES.join(', ')}`); process.exit(1); }
  const list = type ? usableFor(skills, type) : skills;
  for (const skill of list) console.log(`${(skill.types.join(', ') || 'MISSING').padEnd(18)} ${skill.name}`);
  if (bad.length) console.error(`\n${bad.length} skill(s) with a missing or invalid card-type: ${bad.map(skill => skill.name).join(', ')}`);
}
