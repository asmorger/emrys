# 0012. The share of specifications is rough guidance

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by: 0021

## Decision or non-goal
Specifications are about 5 to 10 percent of the tests. This is rough
guidance, and no check fails on it. A specification states what the
Product Owner must judge. All other tests are in `specs/test/unit`, run
by the same `gleam test`. Text that a script gives is compared with
`match_snapshot` of dream_test: a case is a folder in `specs/fixtures`,
and `specs/fixtures/record-expected` writes the answer of `tools/flow`.
This record supersedes engine record 0005, and keeps its other parts.

## Reason
Andrew Morger, 2026-12-02: "ammend the 5-10% rule to be rough guidance.
That ratio should be generally accurate." The number depends on how a
case is counted: 118 of 1,665 tests is 7.1 percent, and without the
second run of each case with CRLF it was 10.7 percent in the analysis of
that day.

## Consequences
The consequences of 0005 stay: the tests run on Erlang only, and
`specs/test/support/script.gleam` fails first when a snapshot is absent.
A person judges a set of specifications that is far from the share. The
number alone does not decide if a sentence is needed.
