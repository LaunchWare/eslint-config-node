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
        NodeJS: "readonly",
        __dirname: "readonly",
        afterAll: "readonly",
        beforeAll: "readonly",
        describe: "readonly",
        expect: "readonly",
        process: "readonly",
        test: "readonly",
      },
    },
  },
  {
    // The fixtures and the install project break the rules on purpose.
    ignores: ["dist/**/*", "tests/fixtures/**/*", "tests/install/project/"],
  },
]
