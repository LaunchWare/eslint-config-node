# PRD: Support TypeScript 6 and Bun

| Change id    | `typescript-6-and-bun` |
| :----------- | :--------------------- |
| Product lead | Dan Pickett            |
| Tracker item | none                   |
| Status       | agreed                 |

## Goals and Context

A monorepo that uses TypeScript 6 and Bun can install the package, load it and lint with it, without overrides or false errors. The change ships as release 0.3.0.

Today, such a project meets these problems:

- npm refuses to install the package beside TypeScript 6 or version 4 of the import resolver.
- On a clean install, the package fails to load because it needs `tslib` and does not declare it.
- `process`, and types such as `NodeJS.ProcessEnv`, are reported as undefined in TypeScript files.
- Each unused variable in a TypeScript file is reported twice.
- Imports such as `bun:test` are reported as unresolved.

It also fixes these known limitations: unused variables reported twice, the resolver's peer range, the two unused peer packages and, in TypeScript files, undeclared global variables.

## What This Change Is

- Peer ranges that accept TypeScript 6.0 and version 4 of the import resolver, and still accept ESLint 9
- Core ESLint rules turned off in TypeScript files where the compiler or typescript-eslint does the same check
- A rule for unused names that start with an underscore
- `bun:` imports accepted in TypeScript files

## What This Change Isn't

- TypeScript 7, which typescript-eslint does not accept yet
- Global variables in JavaScript files
- `.mts` and `.cts` files
- Optional types for the options of `getConfiguration`

## Who It Serves and Why

### Project developer

Installs the package in a TypeScript 6 or Bun project, and trusts that each error it reports is a real one.

### Maintainer

Knows from a test, before a release, that the package installs and loads in a new project.

## Hypotheses and Measures

### Hypothesis 1

| We believe that:         | the package works in a new TypeScript 6 project without workarounds                    |
| :----------------------- | :------------------------------------------------------------------------------------- |
| To verify that, we will: | install the packed package in a new project, with npm and pnpm refusing peer conflicts |
| And measure:             | whether it installs, and which rules it reports                                        |
| We are right if:         | every install succeeds and only the expected rule is reported                          |

## What It Needs to Do

### Install and load on supported versions

Needed for launch.

### One report for each problem in TypeScript files

Needed for launch.

### Underscore names

Needed for launch.

### Bun imports

Needed for launch.

## Milestones

### Milestone 1

_We know we are done when 0.3.0 is ready to release, and a new TypeScript 6 project that imports `bun:test` installs it and lints without false errors._
