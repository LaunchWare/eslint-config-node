import path from "node:path"

import eslint from "@eslint/js"
import tsEslintUtils from "@typescript-eslint/utils"
import { createTypeScriptImportResolver } from "eslint-import-resolver-typescript"
import eslintPluginImportX from "eslint-plugin-import-x"
import {
  configs as tsEslintConfigs,
  config as tsEslintConfig,
  parser as tsParser,
  plugin as tsEslintPlugin,
} from "typescript-eslint"

import packageJson from "../package.json"

const typeScriptFileGlobs = ["**/*.ts", "**/*.tsx"]

type ConfigurationOutput = {
  meta: {
    name: string
    version: string
  }
  configs: {
    recommended: tsEslintUtils.TSESLint.FlatConfig.ConfigArray
  }
}
export const getConfiguration = ({
  tsconfigRootDir,
  project,
  allowDefaultProject,
}: {
  tsconfigRootDir: string
  project: string | boolean | string[] | null | undefined
  allowDefaultProject: string[] | undefined
}): ConfigurationOutput => {
  // typescript-eslint refuses to parse a file when both of these are set.
  const typeInformationOptions = project
    ? { project }
    : { projectService: { allowDefaultProject } }

  const flatConfig = tsEslintConfig(
    eslint.configs.recommended,
    eslintPluginImportX.flatConfigs.recommended,
    eslintPluginImportX.flatConfigs.typescript,
    {
      name: "LaunchWare Rules",
      extends: [],
      files: typeScriptFileGlobs,
      languageOptions: {
        parser: tsParser,
        parserOptions: {
          tsconfigRootDir: path.resolve(tsconfigRootDir),
          ...typeInformationOptions,
          ecmaVersion: "latest",
        },
        ecmaVersion: "latest",
      },
      rules: {
        "quote-props": 0,
        "object-curly-spacing": 0,
        "arrow-parens": 0,
        "new-cap": 0,
        "require-jsdoc": 0,
        "no-console": 2,
        "no-multiple-empty-lines": ["error", { max: 1 }],
      },
    },
    {
      files: typeScriptFileGlobs,
      plugins: {
        "@typescript-eslint": tsEslintPlugin,
      },
      settings: {
        "import-x/resolver-next": [
          createTypeScriptImportResolver({
            alwaysTryTypes: true,
            project: project === null || typeof project === "boolean" ? undefined : project,
          }),
        ],
      },
      rules: {
        // TypeScript reports undefined names itself, and knows the ones that type packages declare.
        "no-undef": "off",
        // These report valid TypeScript: overloads, a type and a value that share a name, and getters
        // whose switch covers every case. The compiler does the same checks correctly.
        "no-redeclare": "off",
        // Only early versions of ESLint 9 report method overloads. `pnpm test:install` covers them.
        "no-dupe-class-members": "off",
        "getter-return": "off",
        // @typescript-eslint/no-unused-vars does the same check, and understands types.
        "no-unused-vars": "off",
        "@typescript-eslint/no-var-requires": 0,
        // Position or syntax can require these names. An unused variable or import can be deleted.
        "@typescript-eslint/no-unused-vars": [
          "error",
          {
            argsIgnorePattern: "^_",
            caughtErrorsIgnorePattern: "^_",
            destructuredArrayIgnorePattern: "^_",
            // Deleting the name would put the property back into the rest object.
            ignoreRestSiblings: true,
          },
        ],
        "import-x/no-default-export": "error",
        // Not the resolver's `bun` setting, which stops it from finding modules only Node has.
        "import-x/no-unresolved": ["error", { ignore: ["^bun(:|$)"] }],
        "import-x/order": [
          "error",
          {
            groups: ["builtin", "external", "internal", "parent", "sibling", "index"],
            pathGroups: [
              // Bun counts these as built-in and Node does not. Group them the same way in both.
              {
                pattern: "bun",
                group: "builtin",
              },
              {
                pattern: "bun:*",
                group: "builtin",
              },
              {
                pattern: "@/**",
                group: "internal",
                position: "after",
              },
            ],
            pathGroupsExcludedImportTypes: ["builtin"],
            "newlines-between": "always",
            alphabetize: { order: "asc", caseInsensitive: true },
          },
        ],
      },
    },
    {
      files: ["**/*.test.ts"],
      rules: {
        "no-restricted-imports": [
          "error",
          {
            patterns: ["**/../../*"],
          },
        ],
      },
    },
    {
      files: ["**/*.js", "**/*.mjs"],
      extends: [tsEslintConfigs.disableTypeChecked],
    }
  )

  const config = {
    meta: {
      name: "@launchware/eslint-config-node",
      version: packageJson.version,
    },
    configs: {
      recommended: flatConfig,
    },
  }

  return config
}
