# Architecture

One TypeScript module that assembles an ESLint configuration, bundled for ES modules and CommonJS and published to npm.

Current state only. Rationale lives in [decisions](../decisions/).

## Context

- **Consumer projects** install the package and call it from their ESLint config file.
- **ESLint** loads the returned array and runs the rules.
- **The rules** come from `@eslint/js`, `eslint-plugin-import-x` and `typescript-eslint`. `eslint-import-resolver-typescript` resolves imports.
- **npm and GitHub Releases** receive each release.

## Components

- **`src/index.ts`** holds all the source: the `getConfiguration` function and the rules.
- **`rollup.config.mjs`** builds the two bundles, copies `package.json` into `dist/`, and marks the CommonJS folder as CommonJS. `tsc` then writes the types.
- **`tests/`** runs ESLint with the shared config on files in `tests/fixtures/`. `tests/tsconfig.json` includes the fixtures so that typescript-eslint can parse them. `tests/install/` packs the build and installs it in new projects with npm and pnpm, on the oldest and newest supported versions. It needs network access, so it runs with `pnpm test:install` and not with `pnpm test`.
- **`eslint.config.mjs`** lints this repository with its own build, so `pnpm build` must run before `pnpm lint`.
- **`.github/workflows/release.yml`** is started by hand, on `main`. On any other branch, both of its jobs are skipped. The first job runs the tests, builds, runs lint and packs `dist/`. The second runs only if the first passes: it publishes the packed file to npm, then creates a GitHub release tagged with the version in `package.json`. Only the second job has permission to publish, and it installs no dependencies. npm accepts the package through [trusted publishing](../decisions/20261223-npm-trusted-publishing.md): the package's settings on npm name this repository and `release.yml`, and the workflow uses no npm token. The `repository` field in `package.json` has to match the repository.
- **`scripts/`** creates and removes git worktrees, for work on several branches at once, and manages stacked pull requests. [AGENTS.md](../../AGENTS.md) describes the commands. Nothing in it is published.
- **`.herdr/workspace.toml`** lists the commands [herdr](https://herdr.dev) can start on demand in this project's workspace: install, tests in watch mode and the bundle build in watch mode. Nothing else reads it.
- **`mise.toml`** pins the Node version used for development, managed by [mise](https://mise.jdx.dev).

pnpm manages dependencies.

## Contracts

The published package root is `dist/`:

| Path                        | Used for                      |
| --------------------------- | ----------------------------- |
| `cjs/eslint-config-node.js` | `main`, for `require`         |
| `esm/eslint-config-node.js` | `module`, the ES module build |
| `types/index.d.ts`          | TypeScript types              |

`getConfiguration` takes one object:

| Option                | Meaning                                                                    |
| --------------------- | -------------------------------------------------------------------------- |
| `tsconfigRootDir`     | The directory that holds the project's `tsconfig.json`                     |
| `project`             | Which TypeScript configuration to use, instead of finding it automatically |
| `allowDefaultProject` | Patterns for files to lint though no `tsconfig.json` includes them         |

It returns `meta` (`name` and `version`) and `configs.recommended`. The behavior of each is in the [Shared config](../product/capabilities/shared-config.md) spec.

`typescript-eslint` is both a dependency and a peer dependency. ESLint, `eslint-plugin-import-x`, the import resolver and TypeScript are peers. Their ranges in `package.json` are part of the contract. `@eslint/js` stays on version 9 [while the package supports ESLint 9](../decisions/20261227-eslint-js-9.md).

## Invariants

- `project` and the project service are never both set, because typescript-eslint refuses to parse a file when they are. `getConfiguration` chooses one, and `tests/configuration.test.ts` covers each kind of `project` value.
- A fixture that does not parse fails its test. `tests/lint-fixture.ts` enforces this, because a file that does not parse reports no rule violations.
