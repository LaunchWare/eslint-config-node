# Design: Support TypeScript 6 and Bun

> Change: `typescript-6-and-bun`. PRD: [prd.md](prd.md). Spec changes: [spec-changes.md](spec-changes.md).

## Durable Decisions

- **Peer ranges:** `typescript` `>=5.0.0 <6.1.0`, the same upper limit as typescript-eslint and `@launchware/eslint-config-react` 0.3.0; `eslint-import-resolver-typescript` `^3.10.1 || ^4.0.0`; `typescript-eslint` `^8.58.0`, the first version that accepts TypeScript 6. `eslint` is unchanged. `eslint-plugin-import` and `eslint-config-prettier` are no longer peers.
- **`tslib`** is a dependency, because the built files require it.
- **Test seams:** `lintFixture`, which lints a fixture with the shared config, and an install check that packs the package and installs it in a new project.
- **Decisions:** [Stay on `@eslint/js` 9](../../decisions/20261227-eslint-js-9.md), [Accept underscore names only where they are needed](../../decisions/20261227-underscore-names.md), [Accept `bun:` imports without an option](../../decisions/20261227-bun-imports.md)

## Stories

### User story: Lint a TypeScript 6 and Bun monorepo

**Blocked by:** none.

**As a** project developer\
**I want to** use the shared config in a monorepo with TypeScript 6 and Bun\
**So that** it follows the LaunchWare rules without overrides or false errors

One PR of ordered commits, ending with the version and changelog of 0.3.0. A maintainer runs the release.

#### Acceptance Criteria

- [x] A new project with TypeScript 6.0 and version 4 of the import resolver installs the package with npm and pnpm refusing peer conflicts, on ESLint 9 and on ESLint 10, and lints with it.
- [x] Names declared by type packages are not reported as undefined in TypeScript files. Undefined names in JavaScript files still are.
- [x] An unused variable in a TypeScript file is reported once.
- [x] Unused parameters, caught errors and array destructuring elements that start with an underscore are accepted. Other unused variables that start with one are reported.
- [x] `bun:` imports are accepted in TypeScript files. Node's own modules still resolve, and a package that does not exist is still reported.
- [ ] The version is 0.3.0, and the changelog describes everything that changed since 0.2.3.

**Spec changes applied:** all entries.

**Tracker item:** none.
