import { lintFixture } from "./lint-fixture"

describe("unused names", () => {
  test("accepts an underscore on a parameter, a caught error and an array destructuring element", async () => {
    expect(await lintFixture("unused-names/accepted.ts")).toEqual([])
  })

  test("accepts a property that is named to leave it out of a rest object", async () => {
    expect(await lintFixture("unused-names/rest-sibling.ts")).toEqual([])
  })

  test.each(["variable", "import"])("reports an unused %s that starts with an underscore", async (kind) => {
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
