// The gate of the architecture model (engine records 0015, 0016 and 0017). It needs no shell.
//   node tools/architecture/check.mjs
// 1. Validates docs/architecture with the LikeC4 command line of package.json.
// 2. Reads the model as JSON, and compares it with the imports of the Gleam code:
//    - a container with "paths" owns the files under those paths;
//    - an import of a module of another container needs a relation between the two;
//    - a container with "uses" may import only modules that start with one of its words.
// 3. Compares each dynamic view with the kind of work of the core (engine record 0008), as the
//    Node build of emrys gives it (run after the build):
//    - a decision is a step from a person to the agent whose label is a status of the kind, or
//      "approved". The decisions of a view come in the order of the statuses, with none skipped;
//      "approved" comes after the last status;
//    - the person of a decision is named in the line "who" of the step of the status before it
//      (for "approved": of the last status);
//    - a person who merges ("<person> -> git 'merges ...'") is named in the line "who" of the
//      last status when it waits for a merge;
//    - a step "command -> git" says only what `emrys brief advance` does at the decision before it
//      ("creates <branch>", "commits", "merges <branch>", "does not merge"), as the Node build
//      prints it on a repository in memory (advance.mjs). A view may leave an action out. After a
//      person merges, the next advance is the one after the merge. A view whose title has
//      "pull_requests = true" runs with that setting.
//    - each "emrys <words>" in the label of a step or of a relation fits a form that `emrys help`
//      prints (commands.mjs).
// The model and the core state the rules. This file has no list of its own.
// Not checked yet: relations to systems outside the code.
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, readdirSync, statSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, relative, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { actions, said } from "./advance.mjs";
import { fits, forms, named } from "./commands.mjs";

const root = fileURLToPath(new URL("../../", import.meta.url));
const cli = join(root, "node_modules", "likec4", "bin", "likec4.mjs");
if (!existsSync(cli)) stop("The LikeC4 command line is not installed. Run: npm ci");

const run = (args) =>
  spawnSync(process.execPath, [cli, ...args], { cwd: root, encoding: "utf8" });

const valid = run(["validate", "docs/architecture"]);
if (valid.status !== 0) stop(`The model is not valid:\n${valid.stdout}${valid.stderr}`);

const out = join(mkdtempSync(join(tmpdir(), "emrys-model-")), "model.json");
const exported = run(["export", "json", "docs/architecture", "-o", out, "--skip-layout"]);
if (exported.status !== 0 || !existsSync(out)) stop(`The export failed:\n${exported.stderr}`);
const model = JSON.parse(readFileSync(out, "utf8"));

const words = (text) => (text ?? "").split(/\s+/).filter(Boolean);
const containers = Object.values(model.elements)
  .filter((e) => e.metadata?.paths)
  .map((e) => ({ id: e.id, paths: words(e.metadata.paths), uses: e.metadata.uses ? words(e.metadata.uses) : null }));
const related = new Set(
  Object.values(model.relations).map((r) => `${r.source.model} ${r.target.model}`),
);

const owner = (file) =>
  containers
    .flatMap((c) => c.paths.map((p) => ({ c, p })))
    .filter(({ p }) => file === p || file.startsWith(p.endsWith("/") ? p : `${p}/`))
    .sort((a, b) => b.p.length - a.p.length)[0]?.c;

const files = (dir) =>
  readdirSync(join(root, dir)).flatMap((name) => {
    const path = `${dir}/${name}`;
    if (name === "build" || name === "node_modules") return [];
    return statSync(join(root, path)).isDirectory() ? files(path) : [path];
  });

const faults = [];
faults.push(...await viewFaults());
for (const file of files("app/src").filter((f) => f.endsWith(".gleam"))) {
  const from = owner(file);
  if (!from) {
    faults.push(`${file} belongs to no container of the model.`);
    continue;
  }
  const text = code(readFileSync(join(root, file), "utf8"));
  for (const [, module] of text.matchAll(/^import\s+([a-z0-9_/]+)/gm)) {
    const target = owner(`app/src/${module}.gleam`);
    if (target) {
      if (target !== from && !related.has(`${from.id} ${target.id}`)) {
        faults.push(`${file} imports ${module}, and the model has no relation from ${from.id} to ${target.id}.`);
      }
    } else if (from.uses && !from.uses.some((u) => module === u || module.startsWith(u.endsWith("/") ? u : `${u}/`))) {
      faults.push(`${file} imports ${module}, which the model does not list in "uses" of ${from.id}.`);
    }
  }
}

