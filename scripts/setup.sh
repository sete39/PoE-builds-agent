#!/usr/bin/env bash
# One-shot setup: build the engine, fetch Path of Building for both games, run the smoke test.
# Needs: cargo (Rust), git, luajit. Optional: luarocks (only if PoB complains about lua-utf8).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
for bin in cargo git luajit; do
  command -v "$bin" >/dev/null || { echo "missing: $bin" >&2; exit 1; }
done
(cd "$ROOT/engine" && cargo build --release)
BIN="$ROOT/engine/target/release/poe-agent"
games="${*:-poe1 poe2}"
for g in $games; do "$BIN" pob setup --game "$g"; done
POE_AGENT="$BIN" "$ROOT/tests/smoke.sh" || echo "smoke test failed (see above)" >&2
echo
echo "Engine: $BIN"
echo "Put it on PATH (e.g. ln -s \"$BIN\" ~/.local/bin/poe-agent) or set POE_AGENT_BIN."
echo "Then install the skill: scripts/install_skill.sh claude|codex|hermes|<dir>"
