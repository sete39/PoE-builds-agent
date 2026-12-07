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
"$A" pob -s smoke1 ascendancy Berserker | j 'assert d["tree_version"]=="3_13" and d["notable_count"]>=6, d'
"$A" pob gem "Spectral Throw" --game poe1 | j 'assert any("spectral_throw_forget_hit_list_time_override" in h for s in d["effects"][0]["stat_sets"] for h in (s.get("hidden_unmodelled") or [])), d["effects"][0]["stat_sets"]'
"$A" pob gem "Spark" --game poe2 | j 'assert any("same target" in l.replace(chr(10)," ") for s in d["effects"][0]["stat_sets"] for l in (s.get("unmodelled") or [])), d["effects"][0]["stat_sets"]'
"$A" pob new --game poe2 -s smoke_tw >/dev/null
printf 'Twister 20/0\n' | "$A" pob -s smoke_tw add-skill - --main >/dev/null
"$A" pob -s smoke_tw audit | j 'o=d["main_skill_options_at_default"]; assert any(x["var"]=="twisterCold" and "dps_if_on" in x for x in o["options"]), o'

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
# Inflate/Deflate are real (timeless jewel lookup tables need them).
"$A" pob -s smoke3 lua 'local s=string.rep("timeless ",9999); return {Inflate(Deflate(s))==s, Inflate(Deflate(s,true))==s}' | j 'assert d==[True,True], d'
"$A" pob -s smoke3 ext-ping | j 'assert "core" in d["extensions"] and "whatif" in d["extensions"]'
"$A" pob -s smoke3 lua 'local c=build.configTab; local l=c.configSets[c.activeConfigSetId].customModsList; l[1].text="100% more Damage"; l[1].enabled=true; c:BuildModList(); build.buildFlag=true; runCallback("OnFrame"); return true' >/dev/null
"$A" pob -s smoke3 audit | j 'e=[a for a in d["assumptions"] if a["kind"]=="custom_mods"]; assert e and e[0]["effect_when_reset"]["CombinedDPS"]["pct"] < -40, d["custom_mods"]'
"$A" pob -s smoke3 ext-ping | j 'assert "data" in d["extensions"]'
# Ranked supports-for is read-only: the saved build and its freshly recalculated stats must not change.
RECALC='build.buildFlag=true runCallback("OnFrame") runCallback("OnFrame") return 1'
same_build() {  # session, then the command to run in between
  local s=$1; shift
  "$A" pob -s "$s" lua "$RECALC" >/dev/null
  local b1 s1; b1=$("$A" pob -s "$s" save); s1=$("$A" pob -s "$s" stats)
  "$@"
  "$A" pob -s "$s" lua "$RECALC" >/dev/null
  [[ "$b1" == "$("$A" pob -s "$s" save)" && "$s1" == "$("$A" pob -s "$s" stats)" ]] || { echo "read-only command changed the build in $s"; exit 1; }
}
rank_la() { "$A" pob -s smoke3 supports-for "Lightning Arrow" --top 5 | j 'assert d["ranked_by"]=="CombinedDPS" and len(d["supports"])==5 and d["base_dps"]>0 and d["supports"][0]["dps"]>=d["supports"][-1]["dps"], d'; }
same_build smoke3 rank_la
# Quality checks (ext/quality.lua): broken CwDT setups, mana sustain, under-built gear, gem swap.
printf 'Cast when Damage Taken 1/0 1\nVulnerability 20/0 1\nEnduring Cry 20/0 1\n' | "$A" pob -s smoke3 add-skill - >/dev/null
"$A" pob -s smoke3 validate | j 'm=" ".join(i["message"] for i in d["issues"]); assert "only triggers gems requiring level 38" in m and "Enduring Cry can\x27t be triggered" in m and "mana/s" in m and "Fireball" not in m, m'
"$A" pob -s smoke3 underbuilt | j 'assert d["flasks"]==0 and "no flasks equipped" in d["flags"] and d["weapon"]["total_dps"]>0 and d["main_skill_is_attack"], d'
"$A" pob -s smoke3 set-gem --group 4 --gem 3 --name "Arcane Surge Support" | j 'assert d["gem"]["name"]=="Arcane Surge", d'
! "$A" pob -s smoke3 set-gem --group 4 --gem 3 --name "Not A Gem" >/dev/null 2>&1 || { echo "bad gem name accepted"; exit 1; }
"$A" pob -s smoke3 changes | j 'assert d["changes"][-1]["summary"].endswith("swapped for Arcane Surge"), d["changes"][-1]'
printf 'Rarity: MAGIC\nDivine Life Flask\n' | "$A" pob -s smoke3 add-item - --slot "Flask 1" >/dev/null
"$A" pob -s smoke3 flask --slot "Flask 1" | j 'assert d["active"] and d["_summary"].startswith("Activated"), d'
"$A" pob -s smoke3 underbuilt | j 'assert d["flasks_active"]==1, d'
"$A" pob -s smoke3 level 68 >/dev/null
"$A" pob -s smoke3 validate | j 'm=" ".join(i["message"] for i in d["issues"]); assert "a level 68 character has" in m and "above what a level 68 character can use" in m, m'
"$A" pob -s smoke3 level 92 >/dev/null

