# Scripted review of extracted patch-note changes (run after check.py).
# Usage: python3 -I review.py <work_dir>
# Flags, per part: (1) now/was numbers that don't match the quote's "previously" clause,
# (2) headings that differ from the nearest heading line above the quote, (3) subjects that
# differ from the text before the first colon of the line (skills/supports) or from the
# nearest "… Unique item: X" header (uniques), (4) lines whose quotes cover under 60% of
# the line's characters.
import json, os, re, sys

D = sys.argv[1]
NUM = re.compile(r'\d+(?:[.,]\d+)?')
PARTS = {f[:2]: f for f in sorted(os.listdir(os.path.join(D, 'parts'))) if f[:2].isdigit() and f.endswith('.txt')}


def nums(s):
    return [n.replace(',', '') for n in NUM.findall(s)]


def swap_issue(o):
    s, q = o['short'], o['quote']
    was = [n for g in re.findall(r'\(was ([^)]*)\)', s) for n in nums(g)]
    prev_groups = re.findall(r'[Pp]reviously([^)]*)', q)
    if not was or not prev_groups:
        return None
    prev = {n for g in prev_groups for n in nums(g)}
    rest = nums(re.sub(r'\([Pp]reviously[^)]*\)', '', q))
    if not set(was) <= prev:
        return f'was {was} not in previously-clauses {sorted(prev)}'
    now_s = nums(re.sub(r'\(was [^)]*\)', '', s))
    if now_s and set(now_s) <= prev and not set(now_s) & set(rest):
        return f'now {now_s} found only in previously-clauses'
    return None


def headings(lines, pred):
    out, cur = [], None
    for l in lines:
        if pred(l):
            cur = l.strip()
        out.append(cur)
    return out


report = {}
for k, fn in PARTS.items():
    fx = os.path.join(D, 'out', k + '.fixed.json')
    if not os.path.exists(fx):
        continue
    lines = open(os.path.join(D, 'parts', fn)).read().split('\n')
    objs = json.load(open(fx))
    issues = []
    # heading lines: short, no final period, followed by a blank line
    is_head = lambda l: 0 < len(l.strip()) < 45 and not l.strip().endswith(('.', ':', ')')) and ':' not in l
    heads = headings(lines, is_head)
    uniq_heads = headings(lines, lambda l: re.match(r'^(New|Reworked|Rebalanced) [Uu]nique [Ii]tem: ', l.strip()) is not None)
    cover = {}
    for o in objs:
        ln = o['line']
        line = lines[ln - 1]
        cover.setdefault(ln, set()).update(range(line.find(o['quote']), line.find(o['quote']) + len(o['quote'])))
        w = swap_issue(o)
        if w:
            issues.append(('swap', ln, o['subject'], w, o['short'][:120]))
        h = heads[ln - 1]
        if k in ('04', '06') and h and o['heading'].strip() != h:
            issues.append(('heading', ln, o['subject'], f'heading "{o["heading"]}" vs nearest "{h}"', ''))
        if k in ('06', '07') and ':' in line:
            pre = line.split(':')[0].strip()
            if len(pre) < 60 and pre.lower() != o['subject'].lower() and o['subject'].lower() not in pre.lower() and pre.lower() not in o['subject'].lower():
                issues.append(('subject', ln, o['subject'], f'line starts with "{pre}"', ''))
        if k == '02' and uniq_heads[ln - 1]:
            name = re.sub(r'^.*[Ii]tem: ', '', uniq_heads[ln - 1]).rstrip('.').strip()
            if name.lower() not in o['subject'].lower() and o['subject'].lower() not in name.lower() and o['kind'] != 'new':
                issues.append(('subject', ln, o['subject'], f'nearest unique header "{name}"', ''))
    for ln, idx in cover.items():
        L = len(lines[ln - 1].strip())
        if L > 80 and len(idx) / L < 0.6:
            issues.append(('partial', ln, '', f'quotes cover {len(idx)}/{L} chars', lines[ln - 1][:140]))
    report[k] = issues
    print(f'== {k}: {len(issues)} flags')
    for i in issues:
        print('  ', i)
