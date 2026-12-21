# Start releases by hand

| Status        | accepted                                            |
| :------------ | :-------------------------------------------------- |
| Date          | 2024-09-13                                          |
| Change        | none (recorded at onboarding from commit `a83ffc4`) |
| Supersedes    |                                                     |
| Superseded by |                                                     |

## Context

The release workflow ran when a GitHub release was published. The commit that replaced it cites "git constraints with pnpm publish" and gives no further detail.

## Decision

A maintainer starts the release workflow by hand. The workflow creates the GitHub release and publishes to npm in one run, using the version in `package.json`.

## Alternatives Considered

- **Publishing when a GitHub release is published:** used until this decision, and dropped because of the git constraints above.

## Consequences

A maintainer must raise the version in `package.json` before starting a release. Merging to `main` publishes nothing.
