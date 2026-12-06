// The test adapter of emrys for its two stacks: "engine" is the specifications in specs/test/core,
// "client" is the ones in specs/test/command. It needs no shell.
//   node tools/adapters/emrys.mjs <engine|client> results <feature>
//     Prints one line for each specification of the feature:
//     passed<TAB>name   failed<TAB>name   pending<TAB>name
//   node tools/adapters/emrys.mjs <engine|client> render <feature> [pending|all]
//     Prints the sentences of the feature as Markdown: the stubs, or all.
//   node tools/adapters/emrys.mjs engine render <feature> tests
//     Prints the tests in specs/test/unit that carry the feature id (engine record 0014):
//     "## Tests: <group>", or "## Recorded cases: <command>" for a group "The cases of <command>",
//     with each case one time (the test with Windows line endings is left out).
// It builds emrys for Node, runs the tests of the suite one time, and reads the JSON report of
// dream_test. A specification carries the feature id as a tag. A stub has the status "pending".
// With "--report <file>" first, it reads that report, a path from the root, and runs nothing: the
// specifications of the adapter use it, because a run of the tests cannot start a second one.
// A specification file that does not compile stops both commands.
// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../", import.meta.url));
const stacks = { engine: ["core", "Core"], client: ["command", "Command line"] };

const words = process.argv.slice(2);
const recorded = words[0] === "--report" ? words.splice(0, 2)[1] : null;
const [stack, mode, feature, only = "pending"] = words;
const [suite, label] = only === "tests" ? ["unit", "Tests"] : stacks[stack] ?? [];
if (!stacks[stack] || !["results", "render"].includes(mode) || !feature) {
  stop(2, "Use: tools/adapters/<engine|client> results <feature> | render <feature> [pending|all|tests]");
}

const report = recorded ? readFileSync(`${root}${recorded}`, "utf8") : ran();
if (!report) stop(1, `${suite} adapter: the specifications did not run. Try: (cd specs && gleam test)`);

const tests = JSON.parse(report).tests.filter((t) => t.full_name[0] === suite && t.tags.includes(feature));

if (mode === "results") {
  for (const t of tests) {
    const result = t.status === "passed" || t.status === "pending" ? t.status : "failed";
    console.log(`${result}\t${t.full_name.slice(1).join(": ")}`);
  }
} else if (only === "tests") {
  const cases = "The cases of ";
  const script = "answers as recorded: ";
  const groups = new Map();
  for (const t of tests) {
    const group = t.full_name.slice(1, -1).join(": ");
    const isCases = group.startsWith(cases);
    if (isCases && !t.name.startsWith(script)) continue;
    const heading = isCases ? `Recorded cases: ${group.slice(cases.length)}` : `Tests: ${group}`;
    if (!groups.has(heading)) groups.set(heading, []);
    groups.get(heading).push(isCases ? t.name.slice(script.length) : t.name);
  }
  const order = (heading) => (heading.startsWith("Tests: ") ? `0${heading}` : `1${heading}`);
  for (const heading of [...groups.keys()].sort((a, b) => order(a).localeCompare(order(b)))) {
    console.log(`## ${heading}\n`);
    for (const name of groups.get(heading)) console.log(`- ${name}`);
    console.log("");
  }
} else {
  const groups = new Map();
  for (const t of tests) {
    if (only !== "all" && t.status !== "pending") continue;
    const group = t.full_name.slice(1, -1).join(": ");
    if (!groups.has(group)) groups.set(group, []);
    groups.get(group).push(t);
  }
  for (const [group, list] of groups) {
    console.log(`## ${label}: ${group}\n`);
    for (const t of list) console.log(`- ${t.name}${only === "all" && t.status === "pending" ? " (pending)" : ""}`);
    console.log("");
  }
}

// Builds emrys for Node, and its release file, and runs the tests of the suite: the last line of
// JSON is the report. The specifications of packaging run the release file (client record 0002).
function ran() {
  const build = spawnSync(process.execPath, [`${root}tools/bundle`], {
    cwd: root,
    stdio: ["ignore", "ignore", "inherit"],
  });
  if (build.status !== 0) {
    stop(1, `${suite} adapter: the Node build failed. Try: node tools/bundle`);
  }
  const run = spawnSync("gleam", ["test", "--", "--json", "--only", suite], {
    cwd: `${root}specs`,
    stdio: ["ignore", "pipe", "ignore"],
    encoding: "utf8",
    maxBuffer: 256 * 1024 * 1024,
  });
  return (run.stdout ?? "").split(/\r?\n/).filter((line) => line.startsWith("{")).at(-1);
}

function stop(code, text) {
  console.error(text);
  process.exit(code);
}
