# Finding: a test ending must be a quoted name in a file with the Gleam id

Date: 2026-12-03
Found by: Claude Code (Opus 5.5)
During: a spike of emrys on a Go repository, before the brief stack-agnostic-adapter
About: command
Status: done

## What happened
In the Go repository, `emrys feature specs greet --all` showed the test
`TestTrimsTheSpacesAroundAName` on the full page: the adapter answers
`render greet tests`. A goal of a brief ended with
`(test: TestTrimsTheSpacesAroundAName)`, and `emrys brief close` gave:

    FAIL  Goals: no test has the name "TestTrimsTheSpacesAroundAName". Give
    the name as "emrys feature specs greet --all" shows it, or write that test.

That is the name the page shows. `brief_close.find_test` looks for the
name between double quotes in the files of TEST_DIR, and a Go test
function has no quotes. With the name in quotes in a comment, the close
gave "does not carry the feature id", because the file had no
`feature("greet"`, though the adapter had put the test on the page.

## What you expected
That a name that the full page shows is a name the close accepts: emrys
and the adapter agree which tests belong to a feature.

## What you did then
Nothing in the repository. The spike is in a scratch folder.

## Proposed change to the design
`brief close` checks a `(test: <name>)` against the page that the
adapter gives for `render <feature> tests`, and reads no test file. The
brief stack-agnostic-adapter.

## Why it is done
The brief stack-agnostic-adapter, 2026-12-03: `brief close` checks a
"(test: <name>)" against the full page of the feature from the engine
adapter, and reads no test file (engine record 0019, feature record
advance 0004).
