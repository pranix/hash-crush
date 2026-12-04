#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-crush-run}"
CRUSH_PKG="${CRUSH_PKG:-crush-pkg}"
CRUSH_TEST_SRC="${CRUSH_TEST_SRC:-$ROOT/../crush-test/src}"

echo "=== 1. Zero-capability audit on src/hash.crush ==="
CAPS_OUT="$("$CRUSH_RUN" caps "$ROOT/src/hash.crush")"
echo "$CAPS_OUT"
if echo "$CAPS_OUT" | grep -qE "needs these grants to run:"; then
    echo "FAIL: hash.crush must require zero host capabilities"
    exit 1
fi
echo "OK: hash.crush requires zero capabilities"

echo ""
echo "=== 2. Running tests/test_hash.crush (powered by crush-test) ==="
"$CRUSH_RUN" run -L "$ROOT/src" -L "$CRUSH_TEST_SRC" --max-steps 50000000 "$ROOT/tests/test_hash.crush" < /dev/null

echo ""
echo "=== 3. crush-pkg check ==="
(cd "$ROOT" && "$CRUSH_PKG" check)

echo ""
echo "ALL HASH-CRUSH CHECKS PASSED."
