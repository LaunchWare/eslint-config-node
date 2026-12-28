import { execFile } from "node:child_process"
import { cp, mkdtemp, readFile, readdir, rm } from "node:fs/promises"
import os from "node:os"
import path from "node:path"
import { promisify } from "node:util"

const run = promisify(execFile)

const distDirectory = path.join(__dirname, "../../dist")

// `pnpm test:install` passes its own settings to child processes through npm_ variables. A
// project that installs the package would not have them.
const env = Object.fromEntries(
  Object.entries(process.env).filter(([name]) => !name.toLowerCase().startsWith("npm_"))
) as NodeJS.ProcessEnv

const installCommands = {
  npm: ["install", "--save-dev", "--strict-peer-deps", "--no-audit", "--no-fund"],
  pnpm: ["add", "--save-dev"],
}

let workDirectory: string
let tarball: string

beforeAll(async () => {
  workDirectory = await mkdtemp(path.join(os.tmpdir(), "eslint-config-node-install-"))
  await run("pnpm", ["pack", "--pack-destination", workDirectory], { cwd: distDirectory })
  const [file] = (await readdir(workDirectory)).filter((name) => name.endsWith(".tgz"))
  tarball = path.join(workDirectory, file)
}, 60_000)

afterAll(async () => {
  await rm(workDirectory, { recursive: true, force: true })
})

const installedVersion = async (project: string, name: string) =>
  JSON.parse(await readFile(path.join(project, "node_modules", name, "package.json"), "utf8"))
    .version

/** The rules ESLint's own command line reports for each file, by file name. */
const lint = async (project: string) => {
  const eslint = path.join(project, "node_modules/eslint/bin/eslint.js")
  const { stdout } = await run(process.execPath, [eslint, "--format", "json", "src"], {
    cwd: project,
    env,
  }).catch((error) => {
    // ESLint exits with 1 when it reports an error, and with 2 when it cannot run.
    if (error.code === 1) return error
    throw error
  })

  const results: { filePath: string; messages: { ruleId: string | null }[] }[] = JSON.parse(stdout)
  return Object.fromEntries(
    results.map(({ filePath, messages }) => [
      path.basename(filePath),
      messages.map(({ ruleId }) => ruleId),
    ])
  )
}

describe("installation", () => {
  // The oldest supported versions, then the newest on each major version of ESLint.
  test.concurrent.each([
    { manager: "npm", eslint: "9.0.0", typescript: "5.0.2", resolver: "3.10.1" },
    { manager: "npm", eslint: "^9.0.0", typescript: "~6.0.0", resolver: "^4.0.0" },
    { manager: "pnpm", eslint: "^9.0.0", typescript: "~6.0.0", resolver: "^4.0.0" },
    { manager: "npm", eslint: "^10.0.0", typescript: "~6.0.0", resolver: "^4.0.0" },
    { manager: "pnpm", eslint: "^10.0.0", typescript: "~6.0.0", resolver: "^4.0.0" },
  ] as const)(
    "installs and lints with $manager, ESLint $eslint, TypeScript $typescript and resolver $resolver",
    async ({ manager, eslint, typescript, resolver }) => {
      const project = await mkdtemp(path.join(workDirectory, `${manager}-`))
      await cp(path.join(__dirname, "project"), project, { recursive: true })

      const { stdout } = await run(
        manager,
        [
          ...installCommands[manager],
          tarball,
          `eslint@${eslint}`,
          `typescript@${typescript}`,
          `eslint-import-resolver-typescript@${resolver}`,
          "eslint-plugin-import-x@^4.16.0",
          "typescript-eslint@^8.58.0",
        ],
        { cwd: project, env }
      )

      // npm stops at a peer conflict. pnpm only reports it, even with its strict setting.
      expect(stdout).not.toContain("Issues with peer dependencies")

      const major = (range: string) => range.replace(/^\D/, "").split(".")[0]
      expect(major(await installedVersion(project, "eslint"))).toBe(major(eslint))
      expect(major(await installedVersion(project, "typescript"))).toBe(major(typescript))
      expect(await lint(project)).toEqual({
        "accepted.ts": [],
        "reported.ts": ["import-x/no-default-export"],
      })
    },
    110_000
  )
})
