# 0045. The settings can be a TOML file at the root

Status: accepted
Date: 2026-12-15
Level: engine
Feature:
Area:
Superseded by:

## Decision or non-goal
emrys reads its settings from `emrys.toml` at the root, when that file
exists. With no `emrys.toml`, it reads `tools/settings.env`, as before.
The core reads TOML with the library `tom`, in the one module of the
settings. The edge takes as the root the nearest folder, from the
current one upward, that holds `emrys.toml` or `docs/feature-map.yml`.

Each setting has one name in each file:

| `tools/settings.env` | `emrys.toml` | Value in `emrys.toml` |
| --- | --- | --- |
| `NOW_LIMIT` | `now_limit` | A number |
| `PO_LOAD_LIMIT` | `po_load_limit` | A number |
| `REQUIRE_TICKET` | `require_ticket` | `true` or `false` |
| `CONTRACT_COMPARE` | `contract_compare` | `true` or `false` |
| `PULL_REQUESTS` | `pull_requests` | `true` or `false` |
| `HAND_OFF` | `hand_off` | `true` or `false` |
| `BRANCH_PREFIX` | `branch_prefix` | A text |
| `GATE` | `gate` | A text: the command |
| `MODEL_DIR` | `model_folder` | A text: a path from the root |
| `TESTS_STACK` | `tests_stack` | A text: the name of a stack |
| `STACKS` | One table `[[stacks]]` for each stack, in their order | |
| The name of a stack | `name`, in its table | A text |
| `<NAME>_DIR` | `folder`, in the table of the stack | A text |
| `<NAME>_SPEC_FILES` | `spec_files`, in the table of the stack | A text |
| `<NAME>_FEATURE_ID` | `feature_id`, in the table of the stack | A text |
| `<NAME>_ADAPTER` | `adapter`, in the table of the stack | A text: the command |
| `<NAME>_INSTALL` | `install`, in the table of the stack | A text: the command |
| `<NAME>_ROOT` | `root`, in the table of the stack | A text |
| `TRACKERS` | One table `[[trackers]]` for each tracker | |
| The name of a tracker | `name`, in its table | A text |
| `<NAME>_TRACKER` | `command`, in the table of the tracker | A text: the command |

## Reason
The settings were in `tools`, a folder that a team must be able to move
(finding `2026-12-12-the-docs-folder-cannot-move`). A file at the root
is the anchor: it holds the settings, and it marks the root.

In `tools/settings.env`, the name of a setting carries its meaning. A
stack "model" and the folder of the model both read `MODEL_DIR`. The
draft of the settings of the three folders had the same fault, with a
stack "docs". Andrew Morger, 2026-12-15: "should we introduce a `toml`
configuration file?", and "we could add configuration settings that
would prevent clashes like this". A table gives each stack and each
tracker its own names.

The file at the root is new, so no repository has one. With TOML from
its first version, no team changes its settings two times.

Rejected alternatives:

- The format of `tools/settings.env` in the new file. The names keep
  their fault.
- A table `[stacks.<name>]` for each stack. `tom` gives the names of a
  table with no order, and the first stack has a meaning.
- YAML, which the core reads for the map. A settings file with tables
  is more usual in TOML, and Gleam itself uses it.

## Consequences
emrys has one more library, `tom` (2.1.0 on 2026-12-15), which is
written in Gleam and compiles to JavaScript and to Erlang. It adds to
engine record 0004.

The core reads two formats while `tools/settings.env` has no end date.
The other modules do not know the format: they ask the module of the
settings.

It changes feature record check/0003: the map is not the only mark of a
root. A root in a folder of a larger repository works as before.

`emrys init` and the starting files stay on `tools/settings.env` until
a later brief. A team writes `emrys.toml` by hand, from the table above.

A fault of TOML has no line number, because `tom` gives none.
