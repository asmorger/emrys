# 0017. The commands of a view are forms of emrys help

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
The gate of the architecture model also compares each "emrys <words>"
in the label of a step of a dynamic view, or of a relation, with the
forms that `emrys help` prints, from the Node build
(`tools/architecture/commands.mjs`). The literal words of a form come in
its order; a placeholder takes one word, or the rest of the label when
it is the last one, and never a word that starts with "--"; a part in
[ ] may be left out. A label ends at a comma. This record adds to engine
records 0015 and 0016.

## Reason
Andrew Morger, 2026-12-03: "the command wording in the views". The
views said `emrys brief advance --by Product Owner`, with no name: a
person who copies it gets a refusal. The usage of the product states the
forms, so the check keeps no list of commands. Alternatives: a list of
commands in the check (a second copy of the usage), or no check (the
views drift, as the finding a-dynamic-view-says-more-than-the-process
showed).

## Consequences
A command in a view that emrys does not have, or with a missing or extra
word, fails the gate. The check is as good as `emrys help`: a form that
the usage does not print, such as `--all` of `feature specs` (finding
stet-help-does-not-show-all), is refused in a view until the usage
prints it. Values are not checked: "Product Owner" fills `<person>`. The
time of the gate step does not change (about 1.8 s). Still not checked:
the relations to systems outside the code.
