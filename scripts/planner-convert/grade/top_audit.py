import os, sys
# Run from the converter's <work_dir>. GUIDES_DIR = the raw guide JSON folder.
import json,subprocess,re
S=os.environ.get('POE_AGENT') or os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../skills/poe-builds/scripts/poe-agent')
rows=json.load(open('table.json'))
out={}
for r in rows:
    profs=r['profiles']
    # endgame-most: last profile whose name is not campaign/leveling-like, else last
    idx=[i for i,p in enumerate(profs) if not re.search(r'campaign|level|act|start|early|crossbow|twister lev|plants', p['profile'], re.I)]
    i=idx[-1] if idx else len(profs)-1
    # prefer the highest-dps profile among endgame candidates
    if idx: i=max(idx,key=lambda k: profs[k]['dps'])
    xml=f"xml/{r['guide']}__{i}.xml"
    subprocess.run([S,'pob','load',xml,'-s','top'],capture_output=True)
    a=json.loads(subprocess.run([S,'pob','audit','-s','top'],capture_output=True,text=True).stdout)
    o=a.get('main_skill_options_at_default') or {}
    out[r['guide']]={'profile_index':i,'profile':profs[i]['profile'],'options':[(x['var'],x.get('dps_if_on') or x.get('dps_if_1'),x.get('from_other_group')) for x in o.get('options',[])],'dps_now':o.get('dps_now'),
      'unmodelled':[g['name'] for g in ((a.get('main_skill_unmodelled') or {}).get('gems') or [])]}
    print(r['guide'], i, profs[i]['profile'], len(out[r['guide']]['options']), flush=True)
json.dump(out,open('top_audit.json','w'),indent=1)
