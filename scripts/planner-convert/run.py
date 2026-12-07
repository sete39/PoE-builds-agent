# Convert and measure every planner guide in a folder of PoE2 guide JSON files.
# Usage: python3 -I run.py <guides_dir> <work_dir> <base_items.json> [main_overrides.json]
# Writes <work_dir>/specs/*.json, <work_dir>/xml/*.xml and <work_dir>/results.jsonl
# (convert report, audit, stats, validate per profile). Re-running skips profiles already done.
import json, glob, subprocess, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
G, C, BASES = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3]
OVR = sys.argv[4] if len(sys.argv) > 4 else ''
S = os.environ.get('POE_AGENT') or os.path.join(HERE, '..', '..', 'skills', 'poe-builds', 'scripts', 'poe-agent')
os.makedirs(C + '/xml', exist_ok=True)
done = set()
outp = C + '/results.jsonl'
if os.path.exists(outp):
    for l in open(outp): done.add(json.loads(l)['spec'])
def run(args, timeout=300):
    r = subprocess.run([S] + args, capture_output=True, text=True, timeout=timeout)
    if r.returncode: raise RuntimeError(r.stderr[-800:] or r.stdout[-800:])
    return json.loads(r.stdout)
for f in sorted(glob.glob(G + '/*.json')):
    g = json.load(open(f))
    if g.get('guide_type') != 'planner' or g.get('game') not in (None, 'poe2'): continue
    specs = subprocess.run(['python3', '-I', HERE + '/prep.py', f, C + '/specs', BASES] + ([OVR] if OVR else []),
                           capture_output=True, text=True).stdout.split()
    for sp in specs:
        sp = os.path.abspath(sp)
        if sp in done: continue
        rec = {'spec': sp}
        try:
            code = ('local f=assert(loadfile("%s/convert.lua")); setfenv(f, getfenv(1)); return f("%s")' % (HERE, sp))
            rec['convert'] = run(['pob', 'lua', '-s', 'conv', code])
            rec['audit'] = run(['pob', 'audit', '-s', 'conv'])
            rec['stats'] = run(['pob', 'stats', '-s', 'conv'])
            rec['validate'] = run(['pob', 'validate', '-s', 'conv'])
            run(['pob', 'save', '-s', 'conv', '--out', C + '/xml/' + os.path.basename(sp).replace('.json', '.xml')])
        except Exception as e:
            rec['error'] = str(e)[-800:]
        with open(outp, 'a') as o: o.write(json.dumps(rec) + '\n')
        print(os.path.basename(sp), 'ERR' if 'error' in rec else 'ok', flush=True)
