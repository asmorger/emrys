# Finding: a replaced test file loses tests, and no check reports it

Date: 2026-12-16
Found by: Claude (Fable 5.2), in Claude Code
During: brief record-number-at-the-join, skill emrys-implement
About: test tool
Status: open

## What happened
The agent wrote the unit tests of the brief to `specs/test/unit/record_number_test.gleam`. A file with that name was there, with 11 tests of the feature "check". The write replaced them with 5 new tests. `tools/precommit` passed: 2662 run, 0 failed.

The agent saw it only because the number of the run was 6 lower than its own sum. `git status` showed the file as changed, and not as new.

## What you expected
A fault, or a line, for a change that removes tests of a feature that the brief does not name.

## What you did then
Restored the file from the last commit. Wrote the new tests to `specs/test/unit/record_number_at_the_join_test.gleam`. The gate then ran 2668 tests.

## Proposed change to the design
Two possible changes, for a person to decide:

- The skill emrys-implement says: before you create a test file, look if a file with that name exists.
- `emrys check`, or the approval of an implementation, compares the tests of each feature with main. It names each test that main has and the branch does not have, when the brief is of another feature.
