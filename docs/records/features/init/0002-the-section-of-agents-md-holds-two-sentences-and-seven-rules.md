# 0002. The section of emrys in AGENTS.md holds two sentences and seven rules, and emrys writes no file of one harness

Status: accepted
Date: 2026-12-14
Level: feature
Feature: init
Superseded by:

## Decision or non-goal
The section of `AGENTS.md` that emrys owns (engine record 0044) holds a
heading, two sentences and seven rules. The sentences say that the
repository uses emrys, and that an agent runs `emrys help --agent`
before the first command. The rules say when an agent uses emrys: a
brief before code, no brief for a defect, where to continue, the skill
before the step, who decides, the check, and the finding. The section
holds no list of the commands, the statuses, the skills or the roles.
emrys does not warn when the section in a file is old. emrys writes this
section into `AGENTS.md` only, and into no file of one harness, such as
`CLAUDE.md`. This record supersedes feature record init/0001, whose
sentence "emrys never changes an `AGENTS.md` that exists" is no longer
true.

## Reason
Andrew Morger, 2026-12-14, in two briefs of the same day. First:
"two sentences". Then, after the section was read in a file: "a little
more information about the emrys workflow", but "I don't want to
overwhelm the Agents.md context". The two sentences say how an agent
learns the commands. They do not say when an agent uses emrys, so a
session can start code with no brief. Each rule is a trigger or a habit,
and changes only when the process changes. The reason of record
init/0001 still holds for the lists: a copy of the commands in a file of
a team goes old with no fault, and `emrys help --agent` prints the text
of the installed version. Rejected:
- The list of the statuses, the table of the skills, the roles and the
  two pull requests in the section: the skills and `emrys brief next`
  say each of these at the moment that an agent needs it, and the
  section is read in each session.
- A warning in `emrys ready` for an old section: an old section is
  still correct, only shorter (Andrew Morger, 2026-12-14, two times).
- A section in `CLAUDE.md` or in the file of another harness: emrys knows
  no harness outside the two folder structures of the skills.

## Consequences
The section is about fifteen lines. The rules name five commands, one
status and one skill: a test fails when emrys no longer has one of them,
so a rename changes the section in the same change. A team that wants
more instructions writes them outside the two marks. A team gets a new
text of the section only when it runs `emrys agents sync`. A later brief
that adds a list to the section must first change this record.
