#!/usr/bin/env node
/* Lean の形式化（lean/）の検査（2026-12-23）。
 *
 *   node verification/check_lean.js                 # Lean なしで回る分：数・禁止の語・つなぎ・取り込み・README の名と数
 *   node verification/check_lean.js --audit-src     # 公理監査の Lean の文（#print axioms を全定理に一つずつ）を標準出力へ書く
 *   node verification/check_lean.js --axioms <file> # その文を lake env lean で走らせた出力を読み、公理と README の数を突き合わせる
 *   node verification/check_lean.js --break         # 中身の写しを壊し、どの壊し方でも落ちることを確かめる
 *
 * 定理の数（ファイルごとの内訳）・公理の組ごとの数は、README（日英）に書いた数と突き合わせる（決めごと 5）。
 * README が挙げる Lean の名は、どれも lean/ に在る定理の名でなければならない。
 * lean/ には、研究の系列へのつなぎ、運営者の名、手元のパス、もとの置き場の名を置かない（決めごと 4）。 */
'use strict';
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const LEAN = 'lean';
const MODULES = ['StealthWizard/Core.lean', 'StealthWizard/Models.lean', 'StealthWizard/Forms.lean'];
const SHALLOW = 'StealthWizard/Forms.lean';
const TOOLCHAIN = 'leanprover/lean4:v4.15.0';
const ALLOWED_AXIOMS = ['propext', 'Quot.sound', 'Classical.choice'];
/* 証明を飛ばす手立てと、項目の外に公理を足す手立て。 */
const ESCAPES = [/\bsorry\b/, /\badmit\b/, /^\s*(private\s+|noncomputable\s+)*axiom\s/m, /\bnative_decide\b/, /@\[\s*(implemented_by|extern)\b/, /^\s*unsafe\s/m, /\bdebug\.skipKernelTC\b/, /\bofReduceBool\b/];
/* 研究の系列とほかの遊びの国（check.js の AWAY と同じ並び）、もとの置き場、運営者の名、手元のパス。 */
const AWAY = ['cpsbvbng26-dotcom.github.io', 'sophaxis', 'nusquama', 'zenodo.org', 'orcid.org', 'doi.org', 'researchmap', 'osf.io', 'ssrn', 'psyarxiv', 'hcommons'];
const TIES = ['LeanAllPapers', 'lean-all-papers', 'workspace', 'research notes', 'Nemoto', 'Takuya', '根本', '卓哉', '/home/', '/Users/', '~/', 'C:\\'];

function read(rel) { return fs.readFileSync(path.join(ROOT, rel), 'utf8'); }

function load() {
  const x = { lean: {} };
  for (const m of MODULES) x.lean[m] = read(path.join(LEAN, m));
  for (const f of ['StealthWizard.lean', 'lakefile.lean', 'lean-toolchain', 'lake-manifest.json']) x.lean[f] = read(path.join(LEAN, f));
  x.readme = read('README.md');
  x.readmeEn = read('README.en.md');
  x.workflow = read('.github/workflows/lean.yml');
  return x;
}

/* 定理の名を、名前空間を付けて拾う。section は名を変えない。 */
function theorems(src) {
  const out = [];
  const ns = [];
  for (const l of src.split('\n')) {
    let m;
    if ((m = l.match(/^\s*namespace\s+(\S+)/))) ns.push(m[1]);
    else if ((m = l.match(/^\s*end\s+(\S+)\s*$/)) && ns.length && ns[ns.length - 1] === m[1]) ns.pop();
    else if ((m = l.match(/^\s*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?(?:theorem|lemma)\s+(\S+)/))) out.push([...ns, m[1]].join('.'));
  }
  return out;
}

function counts(x) {
  const all = [];
  const per = {};
  for (const m of MODULES) { const t = theorems(x.lean[m]); all.push(...t); per[m] = t.length; }
  return { all, total: all.length, models: per['StealthWizard/Models.lean'], core: per['StealthWizard/Core.lean'], shallow: per[SHALLOW] };
}

/* README に書く数の文。数が変われば、ここが読む文も同じ数で変わる。 */
function readmeLines(c) {
  return {
    ja: ['| 定理 | ' + c.total + '（第二巻の模型 ' + c.models + '、ほかの巻の定義と数 ' + c.core + '、文の形だけを写したもの ' + c.shallow + '） |'],
    en: ['| Theorems | ' + c.total + ' (' + c.models + ' on the models of Book II, ' + c.core + ' on definitions and numbers of the other books, ' + c.shallow + ' copying only the form of a statement) |'],
  };
}
function axiomLines(a) {
  return {
    ja: ['公理を一つも使わないもの ' + a.none + '、propext だけ ' + a.p + '、propext と Quot.sound ' + a.pq + '、三つすべて ' + a.pqc + ' です。'],
    en: [a.none + ' use no axiom, ' + a.p + ' use propext only, ' + a.pq + ' use propext and Quot.sound, and ' + a.pqc + ' use all three.'],
  };
}

function staticVerdict(x) {
  const bad = [];
  const c = counts(x);
  if (new Set(c.all).size !== c.all.length) bad.push('定理の名が重なっている');
  if (!(c.models > 0 && c.core > 0 && c.shallow > 0)) bad.push('三つの組のどれかに定理が無い');
  for (const [f, s] of Object.entries(x.lean)) {
    for (const r of ESCAPES) if (r.test(s)) bad.push(f + '：証明を飛ばす手立てか公理の宣言 ' + r);
    for (const w of [...AWAY, ...TIES]) if (s.toLowerCase().includes(w.toLowerCase())) bad.push(f + '：置かない語 ' + w);
  }
  for (const m of MODULES) {
    for (const l of x.lean[m].split('\n')) { const i = l.match(/^\s*import\s+(\S+)/); if (i && !/^StealthWizard\.[A-Z]\w*$/.test(i[1])) bad.push(m + '：外からの取り込み ' + i[1]); }
    if (!x.lean[m].includes('SPDX-License-Identifier: MIT')) bad.push(m + '：MIT の印');
    if (!x.lean[m].includes("Claude is not an")) bad.push(m + '：言語モデル利用の開示');
  }
  const root = MODULES.map((m) => 'import ' + m.replace(/\.lean$/, '').replace(/\//g, '.')).join('\n') + '\n';
  if (x.lean['StealthWizard.lean'] !== root) bad.push('StealthWizard.lean：三つの組をすべて取り込む');
  if (x.lean['lean-toolchain'].trim() !== TOOLCHAIN) bad.push('lean-toolchain：' + TOOLCHAIN);
  let man = null;
  try { man = JSON.parse(x.lean['lake-manifest.json']); } catch (e) { bad.push('lake-manifest.json が読めない'); }
  if (man && (!Array.isArray(man.packages) || man.packages.length !== 0)) bad.push('lake-manifest.json：依存を持たない');
  if (/\brequire\b/.test(x.lean['lakefile.lean'])) bad.push('lakefile.lean：依存を持たない');
  if (!x.workflow.includes('lean-4.15.0-linux.tar.zst') || !/sha256sum -c/.test(x.workflow)) bad.push('lean.yml：Lean 4.15.0 を指紋つきで取る');
  for (const cmd of ['node verification/check_lean.js', 'node verification/check_lean.js --audit-src', 'node verification/check_lean.js --axioms', 'node verification/check_lean.js --break', 'lake build']) if (!x.workflow.includes(cmd)) bad.push('lean.yml：' + cmd);
  const L = readmeLines(c);
  for (const w of L.ja) if (!x.readme.includes(w)) bad.push('README.md：' + w);
  for (const w of L.en) if (!x.readmeEn.includes(w)) bad.push('README.en.md：' + w);
  /* README が挙げる Lean の名（`StealthWizard.…`）は、どれも在る定理でなければならない。* は名の続きを表す。 */
  for (const [f, s] of [['README.md', x.readme], ['README.en.md', x.readmeEn]]) {
    const named = [...s.matchAll(/`(StealthWizard\.[\w.*′']+)`/g)].map((m) => m[1]);
    if (named.length < 10) bad.push(f + '：原理の定理と Lean の名の対応表');
    for (const n of named) {
      const re = new RegExp('^' + n.replace(/[.]/g, '\\.').replace(/\*/g, '\\w+') + '$');
      if (!c.all.some((t) => re.test(t))) bad.push(f + '：在らない Lean の名 ' + n);
    }
  }
  return { bad, c };
}

function auditSource(c) {
  return '-- 公理監査。node verification/check_lean.js --audit-src が書く。手で直さない。\nimport StealthWizard\n' + c.all.map((t) => '#print axioms ' + t).join('\n') + '\n';
}

function axiomVerdict(x, out) {
  const bad = [];
  const c = counts(x);
  const seen = new Map();
  for (const l of out.split('\n')) {
    let m;
    if ((m = l.match(/^'([^']+)' does not depend on any axioms\s*$/))) seen.set(m[1], [].concat(seen.get(m[1]) ? ['twice'] : []));
    else if ((m = l.match(/^'([^']+)' depends on axioms: \[([^\]]*)\]\s*$/))) seen.set(m[1], (seen.has(m[1]) ? ['twice'] : []).concat(m[2].split(',').map((s) => s.trim()).filter(Boolean)));
    else if (/error|warning|sorry/i.test(l)) bad.push('監査の出力：' + l.slice(0, 80));
  }
  const a = { none: 0, p: 0, pq: 0, pqc: 0 };
  for (const t of c.all) {
    if (!seen.has(t)) { bad.push('監査に無い定理 ' + t); continue; }
    const ax = seen.get(t);
    if (ax.includes('twice')) bad.push('監査に二度ある定理 ' + t);
    for (const k of ax) if (k !== 'twice' && !ALLOWED_AXIOMS.includes(k)) bad.push(t + '：許さない公理 ' + k);
    const key = ['propext', 'Quot.sound', 'Classical.choice'].map((k) => ax.includes(k) ? '1' : '0').join('');
    if (key === '000') a.none++; else if (key === '100') a.p++; else if (key === '110') a.pq++; else if (key === '111') a.pqc++; else bad.push(t + '：数えない公理の組 ' + ax.join(','));
  }
  for (const t of seen.keys()) if (!c.all.includes(t)) bad.push('監査にだけある名 ' + t);
  const L = axiomLines(a);
  for (const w of L.ja) if (!x.readme.includes(w)) bad.push('README.md：' + w);
  for (const w of L.en) if (!x.readmeEn.includes(w)) bad.push('README.en.md：' + w);
  return { bad, a };
}

function report(name, bad) {
  if (bad.length) { console.log('FAIL ' + name); for (const b of bad) console.log('  - ' + b); return false; }
  console.log('OK   ' + name);
  return true;
}

function breakAll(x, out) {
  const clone = () => JSON.parse(JSON.stringify(x));
  const mut = (f) => { const y = clone(); f(y); return y; };
  const M = 'StealthWizard/Models.lean';
  const ways = [
    ['sorry を一つ入れる', mut((y) => { y.lean[M] = y.lean[M].replace(':= by\n', ':= by\n  sorry\n'); })],
    ['公理を一つ宣言する', mut((y) => { y.lean[M] += '\naxiom magic_exists : True\n'; })],
    ['native_decide を使う', mut((y) => { y.lean['StealthWizard/Core.lean'] = y.lean['StealthWizard/Core.lean'].replace('by decide', 'by native_decide'); })],
    ['もとの置き場の名前空間に戻す', mut((y) => { y.lean[M] = y.lean[M].replace('namespace StealthWizard.Models', 'namespace LeanAllPapers.StealthWizard.Models'); })],
    ['研究の系列へのつなぎを書く', mut((y) => { y.lean[SHALLOW] += '\n-- https://orcid.org/\n'; })],
    ['手元のパスを書く', mut((y) => { y.lean[SHALLOW] += '\n-- ~/workspace/notes\n'; })],
    ['Mathlib を取り込む', mut((y) => { y.lean['StealthWizard/Core.lean'] = 'import Mathlib\n' + y.lean['StealthWizard/Core.lean']; })],
    ['開示を消す', mut((y) => { y.lean[SHALLOW] = y.lean[SHALLOW].replace("Claude is not an", 'Claude is an'); })],
    ['定理を一つ足して README を直さない', mut((y) => { y.lean[SHALLOW] = y.lean[SHALLOW].replace('end StealthWizard.Forms', 'theorem one_more : True := trivial\n\nend StealthWizard.Forms'); })],
    ['README の定理の数を違える', mut((y) => { y.readme = y.readme.replace(/\| 定理 \| (\d+)/, (s, n) => '| 定理 | ' + (Number(n) + 1)); })],
    ['英語の README の文の形の数を違える', mut((y) => { y.readmeEn = y.readmeEn.replace(/(\d+) copying only/, (s, n) => (Number(n) + 1) + ' copying only'); })],
    ['README に在らない Lean の名を書く', mut((y) => { y.readme = y.readme.replace('`StealthWizard.Models.M0_consistent`', '`StealthWizard.Models.M0_true`'); })],
    ['依存を足す', mut((y) => { y.lean['lakefile.lean'] += '\nrequire mathlib from git "x"\n'; })],
    ['toolchain を変える', mut((y) => { y.lean['lean-toolchain'] = 'leanprover/lean4:v4.16.0\n'; })],
    ['CI から壊し方を外す', mut((y) => { y.workflow = y.workflow.replace('node verification/check_lean.js --break', ''); })],
  ];
  let ok = true;
  for (const [name, y] of ways) { const r = staticVerdict(y).bad.length > 0; if (!r) ok = false; console.log((r ? 'OK   ' : 'FAIL ') + '壊すと落ちる：' + name); }
  if (out !== null) {
    const t0 = counts(x).all[0];
    const axWays = [
      ['監査の出力に sorryAx が出る', out.replace(/'([^']+)' does not depend on any axioms/, "'$1' depends on axioms: [sorryAx]")],
      ['監査の出力から定理が一つ欠ける', out.split('\n').filter((l) => !l.startsWith("'" + t0 + "'")).join('\n')],
      ['監査の出力に誤りの行が出る', out + "\nerror: unknown constant\n"],
      ['公理の組の数を README と違える', out.replace(/'([^']+)' does not depend on any axioms/, "'$1' depends on axioms: [propext]")],
    ];
    for (const [name, o] of axWays) { const r = axiomVerdict(x, o).bad.length > 0; if (!r) ok = false; console.log((r ? 'OK   ' : 'FAIL ') + '壊すと落ちる：' + name); }
  }
  return ok;
}

function main() {
  const args = process.argv.slice(2);
  const x = load();
  const s = staticVerdict(x);
  if (args[0] === '--audit-src') { if (s.bad.length) { report('Lean の形式化（数・語・取り込み・README）', s.bad); process.exit(1); } process.stdout.write(auditSource(s.c)); return; }
  let ok = report('Lean の形式化：定理 ' + s.c.total + '（第二巻の模型 ' + s.c.models + '、ほかの巻 ' + s.c.core + '、文の形 ' + s.c.shallow + '）、証明を飛ばす手立てと公理の宣言が無い、つなぎと名とパスが無い、取り込みは自前だけ、README の数と名', s.bad);
  const ai = args.indexOf('--axioms');
  const out = ai >= 0 ? fs.readFileSync(args[ai + 1], 'utf8') : null;
  if (out !== null) { const v = axiomVerdict(x, out); ok = report('公理監査：' + s.c.total + ' 定理のすべてが ' + ALLOWED_AXIOMS.join('・') + ' の内（使わない ' + v.a.none + '、propext だけ ' + v.a.p + '、propext と Quot.sound ' + v.a.pq + '、三つすべて ' + v.a.pqc + '）、README の数と同じ', v.bad) && ok; }
  if (args.includes('--break')) ok = breakAll(x, out) && ok;
  process.exit(ok ? 0 : 1);
}

if (require.main === module) main();
module.exports = { theorems, counts, staticVerdict, axiomVerdict, auditSource };
