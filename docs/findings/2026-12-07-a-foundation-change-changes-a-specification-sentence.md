# Finding: a change of the adapter, which is foundation, changes a specification sentence

Date: 2026-12-07
Found by: Claude Code (Opus 5.5)
During: the adapter of emrys answers the question "report", on the word of Andrew Morger, after brief test-reports
About: rule
Status: open

## What happened
Andrew Morger asked for the adapter of this repository,
`tools/adapters/emrys.mjs`, to answer `report [feature]` with the report
of dream_test for a person (engine record 0031), in place of nothing. The
adapter is foundation: AGENTS.md puts it outside the brief process, a
change by a person in the architect role. But the feature `reports` has a
specification about this same adapter, in
`specs/test/command/command_line_test.gleam`:

- Before: "emrys feature report usage: in this repository, says "note  engine: the adapter gives no report." and "note  client: the adapter gives no report.", with exit code 0"
- After: "emrys feature report usage: in this repository, each adapter names the report of dream_test for the feature, specs/build/reports/engine/usage.txt and specs/build/reports/client/usage.txt, which git ignores, so emrys says "ok    engine: specs/build/reports/engine/usage.txt" and "ok    client: specs/build/reports/client/usage.txt", with exit code 0"

So a change of foundation changes a sentence that the Product Owner reads,
with no brief.

## What you expected
That a change of foundation changes no specification sentence, or that
the rules say how such a change flows. The rule for a rename ("a change
by the architect on the explicit word of the Product Owner, on its own
branch, with a finding ... list each specification sentence that it
changes") is the nearest.

## What you did then
Followed the rule for a rename: the branch `adapter/dream-test-report`,
this finding, and the changed sentence above, for the Product Owner. The
branch is not merged: a person approves the merge. The specification can
no longer run the real adapter for a report, because a run of the tests
cannot start a second one, so it uses the recorded mode of the adapter,
`--report <file>`, with the report files already in their place.

## Proposed change to the design
The rules in AGENTS.md name a change of foundation that changes a
specification sentence, with the same route as a rename. Or a
specification of a feature does not describe the adapter of this
repository, and that sentence moves to a unit test of the adapter.
