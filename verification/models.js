#!/usr/bin/env node
/* 原理の第二巻を機械で確かめる。
 *
 *   node verification/models.js
 *
 * 一、十の法則と定義六を、原理の第二巻に書いた式のとおりに評価する。
 * 二、模型 M₀ がすべてを満たし（定理八）、M₁〜M₁₀ がそれぞれ一つだけを破る（定理九）ことを確かめる。
 * 三、M₀ と M₀⁻ が、外から見えるものを等しくして、魔法使いかどうかだけが違うことを確かめる（定理十）。
 * 四、五つの正多面体について、面の中心の集まりが中心対称か（定理十二）と、回転で重なるものを同じとみた
 *     負正の割り当ての数（定理十三、バーンサイドの補題）を、座標から計算する。
 * 五、第三巻：回転群が面の上に推移的に働くことと面の安定化群（定理十四）、頂点・辺・面の数とオイラーの公式
 *     （定理十五）、双対で面と頂点の数が入れ替わること（定理十六）、完全な網での構造均衡定理（定理十七、
 *     三人から六人まで総当たり）、輪の網で一本の線から源が二人に残ること（定理十八）を確かめる。
 * 六、第四巻：転化と魔法を式のとおりに評価し、定理十九から二十二を模型で確かめる。
 * 七、第五巻：観測の記録（Obs と V）をいくつも取り、どれも法則の模型で実現できること（定理二十四）、Obs・V・L を
 *     見えるとすれば、魔法使いにしてもしなくても法則の破れる記録があること（定理二十五の二つの候補）、T⁺（魔法使いがいる）も T⁻（いない）も同じ記録を
 *     すべて実現すること、Obs・V・L の記録なら T⁺ と T⁻ が分かれること（定理二十六）を確かめる。
 * 八、第六巻：界面の相の表で片転と相転を確かめ（定理二十八・二十九）、三人の輪・八人の輪・四人の完全な網で、線の相の割り当てのすべてについて、
 *     閉路を数え上げて均衡を定め、片転が通る閉路の均衡だけを反すこと（定理三十）、総反がどの閉路の均衡も動かさないこと（定理三十一）、
 *     均衡する網で総反が組を移すことと、均衡する割り当てが総反で互いに移ること（定理三十二）、均衡する割り当ての数 2^{n−1} と類の数 2^{m−n+1}（定理三十三）を確かめる。
 * 依存は Node.js だけ。
 */
'use strict';

const T_MAX = 100;
const NEG = '-', POS = '+';

/* ---- 一、式の評価 ---- */

/* 正六面体の面と逆（定義十）。面 0 と 1、2 と 3、4 と 5 が向かい合う。 */
const CUBE = { faces: [0, 1, 2, 3, 4, 5], iota: (u) => u ^ 1 };

function range(a, b) { const r = []; for (let i = a; i <= b; i++) r.push(i); return r; }

function H(m, p, t) {
  const out = new Set();
  p.E.forEach((el, ei) => { for (const s of range(0, Math.min(t, p.L))) for (const c of m.C) if (m.sigma(p, ei, el.phi(s, c), s, c) === NEG) out.add(ei + '@' + s + '@' + c); });
  return out;
}
const N = (m, p, t) => (p.N ? p.N(t, H(m, p, t)) : H(m, p, t));
const A = (m, p, t) => N(m, p, t).size;

function W(m, p, t) {
  return p.Act.some((a) => a.t <= t && a.R.length > 0 && a.U.every(([, s]) => s <= a.t)
    && a.U.some(([ei, s, c]) => m.sigma(p, ei, p.E[ei].phi(s, c), s, c) === NEG)
    && a.U.some(([ei, s, c]) => m.sigma(p, ei, p.E[ei].phi(s, c), s, c) === POS));
}

function Sw(m, p, t) {
  for (const k of N(m, p, t)) {
    const [ei, s, c] = k.split('@').map((v, i) => (i < 2 ? Number(v) : v));
    if (!(s < t)) continue;
    const el = p.E[ei], star = el.type.iota(el.phi(s, c));
    if (m.C.some((c2) => el.phi(t, c2) === star && m.sigma(p, ei, star, t, c2) === POS)) return true;
  }
  return false;
}

/* 第四巻。転化：負の向き (e, s, c) と、のちの (e, s′, c′) で、その逆を正として向けた向きとを、ともに用いること。
 * 魔法：転化を用い、成果が空でなく、成果が x の関係の中にあり、関係が外から見えないこと。 */
