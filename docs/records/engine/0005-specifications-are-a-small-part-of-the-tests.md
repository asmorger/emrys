# 0005. Specifications are 5 to 10 percent of the tests, and the other tests are in specs/test/unit

Status: superseded
Date: 2026-12-02
Level: engine
Superseded by: docs/records/engine/0012-specifications-are-roughly-5-to-10-percent.md

## Decision or non-goal
A specification states what the Product Owner must judge. All other
tests are in `specs/test/unit`, run by the same `gleam test`, with no
feature id. Text that a script gives is compared with `match_snapshot`
of dream_test: a case is a folder in `specs/fixtures`, and
`specs/fixtures/record-expected` writes the answer of `tools/flow`.

## Reason
The person who owns this repository, 2026-12-02: "the Specs should only
be 5-10% of the tests. I expect a full test suite outside of that." They
named birdie, and then the snapshot tool of dream_test, which needs no
new dependency. A snapshot of the script is an expected result that
neither a person nor emrys writes.

## Consequences
The tests run on Erlang only, as the specifications do (record 0003), so
the Node build is covered by the command-line specifications.
`match_snapshot` writes a file that does not exist, and passes, so
`specs/test/support/script.gleam` fails first when the file is absent.
When emrys replaces a script, its snapshots stay as the record of it.
