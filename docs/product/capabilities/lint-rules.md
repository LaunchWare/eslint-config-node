# Lint rules

Reports code that departs from LaunchWare's conventions, for developers working in a project that uses the shared config.

"TypeScript files" here means `.ts` and `.tsx`. How a project turns the rules on is in [Shared config](shared-config.md).

## Requirements

### Requirement: General recommended rules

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

### Requirement: Import order

The system SHALL require imports in TypeScript files to be grouped in this order, with a blank line between groups: Node and Bun built-ins, external packages, internal modules, parent directories, the same directory, then the directory's index.

#### Scenario: Package before a built-in

- **Given** a TypeScript file that imports `eslint` before `node:fs`
- **When** ESLint checks it
- **Then** it reports an error

#### Scenario: No blank line between groups

- **Given** a TypeScript file with a built-in import directly above a package import
- **When** ESLint checks it
- **Then** it reports an error

### Requirement: Alphabetical imports

The system SHALL require imports within a group in TypeScript files to be in alphabetical order, ignoring case.

#### Scenario: Out of order

- **Given** a TypeScript file that imports `node:path` before `node:fs`
- **When** ESLint checks it
- **Then** it reports an error

### Requirement: Alias imports

The system SHALL place imports that start with `@/` after external packages and before parent directories.

#### Scenario: Alias before a package

- **Given** a TypeScript file that imports `@/x` before `eslint`
- **When** ESLint checks it
- **Then** it reports an error

### Requirement: Named exports only

The system SHALL report default exports in TypeScript files. JavaScript files may use them.

#### Scenario: Default export

- **Given** a `.tsx` file with `export default`
- **When** ESLint checks it
- **Then** it reports an error

### Requirement: No console calls

The system SHALL report `console` calls in TypeScript files.

#### Scenario: Leftover logging

- **Given** a TypeScript file that calls `console.log`
- **When** ESLint checks it
- **Then** it reports an error

### Requirement: No unused variables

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

### Requirement: Single blank lines

The system SHALL report more than one blank line in a row in TypeScript files.

#### Scenario: Two blank lines

- **Given** a TypeScript file with two blank lines between statements
- **When** ESLint checks it
- **Then** it reports an error

### Requirement: Nearby imports in tests

The system SHALL report imports from two or more directories up in `.test.ts` files. Other files may use them.

#### Scenario: Test reaching two levels up

- **Given** a `.test.ts` file that imports `../../x`
- **When** ESLint checks it
- **Then** it reports an error

#### Scenario: Test reaching one level up

- **Given** a `.test.ts` file that imports `../x`
- **When** ESLint checks it
- **Then** the import is accepted

### Requirement: Bun imports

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
