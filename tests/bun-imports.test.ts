import { lintFixture } from "./lint-fixture"

describe("Bun imports", () => {
  test("accepts Bun's modules and groups them with the built-ins", async () => {
    expect(await lintFixture("bun-imports/bun.ts")).toEqual([])
  })

  test("accepts Node modules that Bun does not have", async () => {
    expect(await lintFixture("bun-imports/node.ts")).toEqual([])
  })

  test("still reports a package that does not exist", async () => {
    expect(await lintFixture("bun-imports/missing.ts")).toEqual(["import-x/no-unresolved"])
  })
})
