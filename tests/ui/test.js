const { chromium } = require('playwright');
const path = require('path');
const OUT = path.join(__dirname, 'out') + '/';
const SHOTS = path.join(OUT, 'shots') + '/';
const SHOT = !!process.env.SHOTS;
const shot = (p, o) => SHOT ? p.screenshot(o) : null;
if (SHOT) require('fs').mkdirSync(SHOTS, { recursive: true });
const pages = (process.env.PAGES || 'static-poe1,static-poe2,static-c1,static-w2,live,live-c1,live-w2,raw').split(',');
const gameOf = pg => /c1/.test(pg) ? 'c1' : /w2/.test(pg) ? 'w2' : /poe2/.test(pg) ? 'poe2' : 'poe1';
const sizes = (process.env.SIZES || '1400x900,700x900,400x800').split(',').map(s => s.split('x').map(Number));
const tabs = (process.env.TABS || 'tree,skills,items,config,reality,changes,export').split(',');
const theme = process.env.THEME || '';
const fs = require('fs'); const D = path.join(__dirname, 'data') + '/';
const TREES = {};
for (const g of ['poe1', 'poe2', 'c1', 'w2']) { const t = JSON.parse(fs.readFileSync(D + 'tree-' + g + '.json')); const v = JSON.parse(fs.readFileSync(D + 'view-' + g + '.json'));
  const al = new Set(v.allocated); TREES[g] = t.nodes.filter(n => (n.t === 'N') && !n.asc && !n.proxy && !al.has(n.id)).map(n => n.id); }
(async () => {
  const browser = await chromium.launch();
  let problems = 0;
  for (const pg of pages) for (const [w, hgt] of sizes) {
    const ctx = await browser.newContext({ viewport: { width: w, height: hgt }, deviceScaleFactor: 1 });
    if (theme) await ctx.addInitScript(t => { try { localStorage.setItem('poeui.theme', t); } catch (e) { } }, theme);
    const page = await ctx.newPage();
    await page.route(/fonts\.(googleapis|gstatic)\.com/, r => r.abort());
    const errs = [];
    page.on('console', m => { if (m.type() === 'error' && !/ERR_FAILED|net::/.test(m.text())) errs.push('console: ' + m.text()); });
    page.on('pageerror', e => errs.push('pageerror: ' + e.message));
    await page.goto('file://' + OUT + pg + '.html');
    await page.waitForFunction(() => document.documentElement.dataset.ready === '1', null, { timeout: 8000 }).catch(() => errs.push('not ready'));
    await page.waitForTimeout(300);
    const tag = `${pg}-${w}${theme ? '-' + theme : ''}`;
    if (pg === 'raw') { await shot(page, { path: SHOTS + tag + '.png' }); }
    else {
      for (const t of tabs) {
        await page.click('#tab-' + t);
        await page.waitForTimeout(t === 'reality' && pg.startsWith('live') ? 700 : t === 'export' && pg.startsWith('live') ? 200 : 120);
        if (t === 'tree' && process.env.CLICK !== '0') {
          // click a node: pick an unallocated notable near the build
          const game = gameOf(pg);
          const T = TREES[game];
          const id = await page.evaluate(ids => { const c = document.querySelector('.tree-wrap canvas'); const r = document.querySelector('.tree-wrap').getBoundingClientRect();
            const cx = (r.left + r.right) / 2, cy = (r.top + r.bottom) / 2; let best = null, bd = 1e18;
            for (const id of ids) { const p = c.__nodeScreen(id); if (!p) continue; const d = (p.x - cx) ** 2 + (p.y - cy) ** 2; if (d < bd) { bd = d; best = id; } } return best; }, T);
          const pos = await page.evaluate(id => { const c = document.querySelector('.tree-wrap canvas'); return c && c.__nodeScreen ? c.__nodeScreen(id) : null; }, id);
          const box = await page.evaluate(() => { const r = document.querySelector('.tree-wrap').getBoundingClientRect(); return { l: r.left, t: r.top, r: r.right, b: r.bottom }; });
          if (pos && pos.x > box.l && pos.x < box.r && pos.y > box.t && pos.y < box.b) {
            await page.mouse.move(pos.x, pos.y); await page.waitForTimeout(80);
            await shot(page, { path: SHOTS + tag + '-tree-hover.png' });
            await page.mouse.click(pos.x, pos.y); await page.waitForTimeout(pg.startsWith('live') ? 400 : 150);
          } else errs.push('node ' + id + ' not on screen ' + JSON.stringify(pos));
        }
        const sw = await page.evaluate(() => [document.documentElement.scrollWidth, window.innerWidth]);
        if (sw[0] > sw[1]) errs.push(`horizontal overflow on ${t}: ${sw[0]} > ${sw[1]}`);
        const po = await page.evaluate(t => { const p = document.getElementById('panel-' + t); const bad = [];
          if (p.scrollWidth > p.clientWidth + 1) bad.push('panel ' + p.scrollWidth + '>' + p.clientWidth);
          const pr = p.getBoundingClientRect();
          for (const e of p.querySelectorAll('.grp,.icard,.cfg-sec,.bars,.verdict,.chg,.reqs,table')) { const r = e.getBoundingClientRect(); if (r.width && e.scrollWidth > e.clientWidth + 1 && getComputedStyle(e).overflowX === 'visible') bad.push(e.className + ' content ' + e.scrollWidth + '>' + e.clientWidth); if (r.right > pr.right + 1) bad.push(e.className + ' sticks out'); }
          return bad.slice(0, 5); }, t);
        if (po.length) errs.push('overflow in ' + t + ': ' + po.join('; '));
        await shot(page, { path: SHOTS + `${tag}-${t}.png` });
      }
      const banner = await page.evaluate(() => { const b = document.getElementById('banner'); return b && !b.hidden ? b.textContent : null; });
      if (banner) errs.push('banner: ' + banner);
      if (pg.startsWith('live')) {
        const calls = await page.evaluate(() => window.__mockCalls.filter(c => c.includes('/api/cmd')));
        if (!calls.length) errs.push('no cmd call made');
      }
      if (pg.startsWith('static')) {
        const n = await page.evaluate(() => document.querySelectorAll('.reqs li').length);
        if (!n) errs.push('no requested change recorded');
      }
    }
    // Known app issue (reported, not fixed): the tree toolbar points text ("Passives x / y · Ascendancy ...") is wider than a 400px viewport.
    console.log(tag, errs.length ? 'PROBLEMS:\n  ' + errs.join('\n  ') : 'ok');
    problems += errs.length;
    await ctx.close();
  }
  await browser.close();
  process.exit(problems ? 1 : 0);
})();
