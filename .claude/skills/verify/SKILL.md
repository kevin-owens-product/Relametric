---
name: verify
description: Check a change by using Relametric the way people do, as a packed npm package from a consumer project, in the WebGL browser harnesses with screenshots, and through the local connector lab, including input that must be rejected.
---

# Verify a change in Relametric

Everything here is local: fictional fixture data, a local SQLite connector lab on 127.0.0.1, and headless Chromium with a software renderer. It needs no keys. A packed tarball is not a publish: never run `npm publish`, push a tag or start a workflow from here.

## Setup, from a fresh clone

```bash
bash scripts/check.sh                          # npm ci if node_modules is missing, then every check except `test:package` and the browser harnesses
npx --no-install playwright install chromium   # once per machine; about 120 MB. Add --with-deps on a bare Ubuntu image
```

## For every change

1. Run the part that changed, the way a user would:
   - **Library (`src/`)**: pack it and use it from a separate project, so you test what npm would ship, not the working tree.
```bash
T=$(mktemp -d) && npm pack --silent --pack-destination "$T"
(cd "$T" && npm init -y >/dev/null && npm i -s ./relametric-*.tgz three@0.180.0)
cat > "$T/use.mjs" <<'EOF'
import * as r from 'relametric';
const layer = r.particleField({ count: 500 });
console.log('layer:', layer.kind, layer.count);
layer.update(0.5, 0.016);
try { r.particleField({ count: -1 }); console.log('UNEXPECTED: accepted'); }
catch (e) { console.log('rejected as expected:', e.message); }
layer.dispose(); layer.dispose(); console.log('dispose twice: ok');
EOF
(cd "$T" && node use.mjs)
```
   Change the script to call what you changed. `createRelametric` needs a browser; layers and validation run in Node.
   - **Rendering, gallery, site, connector guides**: run the matching browser harness. Each one starts its own Vite server on 127.0.0.1 and writes a screenshot, a log and a console log to `artifacts/browser-checks/` (Read the PNG):
```bash
npm run test:browser -- lifecycle            # or: unified-site, examples, core-pressure, gallery-pressure,
                                             # connected-pressure, connector-guides-pressure, relametric-pressure, render-pressure
```
   `docs/COMPATIBILITY.md` says what each harness covers. For a look by hand, `npm run dev` serves on http://127.0.0.1:5185 and `npm run preview` serves the built site from `demo-dist/`.
   - **Connectors (`packages/connectors/`)**: start the lab and call it as an application would.
```bash
npm run demo:connectors > /tmp/relametric-lab.log 2>&1 &
sleep 12
curl -s -X POST http://127.0.0.1:5190/api/relametric -H 'content-type: application/json' \
  -d '{"operation":"customer-exposure","parameters":{"segment":"Growth"}}' | head -c 300
```
2. Try something that should fail, and show it did:
   - The packed library rejects bad settings (`count: -1` above) and survives a second `dispose()`.
   - The gateway refuses a parameter outside the registered values (`"segment":"x OR 1=1"` gives 400 `INVALID_PARAMETERS`), an unknown operation (404), and a foreign origin (`-H 'origin: https://evil.example'` gives 403 `FORBIDDEN`).
   - The pressure harnesses (`core-pressure`, `gallery-pressure`, `render-pressure`) are the failure paths for rendering: invalid routes, failed initialization, context loss.
   - For your change, pick the input it should reject and show the refusal.
3. Show the output: paste the commands, the printed lines and the harness `PASS` lines into the PR, and attach or describe the screenshots.
4. Stop the lab: `pkill -f packages/connectors/examples/server.ts` (killing the npm process alone leaves the server running).

## What this cannot verify

- Real devices and GPUs: the harnesses use a software renderer, so a pass is not a performance benchmark.
- Live data providers: connector tests use mocks and fixtures, so they do not certify a provider.
- npm publication and the Pages deploy: both run only from GitHub Actions, which is off, and only on the owner's request.
