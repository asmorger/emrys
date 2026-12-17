// What `emrys brief advance` does to git at each decision, from the Node build of emrys: the gate
// runs the command on a repository in memory, with a small git that answers its questions, and
// reads the lines that it prints ("created the branch", "committed on", "merged ... into main").
// The printed lines are the output of the product, and its specifications state them. This file
// knows the questions of git, not what advance does with the answers.
import { join, sep } from "node:path";

const map = "features:\n  - id: a\n    name: A\n    horizon: now\n";
const brief = (status) =>
  `# Brief: x\n\nStatus: ${status}\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n` +
  "## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n" +
  "## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n";

// The situations of a change: the status of the brief, the branch, and what main has.
const situations = {
  proposed: { status: "draft", head: "main", branches: ["main"], onMain: true },
  accepted: { status: "proposed", head: "plan/x", branches: ["main", "plan/x"], onMain: false },
  specified: { status: "accepted", head: "plan/x", branches: ["main", "plan/x"], onMain: false },
  merged: { status: "specified", head: "main", branches: ["main", "plan/x"], onMain: true },
  approved: { status: null, head: "impl/x", branches: ["main", "plan/x", "impl/x"], onMain: true },
};

// The actions that advance printed for this decision: "creates <branch>", "commits", "merges <branch>".
export async function actions(built, decision, pullRequests) {
  const url = (path) => new URL(`file://${path.split(sep).join("/")}`).href;
  const { toList, Ok, Error } = await import(url(join(built, "prelude.mjs")));
  const { Files } = await import(url(join(built, "emrys", "emrys", "files.mjs")));
  const cli = await import(url(join(built, "emrys", "emrys", "cli.mjs")));
  const s = situations[decision];
  if (!s) return null;
  const branches = new Set(s.branches);
  let head = s.head;
  const files = new Map([
    ["docs/feature-map.yml", map],
    ["emrys.toml", `pull_requests = ${pullRequests}\n\n[[stacks]]\nname = "engine"\n\n[[stacks]]\nname = "client"\n`],
  ]);
  if (s.status) files.set("docs/briefs/x.md", brief(s.status));
  const git = (words) => {
    const w = words.toArray();
    const said = w.join(" ");
    if (said === "rev-parse --is-inside-work-tree") return new Ok("true\n");
    if (said === "rev-parse --abbrev-ref HEAD") return new Ok(`${head}\n`);
    if (w[0] === "rev-parse" && w.includes("--verify")) {
      return branches.has(w.at(-1)) ? new Ok("abc\n") : new Error("");
    }
    if (w[0] === "cat-file") return s.onMain ? new Ok("") : new Error("");
    if (w[0] === "checkout") {
      const b = w.indexOf("-b");
      if (b >= 0) branches.add(w[b + 1]);
      head = b >= 0 ? w[b + 1] : w.at(-1);
      return new Ok("");
    }
    if (w[0] === "rev-list") return new Ok("0\n");
    if (w[0] === "show") return new Ok("docs/briefs/x.md\n");
    return new Ok("");
  };
  const repo = new Files(
    (path) => (files.has(path) ? new Ok(files.get(path)) : new Error(undefined)),
    () => toList([]),
    () => new Ok(toList([])),
    () => true,
    () => "2026-12-03",
    (path, text) => (files.set(path, text), new Ok(undefined)),
    () => new Error(undefined),
    git,
    (path) => (files.delete(path), new Ok(undefined)),
    () => new Error(undefined),
    // A home with no role file: the person is a developer (engine record 0035).
    () => "/home/gate",
    () => "/home/gate/repository",
    () => false,
    () => new Error(undefined),
  );
  const outcome = cli.run(toList(["brief", "advance", "x", "--by", "P"]), repo);
  const found = new Set();
  for (const line of outcome.text.split("\n")) {
    const created = line.match(/^ok {4}created the branch (\S+)/);
    const merged = line.match(/^ok {4}merged (\S+) into main/);
    if (created) found.add(`creates ${created[1]}`);
    if (merged) found.add(`merges ${merged[1]}`);
    if (/^ok {4}committed on /.test(line)) found.add("commits");
  }
  return { found, text: outcome.text };
}

// The actions that the label of a step of a view says: "creates plan/<name>, commits".
export function said(label) {
  const found = new Set();
  for (const part of label.replaceAll("<name>", "x").split(",").map((p) => p.trim())) {
    const created = part.match(/^creates (\S+)/);
    const merged = part.match(/^merges (\S+)/);
    if (created) found.add(`creates ${created[1]}`);
    else if (merged) found.add(`merges ${merged[1]}`);
    else if (/^commits\b/.test(part)) found.add("commits");
  }
  return found;
}