function Tr(m, p, a) {
  return a.U.some(([ei, s, c]) => m.sigma(p, ei, p.E[ei].phi(s, c), s, c) === NEG
    && a.U.some(([ej, s2, c2]) => ej === ei && s < s2 && p.E[ei].phi(s2, c2) === p.E[ei].type.iota(p.E[ei].phi(s, c)) && m.sigma(p, ei, p.E[ei].phi(s2, c2), s2, c2) === POS));
}
const Mag = (m, p, a) => Tr(m, p, a) && a.R.length > 0 && a.R.every((r) => p.Rel.has(r)) && a.R.every((r) => !m.Obs.has(r)) && a.U.every(([, s]) => s <= a.t);
const alive = (p) => range(0, p.L);
const LAWS = {
  D6: (m) => m.P.every((p) => p.E.every((el, ei) => el.type.faces.every((u) => {
    const sig = range(0, T_MAX).flatMap((t) => m.C.map((c) => m.sigma(p, ei, u, t, c)));
    return sig.includes(NEG) && sig.includes(POS);
  }))),
  D7: (m) => m.P.every((p) => alive(p).every((t) => [...N(m, p, t)].every((k) => H(m, p, t).has(k)))),
  /* 能動の定め：時は生きている長さの内、用いる向きはみな自らの要素のもので、能動の時以前。 */
  ACT: (m) => m.P.every((p) => p.Act.every((a) => a.t <= p.L && a.U.every(([ei, s]) => ei < p.E.length && s <= a.t))),
  L1: (m) => m.P.every((p) => !(p.L >= 30 && p.V(30)) || alive(p).some((t) => W(m, p, t))),
  L2: (m) => m.P.every((p) => p.E.every((el) => new Set(alive(p).flatMap((t) => m.C.map((c) => el.phi(t, c)))).size >= 2)),
  L3: (m) => m.P.every((p) => alive(p).every((t) => { const n = N(m, p, t), h = H(m, p, t); return n.size === h.size && [...h].every((k) => n.has(k)); })),
  /* 閾に初めて達した時 t₀ より後（t₀ を含む）に、切り替わりがある。 */
  L4: (m) => m.P.every((p) => { const t0 = alive(p).find((t) => A(m, p, t) >= p.kappa); return t0 === undefined || range(t0, p.L).some((t) => Sw(m, p, t)); }),
  L5: (m) => m.P.some((p) => range(0, Math.min(29, p.L)).some((t) => Sw(m, p, t))),
  L6: (m) => m.P.every((p) => p.Act.every((a) => a.R.every((r) => p.Rel.has(r))) && [...p.Rel].every((r) => !m.Obs.has(r))),
  L7: (m) => m.P.every((p) => alive(p).every((t) => !W(m, p, t) || range(t, p.L).every((s) => p.Act.some((a) => a.t === s && a.R.length > 0)))),
  L8: (m) => m.P.every((p) => alive(p).every((t) => !W(m, p, t) || range(t, p.L).every((s) => p.B(s)))),
  L9: (m) => m.Wr.every(([y]) => m.Harm.has(y)),
  L10: (m) => m.P.every((p) => (!alive(p).some((t) => W(m, p, t)) || p.L >= m.Lambda) && range(0, p.L - 1).every((s) => p.Toil(s) < p.Toil(s + 1))),
};
const LAW_NAMES = ['L1', 'L2', 'L3', 'L4', 'L5', 'L6', 'L7', 'L8', 'L9', 'L10'];

/* ---- 二、模型 ---- */

/* M₀ の x。負の時 n（M₀ では 20）に面 f を負に向け、のちに逆 f* を正に向け、n+1 から毎年成果を生む。 */
const G = 2, F = 0, FSTAR = 1;
function wizard(id, n, opts = {}) {
  const L = opts.L ?? 100;
  const acts = opts.acts ?? range(n + 1, L);
  return {
    id, L, kappa: 1, V: opts.V ?? (() => true),
    E: [{ type: CUBE, phi: opts.phi ?? ((t) => (t < n ? G : t === n ? F : FSTAR)) }],
    Act: acts.map((s) => ({ t: s, U: [[0, n, 'c'], [0, s, 'c']], R: [(opts.rp ?? 'r') + id + s] })),
    Rel: new Set(acts.map((s) => (opts.rp ?? 'r') + id + s)),
    B: opts.B ?? (() => true), Toil: (t) => t, N: opts.N,
  };
}
/* 場面は一つ。どの要素のどの面も、負の時 n にだけ負で、ほかは正（定義六）。 */
const world = (P, n, extra = {}) => Object.assign({ P, C: ['c'], sigma: (p, ei, u, t) => (t === n ? NEG : POS), Obs: new Set(), Wr: [], Harm: new Set(), Lambda: 80 }, extra);

