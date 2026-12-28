# Accept Bun's imports without an option

| Status        | accepted               |
| :------------ | :--------------------- |
| Date          | 2026-12-27             |
| Change        | `typescript-6-and-bun` |
| Supersedes    |                        |
| Superseded by |                        |

## Context

Under Node, version 4 of `eslint-import-resolver-typescript` does not resolve Bun's built-in modules, so `import-x/no-unresolved` reports imports such as `bun:test`.

## Decision

In TypeScript files, `import-x/no-unresolved` ignores `bun`, Bun's main module, and names that start with `bun:`. This is always on. No Node project has such imports by accident, and the TypeScript compiler reports one that does not exist.

`import-x/order` groups these imports with the built-ins. Left alone, it does so only when ESLint runs under Bun, and treats them as packages under Node.

## Alternatives Considered

- **The resolver's `bun: true` setting:** ruled out because it replaces the resolver's check for Node's modules with Bun's list. `node:sqlite`, `node:sea`, `node:test/reporters` and `node:inspector/promises` are then reported as unresolved.
- **An option of `getConfiguration`:** ruled out because it adds to a public contract to prevent a mistake the compiler already reports.
- **Leave it to each project:** ruled out because every Bun project would repeat the same setting.

## Consequences

ESLint alone does not report a misspelled `bun:` import, or an import of `bun` in a project without its types. A project that sets its own options for `import-x/no-unresolved` replaces this one and has to repeat it.
