# 0021. The recorded cases are snapshots of what emrys answers

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
A recorded case is a folder in `specs/fixtures`, and its
`expected.snap` holds what emrys answers, compared with `match_snapshot`
of dream_test. The first run of a new case writes its snapshot, and a
person reads it in the diff before the commit; to record a case again,
delete its `expected.snap` and run the tests. The run with Windows line
endings writes nothing: it fails until the first run wrote the
snapshot. Specifications are still about 5 to 10 percent of the tests,
as rough guidance. This record supersedes engine record 0012, and keeps
its other parts.

## Reason
Andrew Morger, 2026-12-03, before the repository is made public:
`tools/flow`, the first script, is removed. The port is done, and the
script was only the reference that wrote the snapshots. When the
snapshots were recorded again from emrys, each of the 71 that changed
differed only by the translations to the text of the script, which the
test support no longer makes: the name of a command, the title of a new
brief, and the load of a draft.

## Consequences
`specs/fixtures/record-expected` and the translations in
`specs/test/support/script.gleam` are removed; the tests of a case are
named "answers as recorded: <case>". `contract diff` and `brief contract`
left with the script: the feature `contract` (later) builds them in
emrys, and until then `emrys brief close` stops when `CONTRACT_COMPARE`
is yes. The feature records `differences-from-flow` stay, as the record
of the decisions of the port.
