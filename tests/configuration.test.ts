import path from "node:path"

import { plugin as tsEslintPlugin } from "typescript-eslint"

import { lintFixture } from "./lint-fixture"

const fixture = "configuration/unused-variable.ts"
const unusedVariableRule = "@typescript-eslint/no-unused-vars"

describe("getConfiguration", () => {
  test("works without any other configuration", async () => {
    expect(await lintFixture(fixture)).toContain(unusedVariableRule)
  })

  test("works beside a configuration that registers the same typescript-eslint plugin", async () => {
    const otherConfig = { plugins: { "@typescript-eslint": tsEslintPlugin } }

    expect(await lintFixture(fixture, {}, [otherConfig])).toContain(unusedVariableRule)
  })

  test.each([
    ["a path", path.join(__dirname, "tsconfig.json")],
    ["a list of paths", [path.join(__dirname, "tsconfig.json")]],
    ["true", true],
    ["false", false],
    ["null", null],
  ])("lints TypeScript files when project is %s", async (_description, project) => {
    expect(await lintFixture(fixture, { project })).toContain(unusedVariableRule)
  })
})