const M = {};
M[0] = world([wizard('x', 20)], 20);
/* M₁：人 y は三十歳まで童貞だが、能動がなく、魔法使いと成らない。閾 2 には届かない。 */
M[1] = world([wizard('x', 20), { id: 'y', L: 100, kappa: 2, V: () => true, E: [{ type: CUBE, phi: (t) => (t % 2 ? 3 : 2) }], Act: [], Rel: new Set(), B: () => true, Toil: (t) => t }], 20);
/* M₂：x に、向きの変わらない要素 e′ を足す。 */
M[2] = world([Object.assign(wizard('x', 20), { E: [wizard('x', 20).E[0], { type: CUBE, phi: () => 4 }] })], 20);
/* M₃：時 50 より後、蓄積から出来事が消える。 */
M[3] = world([wizard('x', 20, { N: (t, h) => (t > 50 ? new Set() : h) })], 20);
/* M₄：x は時 20 より後も f を向け続け、逆が顕れない。z は M₀ の x の写しで、第五法則を保つ。 */
M[4] = world([wizard('x', 20, { phi: (t) => (t < 20 ? G : F) }), wizard('z', 20)], 20);
/* M₅：負の時を 40 に移す。切り替わりは時 41。 */
M[5] = world([wizard('x', 40)], 40);
/* M₆：成果の一つが外から見える。 */
M[6] = world([wizard('x', 20)], 20, { Obs: new Set(['rx21']) });
/* M₇：能動は時 21 の一つだけ。 */
M[7] = world([wizard('x', 20, { acts: [21] })], 20);
/* M₈：時 50 に脳が止まる。 */
M[8] = world([wizard('x', 20, { B: (t) => t !== 50 })], 20);
/* M₉：具体を記したのに、害が返らない。 */
M[9] = world([wizard('x', 20)], 20, { Wr: [['x', 'rx21']] });
/* M₁₀：魔法使いの生きる長さが 50 で、Λ = 80 に届かない。 */
M[10] = world([wizard('x', 20, { L: 50 })], 20);
/* M₀⁻：M₀ から能動を除き、童貞を偽とする。外から見えるもの（Obs）は M₀ と同じ。 */
const M0minus = world([Object.assign(wizard('x', 20, { V: () => false }), { Act: [], Rel: new Set() })], 20);
/* M″：時 21 に逆 f* を正として向けるが、時 22 からは f を正として向け、能動は f の負と f の正とを用いる。
 * 魔法使いだが、転化を用いないので魔法を為さない（定理二十）。 */
const M2dash = world([wizard('x', 20, { phi: (t) => (t < 20 ? G : t === 21 ? FSTAR : F), acts: range(22, 100) })], 20);
/* M₃′：M₀ で N を常に空とし、M₀ の x の写し z を足す。 */
const M3prime = world([wizard('x', 20, { N: () => new Set() }), wizard('z', 20)], 20);
/* M₀′：M₀ で童貞を偽とする。童貞でない魔法使い（定理二・定理十）。 */
const M0prime = world([wizard('x', 20, { V: () => false })], 20);

function evaluate(m) { const r = {}; for (const k of ['D6', 'D7', 'ACT', ...LAW_NAMES]) r[k] = LAWS[k](m); return r; }

/* ---- 四、正多面体 ---- */

const PHI = (1 + Math.sqrt(5)) / 2;
function signs3(v) { const out = []; for (const a of [1, -1]) for (const b of [1, -1]) for (const c of [1, -1]) out.push([v[0] * a, v[1] * b, v[2] * c]); return out; }
function uniq(ps) { const out = []; for (const p of ps) if (!out.some((q) => dist(p, q) < 1e-9)) out.push(p); return out; }
const dist = (p, q) => Math.hypot(p[0] - q[0], p[1] - q[1], p[2] - q[2]);
const cyc = (v) => [[v[0], v[1], v[2]], [v[1], v[2], v[0]], [v[2], v[0], v[1]]];
const icosaV = uniq([[0, 1, PHI], [0, 1, -PHI], [0, -1, PHI], [0, -1, -PHI]].flatMap(cyc));
const dodecaV = uniq([...signs3([1, 1, 1]), ...[[0, PHI, 1 / PHI]].flatMap((v) => signs3(v)).flatMap(cyc)]);
/* 面の中心の向き。正四面体の面の中心は −v（v は向かい合う頂点）、ほかは双対の頂点。 */
const SOLIDS = [
  { name: '正四面体', verts: [[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]], faces: [[-1, -1, -1], [-1, 1, 1], [1, -1, 1], [1, 1, -1]], gens: [rot([1, 1, 1], 2 * Math.PI / 3), rot([1, 0, 0], Math.PI)] },
  { name: '正六面体', verts: signs3([1, 1, 1]), faces: [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], gens: [rot([0, 0, 1], Math.PI / 2), rot([1, 1, 1], 2 * Math.PI / 3)] },
  { name: '正八面体', verts: [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], faces: signs3([1, 1, 1]), gens: [rot([0, 0, 1], Math.PI / 2), rot([1, 1, 1], 2 * Math.PI / 3)] },
  { name: '正十二面体', verts: dodecaV, faces: icosaV, gens: [rot([0, 1, PHI], 2 * Math.PI / 5), rot([1, 1, 1], 2 * Math.PI / 3)] },
  { name: '正二十面体', verts: icosaV, faces: dodecaV, gens: [rot([0, 1, PHI], 2 * Math.PI / 5), rot([1, 1, 1], 2 * Math.PI / 3)] },
];
function rot(axis, ang) {
  const n = Math.hypot(...axis), [x, y, z] = axis.map((a) => a / n), c = Math.cos(ang), s = Math.sin(ang), k = 1 - c;
  return [[c + x * x * k, x * y * k - z * s, x * z * k + y * s], [y * x * k + z * s, c + y * y * k, y * z * k - x * s], [z * x * k - y * s, z * y * k + x * s, c + z * z * k]];
}
const mul = (a, b) => a.map((r, i) => [0, 1, 2].map((j) => r[0] * b[0][j] + r[1] * b[1][j] + r[2] * b[2][j]));
const app = (a, p) => [0, 1, 2].map((i) => a[i][0] * p[0] + a[i][1] * p[1] + a[i][2] * p[2]);
const same = (a, b) => a.every((r, i) => r.every((v, j) => Math.abs(v - b[i][j]) < 1e-9));
function closure(gens) {
  const I = [[1, 0, 0], [0, 1, 0], [0, 0, 1]], g = [I];
  for (let i = 0; i < g.length; i++) for (const h of gens) { const p = mul(g[i], h); if (!g.some((q) => same(p, q))) g.push(p); }
  return g;
}
function solidFacts(sol) {
  const G = closure(sol.gens), F = sol.faces;
  const perm = (g) => F.map((p) => { const q = app(g, p); const j = F.findIndex((r) => dist(q, r) < 1e-9); if (j < 0) throw new Error(sol.name + '：回転が面を面に移さない'); return j; });
  const cycles = (pm) => { const seen = new Set(); let c = 0; for (let i = 0; i < pm.length; i++) if (!seen.has(i)) { c++; for (let j = i; !seen.has(j); j = pm[j]) seen.add(j); } return c; };
  const sum = G.reduce((acc, g) => acc + 2n ** BigInt(cycles(perm(g))), 0n);
  if (sum % BigInt(G.length) !== 0n) throw new Error(sol.name + '：割り切れない');
  /* 面 0 の軌道（推移的か）と安定化群の位数。辺は、最も近い頂点の対の数。 */
  const orbit = new Set(G.map((g) => perm(g)[0]));
  const stab = G.filter((g) => perm(g)[0] === 0).length;
  const Vt = sol.verts; let dmin = Infinity;
  for (let i = 0; i < Vt.length; i++) for (let j = i + 1; j < Vt.length; j++) dmin = Math.min(dmin, dist(Vt[i], Vt[j]));
  let E = 0; for (let i = 0; i < Vt.length; i++) for (let j = i + 1; j < Vt.length; j++) if (Math.abs(dist(Vt[i], Vt[j]) - dmin) < 1e-9) E++;
  return { name: sol.name, faces: F.length, verts: Vt.length, edges: E, euler: Vt.length - E + F.length, transitive: orbit.size === F.length, stabilizer: stab, order: G.length, all: 2n ** BigInt(F.length), orbits: sum / BigInt(G.length), centrallySymmetric: F.every((p) => F.some((q) => dist(q, p.map((v) => -v)) < 1e-9)) };
}

