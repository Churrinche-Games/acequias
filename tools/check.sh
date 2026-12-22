#!/usr/bin/env bash
# Everything that must pass before work is done: import, GUT tests, shell tests, lint, format.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

# The lint runs beside the tests.
lint="$(mktemp)"
trap 'rm -f "$lint"' EXIT
{ gdlint src tests && gdformat --check src tests; } > "$lint" 2>&1 &
lint_job=$!

echo "== import and GUT"
tools/gut.sh

echo "== shell tests"
for t in tests/tools/test_*.sh; do
  [ -e "$t" ] || continue
  echo "-- $t"
  bash "$t"
done

echo "== lint"
status=0
wait "$lint_job" || status=$?
cat "$lint"
[ "$status" -eq 0 ]
echo "== all checks passed"
