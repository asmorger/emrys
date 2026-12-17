# 0046. A table of emrys.toml names the folders of emrys

Status: accepted
Date: 2026-12-15
Level: engine
Feature:
Area:
Superseded by:

## Decision or non-goal
The table `[paths]` of `emrys.toml` names the three folders of emrys,
each as a path from the root: `docs`, `templates` and `tools`. A folder
with no setting is at the root, with its name of today. The setting
names the folder itself: with `docs = "a/b"`, the map is
`a/b/feature-map.yml`.

One function of the core makes each path of the three folders from the
settings. No other module writes a text that starts with `docs/`,
`templates/` or `tools/`. git, and each line that a command prints, get
the real path.

## Reason
A repository can have a layout where the three folders cannot be at the
top (finding `2026-12-12-the-docs-folder-cannot-move`). Two tests of
arete_cipher_cli showed that the routes of today are not sufficient. A
root in a subfolder leaves the files of the other folders out of the
commits. A symlink fails, because git does not follow one.

Andrew Morger, 2026-12-15: "we need to be able to move these folders
around via the settings", and "add 3 configurable settings, one for
docs, one for templates, and one for tools. This will give maximal
configuration options to the host repository".

The settings file at the root, `emrys.toml`, is the anchor (engine
record 0045). Thus the root stays the top of the repository, and git
commits a change in each folder.

Rejected alternatives:

- One setting, for one folder that holds the three. The repository
  cannot put each folder where its layout asks.
- Three settings with one name each, as `DOCS_DIR`. A stack with the
  name docs asks for the same name. A table has its own names.
- The same settings in `tools/settings.env`. That file is in `tools`,
  so the folder that holds the settings cannot name its own place.
- The name `[folders]` for the table. A stack has a setting `folder`,
  and there is `model_folder`: the table is not the home of those.
  Andrew Morger, 2026-12-15: "let's go with [paths]".
- The edge changes each path, and the core knows nothing. Then git and
  the printed lines get a path that does not exist.

## Consequences
Each module that names a path of the three folders asks the one
function. A unit test fails for a fixed path in another module.

The folders of the stacks and `model_folder` stay paths from the root.
With `docs` moved and no `model_folder`, the model is in `architecture`
of the folder of `docs`.

The skills and the starting `AGENTS.md` keep the default names.
`emrys help --agent` names each moved folder, and `emrys context`
prints real paths.

`emrys init` writes a root with the three folders at the root. A team
that moves a folder does it by hand: it moves the folder, and it writes
the table.