/* 定理十七：完全な網 K_n の符号のすべてについて、「すべての三角の積が正」と「二つの組に分けられる」が同じか。
 * 完全な網では、すべての閉路の均衡は、すべての三角の均衡と同じ（閉路は三角の積に分かれる）。 */
function balanceTheorem(nMax) {
  for (let n = 3; n <= nMax; n++) {
    const pairs = []; for (let i = 0; i < n; i++) for (let j = i + 1; j < n; j++) pairs.push([i, j]);
    for (let mask = 0; mask < 2 ** pairs.length; mask++) {
      const s = {}; pairs.forEach(([i, j], k) => { s[i + ',' + j] = (mask >> k) & 1 ? -1 : 1; });
      const sg = (i, j) => (i < j ? s[i + ',' + j] : s[j + ',' + i]);
      let tri = true; for (let a = 0; a < n && tri; a++) for (let b = a + 1; b < n && tri; b++) for (let c = b + 1; c < n; c++) if (sg(a, b) * sg(b, c) * sg(a, c) < 0) { tri = false; break; }
      let split = false; for (let part = 0; part < 2 ** (n - 1) && !split; part++) { const side = (i) => (i === 0 ? 0 : (part >> (i - 1)) & 1); split = pairs.every(([i, j]) => (side(i) === side(j)) === (sg(i, j) > 0)); }
      if (tri !== split) return { ok: false, n, mask };
    }
  }
  return { ok: true, nMax };
}
/* 定理十八：輪 C_n（n ≥ 4）で、線 yz を太らせうる源（y か z に隣り、線の端ではない人）は、ちょうど二人。 */
function ringSources(n) {
  const out = [];
  for (let y = 0; y < n; y++) { const z = (y + 1) % n; const cand = new Set(); for (const [a, b] of [[y, z], [z, y]]) for (const w of [(a + 1) % n, (a + n - 1) % n]) if (w !== a && w !== b) cand.add(w); out.push(cand.size); }
  return out;
}

/* ---- 八、第六巻：術 ---- */

