# Build per-topic knowledge digests from extracted patch-note changes.
#
# Input: a folder of <part>.fixed.json files (lists of change objects with line, heading,
# subject, quote, short, kind, tags), checked by check.py against the patch-note text.
# Output: one Markdown file per topic in <out_dir>.
#
# Usage: python3 -I digest.py <extract_dir> <out_dir> <config.json>
# config.json: {"header": {...yaml fields...}, "files": [{"name": "skills.md", "title": "...",
#   "intro": "...", "parts": ["06"], "group": "heading+subject" | "heading" | "subject",
#   "kinds_as_lists": ["new", "removed"], "exclude_kinds": ["fix"], "only_kinds": [...]}]}
import json, os, re, sys
from collections import OrderedDict

src, out, cfg_path = sys.argv[1], sys.argv[2], sys.argv[3]
cfg = json.load(open(cfg_path))
os.makedirs(out, exist_ok=True)

NUM = re.compile(r'\d+(?:\.\d+)?')


def swapped(o):
    """True when the short's 'was' numbers are not in the quote's 'previously' part."""
    s, q = o['short'], o['quote']
    if '(was ' not in s or 'previously' not in q.lower():
        return False
    was = s[s.index('(was ') + 5:]
    prev = q[q.lower().index('previously'):]
    nums = NUM.findall(was)
    return bool(nums) and not all(n in prev for n in nums)


def strip_subject(o):
    """'Arc: now 2% (was 3%)' under the subject 'Arc' → 'now 2% (was 3%)'."""
    s = o['short']
    pre = o['subject'] + ':'
    return s[len(pre):].strip() if s.lower().startswith(pre.lower()) else s


def header(extra):
    lines = ['---']
    for k, v in {**cfg['header'], **extra}.items():
        if isinstance(v, list):
            lines.append(f'{k}:')
            lines += [f'  - {json.dumps(x)}' for x in v]
        else:
            lines.append(f'{k}: {v if re.fullmatch(r"[a-z0-9-]+", str(v)) else json.dumps(v)}')
    return '\n'.join(lines + ['---', ''])


flagged = []
for f in cfg['files']:
    objs = []
    for p in f['parts']:
        objs += [dict(o, _part=p) for o in json.load(open(os.path.join(src, p + '.fixed.json')))]
    if f.get('only_kinds'):
        objs = [o for o in objs if o['kind'] in f['only_kinds']]
    objs = [o for o in objs if o['kind'] not in f.get('exclude_kinds', [])]
    seen = set()  # the notes sometimes repeat a sentence: keep the first
    objs = [o for o in objs if not ((o['subject'], o['quote']) in seen or seen.add((o['subject'], o['quote'])))]
    for o in objs:
        if swapped(o):
            flagged.append((f['name'], o['short'], o['quote']))
            o['short'] = o['quote']  # fall back to the official wording
    as_lists = set(f.get('kinds_as_lists', []))
    md = [header({'topic': f['title']}), f"# {f['title']}", '', f.get('intro', ''), '']
    listed = OrderedDict()
    groups = OrderedDict()
    for o in objs:
        if o['kind'] in as_lists:
            listed.setdefault(o['kind'], [])
            if o['subject'] not in listed[o['kind']]:
                listed[o['kind']].append(o['subject'])
            if f.get('lists_only_names'):
                continue
        key = {'heading': o['heading'], 'subject': o['subject'],
               'heading+subject': o['heading'] + '\x00' + o['subject']}[f.get('group', 'subject')]
        groups.setdefault(key, []).append(o)
    for kind, names in listed.items():
        md.append(f"**{kind.capitalize()} ({len(names)}):** " + ', '.join(names) + '.')
        md.append('')
    last_heading = None
    for key, os_ in groups.items():
        if f.get('group') == 'heading+subject':
            h, s = key.split('\x00')
            if h != last_heading:
                md += ['', f'## {h}', '']
                last_heading = h
            md.append(f'- **{s}**: ' + '; '.join(dict.fromkeys(strip_subject(o).rstrip('.') for o in os_)))
        elif f.get('group') == 'heading':
            md += [f'## {key}', ''] + [f'- {o["short"]}' for o in os_] + ['']
        else:
            md.append(f'- **{key}**: ' + '; '.join(dict.fromkeys(strip_subject(o).rstrip('.') for o in os_)))
    open(os.path.join(out, f['name']), 'w').write('\n'.join(md).rstrip() + '\n')
    print(f['name'], len(objs), 'changes', os.path.getsize(os.path.join(out, f['name'])), 'bytes', file=sys.stderr)

print(json.dumps({'swapped_fallbacks': flagged}, indent=1))
