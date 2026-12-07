import os, sys
# Run from the converter's <work_dir>. GUIDES_DIR = the raw guide JSON folder.
import json
rows=json.load(open('table.json')); top=json.load(open('top_audit.json'))
B=os.path.join(os.environ['GUIDES_DIR'],'')
out=[]
for r in rows:
    t=top[r['guide']]; p=r['profiles'][t['profile_index']]
    src=json.load(open(B+r['guide']+'.json'))
    res=p['res']; capped=all((x or 0)>=75 for x in res); low=min((x or 0) for x in res)
    drop=p['dropped']/max(1,p['nodes'])
    leveling='Leveling' in (r['metas'] or []) and 'Endgame' not in (r['metas'] or [])
    flags=[]
    if leveling: flags.append('leveling-only guide')
    if drop>0.5: flags.append(f"tree broken without jewels ({p['dropped']}/{p['nodes']} nodes dropped)")
    elif drop>0.03: flags.append(f"{p['dropped']}/{p['nodes']} nodes need the missing jewels")
    if not capped: flags.append(f"planner gear leaves resists uncapped (lowest {low}%)")
    if p['attr_short']: flags.append(f"{p['attr_short']} attribute requirement(s) unmet")
    if p['spirit_over']: flags.append('Spirit over-reserved')
    if p['dps']<1000: flags.append('main skill shows no damage in PoB (support/companion/ailment setup)')
    opts=[o for o in t['options'] if o[1] and t['dps_now'] and o[1]>t['dps_now']*1.05]
    if opts: flags.append('PoB skill options at default raise DPS: '+', '.join(f"{o[0]} ×{o[1]/t['dps_now']:.1f}" for o in opts[:4]))
    if leveling or drop>0.5 or p['dps']<1000: v='C'
    elif capped and drop<=0.03 and not p['attr_short'] and not opts: v='A'
    else: v='B'
    out.append(dict(guide=r['guide'],url=r['url'],author=r['author'],asc=p.get('asc') or r['asc'],version=r['version'],profile=p['profile'],main=p['main'],
        dps=p['dps'],life=p['life'],es=p['es'],ehp=p['ehp'],res=res,flags=flags,verdict=v,
        rating=src.get('build_rating'),sw=src.get('strengths_and_weaknesses')))
json.dump(out,open('grades.json','w'),indent=1)
for o in sorted(out,key=lambda o:(o['verdict'],o['guide'])):
    print(o['verdict'],o['guide'][:45],'|',o['profile'][:12],'|',o['main'],f"{o['dps']/1e3:.0f}k",f"L/ES {o['life']}/{o['es']}",f"ehp {o['ehp']/1e3:.0f}k",'|','; '.join(o['flags']))
print(json.dumps(out[0]['rating'])[:300]); print(json.dumps(out[0]['sw'])[:300])
