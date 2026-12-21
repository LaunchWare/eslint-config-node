# eslint-config-node

The shared ESLint configuration for LaunchWare's Node projects, published to npm as `@launchware/eslint-config-node`.

## Vision

LaunchWare's TypeScript projects follow one set of lint rules without each project maintaining its own copy. A project installs the package, adds the shared config to its ESLint setup, and gets the same import order and code rules as the others.

## Users

- **Project developer:** adds the shared config to a project and follows the rules it reports
- **Maintainer:** changes the rules and releases new versions of the package

## Capabilities

- [Shared config](capabilities/shared-config.md): gives a project's ESLint setup the LaunchWare rules through one function call.
- [Lint rules](capabilities/lint-rules.md): reports code that departs from LaunchWare's conventions, for developers working in a project that uses the shared config.

## Non-goals

- LaunchWare's own rules do not target projects written only in JavaScript. JavaScript files in a TypeScript project get the general recommended rules.
- The package supports only ESLint's flat config, not `.eslintrc` files.
- It does not turn on typescript-eslint's rule presets. A project that wants one adds it beside the shared config.

## Known limitations

- **Two copies of typescript-eslint stop ESLint.** If another config, such as nx's, registers a different copy of the `@typescript-eslint` plugin, ESLint stops with `Cannot redefine plugin "@typescript-eslint"`. Dedupe `typescript-eslint` so that the project has one copy.
- **The options are all required by the types.** In a type-checked config file, `getConfiguration({ tsconfigRootDir })` is a type error. Pass `project: undefined` and `allowDefaultProject: undefined` as well. JavaScript config files are unaffected.
- **No global variables are declared.** Using `console`, `process` or a test function such as `describe` is reported as undefined, in TypeScript and JavaScript. Declare the globals a project uses in its own ESLint config.
- **Unused variables in TypeScript are reported twice,** by ESLint's own rule and by typescript-eslint's.
- **Some file types are missed.** The shared config does not match `.mts` or `.cts` files, so ESLint skips them unless another config includes them. The test import rule does not apply to `.test.tsx` files.
- **The accepted range for `eslint-import-resolver-typescript` is too wide.** It includes version 3.6.3, which lacks a function the config calls. This repository is tested with 4.3.1, which is outside the range, so a package manager may warn about it.
- **Two required peer packages are unused:** `eslint-config-prettier` and `eslint-plugin-import`.
- **The npm page has no README.** The published package leaves out `README.md` and `LICENSE`. Read them in the GitHub repository.

## Glossary

- **Shared config:** the array of ESLint configuration objects this package provides as `configs.recommended`. _Avoid:_ preset, ruleset
- **Flat config:** ESLint's configuration format, an array of objects exported from `eslint.config.js`
- **Project service:** typescript-eslint's way of finding the `tsconfig.json` for each file by itself
