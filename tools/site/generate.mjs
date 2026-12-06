// Generates the reference pages of the documentation site from emrys
// (engine record 0022): site/reference/commands.md from "emrys help --json",
// one page for each feature of the map from "emrys feature specs <id>", and
// site/public/likec4-views.js, the web component of the views of the
// architecture model, from LikeC4.
// The pages are not committed. Build emrys for Node first:
//   (cd app && gleam build --target javascript)
//   node tools/site/generate.mjs
import { execFileSync } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../", import.meta.url));
const out = `${root}site/reference`;
const note = "Generated from emrys when the site is built. Do not edit this page: the specifications are the home of what emrys does.";

const emrys = (...words) =>
  execFileSync("node", ["app/bin/emrys.mjs", ...words], { cwd: root, encoding: "utf8", maxBuffer: 1 << 26 });

// Text from emrys, shown as text: no HTML tags and no Vue interpolation.
const text = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/{{/g, "&#123;&#123;");

// The features of the map, in its order, from "emrys map render".
const features = emrys("map", "render")
  .split("\n")
  .filter((line) => line.startsWith("| ") && !line.startsWith("| Feature") && !line.startsWith("| ---"))
  .map((line) => line.split("|").map((cell) => cell.trim()))
  .map(([, name, id, horizon]) => ({ name, id, horizon }));

// The outcome of each feature, from the map: one line, under its id.
const outcomes = new Map();
let current = null;
for (const line of readFileSync(`${root}docs/feature-map.yml`, "utf8").split(/\r?\n/)) {
  const id = line.match(/^\s*- id:\s*(\S+)/);
  if (id) current = id[1];
  const outcome = line.match(/^\s+outcome:\s*(.+)$/);
  if (outcome && current) outcomes.set(current, outcome[1].trim());
}

// The groups of the features on the site, by what a reader does. They are a fact of the site
// only: the map gives the features and their order. Each feature of the map is in one group, or
// the build stops. A "group" field in the map is a possible later step (docs/discovery/open-items.md).
const groupsOfSite = [
  { text: "Set up", ids: ["packaging", "skills", "ready", "stacks"] },
  { text: "Run a change", ids: ["brief", "advance", "fast-forward"] },
  { text: "Find and read", ids: ["map", "context", "feature", "usage"] },
  { text: "Keep the record", ids: ["check", "notes"] },
  { text: "Planned", ids: ["contract"] },
];
const grouped = groupsOfSite.flatMap((g) => g.ids);
const ungrouped = features.filter((f) => !grouped.includes(f.id)).map((f) => f.id);
const unknown = grouped.filter((id) => !features.some((f) => f.id === id));
const twice = grouped.filter((id, i) => grouped.indexOf(id) !== i);
if (ungrouped.length || unknown.length || twice.length) {
  console.error(
    [
      ungrouped.length && `A feature of the map has no group on the site: ${ungrouped.join(", ")}.`,
      unknown.length && `A group of the site names a feature that the map does not have: ${unknown.join(", ")}.`,
      twice.length && `A feature is in two groups of the site: ${twice.join(", ")}.`,
      "Correct groupsOfSite in tools/site/generate.mjs.",
    ]
      .filter(Boolean)
      .join("\n"),
  );
  process.exit(1);
}
const groups = groupsOfSite.map((g) => ({
  text: g.text,
  items: g.ids.map((id) => ({ ...features.find((f) => f.id === id), outcome: outcomes.get(id) ?? "" })),
}));

// A page of a feature: its sentences, as the Product Owner reads them.
const featurePage = ({ name, id, horizon }) => {
  const body = emrys("feature", "specs", id).split("\n").slice(1).join("\n").trim();
  return [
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
    "The features of the map, grouped by what you do. Each page gives the sentences of its specifications.",
    "",
    ...groups.flatMap((g) => [
      `## ${g.text}`,
      "",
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
writeFileSync(`${root}site/.vitepress/features.json`, JSON.stringify(groups, null, 2) + "\n");
console.log(`generated site/reference/commands.md, ${features.length} feature pages, and site/public/likec4-views.js`);
