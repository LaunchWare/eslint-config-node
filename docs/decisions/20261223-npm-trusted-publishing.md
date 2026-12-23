# Publish through npm trusted publishing

| Status        | accepted                                                                    |
| :------------ | :-------------------------------------------------------------------------- |
| Date          | 2026-12-23                                                                  |
| Change        | none ([issue 5](https://github.com/LaunchWare/eslint-config-node/issues/5)) |
| Supersedes    |                                                                             |
| Superseded by |                                                                             |

## Context

The release workflow signed in to npm with a token stored as a repository secret in February 2025. npm removed its older, classic tokens in November 2025. Its documentation says that publishing directly with the newer granular tokens, when they bypass two-factor authentication, ends in January 2027.

## Decision

The release workflow publishes through npm's trusted publishing. npm accepts a release because GitHub vouches for the workflow that sends it, and no npm token is stored. pnpm packs `dist/`, and `npm publish` uploads that file.

## Alternatives Considered

- **Store a new granular token:** ruled out because it would stop working within weeks, and because a stored token can leak or expire.
- **Publish with `pnpm publish`:** ruled out because npm's documentation describes trusted publishing only for its own command line tool.
- **Staged publishing (`npm stage publish`):** a maintainer approves each version with two-factor authentication before it is public. Not used, because every release would need that second step, and the GitHub release would have to wait for it. It remains the way to stop someone who can run the workflow from publishing alone.

## Consequences

- There is no npm secret to rotate or leak.
- The package's settings on npm name this repository and `release.yml`. Renaming either one stops releases until the settings are changed.
- Those settings also have to allow `npm publish`. By default, npm allows a new trusted publisher only `npm stage publish`. A trusted publisher cannot be edited, so a mistake means deleting it and adding it again.
- Anyone who can run the release workflow can publish the package.
- The release workflow needs a Node version that includes npm 11.5.1 or later.
