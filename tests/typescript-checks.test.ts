import { lintFixture } from "./lint-fixture"

describe("rules that TypeScript files check another way", () => {
  test("accepts names that type packages declare", async () => {
    expect(await lintFixture("typescript-checks/declared-by-types.ts")).toEqual([])
  })

  test("reports an unused variable in TypeScript once", async () => {
    expect(await lintFixture("configuration/unused-variable.ts")).toEqual([
      "@typescript-eslint/no-unused-vars",
    ])
  })

  test("still reports an undefined name in JavaScript", async () => {
    expect(await lintFixture("typescript-checks/undefined-name.js")).toEqual(["no-undef"])
  })

  test("still reports an unused variable in JavaScript", async () => {
    expect(await lintFixture("typescript-checks/unused-variable.js")).toEqual(["no-unused-vars"])
  })
})
