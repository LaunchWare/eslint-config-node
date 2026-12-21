# Provide the config through a function

| Status        | accepted                                                                   |
| :------------ | :------------------------------------------------------------------------- |
| Date          | 2024-11-05                                                                 |
| Change        | none (recorded at onboarding from commit `986c9cc`, extended in `34efddb`) |
| Supersedes    |                                                                            |
| Superseded by |                                                                            |

## Context

Linting with type information needs the location of each project's `tsconfig.json`, which a fixed export cannot know. The commits do not record a reason of their own.

## Decision

Projects call `getConfiguration` with their `tsconfig` directory and spread `configs.recommended` from the result. The options are passed as one object.

## Alternatives Considered

- **A fixed config export:** used until this decision. Projects had to add their own TypeScript settings after it.
- **A single directory argument:** the first form of the function, replaced by the options object the same day.

## Consequences

Every project makes a call in its config file, not just an import. The options object is a public contract.
