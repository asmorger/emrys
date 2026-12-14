// The test adapter of emrys for the stack @@stack@@: Serenity/JS specifications on Playwright Test,
// in specs/@@stack@@. emrys wrote it from the template serenity-js. It belongs to the team now:
// emrys does not update it. Node 22.18 or later runs it with no other tool, and emrys starts it
// from the repository root:
//   node tools/adapters/@@stack@@.ts results <feature>
//     One line for each specification of the feature: passed, failed or pending, a tab, and its
//     sentence. A stub, it.fixme('<sentence>', async () => {}), is pending.
//   node tools/adapters/@@stack@@.ts render <feature> pending|all|tests
//     The pending specifications, or all of them, as Markdown. "tests" prints nothing: this stack
//     has only specifications.
//   node tools/adapters/@@stack@@.ts report [feature]
//     Runs the specifications with the configuration of the project, whose Serenity/JS HTML
//     reporter writes the report for a person, and prints "feature" or "all", a tab, and its path.
//   node tools/adapters/@@stack@@.ts install
//     Installs the packages of the project, and the browser of Playwright.
// A describe carries the feature id as a tag: describe('<title>', { tag: '@<id>' }, () => ...).
// Exit 0 when the specifications ran, whatever their results. Exit 1 when they could not run.
import { spawnSync } from "node:child_process";
import { existsSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";

const project = "specs/@@stack@@";
const page = `${project}/reports/serenity-js/index.html`;
// Node starts the command line of Playwright itself: on Windows, npx is a script.
const playwright = resolve(project, "node_modules", "@playwright", "test", "cli.js");

type Spec = { result: string; sentence: string; group: string };

const [question, feature, only] = process.argv.slice(2);
if (question === "install") install();
else if (question === "results" && feature) {
  for (const spec of run(feature)) console.log(`${spec.result}\t${spec.sentence}`);
} else if (question === "render" && feature && ["pending", "all", "tests"].includes(only)) {
  if (only !== "tests") render(run(feature), only === "all");
} else if (question === "report") report(feature);
else stop(2, "Use: node tools/adapters/@@stack@@.ts results <feature> | render <feature> pending|all|tests | report [feature] | install");

// Runs the specifications that carry the tag of the feature, with the JSON reporter of Playwright:
// on the command line, it replaces the reporters of the configuration.
function run(id: string): Spec[] {
  if (!existsSync(playwright)) stop(1, `@@stack@@ adapter: Playwright is not installed. Run: emrys stack install @@stack@@`);
  const ran = spawnSync(process.execPath, [playwright, "test", ...grep(id), "--reporter=json", "--pass-with-no-tests"], {
    cwd: project,
    encoding: "utf8",
    stdio: ["ignore", "pipe", "inherit"],
    maxBuffer: 256 * 1024 * 1024,
  });
  let report;
  try {
    report = JSON.parse(ran.stdout);
  } catch {
    stop(1, `@@stack@@ adapter: the specifications did not run. Try: cd ${project} && npx playwright test`);
  }
  if ((report.errors ?? []).length > 0 && (report.suites ?? []).length === 0) {
    for (const error of report.errors) console.error(error.message ?? error);
    stop(1, `@@stack@@ adapter: the specifications did not run. Try: cd ${project} && npx playwright test`);
  }
  const specs: Spec[] = [];
  // The suites at the top are the files. A describe in a file is a group; a test with no describe
  // has the name of its file as its group.
  const walk = (suite: any, groups: string[]) => {
    for (const spec of suite.specs ?? []) {
      if (!(spec.tags ?? []).includes(id)) continue;
      const statuses = (spec.tests ?? []).map((test: any) => test.status);
      const result = statuses.every((status: string) => status === "skipped")
        ? "pending"
        : statuses.some((status: string) => status === "unexpected")
          ? "failed"
          : "passed";
      specs.push({ result, sentence: spec.title, group: (groups.length > 0 ? groups : [suite.title]).join(": ") });
    }
    for (const child of suite.suites ?? []) walk(child, [...groups, child.title]);
  };
  for (const file of report.suites ?? []) walk(file, []);
  return specs;
}

// A tag is a word: @stack must not run @stack-templates.
function grep(id: string): string[] {
  return ["--grep", `@${id.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}(?![\\w-])`];
}

function render(specs: Spec[], all: boolean) {
  const groups = new Map<string, Spec[]>();
  for (const spec of specs) {
    if (!all && spec.result !== "pending") continue;
    if (!groups.has(spec.group)) groups.set(spec.group, []);
    groups.get(spec.group)!.push(spec);
  }
  for (const [group, list] of groups) {
    console.log(`## @@stack@@: ${group}\n`);
    for (const spec of list) console.log(`- ${spec.sentence}${all && spec.result === "pending" ? " (pending)" : ""}`);
    console.log("");
  }
}

// The reporters of the configuration write the Serenity/JS report. The folder reports is ignored
// by git.
function report(id: string | undefined) {
  if (!existsSync(playwright)) stop(1, `@@stack@@ adapter: Playwright is not installed. Run: emrys stack install @@stack@@`);
  rmSync(join(project, "reports", "serenity-js"), { recursive: true, force: true });
  spawnSync(process.execPath, [playwright, "test", ...(id ? grep(id) : []), "--pass-with-no-tests"], {
    cwd: project,
    stdio: ["ignore", 2, 2],
  });
  if (!existsSync(page)) stop(1, `@@stack@@ adapter: Serenity/JS wrote no report. Is its HTML reporter in ${project}/playwright.config.ts?`);
  console.log(`${id ? "feature" : "all"}\t${page}`);
}

// npm is a script on Windows, which only a shell starts. The words are fixed, so the shell is safe.
function install() {
  const shell = process.platform === "win32";
  const npm = spawnSync("npm", [existsSync(join(project, "package-lock.json")) ? "ci" : "install"], {
    cwd: project,
    stdio: ["ignore", 2, 2],
    shell,
  });
  if (npm.status !== 0) stop(1, `@@stack@@ adapter: npm could not install the packages of ${project}. Does its package.json exist? See tools/adapters/@@stack@@.md.`);
  const browser = spawnSync(process.execPath, [playwright, "install", "chromium"], {
    cwd: project,
    stdio: ["ignore", 2, 2],
  });
  if (browser.status !== 0) stop(1, "@@stack@@ adapter: Playwright could not install its browser.");
  console.log("The packages and the browser of @@stack@@ are installed.");
}

function stop(code: number, text: string): never {
  console.error(text);
  process.exit(code);
}
