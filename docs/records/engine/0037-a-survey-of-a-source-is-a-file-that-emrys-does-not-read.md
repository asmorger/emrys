# 0037. A survey of a source is a file that emrys does not read

Status: accepted
Date: 2026-12-12
Level: engine
Superseded by:

## Decision or non-goal
The skill emrys-survey is an eighth skill (engine record 0024), after
emrys-discover in the order of `node tools/skills`. It writes the survey
of an upstream source to `docs/surveys/<source>.md`. emrys reads no part
of that file: it has no command, no check and no template. The
architecture model says "the eight skills" where it said seven.

## Reason
Andrew Morger, 2026-12-12, the brief profile-a-source: "a skill only".
A source can have any form, and an agent can read each form with no code
in emrys. The team does not know yet what the ledger of statements needs
from a survey, so a format that emrys checks would be a guess. Rejected:
a command `emrys survey new` with a template, because a template fixes
the sections before one survey of a real source exists; the folder
`docs/discovery`, because `emrys check` reads each file there as a
discovery note; the word "profile", because it is the home folder of a
person in `emrys install`.

## Consequences
A new skill costs one name in `tools/skills` and its text. `emrys
install`, `emrys uninstall` and the package carry it with no other
change, because they read the list of the skills. Nothing warns about a
survey that is old or wrong: a person answers "Is this survey correct?",
and deletes the file when the ledger of that source exists. The feature
statement-ledger can give the survey a format later, with its own
record.
