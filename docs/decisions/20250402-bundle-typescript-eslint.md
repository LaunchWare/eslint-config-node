# Ship typescript-eslint as a dependency

| Status        | accepted                                            |
| :------------ | :-------------------------------------------------- |
| Date          | 2025-04-02                                          |
| Change        | none (recorded at onboarding from commit `093742b`) |
| Supersedes    |                                                     |
| Superseded by |                                                     |

## Context

The parser and the plugin were separate peer dependencies that each project installed. The commit describes the change as "unify on bundled typescript-eslint" and gives no further reason.

## Decision

`typescript-eslint` is a dependency of the package, and the parser and plugin both come from it. It also remains a peer dependency.

## Alternatives Considered

- **`@typescript-eslint/parser` and `@typescript-eslint/eslint-plugin` as peer dependencies:** used until this decision.

## Consequences

The parser and plugin versions always match. A project that installs another version of `typescript-eslint` can end up with two copies, which ESLint may reject.