/* 界面の相の表。相は両の面の相の積。片転は負の側を正に、相転は衝の両の側を正にする（定義二十一・二十二）。 */
const PHASE = (a, b) => (a > 0 && b > 0 ? '和' : a < 0 && b < 0 ? '衝' : '偏');
function interfaceArts() {
  const out = { oneSided: {}, mutual: null, oneSidedFlipsSign: true, noneFromConcord: true };
  for (const a of [1, -1]) for (const b of [1, -1]) {
    const sides = [[a, b], [b, a]].filter(([x]) => x < 0);
    if (PHASE(a, b) === '和' && sides.length) out.noneFromConcord = false;
    for (const [x, y] of sides) {
      const after = [-x, y];
      if (after[0] * after[1] !== -(x * y)) out.oneSidedFlipsSign = false;
      out.oneSided[PHASE(a, b)] = (out.oneSided[PHASE(a, b)] || new Set()).add(PHASE(after[0], after[1]));
    }
  }
  for (const k of Object.keys(out.oneSided)) out.oneSided[k] = [...out.oneSided[k]].join();
  out.mutual = { from: PHASE(-1, -1), to: PHASE(1, 1), sameSign: (-1) * (-1) === 1 * 1 };
  return out;
}
/* 網の単純な閉路を、線の集まり（線の番号の組）として数え上げる。小さな網だけに使う。 */
function cyclesOf(n, edges) {
  const adj = Array.from({ length: n }, () => []);
  edges.forEach(([u, v], k) => { adj[u].push([v, k]); adj[v].push([u, k]); });
  const seen = new Set(), out = [];
  for (let s = 0; s < n; s++) {
    const walk = (u, used, verts) => {
      for (const [v, k] of adj[u]) {
        if (used.includes(k)) continue;
        if (v === s && used.length >= 2) { const key = used.concat(k).sort((a, b) => a - b).join(','); if (!seen.has(key)) { seen.add(key); out.push(used.concat(k)); } continue; }
        if (v < s || verts.includes(v)) continue;
        walk(v, used.concat(k), verts.concat(v));
      }
    };
    walk(s, [], [s]);
  }
  return out;
}
function signedNetwork(name, n, edges) {
  const m = edges.length, cyc = cyclesOf(n, edges), sign = (mask, k) => ((mask >> k) & 1 ? -1 : 1);
  const balanced = (mask) => cyc.every((c) => c.reduce((p, k) => p * sign(mask, k), 1) > 0);
  const switchAt = (mask, x) => edges.reduce((mm, [u, v], k) => (u === x || v === x ? mm ^ (1 << k) : mm), mask);
  let count = 0, flip = true, sw = true, moves = true;
  for (let mask = 0; mask < 2 ** m; mask++) {
    const bal = balanced(mask);
    if (bal) count++;
    for (let k = 0; k < m; k++) {
      const after = mask ^ (1 << k);
      /* 定理三十：片転（一本の線の相を反す）は、その線を通る閉路の積だけを反す。 */
      for (const c of cyc) { const before = c.reduce((p, j) => p * sign(mask, j), 1), now = c.reduce((p, j) => p * sign(after, j), 1); if ((now === before) === c.includes(k)) flip = false; }
    }
    for (let x = 0; x < n; x++) {
      const after = switchAt(mask, x);
      /* 定理三十一：総反は、どの閉路の積も変えない。 */
      for (const c of cyc) if (c.reduce((p, j) => p * sign(mask, j), 1) !== c.reduce((p, j) => p * sign(after, j), 1)) sw = false;
      /* 定理三十二の前半：均衡する割り当ての分け方で x だけを移すと、総反の後の割り当ての分け方になる。 */
      if (bal) for (let part = 0; part < 2 ** n; part++) {
        const side = (i) => (part >> i) & 1;
        if (!edges.every(([u, v], k) => (side(u) === side(v)) === (sign(mask, k) > 0))) continue;
        const side2 = (i) => (i === x ? 1 - side(i) : side(i));
        if (!edges.every(([u, v], k) => (side2(u) === side2(v)) === (sign(after, k) > 0))) moves = false;
      }
    }
  }
  /* 類：総反で移り合う割り当ての組を、総反を重ねてたどって数える。 */
  const cls = new Array(2 ** m).fill(-1);
  let classes = 0, balancedClasses = new Set();
  for (let mask = 0; mask < 2 ** m; mask++) {
    if (cls[mask] >= 0) continue;
    const stack = [mask]; cls[mask] = classes;
    while (stack.length) { const a = stack.pop(); for (let x = 0; x < n; x++) { const b = switchAt(a, x); if (cls[b] < 0) { cls[b] = classes; stack.push(b); } } }
    classes++;
  }
  for (let mask = 0; mask < 2 ** m; mask++) if (balanced(mask)) balancedClasses.add(cls[mask]);
  return { name, n, m, cycles: cyc.length, all: 2 ** m, balanced: count, classes, balancedInOneClass: balancedClasses.size === 1, formulaBalanced: 2 ** (n - 1), formulaClasses: 2 ** (m - n + 1), oneSidedFlips: flip, switchKeeps: sw, switchMoves: moves };
}
const ringEdges = (n) => Array.from({ length: n }, (_, i) => [i, (i + 1) % n]);
const completeEdges = (n) => { const e = []; for (let i = 0; i < n; i++) for (let j = i + 1; j < n; j++) e.push([i, j]); return e; };
function arts() {
  return { iface: interfaceArts(), nets: [signedNetwork('三人の輪', 3, ringEdges(3)), signedNetwork('八人の輪', 8, ringEdges(8)), signedNetwork('四人の完全な網', 4, completeEdges(4))] };
}

