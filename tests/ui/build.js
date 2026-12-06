// Builds test pages from app.html + JSON fixtures.
const fs = require('fs'), path = require('path');
const HERE = __dirname, DATA = path.join(HERE, 'data') + '/', OUT = path.join(HERE, 'out') + '/';
const APP = path.join(HERE, '..', '..', 'engine', 'ui', 'app.html');
const D = DATA;
const PH = '/*POE_UI_BOOT*/null';
const rd = f => JSON.parse(fs.readFileSync(D + f, 'utf8'));
const strip = o => { if (o && typeof o === 'object' && !Array.isArray(o)) { delete o._game; delete o._session; } return o; };
const ser = o => JSON.stringify(o).replace(/<\//g, '<\\/').replace(/\u2028/g, '\\u2028').replace(/\u2029/g, '\\u2029');
fs.mkdirSync(OUT, { recursive: true });
const html = fs.readFileSync(APP, 'utf8');
const n = html.split(PH).length - 1;
if (n !== 1) { console.error('placeholder count', n); process.exit(1); }
const findings = {
  verdict: 'Solid mapper, not ready for pinnacle bosses <script>alert(1)</script>', confidence: 'medium',
  summary: 'Huge DPS leans on 8 overlapping spikes and max Pride; chaos res is -53% and phys max hit is under 10k.',
  findings: [
    { severity: 'low', title: 'Movement skill could be better', detail: 'Dash is fine.', fix: 'Consider Whirling Blades.' },
    { severity: 'high', title: 'Chaos resistance -53%', detail: 'Chaos max hit 5.4k, a third of your life pool.', fix: 'Craft chaos res on boots/belt or use Amethyst flask.', evidence: 'pob view: ChaosResist -53' },
    { severity: 'medium', title: 'DPS depends on 8 overlapping spikes', detail: 'Realistic overlap on moving bosses is 3-4.', evidence: 'pob audit: perforateSpikeOverlap reset → −87.5% DPS' },
    { severity: 'info', title: 'Good: 76% fire res with 29% over-cap', detail: 'Safe against curses.' }
  ],
  upgrades: [
    { step: 1, change: 'Craft +chaos res on boots', cost: '~1 div', gain: '+30% chaos max hit', slot: 'Boots' },
    { step: 2, change: 'Swap Second Wind for Arcane Surge... no, just Enhanced Duration', cost: '1c', gain: 'QoL' }
  ],
  realistic: { label: 'Pinnacle profile', stats: { CombinedDPS: 4.1e6, TotalEHP: 21000 } }
};
const changes = [
  { seq: 1, ts: '2026-12-05T13:51:02Z', source: 'cli', kind: 'cmd', cmd: 'set_gem', args: {}, summary: 'Perforate: level 20 → 21', delta: { CombinedDPS: [3.4e7, 3.75e7] } },
  { seq: 2, ts: '2026-12-05T13:52:40Z', source: 'ui', kind: 'note', text: 'want more ES <b>pls</b>', summary: 'Note for the agent' }
];
function page(boot, pre) {
  let h = html.replace(PH, () => ser(boot));
  if (pre) h = h.replace('<script>', () => '<script>' + pre + '</script>\n<script>');
  return h;
}
const games = {};
// poe1/poe2: old fixtures; c1: PoE1 3.30 with a cluster jewel and a mastery; w2: PoE2 0.5 with weapon sets
for (const g of ['poe1', 'poe2', 'c1', 'w2']) {
  games[g] = { view: strip(rd(`view-${g}.json`)), tree: strip(rd(`tree-${g}.json`)), config: rd(`config-${g}.json`) };
  for (const k of ['audit', 'validate', 'underbuilt', 'power', 'mastery', 'whatif']) if (fs.existsSync(D + `${k}-${g}.json`)) games[g][k] = strip(rd(`${k}-${g}.json`));
}
games.poe1.code = fs.readFileSync(D + 'code-poe1.txt', 'utf8').trim();
games.w2.itemText = fs.readFileSync(D + 'item-w2.txt', 'utf8');
// Synthetic mods of every kind on one c1 item (the fixtures only have enchant, rune and desecrated lines).
{
  const ring = games.c1.view.items.find(i => i.slot === 'Ring 1');
  const kinds = ['enchant', 'rune', 'scourge', 'crucible', 'implicit', 'synthesised', 'eater', 'exarch', 'crafted-implicit', 'explicit', 'fractured', 'desecrated', 'mutated', 'crafted', 'custom'];
  ring.mods = kinds.map(k => ({ line: 'Mock ' + k + ' line <b>x</b>', kind: k, flags: [k] }));
  ring.mods.push({ line: 'Allocates Mock Notable', kind: 'enchant', anoint: true, crafted: true, flags: ['enchant'] });
  ring.mods.push({ line: 'Inactive variant line', kind: 'explicit', inactive: true });
  ring.mods.push({ line: 'Two-line mod first\nTwo-line mod second', kind: 'explicit' });
  ring.mods.push({ line: 'Unsupported mock line', kind: 'explicit', unsupported: true });
  ring.corrupted = true;
}
fs.writeFileSync(OUT + 'static-poe1.html', page({ mode: 'static', generated: '2026-12-05T13:50:00Z', view: games.poe1.view, tree: games.poe1.tree, config: games.poe1.config, audit: games.poe1.audit, code: games.poe1.code, findings, changes }));
fs.writeFileSync(OUT + 'static-poe2.html', page({ mode: 'static', generated: '2026-12-05T13:50:00Z', view: games.poe2.view, tree: games.poe2.tree, config: games.poe2.config }));
fs.writeFileSync(OUT + 'static-c1.html', page({ mode: 'static', generated: '2026-12-06T10:00:00Z', view: games.c1.view, tree: games.c1.tree, config: games.c1.config, audit: games.c1.audit, validate: games.c1.validate, power: games.c1.power, code: 'eNrtMOCK' }));
fs.writeFileSync(OUT + 'static-w2.html', page({ mode: 'static', generated: '2026-12-06T10:00:00Z', view: games.w2.view, tree: games.w2.tree, config: games.w2.config, validate: games.w2.validate }));
fs.writeFileSync(OUT + 'raw.html', html);
// live mock
const mock = `
(function(){
  const DATA = ${ser({ ...games, findings, changes })};
  const sess = { ui1: 'poe1', ui2: 'poe2', ui3: 'c1', ui4: 'w2' };
  const SET_KEY = { spec: 'tree_specs', item_set: 'item_sets', skill_set: 'skill_sets', config_set: 'config_sets' };
  const err = e => new Response(JSON.stringify({ ok: false, error: e }));
  const delay = ms => new Promise(r => setTimeout(r, ms));
  function mastery(D, node) {
    const n = D.tree.nodes.find(x => x.id === node); if (!n || !n.me) return null;
    const v = D.view, sel = (v.masteries || []).find(m => m.id === node);
    return { id: node, name: n.n, allocated: v.allocated.includes(node), reachable: true, selected: sel ? sel.effect : null,
      effects: n.me.map(e => { const t = (v.masteries || []).find(m => m.effect === e.id && m.id !== node); return { id: e.id, stats: e.sd, selected: sel && sel.effect === e.id || undefined, taken_by: t ? t.id : undefined }; }) };
  }
  function applyCmd(D, b) {
    const v = D.view, a = b.args || {};
    switch (b.cmd) {
      case 'set_mastery': {
        const n = D.tree.nodes.find(x => x.id === +a.node); const e = n && n.me && n.me.find(x => x.id === +a.effect); if (!e) return 'not an effect';
        v.masteries = (v.masteries || []).filter(m => m.id !== n.id).concat([{ id: n.id, name: n.n, effect: e.id, stats: e.sd }]);
        if (!v.allocated.includes(n.id)) { v.allocated.push(n.id); v.points_used++; } break;
      }
      case 'use_set': { const s = v[SET_KEY[a.kind]]; if (!s || !s.list.some(x => x.index === a.index)) return 'bad set'; s.active = a.index; break; }
      case 'new_set': { const s = v[SET_KEY[a.kind]]; const act = s.list.find(x => x.index === s.active); const i = s.list.length + 1;
        s.list.push(Object.assign({}, act, { index: i, id: i, title: a.title || (act.title + ' (Copy)') })); if (a.activate !== false) s.active = i; break; }
      case 'rename_set': { const s = v[SET_KEY[a.kind]]; const x = s.list.find(y => y.index === a.index); if (!x) return 'bad set'; x.title = a.title; break; }
      case 'delete_set': { const s = v[SET_KEY[a.kind]]; if (s.list.length < 2) return 'cannot delete the last set'; s.list.splice(a.index - 1, 1); s.list.forEach((x, i) => { x.index = i + 1; });
        if (s.active >= a.index) s.active = Math.max(1, s.active - 1); break; }
      case 'set_weapon_set': v.weapon_sets.active = a.set; for (const it of v.items) if (it.weapon_set) it.active = it.weapon_set === a.set;
        for (const g of v.skills) if (g.weapon_set) g.slot_enabled = g.weapon_set === a.set; break;
      case 'set_group_slot': { const g = v.skills.find(x => x.index === a.group_index); g.slot = a.slot || undefined; g.weapon_set = /Swap$/.test(a.slot) ? 2 : /^Weapon/.test(a.slot) ? 1 : undefined;
        g.slot_enabled = !g.weapon_set || g.weapon_set === v.weapon_sets.active; break; }
      case 'set_gem': if (a.name) { const g = v.skills.find(x => x.index === a.group_index); const gem = g.gems.find(x => x.index === a.gem_index); gem.name = a.name; } break;
      case 'alloc_nodes': if (a.weapon_set && v.weapon_sets && v.weapon_sets.nodes) for (const n of a.nodes) v.weapon_sets.nodes[String(a.weapon_set)].push(n); break;
    }
    return null;
  }
  let seq = 2; const log = DATA.changes.slice(); window.__mockCalls = [];
  window.__mockBump = function(){ seq++; const v = DATA.poe1.view; v.level = Math.min(100, v.level + 1);
    log.push({ seq, ts: new Date().toISOString(), source: 'cli', kind: 'cmd', cmd: 'set_level', args: {level: v.level}, summary: 'Level → ' + v.level, delta: {} }); };
  const ok = r => new Response(JSON.stringify({ ok: true, result: r }), { headers: { 'Content-Type': 'application/json' } });
  const clone = o => JSON.parse(JSON.stringify(o));
  window.fetch = async function(url, opts){
    opts = opts || {}; const u = new URL(url, 'http://127.0.0.1:1/'); const s = u.searchParams.get('session') || 'default';
    const g = sess[s] || 'poe1'; const D = DATA[g];
    const hdr = (opts.headers || {})['X-Poe-Token'];
    window.__mockCalls.push(u.pathname + u.search + ' ' + (opts.method||'GET') + ' ' + (opts.body||''));
    await new Promise(r => setTimeout(r, 30));
    if (hdr !== 'tok') return new Response(JSON.stringify({ ok: false, error: 'bad token' }));
    switch (u.pathname) {
      case '/api/sessions': return ok([{ name: 'ui1', game: 'poe1', label: 'Perforate Berserker' }, { name: 'ui2', game: 'poe2', label: 'LA Deadeye' }]);
      case '/api/view': return ok(clone(D.view));
      case '/api/tree': return ok(clone(D.tree));
      case '/api/config': return ok(clone(D.config));
      case '/api/audit': await new Promise(r => setTimeout(r, 300)); return ok(D.audit ? clone(D.audit) : { assumptions: [], baseline: {}, boss_presets: [] });
      case '/api/validate': return ok(D.validate ? clone(D.validate) : { issues: [{ severity: 'medium', message: 'Mock issue' }] });
      case '/api/underbuilt': return ok(D.underbuilt ? clone(D.underbuilt) : { empty_slots: ['Helmet'], flags: ['empty gear slots: Helmet'] });
      case '/api/power': {
        if ((opts.method || 'GET') !== 'GET') return err('use GET');
        await delay(600); const r = clone(D.power || { results: [] }); r.metric = u.searchParams.get('metric') || 'both'; return ok(r);
      }
      case '/api/whatif': {
        if (opts.method !== 'POST') return err('use POST');
        await delay(400); const b = JSON.parse(opts.body);
        if (b.kind === 'item' && D.whatif) return ok(Object.assign(clone(D.whatif), b.slot ? { slot: b.slot } : {}));
        return err('mock: no what-if data for ' + b.kind);
      }
      case '/api/mastery': { const m = mastery(D, +u.searchParams.get('node')); return m ? ok(m) : err('not a mastery'); }
      case '/api/findings': return ok(g === 'poe1' ? clone(DATA.findings) : null);
      case '/api/export': return ok({ code: D.code || 'eNrtCODE', xml: '<PathOfBuilding></PathOfBuilding>' });
      case '/api/changes': { const since = +u.searchParams.get('since') || 0; return ok({ seq, changes: log.filter(c => c.seq > since) }); }
      case '/api/cmd': {
        const b = JSON.parse(opts.body); const v = D.view;
        if (b.cmd === 'fail') return new Response(JSON.stringify({ ok: false, error: 'mock failure' }));
        const e = applyCmd(D, b); if (e) return err(e);
        v.build_rev = (v.build_rev || 0) + 1;
        if (b.cmd === 'alloc_nodes') for (const n of b.args.nodes) { if (!v.allocated.includes(n)) v.allocated.push(n); v.points_used++; }
        if (b.cmd === 'dealloc_nodes') { v.allocated = v.allocated.filter(n => !b.args.nodes.includes(n)); v.points_used--; }
        const before = v.stats.CombinedDPS; v.stats.CombinedDPS *= 1.05; v.stats.Life -= 12;
        seq++; log.push({ seq, ts: new Date().toISOString(), source: 'ui', kind: 'cmd', cmd: b.cmd, args: b.args, summary: b.cmd + ' ' + JSON.stringify(b.args), delta: { CombinedDPS: [before, v.stats.CombinedDPS] } });
        return ok({ result: {}, seq, delta: { CombinedDPS: [before, v.stats.CombinedDPS] }, view: clone(v) });
      }
      case '/api/undo': seq++; log.push({ seq, ts: new Date().toISOString(), source: 'ui', kind: 'undo', summary: 'Undo' }); return ok({ seq, view: clone(D.view) });
      case '/api/note': { const b = JSON.parse(opts.body); seq++; log.push({ seq, ts: new Date().toISOString(), source: 'ui', kind: 'note', text: b.text, summary: 'Note' }); return ok({ seq }); }
      case '/api/load': seq++; return ok({ seq, view: clone(D.view) });
    }
    return new Response(JSON.stringify({ ok: false, error: 'not found ' + u.pathname }));
  };
})();`;
fs.writeFileSync(OUT + 'live.html', page({ mode: 'live', session: 'ui1', token: 'tok', sessions: ['ui1', 'ui2'] }, mock));
fs.writeFileSync(OUT + 'live-c1.html', page({ mode: 'live', session: 'ui3', token: 'tok', sessions: ['ui1', 'ui2', 'ui3', 'ui4'] }, mock));
fs.writeFileSync(OUT + 'live-w2.html', page({ mode: 'live', session: 'ui4', token: 'tok', sessions: ['ui1', 'ui2', 'ui3', 'ui4'] }, mock));
console.log('built');
