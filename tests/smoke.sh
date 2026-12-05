#!/usr/bin/env bash
# End-to-end smoke test: needs LuaJIT and `poe-agent pob setup` done for the games tested.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
A="${POE_AGENT:-$ROOT/engine/target/debug/poe-agent}"
F="$ROOT/tests/fixtures"
j() { python3 -c "import sys,json; d=json.load(sys.stdin); $1"; }

echo "== poe1 load/audit"
"$A" pob -s smoke1 load "$F/poe1/perforate-zerker-3.13.xml" | j 'assert d["info"]["ascendancy"]=="Berserker", d'
"$A" pob -s smoke1 audit | j 'assert any(a.get("var")=="perforateSpikeOverlap" for a in d["assumptions"]); assert len(d["boss_presets"])>=3'
"$A" pob -s smoke1 validate | j 'assert any("Chaos" in i["message"] for i in d["issues"])'
SAVED=$("$A" pob -s smoke1 save --code); [[ ${#SAVED} -gt 100 ]]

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
