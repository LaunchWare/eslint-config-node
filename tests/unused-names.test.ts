import { lintFixture } from "./lint-fixture"

describe("unused names that start with an underscore", () => {
  test("accepts a parameter, a caught error and an array destructuring element", async () => {
    expect(await lintFixture("unused-names/accepted.ts")).toEqual([])
  })

  test.each(["variable", "import"])("reports an unused %s", async (kind) => {
    expect(await lintFixture(`unused-names/${kind}.ts`)).toEqual([
      "@typescript-eslint/no-unused-vars",
    ])
  })

  test("reports an unused parameter without an underscore", async () => {
    expect(await lintFixture("unused-names/parameter.ts")).toEqual([
      "@typescript-eslint/no-unused-vars",
    ])
  })
})
