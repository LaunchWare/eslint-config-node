# Shared config

Gives a project's ESLint setup the LaunchWare rules through one function call.

What the rules report is in [Lint rules](lint-rules.md).

## Requirements

### Requirement: Flat config from a function

The system SHALL export a `getConfiguration` function that returns the **shared config** as `configs.recommended`, an array a project can spread into its flat config.

#### Scenario: Used as the only config

- **Given** a TypeScript project whose ESLint config contains only the shared config
- **When** ESLint checks a TypeScript file in the project
- **Then** it reports violations of the LaunchWare rules

#### Scenario: Used beside a config with the same plugin

- **Given** another config that registers the same copy of the `@typescript-eslint` plugin
- **When** ESLint loads both
- **Then** it checks files with the rules from both

### Requirement: ES module and CommonJS use

The system SHALL provide `getConfiguration` to both `import` and `require`, with TypeScript types.

#### Scenario: CommonJS config file

- **Given** a config file that uses `require`
- **When** it requires the package
- **Then** `getConfiguration` is available as a named export

### Requirement: Type information found automatically

The system SHALL find the TypeScript configuration for each file through the project service when `project` is not set, starting from `tsconfigRootDir`.

#### Scenario: File outside every tsconfig

- **Given** a TypeScript file that no `tsconfig.json` includes
- **When** ESLint checks it and `allowDefaultProject` does not match it
- **Then** ESLint reports a parsing error for that file

#### Scenario: File allowed without a tsconfig

- **Given** a TypeScript file at the project root that no `tsconfig.json` includes
- **When** `allowDefaultProject` has a pattern that matches it
- **Then** ESLint checks it with the LaunchWare rules

### Requirement: Explicit TypeScript project

The system SHALL use the TypeScript configuration named by `project` when it is a path, a list of paths or `true`. `allowDefaultProject` then has no effect.

#### Scenario: Path given

- **Given** `project` is the path to a `tsconfig.json`
- **When** ESLint checks a TypeScript file it includes
- **Then** it reports violations of the LaunchWare rules

#### Scenario: Project turned off

- **Given** `project` is `false` or `null`
- **When** ESLint checks a TypeScript file
- **Then** the project service is used, as if `project` were not set

### Requirement: Package identity

The system SHALL return the package's name and version as `meta`.

#### Scenario: Reading the version

- **When** a project calls `getConfiguration`
- **Then** `meta.version` is the version of the installed package

### Requirement: Supported versions

The system SHALL install and load, without peer dependency conflicts, in a project that uses TypeScript 5.0 to 6.0, ESLint 9 or 10, and `eslint-import-resolver-typescript` 3.10.1 or later, including version 4.

#### Scenario: New TypeScript 6 project

- **Given** a new project with TypeScript 6.0, ESLint 9 or 10, and the peer packages
- **When** the project installs the package with a package manager that refuses peer conflicts
- **Then** the install succeeds and ESLint checks files with the LaunchWare rules
