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
"$A" pob -s smoke3 lua 'local c=build.configTab; local l=c.configSets[c.activeConfigSetId].customModsList; l[1].text="100% more Damage"; l[1].enabled=true; c:BuildModList(); build.buildFlag=true; runCallback("OnFrame"); return true' >/dev/null
"$A" pob -s smoke3 audit | j 'e=[a for a in d["assumptions"] if a["kind"]=="custom_mods"]; assert e and e[0]["effect_when_reset"]["CombinedDPS"]["pct"] < -40, d["custom_mods"]'
"$A" pob -s smoke3 close >/dev/null
"$A" pob -s smoke4 load "$F/poe2/infernalist-fireball-0.5.xml" | j 'assert d["info"]["ascendancy"]=="Infernalist", d'
"$A" pob -s smoke4 close >/dev/null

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
