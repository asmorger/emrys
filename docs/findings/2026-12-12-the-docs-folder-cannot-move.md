# Finding: the folder docs cannot move, and a repository can use it for something else

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: command
Status: open

## What happened
One repository of the team already uses `docs/` for its own content:
the requirements that the team mined, over three months, from a large
system that is more than 20 years old. emrys reads and writes its files
at fixed paths under `docs/`: the map, the briefs, the findings, the
discovery notes, the records, the reports and the foundation checklists.

Fifteen string constants in `app/src` start with `"docs/`, in ten
modules: `feature_map`, `new_brief`, `finding`, `discovery`,
`record`, `new_records`, `foundation`, `cycle_report`, `checks`,
and `init` (`grep -rn '"docs/' app/src`, without `skill_texts`). The
skills, the starting `AGENTS.md` and the help text name the same
paths. Only some folders are settings: `MODEL_DIR`, and the folders of
the specifications of each stack.

## What you expected
A team chooses one base folder for the content of emrys, and each path
of emrys is relative to that folder.

## What you did then
Nothing in the code. The files of emrys stayed beside the requirements.

## Proposed change to the design
First, test the shipped feature `in-a-folder`: it runs emrys in a
folder of a larger repository. With emrys in its own folder, for
example `emrys/`, the content is in `emrys/docs/`. If the team can name
its specification folders from there, a guide page can be enough.

If not, one setting for the base folder, with `docs` as the default, so that a
repository that changes nothing keeps its paths. Each path of emrys is
relative to it. This needs an engine record. Questions for the record:

- How emrys finds the base folder before it reads the settings. Today
  `tools/settings.env` is at a fixed path, and `emrys init` takes a
  folder with `docs/feature-map.yml` as a root already.
- Whether `templates/` and `tools/settings.env` move with it.
- How a repository moves the files that it has already.
- The skills, `AGENTS.md` and the help text name each path. They must
  say the path of the setting, or say no path and use the commands.
