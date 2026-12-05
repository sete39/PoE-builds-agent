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
const games = { poe1: {}, poe2: {} };
for (const g of ['poe1', 'poe2']) {
  games[g] = { view: strip(rd(`view-${g}.json`)), tree: strip(rd(`tree-${g}.json`)), config: rd(`config-${g}.json`) };
}
games.poe1.audit = strip(rd('audit-poe1.json'));
games.poe1.code = fs.readFileSync(D + 'code-poe1.txt', 'utf8').trim();
fs.writeFileSync(OUT + 'static-poe1.html', page({ mode: 'static', generated: '2026-12-05T13:50:00Z', ...games.poe1, findings, changes }));
fs.writeFileSync(OUT + 'static-poe2.html', page({ mode: 'static', generated: '2026-12-05T13:50:00Z', view: games.poe2.view, tree: games.poe2.tree, config: games.poe2.config }));
fs.writeFileSync(OUT + 'raw.html', html);
// live mock
const mock = `
(function(){
  const DATA = ${ser({ poe1: games.poe1, poe2: games.poe2, findings, changes })};
  const sess = { ui1: 'poe1', ui2: 'poe2' };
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
      case '/api/findings': return ok(g === 'poe1' ? clone(DATA.findings) : null);
      case '/api/export': return ok({ code: D.code || 'eNrtCODE', xml: '<PathOfBuilding></PathOfBuilding>' });
      case '/api/changes': { const since = +u.searchParams.get('since') || 0; return ok({ seq, changes: log.filter(c => c.seq > since) }); }
      case '/api/cmd': {
        const b = JSON.parse(opts.body); const v = D.view;
        if (b.cmd === 'fail') return new Response(JSON.stringify({ ok: false, error: 'mock failure' }));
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
console.log('built');
