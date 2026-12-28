# Accept underscore names only where they are needed

| Status        | accepted               |
| :------------ | :--------------------- |
| Date          | 2026-12-27             |
| Change        | `typescript-6-and-bun` |
| Supersedes    |                        |
| Superseded by |                        |

## Context

Developers start a name with an underscore to say that it is unused on purpose. By default, `@typescript-eslint/no-unused-vars` reports these names like any other.

## Decision

In TypeScript files, unused parameters, caught errors and array destructuring elements are accepted when their names start with an underscore. Their position or syntax can require a name that nothing uses. A property named beside a rest element, such as `secret` in `const { secret, ...rest } = user`, is accepted with or without an underscore: deleting it would put the property back into `rest`. Other unused variables and imports are always reported, because they can be deleted.

## Alternatives Considered

- **Accept every underscore name:** ruled out because it lets unused code stay by renaming it.
- **Accept none, the rule's default:** ruled out because a callback that needs only its second parameter then needs a disable comment.

## Consequences

`@launchware/eslint-config-react` 0.3.0 keeps the rule's default, so the same code can pass in a Node package and be reported in a React one.
