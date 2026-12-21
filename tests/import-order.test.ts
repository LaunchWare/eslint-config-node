import fs from "node:fs"
import path from "node:path"

import { fixturesDirectory, lintFixture } from "./lint-fixture"

const fixturesIn = (directory: string) =>
  fs
    .readdirSync(path.join(fixturesDirectory, directory))
    .filter((file) => file.endsWith(".ts"))
    .map((file) => path.join(directory, file))

describe("import order", () => {
  test.each(fixturesIn("import-order/correct"))("accepts %s", async (fixture) => {
    expect(await lintFixture(fixture)).not.toContain("import-x/order")
  })

  test.each(fixturesIn("import-order/incorrect"))("rejects %s", async (fixture) => {
    expect(await lintFixture(fixture)).toContain("import-x/order")
  })
})
