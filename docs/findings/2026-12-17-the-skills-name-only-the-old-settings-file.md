# Finding: the skills name only the old settings file

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: the move of the settings of this repository to `emrys.toml`
About: skill
Status: done

## What happened
`emrys settings migrate` deletes `tools/settings.env`. The skills
emrys-plan, emrys-specify and emrys-recover, the template
`templates/brief.md` and the three files `tools/adapters/@@stack@@.md` of
`templates/stacks` still send the agent to that file, and use only its
names, such as `PULL_REQUESTS` and `MODEL_DIR`.

## What you expected
Each text that emrys gives a team is correct for the two settings files
(engine record 0045).

## What you did then
`AGENTS.md` of this repository says that the settings are in
`emrys.toml`, and that the skills use the old names. The skills and the
templates did not change.

## Proposed change to the design
The skills and the templates say "the settings", and give the two names
of each setting that they need.

## Why it is done
`emrys.toml` is now the one settings file, so each text needs only its
names. The skills, the templates, the messages and the site have them. The
brief one-settings-file made the change (Andrew Morger, 2026-12-17; engine
record 0048).
