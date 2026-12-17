# The settings

The settings are the values that a team gives to the commands of emrys:
the limits, the stacks and their test adapters, the trackers, the gate,
and who merges. They are in one file. emrys reads one of two files:

| File | Format | When emrys reads it |
| --- | --- | --- |
| `emrys.toml`, at the root | TOML | When it exists |
| `tools/settings.env` | Lines `NAME=value` | When the root has no `emrys.toml` |

`emrys init` writes `tools/settings.env`. A team that wants
`emrys.toml` runs `emrys settings migrate`
([from one file to the other](#from-one-file-to-the-other)). While the
two files exist, `emrys check` gives a fault.

## Why TOML

In `tools/settings.env`, the name of a setting carries its meaning. The
folder of a stack `api` is `API_DIR`, and the folder of the
architecture model is `MODEL_DIR`. Thus a stack with the name `model`
and the model itself ask for the same name.

In `emrys.toml`, each stack is a table, and each tracker is a table. A
table has its own names, so two settings cannot meet.

`emrys.toml` at the root also marks the root. emrys takes the nearest
folder, from the current one upward, that holds `emrys.toml` or
`docs/feature-map.yml` (see [several roots](./roots)).

## An example

```toml
now_limit = 3
po_load_limit = 20
pull_requests = false
gate = "bash tools/precommit"
model_folder = "docs/architecture"

[[stacks]]
name = "engine"
folder = "specs/test/core"
spec_files = "*_test.gleam"
feature_id = 'feature("{id}"'
adapter = "node tools/adapters/emrys.mjs engine"

[[stacks]]
name = "client"
folder = "specs/test/command"
spec_files = "*_test.gleam"
feature_id = 'feature("{id}"'
adapter = "node tools/adapters/emrys.mjs client"

[[trackers]]
name = "beads"
command = "node tools/trackers/beads.mjs"
```

The stacks are in the order of the file. The first stack gives the
page of the tests, when `tests_stack` names no other. With no table
`[[stacks]]`, the stacks are engine and client.

## The settings that go together

Some settings do nothing alone:

| To get | Set |
| --- | --- |
| Pull requests that a person merges | `PULL_REQUESTS=yes` |
| A draft pull request from the start of the work | `PULL_REQUESTS=yes` and `DRAFT_PULL_REQUESTS=yes` |
| Pull requests, and each decision on the host with no push by hand | `PULL_REQUESTS=yes` and `HAND_OFF=yes` |
| The words for GitHub Issues | `TICKET_SYSTEM=github-issues` |
| Issues that emrys creates | `TICKET_SYSTEM=github-issues` and `CREATE_TICKETS=yes` |
| A first status on those issues | The two lines above, and `FIRST_TICKET_STATUS='In progress'` |
| The states for Azure Boards | `PLANNING_TICKET_STATE` and `IMPLEMENTATION_TICKET_STATE` |
| A ticket on each brief | `REQUIRE_TICKET=yes` |

`emrys check` gives a fault for `CREATE_TICKETS=yes` with another
ticket system, and for a first status with no create.
[Tickets and boards](/guide/tickets) shows a change with these settings.

## The name of each setting

| `tools/settings.env` | `emrys.toml` | Value in `emrys.toml` |
| --- | --- | --- |
| `NOW_LIMIT` | `now_limit` | A number |
| `PO_LOAD_LIMIT` | `po_load_limit` | A number |
| `BRIEF_LIMIT` | `brief_limit` | A number |
| `REQUIRE_TICKET` | `require_ticket` | `true` or `false` |
| `CONTRACT_COMPARE` | `contract_compare` | `true` or `false` |
| `PULL_REQUESTS` | `pull_requests` | `true` or `false` |
| `DRAFT_PULL_REQUESTS` | `draft_pull_requests` | `true` or `false` |
| `HAND_OFF` | `hand_off` | `true` or `false` |
| `BRANCH_PREFIX` | `branch_prefix` | A text |
| `TICKET_SYSTEM` | `ticket_system` | `azure-boards` or `github-issues` |
| `CREATE_TICKETS` | `create_tickets` | `true` or `false` |
| `FIRST_TICKET_STATUS` | `first_ticket_status` | A text |
| `PLANNING_TICKET_STATE` | `planning_ticket_state` | A text |
| `IMPLEMENTATION_TICKET_STATE` | `implementation_ticket_state` | A text |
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
| No setting | `docs`, `templates` and `tools`, in the table `[paths]` | A text: a folder, as a path from the root |

The table `[paths]` says where the three folders of emrys are. Only
`emrys.toml` has it ([the folders of emrys](./folders)).

The meaning of each other setting is the same in the two files. The notes in
the starting `tools/settings.env` explain each one. A command is one
text, with its words separated by spaces.

## From one file to the other

`emrys settings migrate` writes `emrys.toml` from `tools/settings.env`,
with each setting under its new name. Then it deletes
`tools/settings.env`. It makes no commit: read the new file, run
`emrys check`, and commit.

```sh
emrys settings migrate
emrys check
```

- The stacks and the trackers become tables, in their order. With no
  `STACKS` line, a setting of engine or of client makes a table for each
  of the two.
- A setting with no value is left out, and a name that is in the file
  two times keeps its last value.
- The notes of the old file are not in the new one. The table above
  gives the name of each setting.

The command writes nothing when the old file has a fault. It names each
one:

- **A name that emrys does not know**, such as `NOW_LIMT`. A setting of
  a stack or of a tracker that the file does not list is such a name.
  Correct the name, or delete the line.
- **A limit that is not a number, or a "yes or no" with another word.**
  emrys read such a value as the default, with no word. Correct the
  value.

The command also writes nothing when `emrys.toml` exists already.

## When the file has a fault

- **The file is not correct TOML.** Each command but `emrys help`
  stops, because emrys does not know the settings. The line gives no
  line number.
- **A value has the wrong kind**, for example `now_limit = "three"`.
  `emrys check` gives the fault, and the setting keeps its default.
- **emrys does not know a name**, for example `now_limt`. `emrys check`
  gives the fault.

- **A folder of `[paths]` is not in the repository**, for example
  `docs = "../other"`. `emrys check` gives the fault, and the folder
  stays at the root.

Engine record 0045 gives the reasons.
