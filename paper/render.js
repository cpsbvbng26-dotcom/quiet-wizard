// usage: node render.js <src.html> <out.pdf> <repoDir>
const fs = require('fs'); const { execSync } = require('child_process'); const { chromium } = require('playwright');
const [src, out, repo] = process.argv.slice(2);
const g = (c) => execSync(c, { cwd: repo, env: { ...process.env, TZ: 'Asia/Tokyo' } }).toString().trim();
const head = g('git rev-parse ' + (process.env.SNAPSHOT || 'origin/main'));
const v = {
  SNAPSHOT: head, SNAPSHOT_SHORT: head.slice(0, 7),
  SNAPSHOT_TIME: g("git log -1 " + head + " --date=format-local:'%F %T' --format=%ad"),
  COMMITS: g('git rev-list --count ' + head), MERGES: g('git rev-list --merges --count ' + head),
  DATE: process.env.PAPER_DATE || '（未定）', DOI_PAPER: process.env.DOI_PAPER || '（予約後に記す）',
  DOI_DATASET: process.env.DOI_DATASET || '（予約後に記す）', FIX_COMMIT: process.env.FIX_COMMIT || 'コミットは未定', LINES: process.env.LINES || '?',
};
const days = {}; for (const d of g("git log " + head + " --date=format-local:%F --format=%ad").split('\n')) days[d] = (days[d] || 0) + 1;
let html = fs.readFileSync(src, 'utf8').replace(/\{\{CNT:(\d{4}-\d{2}-\d{2})\}\}/g, (m, d) => String(days[d] || 0)).replace(/\{\{([A-Z_]+)\}\}/g, (m, k) => { if (!(k in v)) throw new Error('unknown ' + k); return v[k]; });
(async () => { const b = await chromium.launch(); const p = await b.newPage();
  await p.setContent(html, { waitUntil: 'load' });
  await p.pdf({ path: out, format: 'A4', printBackground: true, displayHeaderFooter: true, headerTemplate: '<span></span>',
    footerTemplate: '<div style="font-size:8px;width:100%;text-align:center;font-family:serif"><span class="pageNumber"></span> / <span class="totalPages"></span></div>',
    margin: { top: '22mm', bottom: '22mm', left: '20mm', right: '20mm' } });
  await b.close(); console.log(JSON.stringify(v)); })();
