// Generates the reference pages of the documentation site from emrys
// (engine record 0022): site/reference/commands.md from "emrys help --json",
// one page for each feature of the map from "emrys spec list <id>", and
// site/public/likec4-views.js, the web component of the views of the
// architecture model, from LikeC4.
// The pages are not committed. Build emrys for Node first:
//   (cd app && gleam build --target javascript)
//   node tools/site/generate.mjs
import { execFileSync, spawnSync } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../", import.meta.url));
const out = `${root}site/reference`;
const note = "Generated from emrys when the site is built. Do not edit this page: the specifications are the home of what emrys does.";

// The tests run one time here, and each "emrys spec list <id>" below reads their report: the test
// adapter runs nothing when EMRYS_ADAPTER_REPORT names a report. Without it, each feature page
// runs all the tests again.
const report = "build/site-tests.json";
execFileSync(process.execPath, ["tools/bundle"], { cwd: root, stdio: ["ignore", "ignore", "inherit"] });
const run = spawnSync("gleam", ["test", "--", "--json"], {
  cwd: `${root}specs`,
  stdio: ["ignore", "pipe", "ignore"],
  encoding: "utf8",
  maxBuffer: 256 * 1024 * 1024,
});
const json = (run.stdout ?? "").split(/\r?\n/).filter((line) => line.startsWith("{")).at(-1);
if (!json) {
  console.error("The tests wrote no report, so the feature pages have no source. Try: (cd specs && gleam test)");
  process.exit(1);
}
mkdirSync(`${root}build`, { recursive: true });
writeFileSync(`${root}${report}`, json);

const emrys = (...words) =>
  execFileSync("node", ["app/bin/emrys.mjs", ...words], {
    cwd: root,
    encoding: "utf8",
    maxBuffer: 1 << 26,
    env: { ...process.env, EMRYS_ADAPTER_REPORT: report },
  });

