#!/usr/bin/env bash
# Mirrors the "verify" job in .github/workflows/ci.yml. Pass --browser for the Node 24 leg,
# which also installs Chromium and runs the WebGL harnesses.
set -euo pipefail

echo "== node $(node -v), python $(python3 --version)"
echo "== verify npm release metadata"
node scripts/verify-npm-release.mjs
echo "== npm ci"
npm ci
echo "== typecheck"
npm run typecheck
echo "== test"
npm test
echo "== build"
npm run build
echo "== test:types"
npm run test:types
echo "== build:demo"
npm run build:demo
echo "== test:package"
npm run test:package

if [[ "${1:-}" == "--browser" ]]; then
  echo "== install Chromium"
  npx --no-install playwright install --with-deps chromium
  echo "== test:browser"
  npm run test:browser
fi
