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
- CI and publication: `.github/workflows/`, `scripts/`, `docs/RELEASING.md`.

## Setup and checks

Use npm with the committed lockfile and Node 22.16+ for all packages and demos. Python 3 is needed for source archives and package verification.

```sh
npm ci
npm run typecheck
npm test
npm run build
npm run test:types
```

`test:types` needs the prior library build. For site, guide, archive or packaging changes, run `npm run build:demo` and `npm run test:package`. For rendering or interaction changes, install Chromium with `npx --no-install playwright install chromium`, then run `npm run test:browser`; the runner starts its own server. Also inspect changed views manually, including narrow layouts, reduced motion, controls and exports. See `docs/COMPATIBILITY.md` for harness routes. For documentation-only edits, verify links, source/API claims and applicable samples; run packaging checks when changing distributed documentation.

Report commands actually run and any failures or unverified environments. Passing mock tests is not live-provider certification; a passing software-renderer test is not a device performance benchmark.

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
