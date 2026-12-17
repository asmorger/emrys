#!/usr/bin/env node
// Checks a template of a stack on its sample project (engine record 0039): in a new folder, it runs
// emrys init, emrys stack new sample <template>, copies the files of tools/samples/<template> that
// an agent creates from the prompt, then runs emrys stack install sample and emrys ready, asks the
// adapter for the results of the feature "advance", and makes the report of a person. It fails at
// the first answer that is not the expected one. The workflow samples.yml runs it on Linux and
// Windows, and tools/release-macos on a Mac (engine record 0050); the specifications of emrys
// cannot, because they need no .NET and no Playwright.
//
// Usage: node tools/samples/check.mjs <bobcat|serenity-js|dream_test> [folder]
// With a folder, the specification project is there: emrys stack new ... --folder <folder>.
// It needs the Node build of emrys: (cd app && gleam build --target javascript).
import { spawnSync } from "node:child_process";
import { cpSync, mkdirSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const repository = fileURLToPath(new URL("../../", import.meta.url));
const emrys = join(repository, "app", "bin", "emrys.mjs");

// What the adapter of each template answers for the feature "advance" of its sample. A failing
// Acceptance specification of Bobcat is pending (the brief add-a-known-stack, row 8).
const common = ["passed\t1 and 2 make 3", "failed\ta failing specification", "pending\ta pending specification"];
const expected = {
  bobcat: [...common, "pending\tan acceptance specification that fails"],
  "serenity-js": common,
  dream_test: common,
};

const [template, folder = "specs/sample"] = process.argv.slice(2);
if (!expected[template]) stop(`Use: node tools/samples/check.mjs <${Object.keys(expected).join("|")}>`);

const root = mkdtempSync(join(tmpdir(), `emrys-sample-${template}-`));
console.log(`sample ${template} in ${root}`);

run("git", ["init", "-q", "-b", "main"]);
run("git", ["config", "user.name", "emrys sample"]);
run("git", ["config", "user.email", "sample@example.com"]);
expect(emrysRun(["init"]), 0, "Next: emrys ready");
const added = emrysRun(["stack", "new", "sample", template, ...(process.argv[3] ? ["--folder", folder] : [])]);
expect(added, 0, "Next: give tools/adapters/sample.md to an agent");

// The migration writes a file directly in the root. Windows refuses to create the folder "/"
// (finding 2026-12-17-windows-refuses-a-write-at-the-root).
const old = mkdtempSync(join(tmpdir(), "emrys-old-settings-"));
mkdirSync(join(old, "docs"));
mkdirSync(join(old, "tools"));
writeFileSync(join(old, "docs", "feature-map.yml"), "features: []\n");
writeFileSync(join(old, "tools", "settings.env"), "NOW_LIMIT=2\n");
expect(emrysRun(["settings", "migrate"], old), 0, "ok    deleted tools/settings.env");

// What an agent creates from the prompt.
expect(emrysRun(["check"]), 0, "is the example of a template. It waits for the first feature");
const sample = join(repository, "tools", "samples", template);
cpSync(join(sample, "specs", "sample"), join(root, folder), { recursive: true });
cpSync(sample, root, { recursive: true, filter: (path) => path !== join(sample, "specs") });

// The sample has one stack, a map with its features, a model and a gate that passes.
// In TOML, a setting of the repository is above the first table. The default stacks, engine and
// client, are the tables before the table of the sample.
const settings = join(root, "emrys.toml");
const [top, ...tables] = readFileSync(settings, "utf8").split(/^\[\[stacks\]\]\r?\n/m);
const table = tables.find((one) => one.startsWith("name = 'sample'"));
if (!table) stop("stack new wrote no table for the stack sample.");
writeFileSync(settings, `${top}\ngate = 'git status'\nmodel_folder = 'docs/architecture'\n\n[[stacks]]\n${table}`);
writeFileSync(
  join(root, "docs", "feature-map.yml"),
  ["example", "advance", "advance-more"]
    .map((id) => `  - id: ${id}\n    name: ${id}\n    outcome: The sample runs.\n    horizon: now\n    after: []\n`)
    .reduce((map, feature) => map + feature, "features:\n"),
);
mkdirSync(join(root, "docs", "architecture"), { recursive: true });
writeFileSync(join(root, "docs", "architecture", "model.c4"), "model {}\n");
run("git", ["add", "-A"]);
run("git", ["commit", "-q", "-m", "The sample"]);

expect(emrysRun(["stack", "install", "sample"]), 0, "installed the tools of sample");
expect(emrysRun(["ready"]), 0, "The repository is ready.");

const results = adapter(["results", "advance"]);
const lines = results.split(/\r?\n/).filter((line) => line !== "").sort();
const wanted = [...expected[template]].sort();
if (JSON.stringify(lines) !== JSON.stringify(wanted)) {
  stop(`The results of advance are:\n${lines.join("\n")}\nand not:\n${wanted.join("\n")}`);
}
console.log("ok    the adapter gives the results of advance");

expect(emrysRun(["report", "tests", "advance"]), 0, "advance");
console.log(`ok    the template ${template} works on its sample`);

function emrysRun(words, folder = root) {
  const ran = spawnSync(process.execPath, [emrys, ...words], { cwd: folder, encoding: "utf8" });
  console.log(`$ emrys ${words.join(" ")}\n${ran.stdout}${ran.stderr}`);
  return ran;
}

function expect(ran, status, text) {
  if (ran.status !== status || !`${ran.stdout}${ran.stderr}`.includes(text)) {
    stop(`Expected exit code ${status} and "${text}", and got exit code ${ran.status}.`);
  }
}

// The command of the adapter, from the settings that stack new wrote, in the folder of the stack.
function adapter(words) {
  const value = (name) => (table.match(new RegExp(`^${name} = '(.*)'\\r?$`, "m")) ?? [])[1];
  const [program, ...rest] = value("adapter").split(" ");
  const folder = join(root, value("root") ?? ".");
  const ran = spawnSync(program, [...rest, ...words], { cwd: folder, encoding: "utf8", shell: false });
  if (ran.status !== 0) stop(`The adapter did not run:\n${ran.stderr}`);
  return ran.stdout;
}

function run(program, words) {
  const ran = spawnSync(program, words, { cwd: root, encoding: "utf8" });
  if (ran.status !== 0) stop(`${program} ${words.join(" ")} failed:\n${ran.stderr}`);
}

function stop(text) {
  console.error(`FAIL  ${text}`);
  process.exit(1);
}
