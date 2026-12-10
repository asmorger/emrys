# 0032. A discovery note carries its candidates in a table that emrys reads

Status: accepted
Date: 2026-12-10
Level: engine
Superseded by:

## Decision or non-goal
A discovery note is `docs/discovery/<slug>.md`. emrys reads one part of
it: the section "## Candidates", a table whose first cell of a row is
the name of a candidate and whose last cell is its ending, `feature <id>`
or `dropped: <reason>`, or nothing. The state of a note is a closed set
in the core: inbox, open, or expired. A candidate has no id. A module
`discovery` of the core holds this, beside `finding`; its check is the
fifth of `emrys check`. The template `templates/discovery.md` is a
fourth starting file (engine record 0030), and the skill emrys-discover
is a seventh skill (engine record 0024). emrys writes no feature in the
map: a person or an agent does.

## Reason
Andrew Morger, 2026-12-10, the brief intake-funnel: a team works in the
repository with no ticketing system, and a request needs a place before
it is a feature. "The fluid identity is a real concern, but maybe that's
just file edits, personal or agentic": so a candidate has a name and no
id, and nothing of emrys joins to it before it enters the map. Rejected:
a second folder for an inbox, because a note with no table says the same
with one kind of file; a status line in the note, because the endings of
the rows already give the state, and a second fact could differ from
them; a command that writes the map, because `emrys map check` checks an
edit, and the form of a feature would have a second home.

## Consequences
A team has one place for a request, and `emrys check` finds a note that
names a feature that does not exist. A note that a person wrote before
this record, with no table, stays correct. The table is a form that a
person can break by hand: the check names the row. The count of the
skills and of the starting files is in more sentences of the
specifications than before, and each new skill changes them again.
