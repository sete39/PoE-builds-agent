const { chromium } = require('playwright');
const path = require('path');
const OUT = path.join(__dirname, 'out') + '/';
const SH = path.join(OUT, 'shots') + '/';
const SHOT = !!process.env.SHOTS;
if (SHOT) require('fs').mkdirSync(SH, { recursive: true });
(async () => {
  const b = await chromium.launch();
  const errs = [];
  const mk = async (pg, w = 1400, hh = 900) => {
    const ctx = await b.newContext({ viewport: { width: w, height: hh }, deviceScaleFactor: 1 });
    const p = await ctx.newPage();
    await p.route(/fonts\.(googleapis|gstatic)\.com/, r => r.abort());
    p.on('console', m => { if (m.type() === 'error' && !/net::|ERR_FAILED/.test(m.text())) errs.push(pg + ' console: ' + m.text()); });
    p.on('pageerror', e => errs.push(pg + ' pageerror: ' + e.message));
    await p.goto('file://' + OUT + pg + '.html');
    await p.waitForFunction(() => document.documentElement.dataset.ready === '1');
    await p.waitForTimeout(200);
    return p;
  };
  const cmds = p => p.evaluate(() => window.__mockCalls.filter(c => /cmd|undo|note|load/.test(c)));
  // LIVE
  let p = await mk('live');
  await p.click('#tab-skills');
  const lvl = p.locator('.grp').nth(2).locator('input[type=number]').first();
  await lvl.fill('22'); await lvl.press('Enter'); await lvl.blur(); await p.waitForTimeout(300);
  await p.click('#tab-config');
  await p.fill('.cfg-bar input[type=search]', 'onslaught'); await p.waitForTimeout(100);
  const vis = await p.evaluate(() => [...document.querySelectorAll('.opt')].filter(e => !e.hidden).length);
  if (!vis) errs.push('config search found nothing');
  await p.locator('.opt:not([hidden]) input[type=checkbox]').first().click(); await p.waitForTimeout(300);
  await p.click('.cfg-bar input[type=checkbox]'); await p.waitForTimeout(50);
  await p.click('#tab-changes');
  await p.fill('.notebox textarea', 'want more ES'); await p.click('.notebox .btn.primary'); await p.waitForTimeout(300);
  await p.click('text=Undo last edit'); await p.waitForTimeout(300);
  await p.click('#tab-export'); await p.waitForTimeout(300);
  await p.click('text=Copy PoB code'); await p.waitForTimeout(100);
  // agent edits from CLI → poll picks it up
  await p.evaluate(() => window.__mockBump()); await p.waitForTimeout(3600);
  const lv = await p.evaluate(() => document.querySelector('.char input[type=number]').value);
  if (lv !== '94') errs.push('poll did not refresh level: ' + lv);
  await p.click('#tab-changes'); await p.waitForTimeout(100);
  const nchg = await p.evaluate(() => document.querySelectorAll('.chg').length);
  if (SHOT) await p.screenshot({ path: SH + 'func-live-changes.png' });
  console.log('live calls:', (await cmds(p)).join('\n  '), '\nchanges listed', nchg);
  // session switch to poe2
  await p.selectOption('#hRight select', 'ui2'); await p.waitForTimeout(800);
  const title = await p.textContent('#hTitle');
  if (title !== 'Deadeye') errs.push('session switch failed: ' + title);
  await p.click('#tab-tree'); await p.waitForTimeout(200);
  if (SHOT) await p.screenshot({ path: SH + 'func-live-poe2-tree.png' });
  // offline
  await p.evaluate(() => { window.fetch = () => Promise.reject(new TypeError('Failed to fetch')); });
  await p.waitForTimeout(3500);
  const ban = await p.evaluate(() => !document.getElementById('banner').hidden && document.getElementById('banner').textContent);
  if (!ban || !/poe-agent ui/.test(ban)) errs.push('no offline banner'); else console.log('offline banner ok');
  if (SHOT) await p.screenshot({ path: SH + 'func-live-offline.png' });
  // tree controls (live, poe1)
  p = await mk('live');
  const wrapBox = await p.evaluate(() => { const r = document.querySelector('.tree-wrap').getBoundingClientRect(); return { x: r.left + r.width / 2, y: r.top + r.height / 2 }; });
  const view0 = await p.evaluate(() => document.querySelector('.tree-wrap canvas').__nodeScreen(47175));
  await p.mouse.move(wrapBox.x, wrapBox.y); await p.mouse.wheel(0, -400); await p.waitForTimeout(100);
  const view1 = await p.evaluate(() => document.querySelector('.tree-wrap canvas').__nodeScreen(47175));
  if (Math.abs(view0.x - view1.x) < 1 && Math.abs(view0.y - view1.y) < 1) errs.push('wheel zoom did nothing');
  let before = (await cmds(p)).length;
  await p.mouse.move(wrapBox.x, wrapBox.y); await p.mouse.down(); await p.mouse.move(wrapBox.x + 60, wrapBox.y + 30, { steps: 5 }); await p.mouse.up(); await p.waitForTimeout(200);
  const view2 = await p.evaluate(() => document.querySelector('.tree-wrap canvas').__nodeScreen(47175));
  if (Math.abs(view2.x - view1.x - 60) > 2) errs.push('drag did not pan ' + (view2.x - view1.x));
  if ((await cmds(p)).length !== before) errs.push('drag caused a cmd');
  for (const t of ['Zoom in', 'Zoom out', 'Whole tree', 'Show ascendancy', 'Fit allocated nodes']) { await p.click(`.zoom button[title="${t}"]`); await p.waitForTimeout(60); }
  await p.fill('.tree-bar input[type=search]', 'life'); await p.waitForTimeout(300);
  const mc = await p.textContent('.tree-bar .muted'); if (!/\d+ match/.test(mc)) errs.push('search count: ' + mc); else console.log('search:', mc);
  await p.press('.tree-bar input[type=search]', 'Enter'); await p.waitForTimeout(100);
  if (SHOT) await p.screenshot({ path: SH + 'func-tree-search.png' });
  await p.click('.zoom button[title="Fit allocated nodes"]'); await p.waitForTimeout(100);
  const allocPos = await p.evaluate(() => document.querySelector('.tree-wrap canvas').__nodeScreen(224));
  await p.mouse.click(allocPos.x, allocPos.y); await p.waitForTimeout(400);
  const last = (await cmds(p)).pop(); if (!/dealloc_nodes/.test(last)) errs.push('click on allocated node did not dealloc: ' + last);
  // scroll + draft preservation
  await p.click('#tab-config'); await p.evaluate(() => { document.getElementById('panel-config').scrollTop = 2000; });
  const st0 = await p.evaluate(() => document.getElementById('panel-config').scrollTop);
  const cb = p.locator('.opt input[type=checkbox]').filter({ visible: true });
  const boxes = await p.evaluate(() => { const pr = document.getElementById('panel-config').getBoundingClientRect(); const els = [...document.querySelectorAll('#panel-config .opt input[type=checkbox]')]; const e = els.find(e => { const r = e.getBoundingClientRect(); return r.top > pr.top + 80 && r.bottom < pr.bottom - 20; }); const r = e.getBoundingClientRect(); return { x: r.left + 5, y: r.top + 5 }; });
  await p.mouse.click(boxes.x, boxes.y); await p.waitForTimeout(400);
  const st1 = await p.evaluate(() => document.getElementById('panel-config').scrollTop);
  if (Math.abs(st1 - st0) > 2) errs.push('config scroll jumped ' + st0 + ' → ' + st1); else console.log('config scroll kept', st1);
  await p.click('#tab-changes'); await p.fill('.notebox textarea', 'typing in progress');
  await p.evaluate(() => window.__mockBump()); await p.waitForTimeout(3600);
  const nt = await p.inputValue('.notebox textarea'); if (nt !== 'typing in progress') errs.push('draft lost: ' + nt); else console.log('draft kept');
  // STATIC
  p = await mk('static-poe1', 700, 900);
  await p.click('#tab-skills');
  const q = p.locator('.grp').nth(0).locator('input[type=number]').nth(1);
  await q.fill('20'); await q.press('Enter'); await q.blur(); await p.waitForTimeout(100);
  await p.click('#tab-config');
  await p.locator('.opt input[type=checkbox]').nth(3).click(); await p.waitForTimeout(100);
  await p.locator('.opt.set .rs').first().click(); await p.waitForTimeout(100);
  await p.click('#tab-items'); await p.click('text=Request unequip'); await p.waitForTimeout(100);
  await p.click('#tab-changes'); await p.fill('.notebox textarea', 'can\'t afford this ring'); await p.click('.notebox .btn.primary');
  await p.click('#tab-export'); await p.waitForTimeout(100);
  const reqs = await p.evaluate(() => [...document.querySelectorAll('.reqs li span')].map(e => e.textContent));
  console.log('static requests:\n  ' + reqs.join('\n  '));
  if (reqs.length < 5) errs.push('expected 5 requests, got ' + reqs.length);
  await p.click('text=Copy requests'); await p.waitForTimeout(200);
  if (SHOT) await p.screenshot({ path: SH + 'func-static-export.png' });
  console.log(errs.length ? 'PROBLEMS:\n  ' + errs.join('\n  ') : 'ALL OK');
  await b.close();
})();
