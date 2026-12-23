<!-- REVIEW.md is the source for this file. Keep the two the same: change REVIEW.md first, then copy it here. -->

# Review instructions

Relametric is public: the `relametric` and `relametric-connectors` packages are prepared for npm and the gallery is a public site. Failure in this repo means a credential, provider URL, SQL or tenant binding reaches browser code or a published file, the connectors gain an arbitrary query proxy, a public export or type changes without a deliberate, documented API change, or a view presents fictional or modeled numbers as measured records. That is always Important.

- A claim about behavior needs a file and a line as evidence.
- If a bug is part of a pattern, say so, so every case gets fixed.
- When a layer, the gallery routes or a dialog changes, check that cleanup still releases GPU resources, listeners and observers and can run twice (the gallery route cleanup was fixed in 84c2b4c).
- When `packages/connectors/src/` changes, check that the browser entry (`index.ts`) still imports nothing from the server entry (`server.ts`), and that settings are validated before anything is mutated.
- When a version, a manifest or `package-lock.json` changes, check that both packages, the lockfile, the UI version text and `CHANGELOG.md` agree (`scripts/verify-npm-release.mjs`).
- TypeScript import specifiers keep their `.js` extension.
- Skip lockfiles, generated code (`connectors/*/index.html`, `dist/`, `demo-dist/`, `public/llms.txt`), and anything CI already checks (typecheck, tests, builds, package and browser checks).
- Style and naming are a Nit. Report five of those at most.
