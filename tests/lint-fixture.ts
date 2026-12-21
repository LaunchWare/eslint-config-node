import path from "node:path"

import { ESLint } from "eslint"

import { getConfiguration } from "../src/index"

type ConfigurationOptions = Parameters<typeof getConfiguration>[0]
type FlatConfig = ReturnType<typeof getConfiguration>["configs"]["recommended"]

export const fixturesDirectory = path.join(__dirname, "fixtures")

/**
 * Lints one fixture with the shared configuration, as a consumer would use it.
 * `otherConfigs` stands for whatever else the consumer has in their config file.
 */
export const lintFixture = async (
  fixture: string,
  options: Partial<ConfigurationOptions> = {},
  otherConfigs: FlatConfig = []
) => {
  const { configs } = getConfiguration({
    tsconfigRootDir: __dirname,
    project: undefined,
    allowDefaultProject: undefined,
    ...options,
  })

  const eslint = new ESLint({
    overrideConfigFile: true,
    overrideConfig: [...otherConfigs, ...configs.recommended] as ESLint.Options["overrideConfig"],
    cwd: path.resolve(__dirname, ".."),
  })

  const [result] = await eslint.lintFiles([path.join(fixturesDirectory, fixture)])

  // A file that fails to parse reports no rule violations, so without this check a test that
  // expects no violations would pass without any rule having run.
  const parsingErrors = result.messages.filter((message) => message.fatal)
  if (parsingErrors.length > 0) {
    throw new Error(`${fixture}: ${parsingErrors.map(({ message }) => message).join("\n")}`)
  }

  return result.messages.map(({ ruleId }) => ruleId)
}
