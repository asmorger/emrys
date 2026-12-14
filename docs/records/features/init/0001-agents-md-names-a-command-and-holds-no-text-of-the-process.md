# 0001. The AGENTS.md of a new root names emrys help --agent, and holds no text of the process

Status: superseded
Date: 2026-12-10
Level: feature
Feature: init
Superseded by: docs/records/features/init/0002-the-section-of-agents-md-holds-two-sentences-and-seven-rules.md

## Decision or non-goal
The `AGENTS.md` that `emrys init` writes has two sentences: the
repository uses emrys, and an agent runs `emrys help --agent` before the
first command. It does not hold the rules, the commands or the steps of
the process. emrys never changes an `AGENTS.md` that exists.

## Reason
Brief help-for-agents, accepted in a fast-forward by Andrew Morger,
2026-12-10. A file in the repository of a team keeps the text of the
version that wrote it, and a team does not run `emrys init` again after
an upgrade: a copy of the commands there would go old with no fault. The
command prints the text of the installed version. A team that has an
`AGENTS.md` owns its text (engine record 0030: emrys does not write over
a file that exists), so emrys prints the one line to add. The text of the
file is written in `tools/starting-files`, as the map with no feature
is: the `AGENTS.md` of this repository describes this repository.
Rejected: the generic sections of the `AGENTS.md` of this repository as
a starting file (they go old); a line added by emrys to a file of the
team (emrys would change a text that it did not write); a file of one
harness, such as `CLAUDE.md` (emrys knows no harness outside `emrys
install`).

## Consequences
A team that wants more instructions writes them below the two
sentences. A root that exists gets no file: `emrys init` refuses a
folder with a map, and `emrys ready` does not ask for `AGENTS.md`. A
later brief can make it ask.
