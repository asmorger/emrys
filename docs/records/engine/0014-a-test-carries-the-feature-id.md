# 0014. A test carries the feature id, and the engine adapter shows the tests

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
A test in `specs/test/unit` can carry the feature id, with the same call
as a specification: `feature("<id>", [...])`. The folder says what it
is: `core` and `command` hold specifications, which the Product Owner
judges; `unit` holds tests. The engine adapter answers a new question,
`render <feature> tests`, with the tests of the suite `unit` that carry
the id. emrys asks only the engine adapter, because the tests call the
core. `feature check` and `feature pending` read the specifications only.

## Reason
The cold reader of `advance` (2026-12-02 and 03): the specification files
left 4 of 10 questions silent, and the unit tests answered all 10. The
second review by Fable: Specification by Example and Living
Documentation keep the key examples for the person who judges, and
generate the full reference from the same source. Alternatives: move
tests into the specifications (the share of engine record 0012 is lost),
or a third setting for a test adapter (one more command to configure, and
the tests run with the same tool).

## Consequences
A unit test file without the call is not on any page: nothing fails. The
recorded cases of a command show on the page of the feature whose file
of cases carries the id. `emrys check` does not read `specs/test/unit`.
The full page runs the suite `unit` one more time, about 2 seconds.
