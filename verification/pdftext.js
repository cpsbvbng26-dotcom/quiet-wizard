/* PDF の文字を読む（2026-12-15）。本の PDF（tools/book.js が Chromium で作るもの）を、依存を足さずに読む。
 * 検査（verification/check.js）は、ブラウザも pdftotext も無い CI でこれを使う。tools/book.js も、目次の頁を数えるのに使う。
 *
 * 読む形は、Chromium（Skia）の書く PDF に限る：間接の物を一つずつ並べ、流れは FlateDecode か生のまま。
 * 物は、相互参照の表に頼らず、頭から順に読む（流れの長さで飛ばす）。壊し方の検査で流れを書き換えても読めるように。
 * 文字は、字形の番号を ToUnicode の対応で字に戻す。ActualText の付いた区切りは、その文を一度だけ出す。
 * 頁ごとに、描いた順に字を並べる。空白の推し量りはしない（比べる側が空白を除いて比べる）。
 * 頁の大きさ（MediaBox）の外に描いた字は、読まない。Chromium は、次の頁の見出しの字を、頁の外に描くことがある（pdftotext も読まない）。 */
'use strict';
const zlib = require('zlib');

function tokenizer(s, at = 0) {
  let i = at;
  const ws = () => { for (;;) { while (i < s.length && /[\s\0]/.test(s[i])) i++; if (s[i] === '%') { while (i < s.length && s[i] !== '\n' && s[i] !== '\r') i++; } else return; } };
  function value() {
    ws();
    const c = s[i];
    if (c === '<' && s[i + 1] === '<') {
      i += 2; const d = {};
      for (;;) { ws(); if (s[i] === '>' && s[i + 1] === '>') { i += 2; return { t: 'dict', v: d }; } const k = value(); d[k.v] = value(); }
    }
    if (c === '<') { const j = s.indexOf('>', i); const h = s.slice(i + 1, j).replace(/\s+/g, ''); i = j + 1; return { t: 'hex', v: h.length % 2 ? h + '0' : h }; }
    if (c === '[') { i++; const a = []; for (;;) { ws(); if (s[i] === ']') { i++; return { t: 'arr', v: a }; } a.push(value()); } }
    if (c === '(') {
      i++; let depth = 1, out = '';
      while (i < s.length) {
        const ch = s[i++];
        if (ch === '\\') {
          const n = s[i++];
          const map = { n: '\n', r: '\r', t: '\t', b: '\b', f: '\f', '(': '(', ')': ')', '\\': '\\' };
          if (map[n] !== undefined) out += map[n];
          else if (/[0-7]/.test(n)) { let o = n; while (o.length < 3 && /[0-7]/.test(s[i])) o += s[i++]; out += String.fromCharCode(parseInt(o, 8) & 255); }
          else if (n === '\r') { if (s[i] === '\n') i++; } else if (n !== '\n') out += n;
        } else if (ch === '(') { depth++; out += ch; } else if (ch === ')') { if (--depth === 0) break; out += ch; } else out += ch;
      }
      return { t: 'str', v: out };
    }
    if (c === '/') { let j = i + 1; while (j < s.length && !/[\s\0/\[\]<>(){}%]/.test(s[j])) j++; const n = s.slice(i + 1, j).replace(/#([0-9a-fA-F]{2})/g, (m, h) => String.fromCharCode(parseInt(h, 16))); i = j; return { t: 'name', v: n }; }
    let j = i; while (j < s.length && !/[\s\0/\[\]<>(){}%]/.test(s[j])) j++;
    const w = s.slice(i, j); i = j;
    if (/^[+-]?(\d+\.?\d*|\.\d+)$/.test(w)) {
      /* 参照「n g R」。 */
      const save = i; ws(); const m = /^(\d+)\s+R(?![A-Za-z])/.exec(s.slice(i, i + 24));
      if (/^\d+$/.test(w) && m) { i += m[0].length; return { t: 'ref', v: Number(w) }; }
      i = save; return { t: 'num', v: Number(w) };
    }
    return { t: 'op', v: w };
  }
  return { value, ws, pos: () => i, set: (p) => { i = p; }, end: () => i >= s.length };
}

/* 間接の物を、頭から順に読む。 */
function objects(buf) {
  const s = buf.toString('latin1');
  const objs = new Map();
  const head = /(\d+)\s+(\d+)\s+obj\b/g;
  let m;
  while ((m = head.exec(s))) {
    const tk = tokenizer(s, m.index + m[0].length);
    let v;
    try { v = tk.value(); } catch (e) { continue; }
    tk.ws();
    let p = tk.pos(), stream = null;
    if (s.startsWith('stream', p)) {
      p += 6; if (s[p] === '\r') p++; if (s[p] === '\n') p++;
      let len = v && v.t === 'dict' && v.v.Length;
      len = len && len.t === 'num' ? len.v : null;
      const end = len !== null && s.startsWith('endstream', skipWs(s, p + len)) ? p + len : s.indexOf('endstream', p);
      stream = buf.subarray(p, end);
      p = end + 9;
    }
    objs.set(Number(m[1]), { v, stream });
    const e = s.indexOf('endobj', p);
    head.lastIndex = e < 0 ? p : e + 6;
  }
  return { objs, s };
}
const skipWs = (s, p) => { while (p < s.length && /[\s\0]/.test(s[p])) p++; return p; };

function decode(o) {
  if (!o || !o.stream) return Buffer.alloc(0);
  const f = o.v.v.Filter;
  const names = !f ? [] : f.t === 'arr' ? f.v.map((z) => z.v) : [f.v];
  let b = o.stream;
  for (const n of names) { if (n === 'FlateDecode') b = zlib.inflateSync(b); else throw new Error('読めない Filter：' + n); }
  return b;
}

const utf16 = (hex) => { let out = ''; for (let k = 0; k + 4 <= hex.length; k += 4) out += String.fromCharCode(parseInt(hex.slice(k, k + 4), 16)); return out; };
const fromPdfString = (tok) => {
  if (!tok) return '';
  if (tok.t === 'hex') { const h = tok.v; return /^feff/i.test(h) ? utf16(h.slice(4)) : Buffer.from(h, 'hex').toString('latin1'); }
  const v = tok.v;
  if (v.charCodeAt(0) === 0xfe && v.charCodeAt(1) === 0xff) { let out = ''; for (let k = 2; k + 1 < v.length; k += 2) out += String.fromCharCode(v.charCodeAt(k) * 256 + v.charCodeAt(k + 1)); return out; }
  return v;
};

/* ToUnicode の対応。符号の長さ（バイト）と、符号から字への表。 */
function cmap(text) {
  const map = new Map();
  let bytes = 1;
  const cs = /begincodespacerange([\s\S]*?)endcodespacerange/.exec(text);
  if (cs) { const h = /<([0-9a-fA-F]+)>/.exec(cs[1]); if (h) bytes = h[1].length / 2; }
  for (const blk of text.matchAll(/beginbfchar([\s\S]*?)endbfchar/g)) for (const m of blk[1].matchAll(/<([0-9a-fA-F]+)>\s*<([0-9a-fA-F]*)>/g)) map.set(parseInt(m[1], 16), utf16(m[2]));
  for (const blk of text.matchAll(/beginbfrange([\s\S]*?)endbfrange/g)) {
    for (const m of blk[1].matchAll(/<([0-9a-fA-F]+)>\s*<([0-9a-fA-F]+)>\s*(<[0-9a-fA-F]*>|\[[^\]]*\])/g)) {
      const lo = parseInt(m[1], 16), hi = parseInt(m[2], 16);
      if (m[3][0] === '[') { const list = [...m[3].matchAll(/<([0-9a-fA-F]*)>/g)].map((z) => z[1]); for (let c = lo; c <= hi; c++) map.set(c, utf16(list[c - lo] || '')); }
      else { const base = m[3].slice(1, -1); const last = parseInt(base.slice(-4), 16); for (let c = lo; c <= hi; c++) map.set(c, utf16(base.slice(0, -4)) + String.fromCharCode(last + c - lo)); }
    }
  }
  return { bytes, map };
}

function read(buf) {
  const { objs, s } = objects(buf);
  const get = (t) => (t && t.t === 'ref' ? (objs.get(t.v) || {}).v : t);
  const trailer = /trailer\s*<<([\s\S]*?)>>\s*startxref/.exec(s);
  const tt = trailer ? tokenizer('<<' + trailer[1] + '>>').value().v : {};
  const root = get(tt.Root);
  const info = {};
  const iv = get(tt.Info);
  if (iv && iv.t === 'dict') for (const [k, v] of Object.entries(iv.v)) info[k] = fromPdfString(v);
  const fontCache = new Map();
  const fontOf = (ref) => {
    const key = ref && ref.t === 'ref' ? ref.v : null;
    if (key !== null && fontCache.has(key)) return fontCache.get(key);
    const f = get(ref);
    let cm = { bytes: 1, map: new Map() }, name = '';
    if (f && f.t === 'dict') {
      const tu = f.v.ToUnicode;
      if (tu && tu.t === 'ref') cm = cmap(decode(objs.get(tu.v)).toString('latin1'));
      let fd = get(f.v.FontDescriptor);
      if (!fd && f.v.DescendantFonts) { const d = get(get(f.v.DescendantFonts).v[0]); if (d) fd = get(d.v.FontDescriptor); }
      name = fd && fd.v.FontName ? fd.v.FontName.v : (f.v.BaseFont ? f.v.BaseFont.v : '');
      if (f.v.Subtype && f.v.Subtype.v === 'Type0' && !(f.v.ToUnicode)) cm.bytes = 2;
    }
    const r = { cm, name };
    if (key !== null) fontCache.set(key, r);
    return r;
  };
  const fonts = new Set();
  /* 内容の流れを読み、字を集める。Form の XObject は、その場で中へ入る。 */
  const mul = (a, b) => [a[0] * b[0] + a[1] * b[2], a[0] * b[1] + a[1] * b[3], a[2] * b[0] + a[3] * b[2], a[2] * b[1] + a[3] * b[3], a[4] * b[0] + a[5] * b[2] + b[4], a[4] * b[1] + a[5] * b[3] + b[5]];
  function run(content, res, out, box, depth = 0, ctm0 = [1, 0, 0, 1, 0, 0]) {
    const tk = tokenizer(content);
    const ops = [];
    let font = null, ctm = ctm0.slice(), tm = [1, 0, 0, 1, 0, 0], tlm = tm.slice(), lead = 0;
    const stack = [];
    const inside = () => { const m = mul(tm, ctm), x = m[4], y = m[5]; return x >= box[0] - 1 && x <= box[2] + 1 && y >= box[1] - 1 && y <= box[3] + 1; };
    const nextLine = () => { tlm = mul([1, 0, 0, 1, 0, -lead], tlm); tm = tlm.slice(); };
    const marks = [];
    /* ActualText の区切りでは、区切りの中で初めて字を描くときに、その場所で ActualText を一度だけ出し、字形の字は出さない。 */
    const emit = (t) => {
      const a = marks.find((x) => x.actual !== null);
      if (a) { if (!a.done) { a.done = true; if (inside()) out.push(a.actual); } return; }
      if (inside()) out.push(t);
    };
    const show = (tok) => {
      if (!font) return;
      const raw = tok.t === 'hex' ? Buffer.from(tok.v, 'hex') : Buffer.from(tok.v, 'latin1');
      const n = font.cm.bytes;
      let t = '';
      for (let k = 0; k + n <= raw.length; k += n) { const code = n === 1 ? raw[k] : raw.readUInt16BE(k); const u = font.cm.map.get(code); t += u === undefined ? '�' : u; }
      emit(t);
    };
    while (!tk.end()) {
      tk.ws(); if (tk.end()) break;
      const v = tk.value();
      if (v.t !== 'op') { ops.push(v); continue; }
      const op = v.v;
      if (op === 'BI') { const e = content.indexOf('EI', tk.pos()); tk.set(e < 0 ? content.length : e + 2); ops.length = 0; continue; }
      const nv = ops.map((z) => z.v);
      if (op === 'q') stack.push(ctm.slice()); else if (op === 'Q') ctm = stack.pop() || ctm; else if (op === 'cm' && nv.length === 6) ctm = mul(nv, ctm);
      else if (op === 'BT') { tm = [1, 0, 0, 1, 0, 0]; tlm = tm.slice(); } else if (op === 'Tm' && nv.length === 6) { tm = nv.slice(); tlm = tm.slice(); }
      else if (op === 'Td' || op === 'TD') { if (op === 'TD') lead = -nv[1]; tlm = mul([1, 0, 0, 1, nv[0], nv[1]], tlm); tm = tlm.slice(); }
      else if (op === 'TL') lead = nv[0]; else if (op === 'T*' || op === "'" || op === '"') nextLine();
      if (op === 'Tf') { const fr = res && get(res.Font); const ref = fr && fr.v[ops[0] && ops[0].v]; font = ref ? fontOf(ref) : null; if (font && font.name) fonts.add(font.name.replace(/^[A-Z]{6}\+/, '')); }
      else if (op === 'Tj' || op === "'") show(ops[ops.length - 1]);
      else if (op === '"') show(ops[2]);
      else if (op === 'TJ') { const a = ops[ops.length - 1]; if (a && a.t === 'arr') for (const z of a.v) if (z.t === 'str' || z.t === 'hex') show(z); }
      else if (op === 'BDC' || op === 'BMC') {
        let props = op === 'BDC' ? ops[1] : null;
        if (props && props.t === 'name') { const pr = res && get(res.Properties); props = pr ? get(pr.v[props.v]) : null; }
        const at = props && props.t === 'dict' && props.v.ActualText;
        marks.push({ actual: at && !marks.some((x) => x.actual !== null) ? fromPdfString(at) : null, done: false });
      } else if (op === 'EMC') marks.pop();
      else if (op === 'Do' && depth < 8) {
        const xr = res && get(res.XObject); const ref = xr && xr.v[ops[0] && ops[0].v];
        const xo = ref && ref.t === 'ref' ? objs.get(ref.v) : null;
        if (xo && xo.v.v.Subtype && xo.v.v.Subtype.v === 'Form') { const r2 = get(xo.v.v.Resources); const fm = xo.v.v.Matrix ? xo.v.v.Matrix.v.map((z) => z.v) : [1, 0, 0, 1, 0, 0]; run(decode(xo).toString('latin1'), r2 ? r2.v : res, out, box, depth + 1, mul(fm, ctm)); }
      }
      ops.length = 0;
    }
  }
  const pages = [];
  const walk = (node, inherited, inBox) => {
    const n = get(node);
    if (!n || n.t !== 'dict') return;
    const res = n.v.Resources ? get(n.v.Resources).v : inherited;
    const box = n.v.MediaBox ? get(n.v.MediaBox).v.map((z) => z.v) : inBox;
    if (n.v.Type && n.v.Type.v === 'Pages') { for (const k of get(n.v.Kids).v) walk(k, res, box); return; }
    const c = n.v.Contents;
    const parts = !c ? [] : get(c).t === 'arr' ? get(c).v : [c];
    const out = [];
    for (const p of parts) run(decode(objs.get(p.v)).toString('latin1'), res, out, box || [0, 0, 1e9, 1e9]);
    const annots = n.v.Annots ? get(n.v.Annots).v.map((a) => get(a)).filter(Boolean) : [];
    pages.push({ text: out.join(''), annots: annots.length });
  };
  if (root && root.t === 'dict') walk(root.v.Pages, null, null);
  return { pages: pages.map((p) => p.text), annots: pages.reduce((a, p) => a + p.annots, 0), info, fonts: [...fonts].sort(), lang: root && root.v.Lang ? fromPdfString(root.v.Lang) : '', uri: /\/URI\b|\/Launch\b|\/JavaScript\b|\/JS\b|\/EmbeddedFile\b/.test(s) };
}

module.exports = { read, objects, decode, cmap };
if (require.main === module) {
  const r = read(require('fs').readFileSync(process.argv[2]));
  console.log(JSON.stringify({ pages: r.pages.length, info: r.info, fonts: r.fonts, annots: r.annots, uri: r.uri, lang: r.lang }, null, 1));
  r.pages.forEach((p, k) => console.log('--- ' + (k + 1) + '\n' + p));
}
