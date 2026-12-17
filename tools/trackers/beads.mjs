#!/usr/bin/env node
// The adapter of the tracker beads (engine record 0029). It is a tool of this
// repository, and it is not in the package of npm.
//
// Usage, from the root of a repository with a database of beads:
//   node tools/trackers/beads.mjs check <id>   ends with no fault when the bead exists
//   node tools/trackers/beads.mjs done <id>    ends with no fault when the bead is closed,
//                                              and each bead below it is closed
//
// Settings, in emrys.toml:
//   [[trackers]]
//   name = 'beads'
//   command = 'node tools/trackers/beads.mjs'
// emrys reads only the exit code. The reason of a "no" is on the error stream.
// The command bd is "bd", or the value of BD. It only reads: each call has --readonly.
// "bd close" closes a parent while a child is still open, so "done" looks at each
// bead below the link, and not only at the children.
//
// Exit codes: 0 yes, 1 no, 2 the adapter cannot answer (usage, no bd, an answer it
// cannot read).

import { execFileSync } from "node:child_process";

const bd = process.env.BD || "bd";

function fail(code, text) {
  process.stderr.write(`beads: ${text}\n`);
  process.exit(code);
}

/** The answer of bd as JSON, or null when bd ends with a fault. */
function ask(words) {
  let output;
  try {
    output = execFileSync(bd, [...words, "--json", "--readonly"], {
      encoding: "utf8",
      stdio: ["ignore", "pipe", "pipe"],
    });
  } catch (error) {
    if (error.code === "ENOENT") fail(2, `the command "${bd}" is not installed. Set BD to its path.`);
    return null;
  }
  try {
    return JSON.parse(output);
  } catch {
    fail(2, `"${bd} ${words.join(" ")}" gave an answer that is not JSON.`);
  }
}

/** The bead with this id, or null. */
function bead(id) {
  const answer = ask(["show", id]);
  const found = Array.isArray(answer) ? answer : answer ? [answer] : [];
  return found.find((one) => one && one.id === id) ?? null;
}

/** Each bead below this id, at any depth. */
function below(id) {
  const all = [];
  const waiting = [id];
  const seen = new Set(waiting);
  while (waiting.length > 0) {
    const answer = ask(["children", waiting.shift()]);
    if (!Array.isArray(answer)) fail(2, `"${bd} children" gave no list for ${id}.`);
    for (const child of answer) {
      if (seen.has(child.id)) continue;
      seen.add(child.id);
      all.push(child);
      waiting.push(child.id);
    }
  }
  return all;
}

const [question, id, ...rest] = process.argv.slice(2);
if (!["check", "done"].includes(question) || !id || rest.length > 0) {
  fail(2, "use: beads.mjs check <id> | beads.mjs done <id>");
}

const found = bead(id);
if (!found) fail(1, `no bead has the id ${id}.`);
if (question === "check") process.exit(0);

const open = [found, ...below(id)].filter((one) => one.status !== "closed");
if (open.length === 0) process.exit(0);
fail(
  1,
  `${id} is not done. Not closed: ${open.map((one) => `${one.id} (${one.status})`).join(", ")}.`,
);
