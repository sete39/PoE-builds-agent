const fs = require('fs');
const html = fs.readFileSync(require('path').join(__dirname, '..', '..', 'engine', 'ui', 'app.html'), 'utf8');
const grab = name => { const i = html.indexOf(name); let j = html.indexOf('\n}\n', i); return html.slice(i, j + 2); };
const src = ['const HEADER_KEYS', 'const FLAG_RE', 'const SHOW_PROPS'].map(k => html.slice(html.indexOf(k), html.indexOf('\n', html.indexOf(k)) + 1)).join('') + grab('function parseItem');
const parseItem = new Function(src + '; return parseItem;')();
for (const g of ['poe1', 'poe2']) {
  const v = JSON.parse(fs.readFileSync(require('path').join(__dirname, 'data', 'view-' + g + '.json')));
  for (const it of v.items) {
    const p = parseItem(it);
    const lines = new Set([...p.impl, ...p.expl].map(m => m.line));
    const lost = (it.mods || []).filter(m => !lines.has(m.line)).map(m => m.line);
    const extra = [...p.impl, ...p.expl].filter(m => !(it.mods || []).some(x => x.line === m.line)).map(m => (m.kind || '?') + ':' + m.line);
    if (!p.parsed || lost.length || extra.some(e => !/^(crafted|fractured|enchant):/.test(e))) console.log(it.slot, p.parsed, 'LOST', lost, 'EXTRA', extra);
  }
}
console.log('done');