// The text of a Gleam file with no string and no comment, and the same lines: a line "import" in
// a string, such as a template of a stack in a module of the core, is not an import.
function code(text) {
  let out = "";
  let state = "code";
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (state === "string") {
      if (c === "\\") i++;
      else if (c === '"') state = "code";
      else if (c === "\n") out += c;
    } else if (state === "comment") {
      if (c === "\n") {
        state = "code";
        out += c;
      }
    } else if (c === '"') state = "string";
    else if (c === "/" && text[i + 1] === "/") state = "comment";
    else out += c;
  }
  return out;
}

if (faults.length > 0) {
  for (const f of faults) console.log(`FAIL  ${f}`);
  process.exit(1);
}
const views = Object.values(model.views).filter((v) => v._type === "dynamic").length;
console.log(
  `ok    the model is valid, the imports of app/src agree with it (${containers.length} containers), and ${views} dynamic views agree with the kind of the core`,
);

// The faults of the dynamic views against the statuses and the steps of the core.
async function viewFaults() {
  const built = join(root, "app", "build", "dev", "javascript");
  const core = join(built, "emrys", "emrys", "feature_work.mjs");
  if (!existsSync(core)) return ["The Node build of emrys is missing. Run: (cd app && gleam build --target javascript)"];
  const url = (path) => new URL(`file://${path.split(sep).join("/")}`).href;
  const work = await import(url(core));
  const kinds = await import(url(join(built, "emrys", "emrys", "kind.mjs")));
  const kind = work.shape();
  const statuses = kinds.names(kind).toArray();
  const all = kinds.statuses(kind).toArray();
  const who = (status, waits) => {
    const found = all.find((each) => each.name === status);
    // A view with a merge by a person is a view of a repository with pull requests.
    return found ? found.step("x", kinds.planning(!waits, true)).who.toLowerCase() : "";
  };
  const last = statuses.at(-1);
  const persons = new Map(
    Object.values(model.elements).filter((e) => e.kind === "actor").map((e) => [e.id, e.title]),
  );
  const found = [];
  for (const view of Object.values(model.views).filter((v) => v._type === "dynamic")) {
    let before = null;
    let decision = null;
    const pullRequests = (view.title ?? "").includes("pull_requests = true");
    for (const id of view.flow ?? view.edges.map((e) => e.id)) {
      const step = view.edges.find((e) => e.id === id);
      if (step && step.source === "emrys.command" && step.target === "git") {
        const label = (step.label ?? "").trim();
        if (decision === null) {
          found.push(`view ${view.id}: "${label}" comes before any decision, so no advance does it.`);
          continue;
        }
        const done = (await actions(built, decision, pullRequests)).found;
        const extra = [...said(label)].filter((a) => !done.has(a));
        const merges = [...done].some((a) => a.startsWith("merges"));
        if (/does not merge/.test(label) && merges) extra.push("does not merge");
        if (extra.length > 0) {
          const what = done.size > 0 ? [...done].join(", ") : "nothing to git";
          found.push(`view ${view.id}: after "${decision}", the view says "${extra.join(", ")}", and emrys brief advance does: ${what}.`);
        }
        continue;
      }
      if (!step || !persons.has(step.source)) continue;
      const person = persons.get(step.source);
      const label = (step.label ?? "").trim();
      const at = label === "approved" ? statuses.length : statuses.indexOf(label);
      if (step.target === "agent" && at > 0) {
        if (before !== null && at !== before + 1) {
          found.push(`view ${view.id}: "${label}" comes after "${before === statuses.length ? "approved" : statuses[before]}", and the kind has another order: ${statuses.join(", ")}, approved.`);
        }
        const line = who(statuses[at - 1], false);
        if (!line.includes(person.toLowerCase())) {
          found.push(`view ${view.id}: ${person} decides "${label}", and the step of "${statuses[at - 1]}" names another person: ${line}`);
        }
        before = at;
        decision = label;
      } else if (step.target === "git" && label.startsWith("merges")) {
        decision = "merged";
        const line = who(last, true);
        if (!line.includes(person.toLowerCase())) {
          found.push(`view ${view.id}: ${person} ${label}, and the step of "${last}", waiting for a merge, names another person: ${line}`);
        }
      }
    }
  }
  const usage = await forms(built);
  const labels = [
    ...Object.values(model.relations).map((r) => ({ where: `relation ${r.source.model} -> ${r.target.model}`, label: r.title })),
    ...Object.values(model.views)
      .filter((v) => v._type === "dynamic")
      .flatMap((v) => v.edges.map((e) => ({ where: `view ${v.id}`, label: e.label }))),
  ];
  for (const { where, label } of labels) {
    for (const words of named(label ?? "")) {
      if (!usage.some((form) => fits(words, form))) {
        found.push(`${where}: "emrys ${words.join(" ")}" is not a form of emrys help.`);
      }
    }
  }
  return found;
}

function stop(text) {
  console.log(`FAIL  ${text}`);
  process.exit(1);
}
