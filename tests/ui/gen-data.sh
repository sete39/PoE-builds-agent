#!/usr/bin/env bash
# Regenerate the JSON inputs of the UI tests into tests/ui/data/ using the engine CLI.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
BIN="${POE_AGENT_BIN:-$ROOT/engine/target/release/poe-agent}"
[[ -x "$BIN" ]] || { echo "engine binary not found: $BIN (set POE_AGENT_BIN)" >&2; exit 1; }
DATA="$HERE/data"; F="$ROOT/tests/fixtures"
mkdir -p "$DATA"

# Use a private home (own daemon) so other running daemons are not disturbed.
OWN_HOME=0
if [[ -z "${POE_AGENT_HOME:-}" ]]; then
  DEFAULT_HOME="$("$BIN" paths | python3 -c 'import sys,json; print(json.load(sys.stdin)["home"])')"
  export POE_AGENT_HOME="$(mktemp -d "${TMPDIR:-/tmp}/poe-ui-home.XXXXXX")"
  ln -s "$DEFAULT_HOME/pob" "$POE_AGENT_HOME/pob"
  OWN_HOME=1
fi
cleanup() { "$BIN" daemon stop >/dev/null 2>&1 || true; [[ $OWN_HOME == 1 ]] && rm -rf "$POE_AGENT_HOME"; true; }
trap cleanup EXIT

gen() { # game session fixture [--no-audit]
  local g=$1 s=$2 fx=$3
  "$BIN" pob -s "$s" load "$fx" >/dev/null
  "$BIN" pob -s "$s" view > "$DATA/view-$g.json"
  "$BIN" pob -s "$s" tree-layout > "$DATA/tree-$g.json"
  "$BIN" pob -s "$s" config-options > "$DATA/config-$g.json"
  if [[ "${4:-}" != --no-audit ]]; then "$BIN" pob -s "$s" audit > "$DATA/audit-$g.json"; fi
  if [[ $g == poe1 ]]; then "$BIN" pob -s "$s" save --code > "$DATA/code-$g.txt"; fi
}
gen poe1 ui1 "$F/poe1/perforate-zerker-3.13.xml"
gen poe2 ui2 "$F/poe2/deadeye-skeleton.xml" --no-audit
# Current-tree fixtures: cluster jewel + mastery (poe1, "c1"), weapon sets (poe2, "w2"), plus the
# read-only analysis outputs the mock serves (power, what-if, mastery choices, validate, underbuilt).
gen c1 ui3 "$F/poe1/deadeye-la-cluster-3.30.xml"
gen w2 ui4 "$F/poe2/infernalist-weaponsets-0.5.xml"
for g in c1 w2; do
  s=$([[ $g == c1 ]] && echo ui3 || echo ui4)
  "$BIN" pob -s "$s" validate > "$DATA/validate-$g.json"
  "$BIN" pob -s "$s" underbuilt > "$DATA/underbuilt-$g.json"
  "$BIN" pob -s "$s" power --metric both --top 15 > "$DATA/power-$g.json"
done
"$BIN" pob -s ui3 mastery 50757 > "$DATA/mastery-c1.json"
"$BIN" pob -s ui4 what-if item "$F/poe2/items/ws2-wand.txt" --slot "Weapon 1" > "$DATA/whatif-w2.json"
cp "$F/poe2/items/ws2-wand.txt" "$DATA/item-w2.txt"
echo "data written to $DATA" >&2
