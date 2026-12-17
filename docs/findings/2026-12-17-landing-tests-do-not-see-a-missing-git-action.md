# Finding: the scripted tests of a landing do not see a git action that is missing

Date: 2026-12-17
Found by: Claude (Fable 5.2), in Claude Code
During: a review of the domain and the tests, with the skill domain-review
About: test tool
Status: open

## What happened
The tests of `brief advance` give a script to the fake of git: a list of git words, each with its answer. `specs/test` has about 830 such answers. The fake `files_and_git` in `specs/test/support/files.gleam` looks up each answer. It does not notice an answer that nobody asked for.

The agent put one fault at a time into a copy of the repository, and ran all the tests:

| Fault in `brief_advance.gleam` or `git.gleam` | Tests with a script | Tests on a real git repository |
| --- | --- | --- |
| The merge into main does not switch to main first | All pass | 3 fail |
| The merge of main into the branch, before the gate, does not happen | All pass | 3 fail |
| The number of commits behind main is always 0 | 13 fail | 3 fail |
| The fault of the commit of an approval is ignored | 1 fails | All pass |

17 tests of the release files failed in the copy with no fault too. The table does not count them.

The scripts also have a cost. Commit 5826908 added one question to git, `rev-list --count HEAD..main`. It touched 15 files in `specs/test`.

## What you expected
A test of a landing fails when the landing leaves out an action of git. A new question to git changes only the tests of its own behavior.

## What you did then
Nothing changed. The tests on a real git repository protect the two actions today. Andrew Morger decided on 2026-12-17 to record this for later.

## Proposed change to the design
Write one fake repository in `specs/test/support`. It holds the branches, the current branch and the commits, and it answers git from them. A test gives only what differs from a plain repository. After the run, the test checks the state of the repository.

Start with `specs/test/core/brief_advance_test.gleam`: 35 tests in 1,333 lines. Compare the result with the tests of today, and continue only when it is better. The sentences of the specifications do not change.
