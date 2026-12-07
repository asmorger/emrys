# 0001. The skills are named emrys-<name>, not emrys:<name>, and emrys is not a plugin of Claude Code

Status: superseded
Date: 2026-12-06
Level: feature
Feature: skills
Superseded by: docs/records/features/skills/0004-emrys-is-a-plugin-and-keeps-the-names-emrys-dash.md

## Decision or non-goal
Each skill of emrys is named `emrys-<name>`, in a folder of the same name.
emrys does not ship a plugin of Claude Code, so it has no form
`/emrys:<name>`.

## Reason
Andrew Morger, 2026-12-06, brief install-skills: the prefix prevents a
collision with the skills of other packages. He asked for `emrys:<name>`,
and chose `emrys-<name>` when the open standard of skills
(agentskills.io/specification) allowed only `a-z`, `0-9` and `-` in a
name, which must match its folder. In Claude Code the colon comes from a
plugin or a nested folder, and a plugin serves only Claude Code, not the
folder `.agents/skills`. Alternatives that were rejected: a plugin of
Claude Code, and a colon in the name against the standard.

## Consequences
The same skills serve `.agents/skills` and `.claude/skills`. A change to
the form `/emrys:<name>` is a new brief, with a plugin as a second way to
install.
