const { chromium } = require('playwright');
const path = require('path');
const OUT = path.join(__dirname, 'out') + '/';
const SH = path.join(OUT, 'shots') + '/';
const SHOT = !!process.env.SHOTS;
const DATA_ITEM = require('fs').readFileSync(path.join(__dirname, 'data', 'item-w2.txt'), 'utf8');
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
  // ===== New features: masteries, cluster jewels, sets, weapon sets, gem swap, power, what-if, checks =====
  const check = (cond, msg) => { if (!cond) errs.push(msg); };
  const lastCmd = async p => { const c = (await cmds(p)).filter(x => x.includes('/api/cmd')); return c.length ? JSON.parse(c[c.length - 1].replace(/^[^{]*/, '')) : null; };
  const focusClick = async (p, id) => {
    await p.evaluate(id => document.querySelector('.tree-wrap canvas').__focus(id), id); await p.waitForTimeout(80);
    const pos = await p.evaluate(id => document.querySelector('.tree-wrap canvas').__nodeScreen(id), id);
    if (!pos) { errs.push('node ' + id + ' not in the drawn tree'); return false; }
    await p.mouse.click(pos.x, pos.y); await p.waitForTimeout(350); return true;
  };
  p = await mk('live-c1');
  // Reality first: validate + underbuilt are fetched; later edits make them stale
  await p.click('#tab-reality'); await p.waitForTimeout(900);
  check(await p.locator('[data-check=validate] .find').count() >= 2, 'validate issues not shown');
  check(await p.locator('[data-check=underbuilt]').count() === 1, 'underbuilt flags not shown');
  check(await p.locator('.tag.stale').count() === 0, 'fresh checks marked stale');
  await p.click('#tab-tree'); await p.waitForTimeout(200);
  // mastery: change the allocated Evasion Mastery's effect
  await focusClick(p, 50757);
  check(await p.locator('.mpick').isVisible(), 'mastery picker did not open');
  await p.waitForTimeout(150);
  const effs = p.locator('.mpick .eff');
  check(await effs.count() === 6, 'mastery effects: ' + await effs.count());
  check(await p.locator('.mpick .eff.sel').count() === 1 && await p.locator('.mpick .eff.sel').isDisabled(), 'current mastery effect not marked');
  if (SHOT) await p.screenshot({ path: SH + 'func-mastery.png' });
  await p.locator('.mpick .eff:not(.sel)').first().click(); await p.waitForTimeout(300);
  let lc = await lastCmd(p);
  check(lc && lc.cmd === 'set_mastery' && lc.args.node === 50757 && lc.args.effect !== 28676, 'set_mastery not sent: ' + JSON.stringify(lc));
  // another Evasion Mastery: the effect chosen on 50757 is taken there
  await focusClick(p, 27371); await p.waitForTimeout(150);
  const taken = await p.locator('.mpick .eff:disabled').count();
  check(taken === 1, 'taken_by effect not disabled on second mastery: ' + taken);
  check(/Taken by/.test(await p.textContent('.mpick')), 'taken_by text missing');
  await p.locator('.mpick .eff:not(:disabled)').first().click(); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'set_mastery' && lc.args.node === 27371, 'unallocated mastery pick: ' + JSON.stringify(lc));
  // cluster jewel: generated notable is drawn, searchable and allocatable by id
  await p.fill('.tree-bar input[type=search]', 'eye to eye'); await p.waitForTimeout(300);
  check(/^1 match/.test(await p.textContent('.tree-bar .muted')), 'cluster node not searchable: ' + await p.textContent('.tree-bar .muted'));
  await p.fill('.tree-bar input[type=search]', ''); await p.waitForTimeout(200);
  await focusClick(p, 65894);
  lc = await lastCmd(p); check(lc && lc.cmd === 'alloc_nodes' && lc.args.nodes[0] === 65894, 'cluster alloc: ' + JSON.stringify(lc));
  if (SHOT) { await p.mouse.move(10, 10); await p.screenshot({ path: SH + 'func-cluster.png' }); }
  // tree spec: new (inline title), rename, switch, delete
  await p.click('.tree-bar [data-set=spec] button[aria-label="New tree spec"]'); await p.waitForTimeout(100);
  await p.fill('.tree-bar [data-set=spec] input', 'Mapping'); await p.click('.tree-bar [data-set=spec] .btn.primary'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'new_set' && lc.args.kind === 'spec' && lc.args.title === 'Mapping', 'new_set: ' + JSON.stringify(lc));
  check(/Mapping/.test(await p.textContent('.tree-bar [data-set=spec] select')), 'new spec not listed');
  await p.click('.tree-bar [data-set=spec] button[aria-label="Rename tree spec"]'); await p.waitForTimeout(100);
  await p.fill('.tree-bar [data-set=spec] input', 'Bossing'); await p.press('.tree-bar [data-set=spec] input', 'Enter'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'rename_set' && lc.args.index === 2 && lc.args.title === 'Bossing', 'rename_set: ' + JSON.stringify(lc));
  await p.selectOption('.tree-bar [data-set=spec] select', '1'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'use_set' && lc.args.index === 1, 'use_set: ' + JSON.stringify(lc));
  await p.selectOption('.tree-bar [data-set=spec] select', '2'); await p.waitForTimeout(300);
  await p.click('.tree-bar [data-set=spec] button[aria-label="Delete tree spec"]'); await p.waitForTimeout(100);
  await p.click('.tree-bar [data-set=spec] .btn.danger'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'delete_set' && lc.args.index === 2, 'delete_set: ' + JSON.stringify(lc));
  check(await p.locator('.tree-bar [data-set=spec] button[aria-label="Delete tree spec"]').isDisabled(), 'last spec deletable');
  // power: run (GET, not logged), highlight, allocate from the list
  const nBefore = (await cmds(p)).filter(x => x.includes('/api/cmd')).length;
  await p.click('.tree-bar button:text("Power")'); await p.click('.power .btn.primary'); await p.waitForTimeout(150);
  check(await p.locator('.power .prog').count() === 1, 'no power progress shown');
  await p.waitForTimeout(900);
  const prow = await p.locator('.power .pr').count(); check(prow >= 10, 'power rows: ' + prow);
  check((await cmds(p)).filter(x => x.includes('/api/cmd')).length === nBefore, 'power sent a cmd');
  check((await p.evaluate(() => window.__mockCalls)).some(c => /^\/api\/power\?metric=both&kind=major&top=15&session=ui3 GET/.test(c)), 'power GET not called');
  await p.locator('.power .pr').first().click(); await p.waitForTimeout(150);
  if (SHOT) await p.screenshot({ path: SH + 'func-power.png' });
  await p.locator('.power .pr .btn').first().click(); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'alloc_nodes', 'power allocate: ' + JSON.stringify(lc));
  check(await p.locator('.power .tag.stale').count() === 1, 'power list not marked stale after an edit');
  // gem swap
  await p.click('#tab-skills'); await p.locator('.grp').first().locator('.swapb').first().click(); await p.waitForTimeout(100);
  await p.keyboard.type('Fireball'); await p.keyboard.press('Enter'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'set_gem' && lc.args.name === 'Fireball' && lc.args.group_index === 1 && lc.args.gem_index === 1, 'gem swap: ' + JSON.stringify(lc));
  check(/Fireball/.test(await p.textContent('.grp')), 'swapped gem not shown');
  // skill set new
  await p.click('#panel-skills [data-set=skill_set] button[aria-label="New skill set"]'); await p.click('#panel-skills [data-set=skill_set] .btn.primary'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'new_set' && lc.args.kind === 'skill_set' && !('title' in lc.args), 'skill set new: ' + JSON.stringify(lc));
  // items: mod kinds, corrupted, item set
  await p.click('#tab-items'); await p.click('.slot:has-text("Ring 1")'); await p.waitForTimeout(100);
  for (const k of ['enchant', 'rune', 'scourge', 'crucible', 'implicit', 'fractured', 'desecrated', 'mutated', 'crafted', 'custom'])
    check(await p.locator('.icard .mod.k-' + k).count() >= 1, 'mod kind not rendered: ' + k);
  check(await p.locator('.icard .flag.corrupt').count() === 1, 'corrupted not shown');
  check(!/Inactive variant/.test(await p.textContent('.icard')), 'inactive line shown');
  check(await p.locator('.icard .mod:has-text("Two-line mod")').count() === 2, 'two-line mod not split');
  check(await p.locator('.icard .mod.unsup').count() === 1, 'unsupported mod not flagged');
  const scol = await p.evaluate(() => [getComputedStyle(document.querySelector('.icard .mod.k-scourge')).color, getComputedStyle(document.querySelector('.icard .mod.k-explicit')).color]);
  check(scol[0] !== scol[1], 'scourge styled like explicit');
  check(await p.locator('.icard .mod b').count() === 0, 'mod text not escaped');
  if (SHOT) await p.screenshot({ path: SH + 'func-mods.png' });
  await p.click('#panel-items [data-set=item_set] button[aria-label="New item set"]'); await p.fill('#panel-items [data-set=item_set] input', 'Swap gear'); await p.click('#panel-items [data-set=item_set] .btn.primary'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'new_set' && lc.args.kind === 'item_set' && lc.args.title === 'Swap gear', 'item set new: ' + JSON.stringify(lc));
  // stale checks after edits
  await p.click('#tab-reality'); await p.waitForTimeout(200);
  check(await p.locator('.tag.stale').count() >= 1, 'checks not marked stale after edits');
  // what-if without engine data for this game: error shown, nothing equipped
  // ----- live-w2: weapon sets, group slot, what-if item
  p = await mk('live-w2');
  check(/Set 1/.test(await p.textContent('.tree-bar .pts')) && /Set 2/.test(await p.textContent('.tree-bar .pts')), 'weapon-set points missing');
  await p.click('.tree-bar .seg button:text("2")'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'set_weapon_set' && lc.args.set === 2, 'set_weapon_set: ' + JSON.stringify(lc));
  check(await p.getAttribute('.tree-bar .seg button:text("2")', 'aria-pressed') === 'true', 'weapon set 2 not shown active');
  await p.selectOption('.tree-bar select[aria-label="Allocate new passives to"]', '2');
  const wsId = await p.evaluate(ids => { const c = document.querySelector('.tree-wrap canvas'); return ids.find(id => c.__nodeScreen(id)); }, (() => { const t = require(path.join(__dirname, 'data', 'tree-w2.json')); const v = require(path.join(__dirname, 'data', 'view-w2.json')); const al = new Set(v.allocated); return t.nodes.filter(n => n.t === 'N' && !n.asc && !al.has(n.id)).map(n => n.id); })());
  await focusClick(p, wsId);
  lc = await lastCmd(p); check(lc && lc.cmd === 'alloc_nodes' && lc.args.weapon_set === 2, 'weapon-set alloc: ' + JSON.stringify(lc));
  if (SHOT) await p.screenshot({ path: SH + 'func-weaponsets-tree.png' });
  await p.click('#tab-items'); await p.waitForTimeout(100);
  check(await p.locator('.slot .tag.ws2').count() === 2, 'weapon set 2 slot tags');
  check(await p.locator('.slot.inact').count() === 2, 'inactive set slots not dimmed (set 1 after switching to 2)');
  const nCmd = (await cmds(p)).filter(x => x.includes('/api/cmd')).length;
  await p.fill('.paste textarea', DATA_ITEM); await p.selectOption('.paste select', 'Weapon 1');
  await p.click('.paste .btn:text("What-if")'); await p.waitForTimeout(150);
  check(await p.locator('.wi .prog').count() === 1, 'what-if progress missing');
  await p.waitForTimeout(700);
  check(await p.locator('.wi table.tbl tr').count() >= 3, 'what-if delta table missing');
  check((await cmds(p)).filter(x => x.includes('/api/cmd')).length === nCmd, 'what-if sent a cmd');
  check((await p.evaluate(() => window.__mockCalls)).some(c => /^\/api\/whatif\?session=ui4 POST \{"kind":"item"/.test(c)), 'what-if POST not called');
  if (SHOT) await p.screenshot({ path: SH + 'func-whatif.png' });
  await p.click('.wi .btn.primary'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'add_item' && lc.args.slot === 'Weapon 1' && /Rarity/.test(lc.args.text), 'what-if equip: ' + JSON.stringify(lc && lc.args.slot));
  await p.click('#tab-skills'); await p.locator('.grp').first().locator('select.slotsel').selectOption('Weapon 1 Swap'); await p.waitForTimeout(300);
  lc = await lastCmd(p); check(lc && lc.cmd === 'set_group_slot' && lc.args.slot === 'Weapon 1 Swap' && lc.args.group_index === 1, 'set_group_slot: ' + JSON.stringify(lc));
  check(await p.locator('.grp').first().locator('.tag.ws2').count() === 1, 'group weapon-set tag missing');
  if (SHOT) await p.screenshot({ path: SH + 'func-weaponsets-skills.png' });
  await p.click('#tab-config'); await p.waitForTimeout(100);
  check(await p.locator('.cfg-bar [data-set=config_set] select').count() === 1, 'config set switcher missing');
  // ----- static c1: engine-only features disabled, requests queued
  p = await mk('static-c1', 700, 900);
  await focusClick(p, 27371); await p.waitForTimeout(100);
  await p.locator('.mpick .eff:not(:disabled)').first().click(); await p.waitForTimeout(100);
  await p.click('.tree-bar button:text("Power")'); await p.waitForTimeout(100);
  check(await p.locator('.power .btn.primary').isDisabled(), 'static power run enabled');
  check(await p.locator('.power .pr').count() >= 10, 'embedded power list not shown in static mode');
  await p.locator('.power .pr .btn').first().click(); await p.waitForTimeout(100);
  await p.click('.tree-bar [data-set=spec] button[aria-label="New tree spec"]'); await p.fill('.tree-bar [data-set=spec] input', 'Leveling'); await p.click('.tree-bar [data-set=spec] .btn.primary'); await p.waitForTimeout(100);
  await p.click('#tab-items'); check(await p.locator('.paste .btn:text("What-if")').isDisabled(), 'static what-if enabled');
  await p.click('#tab-skills'); await p.locator('.grp').first().locator('.swapb').first().click(); await p.waitForTimeout(100); await p.keyboard.type('Ice Shot'); await p.keyboard.press('Enter'); await p.waitForTimeout(100);
  await p.click('#tab-reality'); await p.waitForTimeout(100);
  check(await p.locator('[data-check=validate] .find').count() >= 2, 'static validate not shown');
  await p.click('#tab-export'); await p.waitForTimeout(100);
  const sreq = await p.evaluate(() => [...document.querySelectorAll('.reqs li span')].map(e => e.textContent));
  console.log('static c1 requests:\n  ' + sreq.join('\n  '));
  check(sreq.some(r => /mastery/i.test(r)) && sreq.some(r => /New tree spec "Leveling"/.test(r)) && sreq.some(r => /Swap .* for Ice Shot/.test(r)) && sreq.some(r => /Allocate passive/.test(r)), 'static requests missing');
  check(/"set_mastery"/.test(await p.evaluate(() => document.querySelector('textarea[aria-label="Requested changes as text"]').value)), 'static set_mastery command not in copy text');
  console.log(errs.length ? 'PROBLEMS:\n  ' + errs.join('\n  ') : 'ALL OK');
  await b.close();
  process.exit(errs.length ? 1 : 0);
})();
