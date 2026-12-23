# Working on Relametric

## Read first

This repository is an experimental TypeScript/Three.js project. Relametric is the project name; the rendering package/import is `relametric`, with `createRelametric` and `RelametricLayer`. The separate `relametric-connectors` package is also prepared for npm publication but still unpublished. Do not invent registry installation commands. Legacy createFive and Five* types are compatibility aliases; use the Relametric names in new code.

Read [docs/INDEX.md](docs/INDEX.md) to select the relevant guide, [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for boundaries, and [CONTRIBUTING.md](CONTRIBUTING.md) for the contribution workflow. Follow the checked-out source and manifests over assumptions about a newer website.

## Where to change things

- Rendering exports: `src/index.ts`; contracts: `src/types.ts`; lifecycle: `src/core.ts`; factories: `src/layers/`.
- Connector contracts and adapters: `packages/connectors/src/`. Browser entry: `index.ts`; server entry: `server.ts`. Reference: `packages/connectors/README.md`.
- Homepage: `demo/relametric.ts`; shared outcome model and scenes: `examples/outcomes/`.
- Earlier connected workflow: `examples/connected/` (separate fixture/contracts).
- Recipes: `examples/catalog.ts` and category folders; authoring: `examples/README.md`.
- Connector landing pages: `connectors/content/*.ts`; regenerate with `npm run prepare:connectors`. Never edit generated HTML as the source of truth.
- Generated and ignored, never committed: `dist/`, `demo-dist/`, `connectors/index.html`, `connectors/*/index.html`, `public/llms.txt`, `public/LICENSE`, `public/THIRD_PARTY_NOTICES.md`, `public/relametric-social.png`, `public/examples/*.zip`. Edit the source each one is generated from (root `llms.txt`, for example).
- CI and publication: `ci/`, `.github/workflows/`, `scripts/`, `docs/RELEASING.md`.

## Setup and checks

Use npm with the committed lockfile and Node 22.16+ for all packages and demos. Python 3 is needed for source archives and package verification.

```sh
npm ci
npm run typecheck
npm test
npm run build
npm run test:types
```

Run one test file with `npx tsx --test tests/foundations.test.ts`, or filter by name with `npx tsx --test --test-name-pattern="zero delta" tests/*.test.ts`. `npm run dev` serves the site at `http://127.0.0.1:5185` (gallery at `/examples/`) and regenerates the connector pages first.

`test:types` needs the prior library build. For site, guide, archive or packaging changes, run `npm run build:demo` and `npm run test:package`. For rendering or interaction changes, install Chromium with `npx --no-install playwright install chromium`, then run `npm run test:browser`; the runner starts its own server. Also inspect changed views manually, including narrow layouts, reduced motion, controls and exports. See `docs/COMPATIBILITY.md` for harness routes. For documentation-only edits, verify links, source/API claims and applicable samples; run packaging checks when changing distributed documentation.

Report commands actually run and any failures or unverified environments. Passing mock tests is not live-provider certification; a passing software-renderer test is not a device performance benchmark.

## CI and publication

- `ci/ci.json` defines two jobs that run `ci/verify.sh`: `verify-node22`, and `verify-node24` with `--browser`. They report as the commit statuses `ko-ci/verify-node22` and `ko-ci/verify-node24`. The script runs `node scripts/verify-npm-release.mjs`, `npm ci`, `typecheck`, `test`, `build`, `test:types`, `build:demo` and `test:package`; the browser leg adds `npx --no-install playwright install --with-deps chromium` and `test:browser`. Running `bash ci/verify.sh` locally is the closest reproduction.
- `ci/verify.sh` mirrors the verify job in `.github/workflows/ci.yml`. Change both together. Read a commit's statuses to see which checks ran for it; do not assume a workflow file ran.
- `scripts/verify-npm-release.mjs` fails unless `package.json`, `packages/connectors/package.json` and `package-lock.json` carry the same alpha version, with matching name, license, repository and `publishConfig`. A version bump touches all three.
- The hosted gallery is the `demo-dist/` output of `npm run build:demo`, deployed by the manually dispatched `.github/workflows/pages.yml` from `main`. Merging to `main` does not update https://kevin-owens-product.github.io/Relametric/. Maintainers run deployments, tags and npm publication (`docs/RELEASING.md`, `docs/NPM_PUBLISHING.md`); do not start them unless asked.
- `scripts/package-examples.py` puts `AGENTS.md`, `llms.txt` and the docs into the downloadable source ZIP served from the gallery, and `scripts/verify-source-archive.py` checks they are present. This file is therefore distributed publicly: keep it to what a contributor to this repository needs.

## Invariants

- Keep TypeScript `.js` import specifiers. Validate settings before mutation.
- Animate through the shared clock; zero delta freezes motion. Release GPU resources, listeners and observers. Preserve app/layer ownership and repeatable cleanup.
- Keep example helpers and outcome UI separate from public exports unless an API change is deliberate and documented.
- Preserve positional data, exact numeric strings, provenance and completeness. Validate join grain and source mappings before aggregating.
- Keep credentials, provider URLs, SQL and tenant binding on the server. Applications own authentication and authorization. Do not add an arbitrary query proxy.
- Keep fictional observations, modeled scenarios and measured outcomes clearly distinguished. Visual motion must not fabricate records or evidence.
- Never commit credentials, local data, dependency folders, generated builds, tarballs or generated source ZIPs, because the repository is public.

Consult [docs/ECOSYSTEM_REVIEW.md](docs/ECOSYSTEM_REVIEW.md) before claiming novelty: Cylynx already uses Motif for a related graph tool. Do not claim the name is available or that no alternatives exist. Use [docs/RELEASING.md](docs/RELEASING.md) for explicitly requested publishing work; preparing a build is not evidence of deployment.

## Checks

- `bash scripts/check.sh` runs the release metadata check, typecheck, unit tests, library build, consumer type test and site build on whatever Node is installed (22.16 or later). It leaves `npm run test:package` and the browser harnesses to ko-ci, so run those yourself for packaging or rendering changes.
- The `verify` skill (`.claude/skills/verify/SKILL.md`) packs the library and uses it from a separate project, runs the WebGL browser harnesses with screenshots, and calls the local connector lab, including input that must be rejected. Follow it before calling a change done.
- In cloud sessions, a Stop hook (`.claude/hooks/on-stop.sh`) runs `scripts/check.sh` each time Claude tries to finish and sends it back with the failures. It gives up after three failed tries, so failing code can still reach a pull request, where ko-ci runs the checks again. On a local machine the hook does nothing.
- `.claude/settings.json` denies `npm publish` and other registry changes, starting workflows, creating releases and pushing tags, because publishing and the Pages deploy are the maintainer's decision and run only from GitHub Actions. It also blocks commands that throw away uncommitted work, force-pushes and merges (a person merges), and edits to the files that decide what passes: `.claude/`, `ci/`, `scripts/check.sh`, `REVIEW.md`, `.cursor/BUGBOT.md` and `.github/CODEOWNERS`.
- `REVIEW.md` tells reviewers what counts as a serious bug here; `.cursor/BUGBOT.md` is a copy for Bugbot and has to match it.
