#!/usr/bin/env bash
# Everything that must pass before work is done: import, GUT tests, shell tests, lint, format.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

echo "== import and GUT"
tools/gut.sh

echo "== shell tests"
for t in tests/tools/test_*.sh; do
  [ -e "$t" ] || continue
  echo "-- $t"
  bash "$t"
done

echo "== lint"
gdlint src tests
gdformat --check src tests
echo "== all checks passed"
