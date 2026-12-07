# Turn one PoE2 planner guide (maxroll-style JSON, as extracted by hand) into compact
# per-profile specs for convert.lua. One spec per profile: its last passive variant, last
# equipment set and last skill set.
# Usage: python3 -I prep.py <guide.json> <out_dir> <base_items.json> [main_overrides.json]
#   base_items.json: RePoE-style map of base metadata path -> {"name", "item_class"}
#   main_overrides.json: optional {"guide-slug": "Active skill name"} for the main skill
import json, sys, os
bases = json.load(open(sys.argv[3]))
SLOT = {'Weapon':'Weapon 1','Offhand':'Weapon 2','Weapon2':'Weapon 1 Swap','Offhand2':'Weapon 2 Swap',
        'Helm':'Helmet','BodyArmour':'Body Armour','Gloves':'Gloves','Boots':'Boots','Amulet':'Amulet',
        'Ring':'Ring 1','Ring2':'Ring 2','Ring3':'Ring 3','Belt':'Belt','Flask1':'Flask 1','Flask2':'Flask 2',
        'Charm1':'Charm 1','Charm2':'Charm 2','Charm3':'Charm 3'}
src, out = sys.argv[1], sys.argv[2]
g = json.load(open(src))
os.makedirs(out, exist_ok=True)
res = []
OV = json.load(open(sys.argv[4])) if len(sys.argv) > 4 and os.path.exists(sys.argv[4]) else {}
def nid(n): return n['id'] if isinstance(n, dict) else n
def apply(alloc, n):
    if isinstance(n, dict): alloc[n['id']] = max(n.get('set', 0) or 0, alloc.get(n['id'], 0))
    else: alloc.setdefault(n, 0)
for pi, p in enumerate(g.get('profiles') or []):
    var = p['passives']['variants'][-1]
    alloc = {}
    for st in var.get('history') or []:
        if isinstance(st, dict) and ('add' in st or 'remove' in st or not st):
            for n in st.get('remove') or []: alloc.pop(nid(n), None)
            for n in st.get('add') or []: apply(alloc, n)
        else:
            apply(alloc, st)
    eq = p['equipment'][-1]
    items = []
    for slot, it in eq['items'].items():
        b = bases.get(it['base'], {})
        st = it.get('stats') or {}
        items.append({'slot': SLOT.get(slot, slot), 'rarity': it.get('rarity'), 'base': b.get('name') or it['base'],
                      'item_class': b.get('item_class'), 'quality': it.get('quality') or 0,
                      'implicit': st.get('implicit') or {}, 'explicit': st.get('explicit') or {},
                      'enchant': st.get('enchant') or {}, 'rune': st.get('rune') or {},
                      'crafted': st.get('crafted') or {}, 'fractured': st.get('fractured') or {},
                      'desecrated': st.get('desecrated') or {},
                      'mod_ids': list(((it.get('mods') or {}).get('explicit') or {}).keys())})
    sk = p['skills'][-1]
    groups = []
    for grp in sk['skills']:
        gems = [{'id': gm['id'].replace('/Items/Gem/', '/Items/Gems/'), 'name': gm.get('name'),
                 'level': gm.get('level') or 20, 'quality': gm.get('quality') or 0} for gm in grp.get('gems') or []]
        if gems: groups.append(gems)
    spec = {'guide': g['slug'], 'profile': p['name'], 'profile_index': pi, 'ascendancy': p.get('ascendancy'),
            'class': p.get('class'), 'level': p.get('level') or 90, 'version': p.get('version'),
            'variant': var.get('name'), 'equip_set': eq.get('name'), 'skill_set': sk.get('name'),
            'nodes': [[k, v] for k, v in alloc.items()],
            'attributes': {str(k): v for k, v in (var.get('attributes') or {}).items()},
            'jewel_sockets': list((var.get('jewels') or {}).keys()),
            'items': items, 'groups': groups, 'main_skill': OV.get(g['slug'])}
    fn = os.path.join(out, f"{g['slug']}__{pi}.json")
    json.dump(spec, open(fn, 'w'))
    res.append(fn)
print('\n'.join(res))
