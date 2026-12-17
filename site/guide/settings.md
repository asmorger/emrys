# The settings

The settings are the values that a team gives to the commands of emrys:
the limits, the stacks and their test adapters, the trackers, the gate,
and who merges. They are in one file, `emrys.toml`, at the root. Its
format is [TOML](https://toml.io/).

`emrys init` writes the file, with a note above each setting and no
value. [The reference page](/reference/settings) shows it. Each stack is
a table, and each tracker is a table. A setting of the whole repository
is above the first table: in TOML, a line below a table belongs to that
table.

`emrys.toml` also marks the root. emrys takes the nearest folder, from
the current one upward, that holds `emrys.toml` or
`docs/feature-map.yml` (see [several roots](./roots)).

emrys 0.11.0 and earlier also read `tools/settings.env`. emrys now stops
when a root has only that file:
[from the old file to emrys.toml](#from-the-old-file-to-emrys-toml).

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
`[[stacks]]`, the repository has no stack: `emrys ready` says how to add
the first one (engine record 0051).

emrys 0.12.1 and earlier wrote a table for engine and for client before the
first stack of a template. When your project does not have these stacks,
delete the two tables.

## The settings that go together

Some settings do nothing alone:

| To get | Set |
| --- | --- |
| Pull requests that a person merges | `pull_requests = true` |
| A draft pull request from the start of the work | `pull_requests = true` and `draft_pull_requests = true` |
| Pull requests, and each decision on the host with no push by hand | `pull_requests = true` and `hand_off = true` |
| The words for GitHub Issues | `ticket_system = "github-issues"` |
| Issues that emrys creates | `ticket_system = "github-issues"` and `create_tickets = true` |
| A first status on those issues | The two lines above, and `first_ticket_status = "In progress"` |
| The states for Azure Boards | `planning_ticket_state` and `implementation_ticket_state` |
| A ticket on each brief | `require_ticket = true` |

`emrys check` gives a fault for `create_tickets = true` with another
ticket system, and for a first status with no create.
[GitHub and GitHub Issues](/guide/github) shows a change with these
settings.

## Each setting

| Setting | Value | In the old file |
| --- | --- | --- |
| `now_limit` | A number | `NOW_LIMIT` |
| `po_load_limit` | A number | `PO_LOAD_LIMIT` |
| `brief_limit` | A number | `BRIEF_LIMIT` |
| `require_ticket` | `true` or `false` | `REQUIRE_TICKET` |
| `contract_compare` | `true` or `false` | `CONTRACT_COMPARE` |
| `pull_requests` | `true` or `false` | `PULL_REQUESTS` |
| `draft_pull_requests` | `true` or `false` | `DRAFT_PULL_REQUESTS` |
| `hand_off` | `true` or `false` | `HAND_OFF` |
| `branch_prefix` | A text | `BRANCH_PREFIX` |
| `ticket_system` | `azure-boards` or `github-issues` | `TICKET_SYSTEM` |
| `create_tickets` | `true` or `false` | `CREATE_TICKETS` |
| `first_ticket_status` | A text | `FIRST_TICKET_STATUS` |
| `planning_ticket_state` | A text | `PLANNING_TICKET_STATE` |
| `implementation_ticket_state` | A text | `IMPLEMENTATION_TICKET_STATE` |
| `gate` | A text: the command | `GATE` |
| `model_folder` | A text: a path from the root | `MODEL_DIR` |
| `tests_stack` | A text: the name of a stack | `TESTS_STACK` |
| One table `[[stacks]]` for each stack, in their order | Tables | `STACKS` |
| `name`, in the table of the stack | A text | The name in `STACKS` |
| `folder`, in the table of the stack | A text | `<NAME>_DIR` |
| `spec_files`, in the table of the stack | A text | `<NAME>_SPEC_FILES` |
| `feature_id`, in the table of the stack | A text | `<NAME>_FEATURE_ID` |
| `adapter`, in the table of the stack | A text: the command | `<NAME>_ADAPTER` |
| `install`, in the table of the stack | A text: the command | `<NAME>_INSTALL` |
| `root`, in the table of the stack | A text | `<NAME>_ROOT` |
| One table `[[trackers]]` for each tracker | Tables | `TRACKERS` |
| `name`, in the table of the tracker | A text | The name in `TRACKERS` |
| `command`, in the table of the tracker | A text: the command | `<NAME>_TRACKER` |
| `docs`, `templates` and `tools`, in the table `[paths]` | A text: a folder, as a path from the root | None |

The table `[paths]` says where the three folders of emrys are
([the folders of emrys](./folders)). A command is one text, with its
words separated by spaces.

## From the old file to emrys.toml

In a root with only `tools/settings.env`, each command stops with one
line that names the migration. `emrys help`, `emrys version` and the
migration itself still run.

Before a team migrates, each person needs a version of emrys later than
0.9.0. An earlier version does not read `emrys.toml` and does not say
so: it works with the defaults, for example with no pull requests.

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
  gives the name of each setting in the two files.

The command writes nothing when the old file has a fault. It names each
one:

- **A name that emrys does not know**, such as `NOW_LIMT`. A setting of
  a stack or of a tracker that the file does not list is such a name.
  Correct the name, or delete the line.
- **A limit that is not a number, or a "yes or no" with another word.**
  emrys read such a value as the default, with no word. Correct the
  value.

The command also writes nothing when `emrys.toml` exists already. With
the two files, emrys reads `emrys.toml`, and `emrys check` gives a fault
until you delete the old one.

## When the file has a fault

- **The file is not correct TOML.** emrys does not know the
  settings, so each command stops. Only `emrys help` and
  `emrys version` still run. The fault gives no line number.
- **A value has the wrong kind**, for example `now_limit = "three"`.
  `emrys check` gives the fault, and the setting keeps its default.
- **emrys does not know a name**, for example `now_limt`. `emrys check`
  gives the fault.
- **A folder of `[paths]` is not in the repository**, for example
  `docs = "../other"`. `emrys check` gives the fault, and the folder
  stays at the root.

A decision does not use a default in place of a wrong value. With any of
these faults, `emrys brief advance`, `emrys brief close` and
`emrys brief drop` change nothing, and name each fault. With a wrong
`pull_requests`, a decision would merge into main. A command that only
prints continues.

A name that a later emrys added is also a fault for an earlier emrys.
Each person of a team then needs the later version before a decision.

Engine records 0045 and 0048, and feature record `advance/0011`, give
the reasons.
