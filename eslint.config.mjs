import { getConfiguration as getLaunchwareConfiguration } from "./dist/esm/eslint-config-node.js"

const launchEslint = getLaunchwareConfiguration({
  tsconfigRootDir: import.meta.dirname,
  allowDefaultProject: ["*.mjs"],
})

export default [
  ...launchEslint.configs.recommended,
  {
    files: ["jest.config.js"],
    languageOptions: { globals: { module: "writable" } },
  },
  {
    files: ["tests/**/*.ts"],
    languageOptions: {
      globals: {
        __dirname: "readonly",
        describe: "readonly",
        expect: "readonly",
        test: "readonly",
      },
    },
  },
  {
    // The fixtures break the rules on purpose.
    ignores: ["dist/**/*", "tests/fixtures/**/*"],
  },
]
