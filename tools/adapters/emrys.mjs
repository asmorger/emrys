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
//   node tools/adapters/emrys.mjs <engine|client> report [feature]
//     Runs the tests of the suite that carry the feature id, or all of them with no feature, and has
//     the runner write the BDD report of dream_test, the one a person reads, to a file under
//     specs/build/reports, which git ignores (engine record 0031). Prints "feature" or "all", a tab,
//     and the path of the file from the root. It deletes the file first, so an old report is never
//     named.
// It builds emrys for Node, runs the tests of the suite one time, and reads the JSON report of
// dream_test. A specification carries the feature id as a tag. A stub has the status "pending".
// With "--report <file>" first, it reads that report, a path from the root, and runs nothing: the
// specifications of the adapter use it, because a run of the tests cannot start a second one. For
// the question "report", it then names the report already at its place, and fails when there is none.
// The variable EMRYS_ADAPTER_REPORT, a path from the root, does the same as "--report" for the
// questions "results" and "render": a tool that asks about each feature, such as the generator of
// the documentation site, runs the tests one time, and names their report there.
// A specification file that does not compile stops both commands.
// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync, rmSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../", import.meta.url));
const stacks = { engine: ["core", "Core"], client: ["command", "Command line"] };

const words = process.argv.slice(2);
const option = words[0] === "--report" ? words.splice(0, 2)[1] : null;
const [stack, mode, feature, only = "pending"] = words;
const recorded = option ?? (mode === "report" ? null : process.env.EMRYS_ADAPTER_REPORT || null);
if (stacks[stack] && mode === "report") named(stack, feature);
const [suite, label] = only === "tests" ? ["unit", "Tests"] : stacks[stack] ?? [];
if (!stacks[stack] || !["results", "render"].includes(mode) || !feature) {
  stop(2, "Use: tools/adapters/<engine|client> results <feature> | render <feature> [pending|all|tests] | report [feature]");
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
  built(suite);
  const run = spawnSync("gleam", ["test", "--", "--json", "--only", suite], {
    cwd: `${root}specs`,
    stdio: ["ignore", "pipe", "ignore"],
    encoding: "utf8",
    maxBuffer: 256 * 1024 * 1024,
  });
  return (run.stdout ?? "").split(/\r?\n/).filter((line) => line.startsWith("{")).at(-1);
}

// The answer to the question "report": the runner writes the report of a person, with only the
// tests that carry the feature id when there is one. The path is from the folder specs for the runner.
function named(stack, feature) {
  const [suite] = stacks[stack];
  const place = feature ? `build/reports/${stack}/${feature}.txt` : `build/reports/${stack}.txt`;
  const file = `${root}specs/${place}`;
  if (!recorded) {
    rmSync(file, { force: true });
    built(suite);
    const tag = feature ? ["--tag", feature] : [];
    spawnSync("gleam", ["test", "--", "--only", suite, ...tag, "--report", place], {
      cwd: `${root}specs`,
      stdio: "ignore",
    });
  }
  if (!existsSync(file)) stop(1, `${suite} adapter: the tests wrote no report. Try: (cd specs && gleam test)`);
  console.log(`${feature ? "feature" : "all"}\tspecs/${place}`);
  process.exit(0);
}

function built(suite) {
  const build = spawnSync(process.execPath, [`${root}tools/bundle`], {
    cwd: root,
    stdio: ["ignore", "ignore", "inherit"],
  });
  if (build.status !== 0) {
    stop(1, `${suite} adapter: the Node build failed. Try: node tools/bundle`);
  }
}

function stop(code, text) {
  console.error(text);
  process.exit(code);
}
