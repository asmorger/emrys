# 0033. The foundation checklist is one file for each level, which emrys ready reads

Status: accepted
Date: 2026-12-10
Level: engine
Superseded by:

## Decision or non-goal
A repository can keep a checklist of its foundation in `docs/foundation`:
`project.md` for the layers of the project, and `<stack>.md` for the
standards of each stack of the settings (engine record 0020). emrys
reads one part of a checklist: the section "## Items", a table whose
first cell of a row is an item and whose last cell is its ending. The
ending is a closed set in the core: `record <level> <number>`,
`done: <where>`, `not needed: <reason>`, `later: <reason>`, or nothing.
`emrys ready` gets a sixth section when a checklist exists: an item with
no ending is to do, and an item for later is a warning. emrys still
checks no tool and no claim of an item (engine record 0011): for a
record, it reads that the record exists and its status. The two
templates are starting files (engine record 0030).

## Reason
Andrew Morger, 2026-12-10, the brief foundation-checklist: "a checklist
of setup/foundational tasks that we need to complete at 2 levels:
stack-level standards and project-specific layers". The levels follow
the stacks that the settings already name, so the levels have one home.
Rejected: one file with two sections, because a team copies the
standards of a stack from another repository as a whole file; a list in
`tools/settings.env`, because an item needs a reason that a person
reads; a check of each item by a command, because emrys would then know
the tools of a stack; a checklist that each repository must have,
because the repositories of today would stop being ready.

## Consequences
A new project sees its open tasks of the foundation in `emrys ready`,
before the first brief. The standards of a stack can be shared as a
file, and emrys does not keep two repositories the same. An ending is
the word of a person that emrys does not verify. `emrys ready` has a
section that only some repositories show.
