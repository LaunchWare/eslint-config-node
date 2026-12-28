# LaunchWare's eslint-config-node

This is the default eslint configuration for LaunchWare's Node projects.

It works exclusively with TypeScript projects.

## Installation

```bash
pnpm add -D @launchware/eslint-config-node eslint typescript@6.0 typescript-eslint eslint-plugin-import-x eslint-import-resolver-typescript
```

| Tool                                | Supported versions      |
| :---------------------------------- | :---------------------- |
| ESLint                              | 9 and 10                |
| TypeScript                          | 5.0 to 6.0              |
| `typescript-eslint`                 | 8.58 or later 8.x       |
| `eslint-plugin-import-x`            | 4.16 or later 4.x       |
| `eslint-import-resolver-typescript` | 3.10.1 or later, or 4.x |

Name the TypeScript version. Without it, you get TypeScript 7, which `typescript-eslint` does not support yet.

## Usage

You need to add the following to your `eslint.config.js` (or equivalent) file:

```javascript
const { getConfiguration: getLaunchwareConfiguration } = require("@launchware/eslint-config-node")

// you need to point to the directory where tsconfig.json resides when you call `getLaunchwareConfiguration`
const launchEslint = getLaunchwareConfiguration({tsconfigRootDir: __dirname})

module.exports = [
  // ... other configurations,
  ...launchEslint.configs.recommended,
]
```

## Documentation

What the rules enforce, the options and the known limitations are in the [product overview](docs/product/overview.md).
