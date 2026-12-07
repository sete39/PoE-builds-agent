import os
# Regenerate the planner tables/counts in the repo docs from conv2 results.
import json, re
C=''
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../')
G=json.load(open(C+'grades.json'))
def dropfrac(o):
    m=re.search(r'(\d+)/(\d+) nodes', ' '.join(o['flags']))
    return int(m.group(1))/int(m.group(2)) if m else 0
def grade(o):
    if o['verdict']=='C' or o['guide'] in ('infernal-legion-lich-build-guide','blasphemy-cursebot-lich-endgame-build-guide'): return 'C'
    return 'A' if all((x or 0)>=75 for x in o['res']) and dropfrac(o)<=0.06 else 'B'
def fmt(n): return f"{n/1e6:.2f}M" if n>=1e6 else f"{n/1e3:.0f}k"
rows=[]
for g in 'AB':
    for o in sorted([o for o in G if grade(o)==g], key=lambda o:o['guide']):
        title=o['guide'].replace('-build-guide','').replace('-',' ')
        gaps=[x for x in o['flags'] if 'attribute' not in x]
        if o['main']=='Comet': gaps.append('Comet at its own cast rate (PoB 0.23.1 applies no Cast on Critical rate)')
        rows.append(f"| {g} | [{title}]({o['url']}) | {o['author']} | {o['asc']} | {o['main']} | {o['profile']} | {fmt(o['dps'])} | {o['life']}/{o['es']} | {fmt(o['ehp'])} | {'/'.join(str(x) for x in o['res'])} | {'; '.join(gaps) or '–'} |")
crows=[]
for o in sorted([o for o in G if grade(o)=='C'], key=lambda o:o['guide']):
    if o['guide']=='infernal-legion-lich-build-guide':
        why='the damage comes from Infernal Legion burning minions; no group shows it as damage in PoB'
    elif o['guide']=='blasphemy-cursebot-lich-endgame-build-guide':
        why='a curse/aura support build for a party; its own damage is not the point and PoB shows only a small side effect'
    else:
        why='; '.join(x for x in o['flags'] if 'attribute' not in x)
    crows.append(f"- [{o['guide']}]({o['url']}) ({o['author']}): {why}")
eg=[o for o in G if 'leveling-only guide' not in o['flags']]
n_eg=len(eg); n_res=sum(1 for o in eg if not all((x or 0)>=75 for x in o['res']))
n_attr=sum(1 for o in eg if any('attribute' in f for f in o['flags'])); n_sp=sum(1 for o in eg if any('Spirit' in f for f in o['flags']))
counts=dict(n_eg=n_eg,n_res=n_res,n_attr=n_attr,n_sp=n_sp,A=sum(grade(o)=='A' for o in G),B=sum(grade(o)=='B' for o in G),C=sum(grade(o)=='C' for o in G))
print(counts)
header='| Grade | Guide | Author | Ascendancy | Main skill | Profile | DPS (floor) | Life/ES | EHP | Res F/C/L | Gaps |\n|---|---|---|---|---|---|---|---|---|---|---|\n'
def replace_table(text):
    i=text.index(header)+len(header)
    j=text.index('\n\n',i)
    return text[:i]+'\n'.join(rows)+text[j:]
p=R+'skills/poe-builds/knowledge/poe2/reference-builds.md'
s=open(p).read(); s=replace_table(s)
i=s.index('**Not usable as references (C):**\n')+len('**Not usable as references (C):**\n'); j=s.index('\n\nRaw guide data',i)
s=s[:i]+'\n'.join(crows)+s[j:]
open(p,'w').write(s)
p=R+'docs/research/2026-12-07/README.md'
s=open(p).read(); s=replace_table(s); open(p,'w').write(s)
json.dump(counts,open(C+'counts.json','w'))
