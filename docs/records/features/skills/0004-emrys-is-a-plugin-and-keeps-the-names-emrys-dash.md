# 0004. emrys is a plugin of Claude Code, Codex and Pi, and its skills keep the names emrys-<name>

Status: accepted
Date: 2026-12-07
Level: feature
Feature: skills
Superseded by:

## Decision or non-goal
emrys ships a plugin of Claude Code, Codex and Pi, as a second way to
install the skills beside `emrys install` (client record 0006). The plugin
does not rename the skills: in Claude Code they are `/emrys:emrys-<name>`.
This record supersedes feature record 0001, whose name `emrys-<name>`
stays.

## Reason
Andrew Morger, 2026-12-07, brief harness-plugins: "a is fine", against
short names such as `/emrys:brief` in the plugin only. One name for each
skill serves the plugin, `.agents/skills` and `.claude/skills`, and the
name `emrys-<name>` still prevents a collision where no plugin gives a
prefix: in Codex, in Pi, and in a folder that `emrys install` writes. The
alternative that was rejected: other names in the plugin, which would
give each skill two names, and two sets of names to `emrys uninstall`
(feature record 0003).

## Consequences
In Claude Code the name of a skill says emrys two times. A change to
shorter names is a new brief, and it decides what happens to the folders
of the old names.
