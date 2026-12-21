# Ship flat config only

| Status        | accepted                                            |
| :------------ | :-------------------------------------------------- |
| Date          | 2024-10-26                                          |
| Change        | none (recorded at onboarding from commit `10c967f`) |
| Supersedes    |                                                     |
| Superseded by |                                                     |

## Context

The package exported an `.eslintrc.cjs` file. The commit moved it to flat config and does not record a reason.

## Decision

The package provides only flat config. The `.eslintrc.cjs` file and the `index.cjs` entry point are gone.

## Alternatives Considered

- **The `.eslintrc.cjs` export:** replaced by this decision. The history does not say why the two were not kept side by side.

## Consequences

Projects that still use `.eslintrc` cannot use current versions. The rules live in TypeScript source and need a build step.
