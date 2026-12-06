#!/usr/bin/env bash
# One-shot setup: build the engine, fetch Path of Building for both games, run the smoke test.
# Needs: cargo (Rust), git, luajit, and the lua-utf8 module (installed here with luarocks if missing).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
for bin in cargo git luajit; do
  command -v "$bin" >/dev/null || { echo "missing: $bin" >&2; exit 1; }
done
(cd "$ROOT/engine" && cargo build --release)
# PoB's text handling needs lua-utf8 (luarocks package "luautf8") for LuaJIT (Lua 5.1).
if ! luajit -e 'require("lua-utf8")' 2>/dev/null; then
  if command -v luarocks >/dev/null; then
    luarocks --lua-version=5.1 install --local luautf8 && eval "$(luarocks --lua-version=5.1 path)" \
      || echo "warning: luarocks could not install luautf8; install it by hand" >&2
    luajit -e 'require("lua-utf8")' 2>/dev/null \
      || echo "warning: lua-utf8 still not loadable; add 'eval \"\$(luarocks --lua-version=5.1 path)\"' to your shell profile" >&2
  else
    echo "warning: lua-utf8 missing and luarocks not found. Install luarocks, then: luarocks --lua-version=5.1 install --local luautf8" >&2
  fi
fi
BIN="$ROOT/engine/target/release/poe-agent"
games="${*:-poe1 poe2}"
for g in $games; do "$BIN" pob setup --game "$g"; done
POE_AGENT="$BIN" "$ROOT/tests/smoke.sh" || echo "smoke test failed (see above)" >&2
echo
echo "Engine: $BIN"
echo "Put it on PATH (e.g. ln -s \"$BIN\" ~/.local/bin/poe-agent) or set POE_AGENT_BIN."
echo "Then install the skill: scripts/install_skill.sh claude|codex|hermes|<dir>"
