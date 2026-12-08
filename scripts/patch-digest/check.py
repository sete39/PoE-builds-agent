# Verify subagent JSONL against the part files.
# Usage: python3 -I check.py <work_dir>
# <work_dir>/parts/NN_name.txt are the patch-note parts; <work_dir>/out/NN.jsonl the extractions.
# Writes out/NN.fixed.json (line numbers corrected) and out/NN.report.txt (bad quotes, numbers
# in the short text that are not in the quote, and part lines no change cites).
import json, os, re, sys

D = sys.argv[1]
PARTS = {f[:2]: f for f in sorted(os.listdir(os.path.join(D, 'parts'))) if f[:2].isdigit() and f.endswith('.txt')}
NUM = re.compile(r'\d+(?:\.\d+)?')
summary = {}
for k, fn in PARTS.items():
    out = os.path.join(D, 'out', k + '.jsonl')
    if not os.path.exists(out):
        summary[k] = 'missing'
        continue
    lines = open(os.path.join(D, 'parts', fn)).read().split('\n')
    text = '\n'.join(lines)
    objs, bad_json, bad_quote, bad_line, bad_num = [], 0, [], [], []
    for i, l in enumerate(open(out)):
        l = l.strip()
        if not l:
            continue
        try:
            o = json.loads(l)
        except Exception:
            bad_json += 1
            continue
        objs.append(o)
        q = o.get('quote', '')
        if q not in text:
            bad_quote.append((o.get('line'), q[:90]))
            continue
        ln = o.get('line')
        if not (isinstance(ln, int) and 1 <= ln <= len(lines) and q in lines[ln - 1]):
            hits = [n + 1 for n, s in enumerate(lines) if q in s]
            bad_line.append((ln, hits[:3]))
            if hits:
                o['line'] = hits[0]
        qn = set(NUM.findall(q))
        miss = [n for n in NUM.findall(o.get('short', '')) if n not in qn]
        if miss:
            bad_num.append((o.get('line'), miss, o.get('short', '')[:100]))
    cited = {o['line'] for o in objs if isinstance(o.get('line'), int)}
    uncited = [n + 1 for n, s in enumerate(lines) if len(s.strip()) > 25 and (n + 1) not in cited]
    json.dump(objs, open(os.path.join(D, 'out', k + '.fixed.json'), 'w'))
    summary[k] = dict(objects=len(objs), bad_json=bad_json, bad_quote=len(bad_quote), bad_line=len(bad_line),
                      bad_num=len(bad_num), uncited=len(uncited), total_lines=len(lines))
    with open(os.path.join(D, 'out', k + '.report.txt'), 'w') as f:
        f.write('BAD QUOTES\n' + '\n'.join(map(str, bad_quote)) + '\n\nBAD NUMBERS\n' + '\n'.join(map(str, bad_num)) +
                '\n\nUNCITED LINES\n' + '\n'.join(f'{n}: {lines[n-1][:160]}' for n in uncited))
print(json.dumps(summary, indent=1))
