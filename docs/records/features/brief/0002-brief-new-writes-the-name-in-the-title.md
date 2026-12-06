# 0002. A new brief has its name as its title, where tools/flow keeps the template's

Status: accepted
Date: 2026-12-03
Level: feature
Feature: brief
Superseded by:

## Decision or non-goal
`emrys brief new <name>` writes "# Brief: <name>" as the title. `tools/flow`
keeps "# Brief: <short name of the change>". The recorded cases of
`brief new` compare the file with the title of the template put back, as
they put back "flow" for "emrys" in the text.

## Reason
Brief brief-check-title (Andrew Morger, 2026-12-03): `brief check` fails
on the title of the template, so a new brief must not start with that
fault. The alternative, to change `tools/flow` too, makes the reference
script hold a decision that it did not make.

## Consequences
The 8 recorded cases of `brief new` keep their comparison with the
script. A reader of `expected.snap` sees the title of the template, and
must know that emrys writes the name.
