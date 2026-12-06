# Finding: the core prototype: a `pending` in a Gleam file is a stub, and the report shows it

Date: 2026-12-02
Found by: agent (Claude Code, Fable 5.2), in the foundation session
During: foundation, the two prototypes
About: test tool
Status: done

## What happened
A `pending("suggests the nearest command for a mistyped word")` was
added to `specs/test/core/usage_test.gleam`. The run passed: "8 run, 0
failed, 7 passed, 1 pending". The JSON report gave it the status
`pending` with the tag `usage`. `tools/adapters/engine results usage`
printed it as `pending`, and `tools/flow feature pending usage` printed
its sentence. With one expected value changed in a different
specification, `tools/precommit` failed at the step `40-specs`.

An earlier prototype the same day used Gherkin `.feature` files: a stub
there needed the tag `@pending` and a filter, because an undefined step
fails. The person then chose Gleam specifications.

## What you expected
READINESS: a person can read the rows before the code exists, and a
script can count the pending specifications of one feature. Both are
true, from the report. A table of three rows is three sentences.

## What you did then
Rewrote engine record 0001 (proposed) and removed the prototype line.

## Proposed change to the design
none

## Why it is done
It proposes no change. Engine record 0001 has the result.
