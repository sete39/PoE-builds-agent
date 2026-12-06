#!/usr/bin/env bash
# End-to-end smoke test: needs LuaJIT and `poe-agent pob setup` done for the games tested.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
A="${POE_AGENT:-${POE_AGENT_BIN:-$ROOT/engine/target/release/poe-agent}}"
[[ -x "$A" ]] || A="$ROOT/engine/target/debug/poe-agent"
F="$ROOT/tests/fixtures"
j() { python3 -c "import sys,json; d=json.load(sys.stdin); $1"; }

echo "== poe1 load/audit"
"$A" pob -s smoke1 load "$F/poe1/perforate-zerker-3.13.xml" | j 'assert d["info"]["ascendancy"]=="Berserker", d'
"$A" pob -s smoke1 audit | j 'assert any(a.get("var")=="perforateSpikeOverlap" for a in d["assumptions"]); assert len(d["boss_presets"])>=3'
"$A" pob -s smoke1 validate | j 'assert any("Chaos" in i["message"] for i in d["issues"])'
SAVED=$("$A" pob -s smoke1 save --code); [[ ${#SAVED} -gt 100 ]]

echo "== poe1 change log / findings / static report"
SEQ=$("$A" pob -s smoke1 changes | j 'print(d["seq"])')
"$A" pob -s smoke1 set-gem --group 3 --gem 7 --level 21 >/dev/null
"$A" pob -s smoke1 changes --since "$SEQ" | j 'c=d["changes"]; assert len(c)==1 and c[0]["source"]=="cli" and c[0]["cmd"]=="set_gem" and "Perforate" in c[0]["summary"], d'
echo '{"verdict":"smoke </script>","findings":[]}' | "$A" pob -s smoke1 findings set - >/dev/null
"$A" pob -s smoke1 findings show | j 'assert d["verdict"].startswith("smoke")'
REPORT="$(mktemp -d)/report.html"
"$A" pob -s smoke1 report --out "$REPORT" --no-audit | j 'assert d["findings"] and d["changes"]>=2'
python3 - "$REPORT" <<'EOF'
import json, sys
html = open(sys.argv[1]).read()
# The boot object replaces app.html's placeholder: `const BOOT = /*POE_UI_BOOT*/null;`
marker = "const BOOT = "
boot, _ = json.JSONDecoder().raw_decode(html, html.index(marker) + len(marker))
assert boot["mode"] == "static" and boot["view"]["class"] == "Marauder" and len(boot["tree"]["nodes"]) > 1000, boot.keys()
assert "smoke <\\/script>" in html and boot["code"]
EOF

echo "== current-tree fixtures"
"$A" pob -s smoke3 load "$F/poe1/deadeye-la-3.30.xml" | j 'assert d["info"]["ascendancy"]=="Deadeye", d'
"$A" pob -s smoke3 view | j 'assert d["tree_version"]=="3_30" and len(d["skills"])==3 and not any(g.get("unknown") for s in d["skills"] for g in s["gems"]), d["tree_version"]'
printf 'Rarity: RARE\nTest Loop\nAmethyst Ring\nItem Level: 84\nImplicits: 1\n+20%% to Chaos Resistance\n+50 to maximum Life\n' | "$A" pob -s smoke3 add-item - --slot "Ring 2" | j 'assert d["name"].startswith("Test Loop"), d'
"$A" pob -s smoke3 ext-ping | j 'assert "core" in d["extensions"]'
"$A" pob -s smoke3 close >/dev/null
"$A" pob -s smoke4 load "$F/poe2/infernalist-fireball-0.5.xml" | j 'assert d["info"]["ascendancy"]=="Infernalist", d'
"$A" pob -s smoke4 close >/dev/null

echo "== poe2 new/edit"
"$A" pob -s smoke2 new --game poe2 --class Ranger | j 'assert d["class"]=="Ranger"'
"$A" pob -s smoke2 class --ascendancy Deadeye | j 'assert d["ascendancy"]=="Deadeye"'
"$A" pob -s smoke2 load "$F/poe2/deadeye-skeleton.xml" | j 'assert d["game"]=="poe2"'
"$A" pob -s smoke2 stats --fields Life,Spirit | j 'assert d["Spirit"]>0'

echo "== state: masteries, cluster jewel, sets (poe1)"
TMP="$(mktemp -d)"
num() { "$A" pob -s "$1" stats --fields "$2" | j "print(d['$2'])"; }
"$A" pob -s st1 load "$F/poe1/deadeye-la-3.30.xml" >/dev/null
"$A" pob -s st1 alloc 50757 | j 'assert not d["allocated"] and "28676" in d["failed"][0]["reason"], d'
"$A" pob -s st1 mastery 50757 | j 'assert d["id"]==50757 and any(e["id"]==28676 for e in d["effects"]), d'
EV0=$(num st1 Evasion)
"$A" pob -s st1 alloc 50757 --effect 28676 | j 'assert d["allocated"][0]["effect"]==28676, d'
"$A" pob -s st1 stats --fields Evasion | j "assert d['Evasion'] > $EV0, d"
"$A" pob -s st1 alloc 21984 >/dev/null
"$A" pob -s st1 add-item "$F/poe1/items/large-cluster-bow.txt" --slot "Jewel 21984" >/dev/null
"$A" pob -s st1 view | j 'n={x["n"]:x for x in d["cluster_nodes"]}; assert n["Repeater"]["id"]==65898 and n["Repeater"]["socket"]==21984 and d["cluster_edges"], d["cluster_nodes"]'
DPS0=$(num st1 CombinedDPS)
"$A" pob -s st1 alloc 65898 | j 'assert d["allocated"][0]["name"]=="Repeater", d'
"$A" pob -s st1 stats --fields CombinedDPS | j "assert d['CombinedDPS'] > $DPS0 * 1.05, d"
"$A" pob -s st1 dealloc 65898 | j 'assert d["deallocated"][0]["id"]==65898, d'
"$A" pob -s st1 view | j 'assert 65898 not in d["allocated"]'
"$A" pob -s st1 alloc 65898 >/dev/null
"$A" pob -s st1 spec new --title "Bare" | j 'assert d["active"]==2 and len(d["sets"]["list"])==2, d'
"$A" pob -s st1 dealloc 21984 >/dev/null
"$A" pob -s st1 view | j 'assert not d["cluster_nodes"] and d["tree_specs"]["active"]==2'
"$A" pob -s st1 spec use 1 | j 'assert d["_summary"]=="Tree: Bare → Default", d'
"$A" pob -s st1 item-set new --title "Swap" >/dev/null
"$A" pob -s st1 skill-set new --no-switch >/dev/null
"$A" pob -s st1 config-set new --title "Boss" >/dev/null
"$A" pob -s st1 config-set new --title "Scratch" >/dev/null
"$A" pob -s st1 config-set delete 3 | j 'assert [s["title"] for s in d["sets"]["list"]]==["Default","Boss"] and d["active"]==2, d'
"$A" pob -s st1 skill-set rename 2 "Leveling" >/dev/null
"$A" pob -s st1 changes | j 'assert any(c["cmd"]=="new_set" and "Swap" in c["summary"] for c in d["changes"])'
CHECK='assert d["masteries"][0]["effect"]==28676 and 65898 in d["allocated"]; assert [s["title"] for s in d["tree_specs"]["list"]]==["Default","Bare"] and d["tree_specs"]["active"]==1; assert d["item_sets"]["active"]==2 and d["skill_sets"]["list"][1]["title"]=="Leveling"; assert d["config_sets"]["list"][1]["title"]=="Boss" and d["config_sets"]["active"]==2, d'
"$A" pob -s st1 view | j "$CHECK"
"$A" pob -s st1 save --out "$TMP/st1.xml" >/dev/null
"$A" pob -s st1b load "$TMP/st1.xml" >/dev/null
"$A" pob -s st1b view | j "$CHECK"
"$A" pob -s st1b close >/dev/null

echo "== state: weapon sets, mod kinds, class starts (poe2)"
"$A" pob -s st2 load "$F/poe2/infernalist-weaponsets-0.5.xml" >/dev/null
"$A" pob -s st2 view | j 'w=d["weapon_sets"]; assert w["active"]==1 and w["passives"] and len(w["nodes"]["2"])==3 and w["points_used"]==[1,3], w
m={x["kind"] for i in d["items"] if i["slot"]=="Weapon 2 Swap" for x in i["mods"]}; assert {"rune","desecrated"} <= m, m'
ES1=$(num st2 EnergyShield)
"$A" pob -s st2 alloc 21336 --weapon-set 2 | j 'assert d["weapon_set"]==2 and d["allocated"], d'
"$A" pob -s st2 changes | j 's=d["changes"][-1]["summary"]; assert "to weapon set 2 (+1 points)" in s, s'
"$A" pob -s st2 group-slot 1 "Weapon 1 Swap" | j 'assert d["weapon_set"]==2, d'
"$A" pob -s st2 weapon-set 2 | j 'assert d["active"]==2'
"$A" pob -s st2 stats --fields EnergyShield | j "assert d['EnergyShield'] > $ES1, d"
"$A" pob -s st2 tree-layout | j 'assert any(n.get("cls")==[1,7] for n in d["nodes"]) and all(c.get("start_node") for c in d["classes"])'
"$A" pob -s st2 save --out "$TMP/st2.xml" >/dev/null
CHECK2='w=d["weapon_sets"]; assert w["active"]==2 and 21336 in w["nodes"]["2"] and d["skills"][0]["weapon_set"]==2, w'
"$A" pob -s st2b load "$TMP/st2.xml" >/dev/null
"$A" pob -s st2b view | j "$CHECK2"
"$A" pob -s st2b dealloc 60230 >/dev/null   # weapon set 2 passives only: PoB must still save them
"$A" pob -s st2b view | j 'assert d["weapon_sets"]["points_used"][0]==0'
"$A" pob -s st2b save | grep -q '<WeaponSet2 '
"$A" pob -s st2b close >/dev/null

echo "== state: daemon restart restores masteries, clusters, sets, weapon sets"
REV=$("$A" pob -s st1 view | j 'print(d["build_rev"])')
"$A" daemon stop >/dev/null
"$A" pob -s st1 view | j "$CHECK; assert d['build_rev'] > $REV, d['build_rev']"
"$A" pob -s st2 view | j "$CHECK2"
"$A" pob -s st1 close >/dev/null; "$A" pob -s st2 close >/dev/null

echo "== offline"
"$A" summary "$F/poe1/perforate-zerker-3.13.xml" | j 'assert d["className"]=="Marauder"'
CODE=$("$A" code encode "$F/poe2/deadeye-skeleton.xml")
XML=$("$A" code decode "$CODE"); [[ "$XML" == *"<PathOfBuilding2>"* ]]

"$A" pob -s smoke1 close >/dev/null; "$A" pob -s smoke2 close >/dev/null
echo "OK"