echo "== what-if / node power / trade-query (read-only; --verify re-applies for real in a scratch session)"
TOP=$("$A" pob -s smoke3 power --top 3 --verify 1 | j 'r=d["results"]; v=d["verification"]["results"][0]
assert len(r)==3 and d["build_unchanged"] and r[0]["gain_per_point"]>=r[1]["gain_per_point"], d
assert v["match"] and v["restored_after_dealloc"], v
print(r[0]["id"])')
"$A" pob -s smoke3 what-if alloc "$TOP" --verify | j 'assert d["verification"]["match"] and d["build_unchanged"] and d["restored"]["xml_identical"] and d["delta"], d'
printf 'Rarity: RARE\nWhat If Loop\nAmethyst Ring\nImplicits: 1\n+20%% to Chaos Resistance\n+90 to maximum Life\n' | "$A" pob -s smoke3 what-if item - --slot "Ring 1" --verify | j 'assert d["verification"]["match"] and d["build_unchanged"] and d["slot"]=="Ring 1", d'
# An item without a Quality line: what-if must normalise quality like add-item does.
"$A" pob -s smoke3 view | j 'print(next(i["raw"] for i in d["items"] if i["slot"]=="Weapon 1"))' | grep -v '^Quality' | "$A" pob -s smoke3 what-if item - --slot "Weapon 1" --verify | j 'assert d["verification"]["match"], d["verification"]'
"$A" pob -s smoke3 what-if config enemyIsBoss=None | j 'assert d["delta"]["CombinedDPS"]["change"]>0 and d["restored"]["xml_identical"], d'
"$A" pob -s smoke3 trade-query --slot Helmet --league Standard --max-price 5 | j 'assert d["url"].startswith("https://www.pathofexile.com/trade/search/Standard/") and d["url_weight_filters"]>0 and d["build_unchanged"], d'
"$A" pob -s smoke3 close >/dev/null
"$A" pob -s smoke4 load "$F/poe2/infernalist-fireball-0.5.xml" | j 'assert d["info"]["ascendancy"]=="Infernalist", d'
# Flame Wall is not in the main group: ranking switches the main skill temporarily.
rank_fw() { "$A" pob -s smoke4 supports-for "Flame Wall" --top 3 | j 'assert d["socket_group"]["index"]==2 and d["base_dps"]>0 and len(d["supports"])==3, d'; }
same_build smoke4 rank_fw
"$A" pob -s smoke4 ascendancy Infernalist | j 'assert d["tree_version"]=="0_5" and d["_game"]=="poe2"'
TOP2=$("$A" pob -s smoke4 power --top 3 | j 'assert len(d["results"])==3 and d["build_unchanged"], d; print(d["results"][0]["id"])')
"$A" pob -s smoke4 what-if alloc "$TOP2" --verify | j 'assert d["verification"]["match"] and d["build_unchanged"], d'
"$A" pob -s smoke4 trade-query --slot Helmet --league Standard | j 'assert d["url"].startswith("https://www.pathofexile.com/trade2/search/poe2/Standard?q=") and d["url_weight_filters"]>0, d'
"$A" pob -s smoke4 close >/dev/null

echo "== game data (no build needed)"
"$A" pob gem "Fireball" --game poe1 --quality 20 --levels 1,20,21 | j 'assert d["colour"]=="blue" and d["requirements"]["level"]==70 and any("Fire Damage" in l for l in d["effects"][0]["stat_sets"][0]["lines"]) and [r["level"] for r in d["levels"]]==[1,20,21] and any(v["kind"]=="transfigured" for v in d["variants"]) and d["tooltip"], d'
"$A" pob gem "Fireball" --game poe2 | j 'assert len(d["effects"][0]["stat_sets"])>=2 and d["effects"][0]["at_level"]["cost"][0]["resource"]=="Mana", d'
"$A" pob gem "Added Fire Damage" --game poe1 | j 'assert d["support"] and d["effects"][0]["at_level"]["cost_and_reservation_multiplier_pct"]>100'
"$A" pob supports-for "Fireball" --game poe1 | j 'n=[s["name"] for s in d["supports"]]; assert "Spell Echo" in n and "Multistrike" not in n, n'
"$A" pob supports-for "Fireball" --game poe2 | j 'assert d["count"]>50 and d["note"]'
"$A" pob unique "Cherrubim's Maleficence" --game poe1 | j 'm=d["matches"][0]; assert [v["name"] for v in m["variants"]]==["Pre 2.0.0","Pre 2.6.0","Current"] and m["legacy"]["has_legacy_variants"] and any(l.get("legacy_only") for l in m["lines"]) and any(l.get("ranges") for l in m["lines"]), m'
"$A" pob unique "Femurs of the Saints" --game poe1 | j 'm=d["matches"][0]; assert m["versions"][-1]["name"]=="Current" and len(m["variants"])==7'
"$A" pob unique "Headhunter" --game poe1 | j 'assert d["matches"][0]["league"]=="Nemesis"'
"$A" pob unique "The Vertex" --game poe1 | j 'assert d["matches"][0]["source"].startswith("Drops from Atziri"), d["matches"][0].get("source")'
"$A" pob unique "Berek's Grip" --game poe2 | j 'assert d["matches"][0]["league"]=="Runes of Aldur" and d["matches"][0]["base"]'
"$A" pob mods --base "Vaal Regalia" --ilvl 86 --game poe1 --influence shaper --craft | j 'f=d["families"]; assert d["influences"]==["Shaper"] and any(x.get("influence") for x in f) and any(x["group"]=="IncreasedLife" for x in f) and d["crafts"] and d["essences"], d.keys()'
"$A" pob mods --base "Vaal Regalia" --ilvl 50 --type suffix --game poe1 | j 'assert all(x["type"]=="Suffix" and all(t["level"]<=50 for t in x["tiers"]) for x in d["families"])'
"$A" pob mods --base "Vile Robe" --game poe2 --craft | j 'assert any(x["group"]=="IncreasedLife" for x in d["families"]) and d["essences"] and any("spawn weights" in n for n in d["notes"])'
"$A" pob ascendancy "Necromancer" --game poe1 | j 'assert d["class"]=="Witch" and d["notable_count"]>=8 and all(n["stats"] for n in d["notables"])'
"$A" pob ascendancy "Infernalist" --game poe2 | j 'assert d["class"]=="Witch" and any(n["name"]=="Pyromantic Pact" for n in d["notables"])'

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

echo "== build UI: read-only HTTP routes are not logged"
"$A" ui -s st2 --no-open >/dev/null
python3 - "$("$A" paths | j 'print(d["home"])')/daemon.json" <<'PY'
import json, sys, urllib.request, urllib.error
info = json.load(open(sys.argv[1])); base = f"http://127.0.0.1:{info['port']}/api/"
op = urllib.request.build_opener(urllib.request.ProxyHandler({}))
def req(path, body=None, token=info["token"]):
    r = urllib.request.Request(base + path + "&session=st2", None if body is None else json.dumps(body).encode(), {"X-Poe-Token": token}, method="GET" if body is None else "POST")
    try: return json.load(op.open(r, timeout=120))
    except urllib.error.HTTPError as e: return {"status": e.code, **json.load(e)}
seq = req("changes?")["result"]["seq"]
w = req("whatif?", {"kind": "config", "values": {"enemyIsBoss": "Pinnacle"}}); assert w["ok"] and w["result"]["build_unchanged"], w
assert req("underbuilt?")["ok"] and req("whatif?", {"kind": "lua", "code": "x"})["ok"] is False
assert req("power?", token="bad")["status"] == 403 and req("whatif?")["status"] == 405
assert req("changes?")["result"]["seq"] == seq
PY

echo "== state: daemon restart restores masteries, clusters, sets, weapon sets"
REV=$("$A" pob -s st1 view | j 'print(d["build_rev"])')
"$A" daemon stop >/dev/null
"$A" pob -s st1 view | j "$CHECK; assert d['build_rev'] > $REV, d['build_rev']"
"$A" pob -s st2 view | j "$CHECK2"
"$A" pob -s st1 close >/dev/null; "$A" pob -s st2 close >/dev/null

echo "== level-plan / dps-breakdown (read-only; --verify re-applies for real in a scratch session)"
"$A" pob -s lp1 load "$F/poe1/deadeye-la-cluster-3.30.xml" >/dev/null
LPSEQ=$("$A" pob -s lp1 changes | j 'print(d["seq"])')
plan_poe1() { "$A" pob -s lp1 level-plan --verify 3 | j 'assert d["heuristic"] and d["note"] and d["build_unchanged"] and all(d["restored"].values()) and d["final_stage_matches_build"], d.get("error", d.keys())
st=d["stages"]; lv=[s["level"] for s in st]; assert lv==sorted(lv) and lv[-1]==d["build_level"]==92 and 33 in lv and 12 in lv, lv
assert next(s for s in st if s["level"]==33)["ascendancy_points_used"]==2 and next(s for s in st if s["level"]==32)["ascendancy_points_used"]==0
added=[n["id"] for s in st for n in s["nodes_added"]]; assert len(added)==len(set(added)) and set(added)==set(d["allocation_order"])|set(d["ascendancy_order"]), "stages must partition the plan"
assert 50757 in d["allocation_order"] and 65898 in d["allocation_order"] and not d["unreachable"]
assert all(s["points_used"]<=s["points_available"] for s in st) and d["verification"]["all_match"], d["verification"]'; }
same_build lp1 plan_poe1
gems_poe1() { "$A" pob -s lp1 level-plan --levels 10,40 --gems-at-level --verify 2 | j 'assert [s["level"] for s in d["stages"]]==[10,40,92] and d["verification"]["all_match"], d.get("verification")
g=next(x for x in d["gems"] if x["name"]=="Lightning Arrow"); assert g["first_socketable_at"]==12 and g["capped_at_stages"][0]=={"level":10,"gem_level":20,"available":False}, g'; }
same_build lp1 gems_poe1
"$A" pob -s lp1 changes --since "$LPSEQ" | j 'assert d["changes"]==[], d["changes"]'
"$A" pob -s lp1 set-group --group 1 --full-dps true >/dev/null; "$A" pob -s lp1 set-group --group 2 --full-dps true >/dev/null
dps_poe1() { "$A" pob -s lp1 dps-breakdown | j 'c=d["current"]; n=[s["name"] for s in c["skill_dps"]]
assert d["full_dps_used"] and d["build_unchanged"] and "Lightning Arrow (Mirage)" in n and "Tornado Shot" in n, n
assert abs(c["full_dps_check"]["unexplained"])<1e-6*c["full_dps"] and abs(sum(s["share_of_full_dps"] for s in c["skill_dps"])-1)<1e-3
assert c["main_skill"]["MirageDPS"]>0 and abs(c["main_skill_parts"]["unexplained"])<1e-6*c["main_skill"]["CombinedDPS"] and d.get("weapon_sets") is None, c["main_skill_parts"]'; }
same_build lp1 dps_poe1
plan_full_poe1() { "$A" pob -s lp1 level-plan --levels 40 --verify 2 | j 'assert d["dps_stat"]=="FullDPS" and "FullDPS" in d["stages"][0]["stats"] and d["final_stage_matches_build"] and d["verification"]["all_match"], d.get("verification")'; }
same_build lp1 plan_full_poe1
"$A" pob -s lp1 close >/dev/null
"$A" pob -s lp2 load "$F/poe2/infernalist-weaponsets-0.5.xml" >/dev/null
plan_poe2() { "$A" pob -s lp2 level-plan --verify 3 | j 'st=d["stages"]; assert d["build_unchanged"] and d["final_stage_matches_build"] and d["verification"]["all_match"], d.get("verification")
assert all(s["ascendancy_points_used"]==0 for s in st[:-1]) and st[-1]["ascendancy_points_used"]==d["target_ascendancy_nodes"]>0 and "PoB-PoE2" in d["ascendancy_timing"]
ws={n["id"]:n.get("weapon_set") for s in st for n in s["nodes_added"]}; assert ws[60230]==1 and ws[26682]==2, ws'; }
same_build lp2 plan_poe2
"$A" pob -s lp2 group-slot 1 "Weapon 1 Swap" >/dev/null
for g in 1 2 3; do "$A" pob -s lp2 set-group --group $g --full-dps true >/dev/null; done
dps_poe2() { "$A" pob -s lp2 dps-breakdown --verify | j 'w=d["weapon_sets"]; assert d["build_unchanged"] and d["active_weapon_set"]==1 and len(w)==2 and d["combining_sets"], d.get("error")
assert w[0]["main_skill_on_inactive_set"] and "still calculates" in w[0]["warning"] and not w[1].get("main_skill_on_inactive_set"), w[0].get("warning")
assert w[0]["groups"][0]["weapon_set"]==2 and not w[0]["groups"][0]["slot_enabled"] and w[1]["groups"][0]["slot_enabled"]
assert w[0]["full_dps"]>0 and w[1]["full_dps"]>0 and w[0]["full_dps"]!=w[1]["full_dps"] and d["verification"]["match"], d["verification"]'; }
same_build lp2 dps_poe2
"$A" pob -s lp2 close >/dev/null

echo "== offline"
"$A" summary "$F/poe1/perforate-zerker-3.13.xml" | j 'assert d["className"]=="Marauder"'
CODE=$("$A" code encode "$F/poe2/deadeye-skeleton.xml")
XML=$("$A" code decode "$CODE"); [[ "$XML" == *"<PathOfBuilding2>"* ]]

"$A" pob -s smoke1 close >/dev/null; "$A" pob -s smoke2 close >/dev/null
echo "OK"
