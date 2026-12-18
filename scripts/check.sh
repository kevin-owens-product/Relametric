#!/usr/bin/env bash
# The checks that must pass before a PR, taken from ci/verify.sh (the ko-ci jobs) and AGENTS.md:
# release metadata, typecheck, unit tests, library build, consumer type test and site build.
# The Stop hook (.claude/hooks/on-stop.sh) runs this in cloud sessions. It uses whatever Node is
# installed (22.16 or later); ko-ci runs it on both Node 22 and Node 24.
#
# Left for ko-ci, to keep this near two minutes:
#   - `npm run test:package` (packs and installs both packages, about 55 s); run it yourself for
#     packaging, docs-in-package, archive or connector package changes;
#   - the browser harnesses (Chromium install plus `npm run test:browser`, the verify-node24 job);
#   - the clean `npm ci` both jobs start with. Here node_modules is installed only when it is
#     missing or incomplete, so after a dependency change run `npm ci` first.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

# npm writes node_modules/.package-lock.json when an install finishes, so a half-done install is redone.
if [ ! -f node_modules/.package-lock.json ]; then
  echo "== npm ci"
  npm ci || { echo "npm ci failed"; exit 1; }
fi

# Each failing step's last lines are repeated at the end, so whoever reads only the tail
# of this output (the Stop hook shows Claude the last 80 lines) still sees why it failed.
failed=()
tails=()
run() {
  local name=$1; shift
  echo "== $name"
  local out rc
  out=$(mktemp)
  "$@" 2>&1 | tee "$out"
  rc=${PIPESTATUS[0]}
  if [ "$rc" -ne 0 ]; then
    failed+=("$name")
    # TAP runners (node --test) print the failing test mid-output, so pull those blocks out too.
    tails+=("--- $name ---" "$(grep -E -A15 '^ *not ok ' "$out" | head -n 30; tail -n 15 "$out")")
  fi
  rm -f "$out"
}

run "npm release metadata" node scripts/verify-npm-release.mjs
run "typecheck" npm run typecheck
run "test" npm test
run "build" npm run build
run "test:types (needs build)" npm run test:types
run "build:demo" npm run build:demo

if [ ${#failed[@]} -gt 0 ]; then
  echo
  printf '%s\n' "${tails[@]}"
  echo
  echo "Failed:"
  printf '  - %s\n' "${failed[@]}"
  exit 1
fi
echo
echo "All checks passed."