function run() {
  const res = { models: {}, M0minus: evaluate(M0minus), M0prime: evaluate(M0prime) };
  for (let k = 0; k <= 10; k++) res.models[k] = evaluate(M[k]);
  res.W = { M0: W(M[0], M[0].P[0], 100), M0minus: W(M0minus, M0minus.P[0], 100), M0prime: W(M0prime, M0prime.P[0], 100), firstM0: range(0, 100).find((t) => W(M[0], M[0].P[0], t)) };
  res.switchM0 = range(0, 100).find((t) => Sw(M[0], M[0].P[0], t));
  res.switchM5 = range(0, 100).find((t) => Sw(M[5], M[5].P[0], t));
  res.sameObs = [...M[0].Obs].join() === [...M0minus.Obs].join();
  res.solids = SOLIDS.map(solidFacts);
  res.balance = balanceTheorem(6);
  res.ring = [4, 5, 6, 7, 8, 9, 10, 11, 12].map((n) => ringSources(n).every((c) => c === 2));
  res.ring3 = ringSources(3);
  /* 定理十一の前半の取り替え：Λ = 150 の模型で、三十歳まで童貞で魔法使いと成らない y を、M₀ の x の形（L = max(100, Λ)）に取り替えると、すべての法則が成り立つ。 */
  const lam = 150, cex = { id: 'y', L: 100, kappa: 2, V: () => true, E: [{ type: CUBE, phi: (t) => (t % 2 ? 3 : 2) }], Act: [], Rel: new Set(), B: () => true, Toil: (t) => t };
  const before = world([wizard('z', 20, { L: 160 }), cex], 20, { Lambda: lam, Obs: new Set(['o1']) });
  const after = world([wizard('z', 20, { L: 160 }), wizard('y', 20, { L: Math.max(100, lam) })], 20, { Lambda: lam, Obs: new Set(['o1']) });
  res.replace = { before: evaluate(before), after: evaluate(after), sameObs: [...before.Obs].join() === [...after.Obs].join() };
  /* 第五巻。記録は、人ごとの V と、Obs。法則の模型で、どの記録も実現できる（𝒪 = {Obs, V}）。
   * 人はみな M₀ の x の形で、L = max(100, Λ)、成果の名は Obs と重ならない新しいものにする。 */
  const realize = (vs, obs, lam) => {
    let rp = 'r'; while ([...obs].some((o) => o.startsWith(rp))) rp += '_';
    return world(vs.map((v, k) => wizard('p' + k, 20, { L: Math.max(100, lam), V: () => v, rp })), 20, { Lambda: lam, Obs: new Set(obs) });
  };
  const records = [];
  for (const n of [1, 2, 3]) for (let mask = 0; mask < 2 ** n; mask++) for (const obs of [[], ['o1'], ['rp021', 'rp121'], ['r', 'r_x']]) for (const lam of [80, 150]) records.push([range(0, n - 1).map((k) => !!((mask >> k) & 1)), obs, lam]);
  res.immune = records.every(([vs, obs, lam]) => { const mm = realize(vs, obs, lam); return Object.values(evaluate(mm)).every(Boolean) && mm.P.map((p) => p.V(30)).join() === vs.join() && [...mm.Obs].join() === obs.join(); });
  res.immuneCount = records.length;
  /* 𝒪 = {Obs, V, L}：V(x, 30) が真で L(x) = 30 の記録は、魔法使いにしても（L10 が破れる）、しなくても（L1 が破れる）実現できない。 */
  const asWizard = world([wizard('x', 20, { L: 30 }), wizard('z', 20)], 20);
  const asPlain = world([Object.assign(wizard('x', 20, { L: 30 }), { Act: [], Rel: new Set() }), wizard('z', 20)], 20);
  res.refutable = { wizardBreaks: Object.entries(evaluate(asWizard)).filter(([, v]) => !v).map(([k]) => k).join(), plainBreaks: Object.entries(evaluate(asPlain)).filter(([, v]) => !v).map(([k]) => k).join() };
  /* 定理二十六：T⁻ の作り方。人はみな M₀⁻ の形（切り替わりはあり、能動はない）、童貞の者は L = 25、そうでない者は L = 100。 */
  const realizeMinus = (vs, obs, lam, lv = 25) => world(vs.map((v, k) => Object.assign(wizard('q' + k, 20, { L: v ? lv : 100, V: () => v }), { Act: [], Rel: new Set() })), 20, { Lambda: lam, Obs: new Set(obs) });
  const allW = (mm) => mm.P.some((p) => range(0, p.L).some((t) => W(mm, p, t)));
  res.rival = {
    plusAll: records.every(([vs, obs, lam]) => { const mm = realize(vs, obs, lam); return Object.values(evaluate(mm)).every(Boolean) && allW(mm); }),
    minusAll: range(21, 29).every((lv) => records.every(([vs, obs, lam]) => { const mm = realizeMinus(vs, obs, lam, lv); return Object.values(evaluate(mm)).every(Boolean) && !allW(mm) && mm.P.map((p) => p.V(30)).join() === vs.join() && [...mm.Obs].join() === obs.join(); })),
    /* 二十一より短いと、切り替わりが生きているうちに来ない。 */
    minusShortFails: records.filter(([vs]) => vs.every(Boolean)).every(([vs, obs, lam]) => !Object.values(evaluate(realizeMinus(vs, obs, lam, 20))).every(Boolean)),
  };
  /* 注：𝒪 = {Obs, V, L} で V(x, 30) が真、L(x) = 50 の記録。T⁺（Λ = 40）は実現し、魔法使いでない x は L1 を破る。 */
  const sepPlus = world([wizard('x', 20, { L: 50 })], 20, { Lambda: 40 });
  const sepMinus = world([Object.assign(wizard('x', 20, { L: 50 }), { Act: [], Rel: new Set() })], 20, { Lambda: 40 });
  res.separate = { plus: Object.values(evaluate(sepPlus)).every(Boolean) && allW(sepPlus), minusBreaks: Object.entries(evaluate(sepMinus)).filter(([, v]) => !v).map(([k]) => k).join() };
  res.arts = arts();
  /* 第四巻 */
  const x0 = M[0].P[0];
  res.magic = {
    M0count: x0.Act.filter((a) => Mag(M[0], x0, a)).length,
    M0negatives: H(M[0], x0, 100).size,
    M0allMagic: x0.Act.every((a) => Mag(M[0], x0, a)),
    M2dashLaws: evaluate(M2dash),
    M2dashWizard: W(M2dash, M2dash.P[0], 100),
    M2dashMagic: M2dash.P[0].Act.some((a) => Mag(M2dash, M2dash.P[0], a)),
    /* 定理二十一：法則を満たす模型（M₀、M₀′、M″）と、第三法則を保つ M_k で、魔法の能動の時までに切り替わりがある。 */
    afterSwitch: [M[0], M0prime, M2dash, ...[1, 2, 4, 5, 6, 7, 8, 9, 10].map((k) => M[k])].every((mm) => mm.P.every((p) => p.Act.filter((a) => Mag(mm, p, a)).every((a) => range(0, a.t).some((t) => Sw(mm, p, t))))),
    /* 定理十九：第六法則を満たす模型では、成果を生む転化はみな魔法。 */
    trIsMag: [M[0], M0prime, M2dash, ...[1, 2, 3, 4, 5, 7, 8, 9, 10].map((k) => M[k])].every((mm) => mm.P.every((p) => p.Act.every((a) => !(Tr(mm, p, a) && a.R.length > 0) || Mag(mm, p, a)))),
    /* M₃′：N を常に空とし、z を足す。第三法則だけを破り、x の魔法の前に切り替わりがない（定理二十一の注）。 */
    M3primeLaws: evaluate(M3prime),
    M3primeNoSwitch: M3prime.P[0].Act.filter((a) => Mag(M3prime, M3prime.P[0], a)).length === 80 && !range(0, 100).some((t) => Sw(M3prime, M3prime.P[0], t)),
    /* 第六法則を破る M₆ では、成果を生む転化でも魔法でないものがある。 */
    M6notMagic: M[6].P[0].Act.some((a) => Tr(M[6], M[6].P[0], a) && a.R.length > 0 && !Mag(M[6], M[6].P[0], a)),
  };
  return res;
}

