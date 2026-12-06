# 0019. The form of a feature id is a setting of each stack, and a test ending is checked on the full page

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
emrys has no fixed text for a feature id. Each stack gives the form of
the id in `tools/settings.env`, `ENGINE_FEATURE_ID` and
`CLIENT_FEATURE_ID`, with the mark `{id}`. With no setting, the form is
`feature("{id}"`, the form of this repository. A file carries an id
when its text has the form with the id in place of the mark. A
"(test: <name>)" ending of a brief is checked against the full page of
the feature, which the engine adapter gives (engine record 0014), and
emrys reads no test file. `TEST_DIR`, `TEST_FILES` and `CASES_DIR`
leave the settings.

## Reason
Andrew Morger, 2026-12-03, at the Plan step of the brief
stack-agnostic-adapter: "A setting". A spike of emrys on Go showed that
only the feature id and the test ending read Gleam text (findings
a-feature-id-must-be-written-as-in-gleam and
a-test-ending-must-be-a-quoted-name-in-a-file-with-the-gleam-id).
Engine record 0011 says that the core knows no language. Rejected: a
question to the adapter for the files of each id. It is exact for any
stack, but `emrys check` and `emrys context` would then need an adapter
and start a process for each stack, and the 83 recorded cases of spec,
context, all and changed have none, so their comparison with
`tools/flow` would end. The test ending uses the page because the page
is already the one list of the tests of a feature, and it holds the
recorded cases.

## Consequences
A team on Go, Rust or another stack writes one line in its settings.
The form is still a text match: a team chooses a form that no other
text has. A "(test: <name>)" ending needs the engine adapter, and the
close takes the time of one run of the tests (about 3 seconds here), and
more for a wrong name, which it looks for on the page of each feature.
The form `feature("<id>", [...])` of engine record 0014 is now the
setting of this repository.
