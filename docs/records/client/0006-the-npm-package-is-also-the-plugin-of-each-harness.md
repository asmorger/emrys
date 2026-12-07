# 0006. The npm package is also the plugin of Claude Code, Codex and Pi, and the public repository is their marketplace

Status: accepted
Date: 2026-12-07
Level: client
Superseded by:

## Decision or non-goal
`tools/bundle` also writes into the npm package `skills/emrys-<name>/SKILL.md`,
copied from `.agents/skills`, a `.claude-plugin/plugin.json` and a root
`plugin.json`, each with the name `emrys` and the version of
`app/gleam.toml`. The root of this repository carries
`.claude-plugin/marketplace.json` and `.agents/plugins/marketplace.json`,
with one plugin, `emrys`, whose source is the npm package `emrys` with no
version. Pi reads the package with no other file. This record adds to
client records 0002 and 0004.

## Reason
Andrew Morger, 2026-12-07, brief harness-plugins: the skills reach a
person through their harness, at the version of the release. Each of the
three harnesses loads `skills/` at the root of a package with no manifest,
and each installs from npm (discovery note `harness-integration`). One
package keeps one release and one version for the command and the skills.
The `skills/` of the package is a copy, as `skill_texts.gleam` is: the
files of `.agents/skills` stay the one home of the text (engine record
0024). Engine record 0024 rejected a folder of skills in the package
because the command would have to find it at run time; here the command
does not read it, only a harness does. Alternatives that were rejected: a
second package for the plugin (a second release and a second version), the
public repository as the plugin (the skills are not files at its root, and
a git source updates apart from npm), and a version in the marketplace
entry (Claude Code warns against a version in two places).

## Consequences
A release changes the version of the plugin, so a harness sees each
release as an update, also with no change to a skill. The marketplace files
change only with the name of the plugin. The behavior of each harness, its
install and its update, is not tested by the gate: the first release checks
it by hand. The package carries the six skills twice in effect: as files
for a harness, and in the bundled file for `emrys install`.