/* 主張：M₀ はすべてを満たし、M_k は L_k だけを破る。 */
function verdict(res) {
  const bad = [];
  const all = (r) => Object.values(r).every(Boolean);
  if (!all(res.models[0])) bad.push('M₀ が満たさない：' + Object.keys(res.models[0]).filter((k) => !res.models[0][k]).join(' '));
  for (let k = 1; k <= 10; k++) {
    const r = res.models[k], broken = Object.keys(r).filter((n) => !r[n]);
    if (broken.join(' ') !== 'L' + k) bad.push('M' + k + ' が破るもの：' + (broken.join(' ') || 'なし'));
  }
  if (!all(res.M0minus) || !all(res.M0prime)) bad.push('M₀⁻ か M₀′ が法則を満たさない');
  if (!(res.W.M0 && !res.W.M0minus && res.W.M0prime && res.sameObs)) bad.push('識別の不能の対が成り立たない');
  if (res.W.firstM0 !== 21 || res.switchM0 !== 21 || res.switchM5 !== 41) bad.push('M₀ の成る時・切り替わりの時、M₅ の切り替わりの時');
  for (const s of res.solids) { if (!s.transitive) bad.push(s.name + '：回転群が面の上に推移的でない'); if (s.euler !== 2) bad.push(s.name + '：V − E + F = ' + s.euler); if (s.stabilizer * s.faces !== s.order) bad.push(s.name + '：軌道と安定化群'); }
  const by = Object.fromEntries(res.solids.map((s) => [s.name, s]));
  for (const [a, b] of [['正六面体', '正八面体'], ['正十二面体', '正二十面体'], ['正四面体', '正四面体']]) if (by[a].faces !== by[b].verts || by[a].verts !== by[b].faces || by[a].edges !== by[b].edges || by[a].order !== by[b].order) bad.push(a + 'と' + b + '：双対の数が合わない');
  if (!res.balance.ok) bad.push('構造均衡定理が K_' + res.balance.n + ' で破れる');
  if (!res.ring.every(Boolean)) bad.push('輪の源が二人でない網がある');
  const rb = res.replace;
  if (!(rb.before.L1 === false && Object.entries(rb.before).every(([k, v]) => k === 'L1' || v) && Object.values(rb.after).every(Boolean) && rb.sameObs)) bad.push('定理十一：取り替えのあとで法則が成り立たない');
  if (!res.immune) bad.push('定理二十四：法則の模型で実現できない記録がある');
  if (!(res.refutable.wizardBreaks === 'L10' && res.refutable.plainBreaks === 'L1')) bad.push('定理二十五：V(x, 30) と L(x) = 30 の記録が、片方の法則だけで止まらない：' + JSON.stringify(res.refutable));
  if (!(res.rival.plusAll && res.rival.minusAll && res.rival.minusShortFails)) bad.push('定理二十六：T⁺ と T⁻ が、どちらも記録のすべてを実現しない');
  if (!(res.separate.plus && res.separate.minusBreaks === 'L1')) bad.push('定理二十六の注：Obs・V・L の記録で T⁺ と T⁻ が分かれない');
  const g = res.magic;
  if (!(g.M0count === 80 && g.M0negatives === 1 && g.M0allMagic)) bad.push('定理二十二：M₀ で一つの負から八十の魔法');
  if (!(Object.values(g.M2dashLaws).every(Boolean) && g.M2dashWizard && !g.M2dashMagic)) bad.push('定理二十：M″ は法則を満たす魔法使いで、魔法を為さない');
  if (!g.afterSwitch) bad.push('定理二十一：切り替わりの前に魔法がある');
  if (!(Object.entries(g.M3primeLaws).filter(([, v]) => !v).map(([k]) => k).join() === 'L3' && g.M3primeNoSwitch)) bad.push('定理二十一の注：M₃′ は第三法則だけを破り、魔法の前に切り替わりがない');
  if (!(g.trIsMag && g.M6notMagic)) bad.push('定理十九：第六法則の下で、成果を生む転化が魔法でない');
  const ar = res.arts, fc = ar.iface;
  if (!(fc.oneSidedFlipsSign && fc.noneFromConcord && fc.oneSided['衝'] === '偏' && fc.oneSided['偏'] === '和' && !fc.oneSided['和'])) bad.push('定理二十八：片転が衝を偏に、偏を和にしない：' + JSON.stringify(fc.oneSided));
  if (!(fc.mutual.from === '衝' && fc.mutual.to === '和' && fc.mutual.sameSign)) bad.push('定理二十九：相転が相を保って衝を和にしない');
  for (const t of ar.nets) {
    if (!t.oneSidedFlips) bad.push('定理三十：' + t.name + 'で、片転が通る閉路だけの均衡を反さない');
    if (!t.switchKeeps) bad.push('定理三十一：' + t.name + 'で、総反が閉路の均衡を動かす');
    if (!t.switchMoves || !t.balancedInOneClass) bad.push('定理三十二：' + t.name + 'で、総反が組を移さないか、均衡する割り当てが一つの類に収まらない');
    if (t.balanced !== t.formulaBalanced || t.classes !== t.formulaClasses) bad.push('定理三十三：' + t.name + 'の数が式と違う（均衡 ' + t.balanced + '、類 ' + t.classes + '）');
  }
  return bad;
}

