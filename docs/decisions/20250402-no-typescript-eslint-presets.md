# Leave out typescript-eslint's rule presets

| Status        | accepted                                                                          |
| :------------ | :-------------------------------------------------------------------------------- |
| Date          | 2025-04-02                                                                        |
| Change        | none (recorded at onboarding from commit `cbe0404`, with the reason in `67393e1`) |
| Supersedes    |                                                                                   |
| Superseded by |                                                                                   |

## Context

The shared config included the `strictTypeChecked` preset. The history says that including it "conflicts with nx".

## Decision

The shared config turns on individual typescript-eslint rules and includes none of its presets. It registers the `@typescript-eslint` plugin itself, because those rules need it.

## Alternatives Considered

- **Including `strictTypeChecked`:** done until this decision, and dropped because of the conflict with nx.

## Consequences

A project chooses its own preset, or gets one from nx. Rules that catch unsafe types are off unless the project adds them.

Registering the plugin means ESLint stops if another config registers a different copy of it. The workaround is under Known limitations in the [product overview](../product/overview.md).
