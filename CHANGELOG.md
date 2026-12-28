# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-27

This release supports TypeScript 5.0 to 6.0, and ESLint 9 and 10.

### Added

- ESLint 10 is supported.
- TypeScript 6.0 and version 4 of `eslint-import-resolver-typescript` are supported.
- Imports of `bun`, and imports that start with `bun:`, are accepted in TypeScript files and grouped with the built-ins, whether or not ESLint runs under Bun.

### Changed

- In TypeScript files, unused parameters, caught errors and array destructuring elements are accepted when their names start with an underscore. So is a property named only to leave it out of a rest object, as in `const { secret, ...rest } = user`. Other unused variables and imports are still reported.
- ESLint's `no-undef` rule is off in TypeScript files. Names that type packages declare, such as `process`, are no longer reported, and the TypeScript compiler reports undefined ones.
- ESLint's `no-redeclare`, `no-dupe-class-members` and `getter-return` rules are off in TypeScript files. They reported valid code, such as function overloads, and the TypeScript compiler does the same checks.
- `eslint-import-resolver-typescript` must be 3.10.1 or later, `eslint-plugin-import-x` 4.16.2 or later, and `typescript-eslint` 8.58 or later.
- `eslint-config-prettier` and `eslint-plugin-import` are no longer peer dependencies, because the package does not use them. `eslint-plugin-import` stopped npm from installing the package with ESLint 10.
- The release workflow runs the tests and lint before it publishes to npm and creates the GitHub release. A failing test or lint stops the run, so nothing is released.
- The release workflow builds and publishes with Node 26, the current LTS. The development Node version is managed by mise (`mise.toml`) instead of the asdf `.tool-versions` file.
- The release workflow creates the GitHub release after publishing to npm. A failed publish no longer leaves a GitHub release for a version that is not on npm.
- Releases are published through npm's trusted publishing instead of a stored token. npm shows which commit and workflow built each version.
- The release workflow runs only on `main`, and publishes from a separate job that runs no code from other packages.

### Fixed

- The shared config works on its own. It no longer needs another config to register the `@typescript-eslint` plugin.
- Setting `project` no longer stops typescript-eslint from parsing TypeScript files.
- The package loads on a clean install. It needed `tslib` without declaring it.
- An unused variable in a TypeScript file is reported once, by `@typescript-eslint/no-unused-vars`. Disable comments that name only `no-unused-vars` no longer have an effect there.
