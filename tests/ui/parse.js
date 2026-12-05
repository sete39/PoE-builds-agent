const fs = require('fs');
const html = fs.readFileSync(require('path').join(__dirname, '..', '..', 'engine', 'ui', 'app.html'), 'utf8');
const grab = name => { const i = html.indexOf(name); let j = html.indexOf('\n}\n', i); return html.slice(i, j + 2); };
const src = ['const HEADER_KEYS', 'const FLAG_RE', 'const SHOW_PROPS'].map(k => html.slice(html.indexOf(k), html.indexOf('\n', html.indexOf(k)) + 1)).join('') + grab('function parseItem');
const parseItem = new Function(src + '; return parseItem;')();
let bad = 0;
const norm = t => t.replace(/\s+/g, ' ').trim();
for (const g of ['poe1', 'poe2']) {
  const v = JSON.parse(fs.readFileSync(require('path').join(__dirname, 'data', 'view-' + g + '.json')));
  for (const it of v.items) {
    const p = parseItem(it);
    const lines = new Set([...p.impl, ...p.expl].map(m => m.line));
    // engine mod lines can contain a wrapped newline; compare whitespace-normalised against the joined parsed text
    const joined = norm([...lines].join(' '));
    const lost = (it.mods || []).filter(m => !lines.has(m.line) && !joined.includes(norm(m.line))).map(m => m.line);
    const extra = [...p.impl, ...p.expl].filter(m => !(it.mods || []).some(x => x.line === m.line)).map(m => (m.kind || '?') + ':' + m.line);
    if (!p.parsed || lost.length || extra.some(e => !/^(crafted|fractured|enchant):/.test(e) && !(it.mods || []).some(x => norm(x.line).includes(norm(e.replace(/^[^:]*:/, '')))))) { bad++; console.log(it.slot, p.parsed, 'LOST', lost, 'EXTRA', extra); }
  }
}
console.log(bad ? 'PROBLEMS: ' + bad : 'ALL OK');
process.exit(bad ? 1 : 0);
