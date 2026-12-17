# 0048. emrys.toml is the one settings file

Status: accepted
Date: 2026-12-17
Level: engine
Feature:
Area:
Superseded by:

## Decision or non-goal
emrys reads its settings only from `emrys.toml` at the root. Only
`emrys settings migrate` reads `tools/settings.env`. In a root with that
file and no `emrys.toml`, each other command stops, but not help and the
version.

This replaces the part of engine record 0045 that reads
`tools/settings.env` when the root has no `emrys.toml`, and the part that
keeps `emrys init` on the old file. The names, the tables and the search
for the root of record 0045 stay. Where an earlier record gives a name of
`tools/settings.env`, the table of record 0045 gives its name now.

## Reason
Brief one-settings-file, Andrew Morger, 2026-12-17: "Emrys is not yet
widely adopted - it's mostly me and my team. Should we just remove the
old file now?" Two formats need two names in each skill, template and
message, and the skills had only the old ones (finding
`the-skills-name-only-the-old-settings-file`).

Rejected alternatives:

- A warning, and a removal later. Each text stays correct for two files
  until then, and more teams must migrate.
- No word about the old file. emrys then uses the defaults: a team that
  merges with pull requests gets a merge into main.
- A migration with no word of a person. It changes files of a team, and a
  person with an older emrys then works with the defaults.

## Consequences
A team migrates before its next command of emrys. emrys 0.9.0 and earlier
do not read `emrys.toml` and say nothing, so each person of a team needs a
later version first.

The names of the old file stay in one module, for the migration. A later
record can remove that command.