module.exports = { run, verdict, LAWS, M };

if (require.main === module) {
  const res = run();
  for (let k = 0; k <= 10; k++) console.log('M' + k, Object.entries(res.models[k]).filter(([, v]) => !v).map(([n]) => n).join(' ') || 'すべて満たす');
  console.log('M0- 魔法使い', res.W.M0minus, ' M0 魔法使い', res.W.M0, ' M0′ 魔法使い', res.W.M0prime);
  for (const s of res.solids) console.log(s.name, 'V', s.verts, 'E', s.edges, 'F', s.faces, 'V−E+F', s.euler, '推移', s.transitive, '安定化群', s.stabilizer, '回転群', s.order, '割り当て', String(s.all), '本質', String(s.orbits), '中心対称', s.centrallySymmetric);
  console.log('構造均衡', JSON.stringify(res.balance), '輪の源', res.ring.join(), 'C3', res.ring3.join());
  console.log('魔法', JSON.stringify(res.magic));
  for (const t of res.arts.nets) console.log('第六巻', t.name, '人', t.n, '線', t.m, '閉路', t.cycles, '割り当て', t.all, '均衡', t.balanced, '類', t.classes);
  console.log('第五巻', '免疫', res.immune, res.immuneCount, '反証', JSON.stringify(res.refutable), '対', JSON.stringify(res.rival), '分け', JSON.stringify(res.separate));
  const bad = verdict(res);
  console.log(bad.length ? '落：' + bad.join(' / ') : '通：すべての主張が成り立つ');
  process.exit(bad.length ? 1 : 0);
}
