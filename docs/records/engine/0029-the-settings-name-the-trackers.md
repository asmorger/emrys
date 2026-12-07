# 0029. The settings name the trackers, and a tracker is an adapter with two questions

Status: accepted
Date: 2026-12-07
Level: engine
Superseded by:

## Decision or non-goal
`TRACKERS` in `tools/settings.env` lists the names of the trackers,
separated by spaces, and each tracker gives the command of its adapter in
`<NAME>_TRACKER`, with the rules of engine record 0009. A brief has one
line `Tracker <name>: <link>` for each tracker. emrys asks the adapter two
questions, `check <link>` and `done <link>`, and reads only whether the
command ends with a fault. emrys writes nothing to a tracker.

## Reason
Andrew Morger, 2026-12-07, the brief trackers-of-a-brief: one brief can
be tracked in Azure Boards and in beads at the same time
(`docs/discovery/pair-with-beads.md`). `REQUIRE_TICKET` knows one tracker
and one form of link, `AB#<number>`, written in the core. Rejected: a
form of link for each tracker in the settings (it checks the text, and not
that the item exists, and it cannot say that the work is done); a
tracker in the core, such as beads or Azure Boards (the core knows no
tool, engine record 0011); `<NAME>_ADAPTER` (a stack and a tracker with
the same name would share one setting); emrys moves the tracker on each
decision (side effects outside git, and a later brief can add it).

## Consequences
The rule that each tracker has a line is a rule of the kind, from
"proposed", with no program. The question `check` is asked by the
commands that check a brief, `emrys brief check` and `emrys brief
advance`, after the rules of the kind; the question `done` by `emrys
brief close`. A check of a brief now starts a program when the settings
name a tracker. A team writes an adapter for each tracker; emrys ships
none. An adapter that does not run and an adapter that says no give the
same fault, and the adapter explains itself on the error stream.
`REQUIRE_TICKET` and its line `Ticket` stay as they are.
