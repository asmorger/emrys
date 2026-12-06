# 0005. brief check gives the load of a draft, and tools/flow does not

Status: accepted
Date: 2026-12-03
Level: feature
Feature: check
Superseded by:

## Decision or non-goal
`emrys brief check` gives the Product Owner's load from the status draft
on, when the draft has a decision to judge. `tools/flow` gives it only
from "proposed" on. This is a difference from the script; it adds to the
rows of record 0004.

## Reason
Andrew Morger, 2026-12-03, chose this correction of the finding
brief-check-prints-no-load-for-a-draft: step 7 of the Brief skill asks
for the load before the question "Do you propose this brief?", and the
command gave it only after. A split is cheaper before the brief is
proposed. Rejected: move step 7 of the skill after the advance (no code
changes, but the load comes after the decision that it informs). A draft
with no example row, no non-goal and no open question shows no load: a
load of 0 tells the Product Owner nothing, and the specification "answers
"ok" with no load for a draft with empty sections" stays.

## Consequences
The comparison with the script leaves out the load of a draft
(`specs/test/support/script.gleam`), as it does for the title of a new
brief. A recorded case of a draft with decisions has no load line in its
snapshot, and emrys has one.
