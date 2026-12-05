#!/usr/bin/env bash
# Run the Playwright UI tests. Usage: tests/ui/run.sh [--no-gen]   (SHOTS=1 saves screenshots to tests/ui/out/shots)
set -uo pipefail
cd "$(dirname "$0")"
if [[ "${1:-}" != --no-gen || ! -f data/view-poe1.json ]]; then ./gen-data.sh || exit 1; fi
rc=0
for s in build test func parse; do
  echo "== $s.js"
  node "$s.js" || { echo "FAILED: $s.js" >&2; rc=1; [[ $s == build ]] && break; }
done
[[ $rc == 0 ]] && echo "ALL UI TESTS PASSED" || echo "UI TESTS FAILED" >&2
exit $rc
