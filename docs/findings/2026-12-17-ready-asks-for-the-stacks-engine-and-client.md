# Finding: emrys ready asks for the stacks engine and client, which the team does not have

Date: 2026-12-17
Found by: Andrew Morger
During: the setup of a repository with emrys, with the templates of stacks
About: command
Status: done

## What happened
`emrys ready` checks the stacks engine and client in a repository that never
named them. Claude Code (Fable 5.2) repeated it in a new repository, after
`emrys init`. Six lines are about the two stacks, three for each:

    todo  emrys.toml has no adapter for the stack engine.
    todo  docs/records/engine has no record.
    todo  No record in docs/records/engine says how to write a feature id and a pending specification. The skill emrys-specify needs it.

After `emrys stack new api bobcat`, the six lines stay, next to the lines of
api. That command also writes a table `[[stacks]]` for engine and for client
into `emrys.toml`, so the default becomes a setting of the team.

The names are not in `ready`. They are the default of the settings:

- `app/src/emrys/stacks.gleam`, `names`: with no list of stacks, the stacks
  are engine and client (engine record 0020).
- `app/src/emrys/settings.gleam`: the same two names, a second time.
- `app/src/emrys/stack_add.gleam`, `with_stack`: it writes the two tables
  before the first stack of a template, to keep that default.

Each command that reads the stacks has the same default: `ready` shows it
first. Without the two tables, `ready` names only api.

## What you expected
`emrys ready` checks the stacks that the team has. With no stack, it says to
add one.

## What you did then
Recorded this finding. To go on, a team deletes the tables of engine and
client from `emrys.toml`, when it does not have these stacks.

## Proposed change to the design
For the architect to decide, because it replaces a part of engine record 0020:

- A repository with no list has no stack. `emrys ready` gives one line:
  "todo  emrys.toml names no stack. Add one: emrys stack new <name> <template>".
- `emrys stack new` writes only the table of the new stack.
- This repository names its two stacks in `emrys.toml`, so it does not change.
  A team that uses the default must add the two tables: the release notes say
  it.

## Why it is done
The brief `only-the-stacks-of-the-team` did it, with engine record 0051. A
repository has only the stacks that its settings name. With no stack,
`emrys ready` gives the one line above, and `emrys stack new` writes only the
table of the new stack.
