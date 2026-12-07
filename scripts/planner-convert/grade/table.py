import os, sys
# Run from the converter's <work_dir>. GUIDES_DIR = the raw guide JSON folder.
import json,collections
B=os.path.join(os.environ['GUIDES_DIR'],'')
guides=collections.OrderedDict()
for l in open('results.jsonl'):
  r=json.loads(l); sp=json.load(open(r['spec']))
  guides.setdefault(sp['guide'],[]).append((sp,r))
rows=[]
for g,lst in guides.items():
  src=json.load(open(B+g+'.json'))
  profs=[]
  for sp,r in lst:
    c=r['convert']; st=r['stats']; a=r['audit']
    bp={p['label']:p for p in a.get('boss_presets',[])}
    pin=bp.get('Pinnacle',{}).get('CombinedDPS')
    ma=c.get('main_active') or {}
    iss=[i['message'] for i in r['validate']['issues'] if i['severity'] in('high','medium')]
    res=[st.get(k+'Resist') for k in ('Fire','Cold','Lightning')]
    profs.append(dict(profile=sp['profile'],asc=c['ascendancy'],main=ma.get('name'),by=c['main_by'],dps=ma.get('dps',0),pin=pin,minion=ma.get('minion'),
      life=st.get('Life'),es=st.get('EnergyShield'),ehp=st.get('TotalEHP'),res=res,
      attr_short=sum(1 for i in iss if ' below requirement' in i),spirit_over=any('Spirit reservation' in i for i in iss),
      dropped=len(c['dropped_nodes']),nodes=c['spec_nodes'],jewels=c['jewel_sockets_in_planner'],dropped_stats=c['dropped_stats'],
      unsup=len(a.get('unsupported_item_lines') or []),unmod=a.get('main_skill_unmodelled'),
      level=sp['level']))
  rows.append(dict(guide=g,url=src['url'],author=(src.get('author') or {}).get('name'),version=','.join(src.get('game_versions') or []),
     metas=src.get('metas'),asc=lst[0][1]['convert']['ascendancy'],profiles=profs))
json.dump(rows,open('table.json','w'),indent=1)
for r in rows:
  print(f"\n{r['guide']} | {r['author']} | {r['asc']} | {r['version']}")
  for p in r['profiles']:
    print(f"   {p['profile'][:16]:16s} {str(p['main'])[:20]:20s} {p['by'][:5]} dps={p['dps']/1e3:7.0f}k pin={(p['pin'] or 0)/1e3:7.0f}k L/ES={p['life']}/{p['es']} ehp={(p['ehp'] or 0)/1e3:.0f}k res={p['res']} attrX={p['attr_short']} drop={p['dropped']}/{p['nodes']} jw={p['jewels']}")
