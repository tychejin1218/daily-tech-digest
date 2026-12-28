#!/usr/bin/env node
// 카테고리 폴더의 md 파일을 항목(### 제목) 단위로 나눠 app/items.json으로 만든다.
// 사용법: node app/build-data.mjs
import { readdirSync, readFileSync, writeFileSync, statSync, existsSync } from 'node:fs';
import { join, dirname, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const CATEGORIES = ['java', 'springboot', 'database', 'architecture', 'react', 'kotlin', 'aws'];

function walk(dir) {
  return readdirSync(dir).flatMap((name) => {
    const p = join(dir, name);
    // README.md는 로드맵·안내 문서라 카드로 만들지 않는다
    return statSync(p).isDirectory() ? walk(p) : name.endsWith('.md') && name !== 'README.md' ? [p] : [];
  });
}

// 코드 블록 안의 '### '는 무시하고 항목을 나눈다.
function splitItems(text) {
  const items = [];
  let cur = null;
  let inFence = false;
  for (const line of text.split('\n')) {
    if (/^\s*(```|~~~)/.test(line)) inFence = !inFence;
    if (!inFence && line.startsWith('### ')) {
      if (cur) items.push(cur);
      cur = { title: line.slice(4).trim(), lines: [] };
    } else if (cur) {
      cur.lines.push(line);
    }
  }
  if (cur) items.push(cur);
  return items;
}

function toItem(raw, category, date, file) {
  let body = raw.lines.join('\n').trim().replace(/\n-{3,}\s*$/, '').trim();
  // 마지막 "> 💡 ..." 인용문을 핵심 요약으로 분리한다.
  let summary = '';
  const m = body.match(/(?:^|\n)((?:>.*(?:\n|$))*>\s*💡[\s\S]*)$/);
  if (m) {
    summary = m[1].split('\n').map((l) => l.replace(/^>\s?/, '')).join(' ')
      .replace(/^💡\s*/, '').replace(/^\*\*[^*]+\*\*\s*:?\s*/, '').trim();
    body = body.slice(0, m.index).trim();
  }
  const title = raw.title.replace(/\*\*/g, '');
  const id = createHash('sha1').update(`${category}|${title}`).digest('hex').slice(0, 12);
  return { id, category, date, title, body, summary, file };
}

// AWS 교재(aws/guide/NN-*.md)는 지금 공부 중인 장까지만 카드로 만든다. 진도는 aws/PROGRESS의 숫자(1~10),
// 0이나 범위 밖 값은 실전 단계라 전부 연다. 아직 안 배운 장의 카드가 복습에 먼저 나오는 것을 막는다.
const progressFile = join(ROOT, 'aws', 'PROGRESS');
const progressRaw = existsSync(progressFile) ? parseInt(readFileSync(progressFile, 'utf8').replace(/\D/g, ''), 10) : 1;
const awsProgress = progressRaw >= 1 && progressRaw <= 10 ? progressRaw : Number.isNaN(progressRaw) ? 1 : Infinity;
let lockedGuide = 0;

const items = [];
const seen = new Set();
for (const category of CATEGORIES) {
  // JPA 가이드는 각 장의 본문(NN-x.md)이 FAQ(NN-x-faq.md)보다 먼저 오도록 정렬한다.
  const sortKey = (p) => p.replace(/-faq\.md$/, '.md~faq');
  const paths = walk(join(ROOT, category)).sort((a, b) => (sortKey(a) < sortKey(b) ? -1 : sortKey(a) > sortKey(b) ? 1 : 0));
  for (const path of paths) {
    const rel = relative(ROOT, path);
    const isJpa = rel.startsWith('java/jpa/');
    const guide = rel.match(/^aws\/guide\/(\d+)-/);
    if (guide && Number(guide[1]) > awsProgress) { lockedGuide++; continue; }
    const dm = rel.match(/(\d{4}-\d{2}-\d{2})/);
    const cat = isJpa ? 'jpa' : category;
    const date = dm ? dm[1] : null;
    for (const raw of splitItems(readFileSync(path, 'utf8'))) {
      const item = toItem(raw, cat, date, rel);
      if (!item.body || seen.has(item.id)) continue;
      seen.add(item.id);
      items.push(item);
    }
  }
}

const out = join(ROOT, 'app', 'items.json');
// 카드당 한 줄, 생성 시각 없음 — 내용이 같으면 파일도 같고, 하루치 diff는 새 카드 몇 줄뿐이다.
writeFileSync(out, '{"items":[\n' + items.map((i) => JSON.stringify(i)).join(',\n') + '\n]}\n');
const counts = items.reduce((a, i) => ((a[i.category] = (a[i.category] || 0) + 1), a), {});
console.log(`items.json: ${items.length} items`, counts);
if (lockedGuide) console.log(`AWS 교재 ${lockedGuide}개 파일은 진도(aws/PROGRESS=${awsProgress}) 이후라 카드에서 제외`);