// Text from emrys, shown as text: no HTML tags and no Vue interpolation.
const text = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/{{/g, "&#123;&#123;");

// A map with a fault makes no site: "emrys map check" names the fault, and the build stops.
try {
  emrys("map", "check");
} catch (error) {
  console.error(`${error.stdout ?? ""}${error.stderr ?? ""}`.trim());
  process.exit(1);
}

// The areas and the features of the map, in its order, from "emrys map list": a heading
// "## <area>" before the table of each area, or one table with no heading for a map with no
// areas (engine record 0026).
const areas = [];
for (const line of emrys("map", "list").split("\n")) {
  if (line.startsWith("## ")) areas.push({ text: line.slice(3).trim(), items: [] });
  if (!line.startsWith("| ") || line.startsWith("| Feature") || line.startsWith("| ---")) continue;
  if (areas.length === 0) areas.push({ text: "", items: [] });
  const [, name, id, horizon] = line.split("|").map((cell) => cell.trim());
  areas.at(-1).items.push({ name, id, horizon });
}
const features = areas.flatMap((g) => g.items);

// The outcome of each feature, from the map: one line, under its id.
const outcomes = new Map();
let current = null;
let inFeatures = false;
for (const line of readFileSync(`${root}docs/feature-map.yml`, "utf8").split(/\r?\n/)) {
  if (/^\S/.test(line)) inFeatures = /^features:/.test(line);
  if (!inFeatures) continue;
  const id = line.match(/^\s*- id:\s*(\S+)/);
  if (id) current = id[1];
  const outcome = line.match(/^\s+outcome:\s*(.+)$/);
  if (outcome && current) outcomes.set(current, outcome[1].trim());
}

for (const g of areas) for (const f of g.items) f.outcome = outcomes.get(f.id) ?? "";

// A page of a feature: its sentences, as the Product Owner reads them.
const featurePage = ({ name, id, horizon, outcome }) => {
  const body = emrys("spec", "list", id).split("\n").slice(1).join("\n").trim();
  return [
    // The description of the page, which a shared link shows.
    ...(outcome ? ["---", `description: ${JSON.stringify(outcome)}`, "---", ""] : []),
    `# ${text(name)}`,
    "",
    `Feature \`${id}\`, horizon **${horizon}**. Each line is the sentence of a specification.`,
    "",
    `::: info`,
    note,
    `:::`,
    "",
    body === "None." ? "No specifications yet." : text(body),
    "",
  ].join("\n");
};

// The form of a command: its words, arguments and options.
const form = (words, command) =>
  [
    ...words,
    ...(command.arguments ?? []).map((a) => (a.required ? `<${a.name}>` : `[${a.name}]`)),
    ...(command.options ?? [])
      .filter((o) => !o.recursive && o.name !== "--version")
      .map((o) => {
        const value = (o.arguments ?? []).map((a) => ` <${a.name}>`).join("");
        return o.required ? `${o.name}${value}` : `[${o.name}${value}]`;
      }),
  ].join(" ");

const commandSections = (words, command) => {
  const here = [...words, command.name];
  if (command.commands?.length) return command.commands.flatMap((c) => commandSections(here, c));
  const lines = [`## ${here.join(" ")}`, "", text(command.description ?? ""), "", "```", form(here, command), "```", ""];
  const rows = [
    ...(command.arguments ?? []).map((a) => [`\`<${a.name}>\``, a.required ? "yes" : "no", a.description ?? ""]),
    ...(command.options ?? [])
      .filter((o) => !o.recursive && o.name !== "--version")
      .map((o) => [`\`${o.name}\``, o.required ? "yes" : "no", o.description ?? ""]),
  ];
  if (rows.length) {
    lines.push("| Argument or option | Required | Meaning |", "| --- | --- | --- |");
    for (const [n, r, d] of rows) lines.push(`| ${n} | ${r} | ${text(d).replace(/\|/g, "\\|")} |`);
    lines.push("");
  }
  for (const example of command.examples ?? []) lines.push("Example:", "", "```sh", example, "```", "");
  return lines;
};

const commandsPage = () => {
  const help = JSON.parse(emrys("help", "--json"));
  const top = help.command;
  return [
    "# Commands",
    "",
    "::: info",
    note,
    ":::",
    "",
    `emrys ${help.info.version}. ${text(top.description)}.`,
    "",
    "| Exit code | Meaning |",
    "| --- | --- |",
    ...top.exitCodes.map((e) => `| ${e.code} | ${text(e.description)} |`),
    "",
    "Each command gives its help with `--help`.",
    "",
    ...top.commands.flatMap((c) => commandSections(["emrys"], c)),
  ].join("\n");
};

rmSync(`${out}/features`, { recursive: true, force: true });
mkdirSync(`${out}/features`, { recursive: true });
writeFileSync(`${out}/commands.md`, commandsPage());
for (const feature of features) writeFileSync(`${out}/features/${feature.id}.md`, featurePage(feature));
writeFileSync(
  `${out}/features/index.md`,
  [
    "# Features",
    "",
    "::: info",
    note,
    ":::",
    "",
    "The features of the map, by area. Each page gives the sentences of its specifications.",
    "",
    ...areas.flatMap((g) => [
      ...(g.text ? [`## ${g.text}`, ""] : []),
      "| Feature | What it is for | Horizon |",
      "| --- | --- | --- |",
      ...g.items.map((f) => `| [${text(f.name)}](./${f.id}) | ${text(f.outcome).replace(/\|/g, "\\|")} | ${f.horizon} |`),
      "",
    ]),
  ].join("\n"),
);
execFileSync(
  `${root}node_modules/.bin/likec4`,
  ["gen", "webcomponent", "docs/architecture", "-o", "site/public/likec4-views.js", "--webcomponent-prefix", "likec4"],
  { cwd: root, stdio: ["ignore", "ignore", "inherit"] },
);
writeFileSync(`${root}site/.vitepress/features.json`, JSON.stringify(areas, null, 2) + "\n");
console.log(`generated site/reference/commands.md, ${features.length} feature pages, and site/public/likec4-views.js`);
