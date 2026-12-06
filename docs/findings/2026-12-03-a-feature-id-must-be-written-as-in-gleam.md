# Finding: a feature id must be written as in Gleam

Date: 2026-12-03
Found by: Claude Code (Opus 5.5)
During: a spike of emrys on a Go repository, before the brief stack-agnostic-adapter
About: command
Status: done

## What happened
A small Go repository gave the feature id of its specifications as
`spec.Feature(t, "greet")`, in the form that its stack records state.
`emrys ready` passed, and `feature pending`, `feature specs` and
`feature check` were correct through the Go adapter. But `emrys check`
and `emrys spec check` gave, for each file:

    FAIL  greet/spec_test.go carries no feature id of docs/feature-map.yml.
    Add the id of its feature, in the form that the stack records give.

and `emrys context greet` listed no specification file. The check is the
text `feature("<id>"` (`specification.carries`). A comment
`// feature("greet")` in each Go file made both pass.

## What you expected
That the form of the feature id is the one the stack records give, as
the message says, and that a stack other than Gleam can satisfy it
without writing Gleam in a comment.

## What you did then
Nothing in the repository. The spike is in a scratch folder.

## Proposed change to the design
emrys asks the adapter which files carry a feature id, as it asks for
the results and the pages (engine record 0009), and reads no syntax of
a test language. A setting with the form of the id, for example
`FEATURE_ID_FORM='feature("{id}"'`, is a smaller alternative. The brief
stack-agnostic-adapter.

## Why it is done
The brief stack-agnostic-adapter, 2026-12-03: the form of the id is a
setting of each stack, ENGINE_FEATURE_ID and CLIENT_FEATURE_ID (engine
record 0019, chosen by Andrew Morger over a question to the adapter).
Real Go files pass `emrys spec check` and `emrys context` with no Gleam
text.
