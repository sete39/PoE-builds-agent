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
"$A" pob -s smoke3 close >/dev/null
"$A" pob -s smoke4 load "$F/poe2/infernalist-fireball-0.5.xml" | j 'assert d["info"]["ascendancy"]=="Infernalist", d'
# Flame Wall is not in the main group: ranking switches the main skill temporarily.
rank_fw() { "$A" pob -s smoke4 supports-for "Flame Wall" --top 3 | j 'assert d["socket_group"]["index"]==2 and d["base_dps"]>0 and len(d["supports"])==3, d'; }
same_build smoke4 rank_fw
"$A" pob -s smoke4 ascendancy Infernalist | j 'assert d["tree_version"]=="0_5" and d["_game"]=="poe2"'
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

echo "== offline"
"$A" summary "$F/poe1/perforate-zerker-3.13.xml" | j 'assert d["className"]=="Marauder"'
CODE=$("$A" code encode "$F/poe2/deadeye-skeleton.xml")
XML=$("$A" code decode "$CODE"); [[ "$XML" == *"<PathOfBuilding2>"* ]]

"$A" pob -s smoke1 close >/dev/null; "$A" pob -s smoke2 close >/dev/null
echo "OK"
