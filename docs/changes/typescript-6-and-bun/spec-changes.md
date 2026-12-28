# Spec Changes: typescript-6-and-bun

The exact edits this change makes to the capability specs. Each entry carries the full text it will have in the spec. Story PRs apply entries as they ship; `delta-archive` applies anything left and then freezes this file in the archive.

Operations: ADDED, MODIFIED (full replacement text), REMOVED (with a reason), RENAMED.

## capabilities/shared-config.md

### ADDED Requirement: Supported versions

The system SHALL install and load, without peer dependency conflicts, in a project that uses TypeScript 5.0 to 6.0, ESLint 9 or 10, and `eslint-import-resolver-typescript` 3.10.1 or later, including version 4.

#### Scenario: New TypeScript 6 project

- **Given** a new project with TypeScript 6.0, ESLint 9 or 10, and the peer packages
- **When** the project installs the package with a package manager that refuses peer conflicts
- **Then** the install succeeds and ESLint checks files with the LaunchWare rules

## capabilities/lint-rules.md

### MODIFIED Requirement: General recommended rules

The system SHALL apply the recommended rules of ESLint and `eslint-plugin-import-x` to TypeScript and JavaScript files. It SHALL leave undefined names in TypeScript files to the TypeScript compiler, which knows the names that type packages declare. It SHALL also leave repeated declarations and getters that do not return a value to the compiler, because ESLint's own checks report valid TypeScript.

#### Scenario: Import that does not resolve

- **Given** a file that imports a module that does not exist
- **When** ESLint checks it
- **Then** it reports an error

#### Scenario: Global name in TypeScript

- **Given** a TypeScript file that uses `process` and the type `NodeJS.ProcessEnv`
- **When** ESLint checks it
- **Then** neither name is reported

#### Scenario: Function overloads

- **Given** a TypeScript file that declares two overloads of a function or method and its implementation
- **When** ESLint checks it
- **Then** no declaration is reported as repeated

#### Scenario: Getter that covers every case

- **Given** a TypeScript getter that returns from every case of an exhaustive `switch`
- **When** ESLint checks it
- **Then** the getter is accepted

#### Scenario: Undefined name in JavaScript

- **Given** a JavaScript file that uses a name nothing declares
- **When** ESLint checks it
- **Then** it reports an error

### MODIFIED Requirement: Import order

The system SHALL require imports in TypeScript files to be grouped in this order, with a blank line between groups: Node and Bun built-ins, external packages, internal modules, parent directories, the same directory, then the directory's index.

#### Scenario: Package before a built-in

- **Given** a TypeScript file that imports `eslint` before `node:fs`
- **When** ESLint checks it
- **Then** it reports an error

#### Scenario: No blank line between groups

- **Given** a TypeScript file with a built-in import directly above a package import
- **When** ESLint checks it
- **Then** it reports an error

### MODIFIED Requirement: No unused variables

The system SHALL report variables and imports that are never used, once each. In TypeScript files, it SHALL accept unused parameters, caught errors and array destructuring elements whose names start with an underscore, and properties named only to leave them out of a rest object.

#### Scenario: Unused import

- **Given** a TypeScript file with an import it does not use
- **When** ESLint checks it
- **Then** it reports an error

#### Scenario: Unused parameter with an underscore

- **Given** a TypeScript function whose last parameter is `_request` and is never used
- **When** ESLint checks it
- **Then** the parameter is accepted

#### Scenario: Property left out of a rest object

- **Given** a TypeScript file that declares `const { secret, ...rest } = user` and uses only `rest`
- **When** ESLint checks it
- **Then** `secret` is accepted

#### Scenario: Unused variable with an underscore

- **Given** a TypeScript file that declares `const _total = 1` and never uses it
- **When** ESLint checks it
- **Then** it reports an error

### ADDED Requirement: Bun imports

The system SHALL accept imports of `bun`, and imports whose names start with `bun:`, in TypeScript files, and group them with the Node built-ins, whether or not ESLint runs under Bun. It does not check that the module exists: the TypeScript compiler does.

#### Scenario: Bun's test module

- **Given** a TypeScript file that imports `bun:test`
- **When** ESLint checks it under Node
- **Then** the import is accepted

#### Scenario: Bun and Node built-ins together

- **Given** a TypeScript file that imports `bun` and `bun:test` directly above `node:path`, with a blank line before its first package import
- **When** ESLint checks it under Node or under Bun
- **Then** the order is accepted

#### Scenario: Node module that Bun lacks

- **Given** a TypeScript file that imports `node:sqlite`
- **When** ESLint checks it under Node
- **Then** the import is accepted
