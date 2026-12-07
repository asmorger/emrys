# 0001. BRANCH_PREFIX is a folder of branches, and git checks its name

Status: accepted
Date: 2026-12-07
Level: feature
Feature: branch-names
Superseded by:

## Decision or non-goal
`BRANCH_PREFIX` is a folder of branches, not the start of a name: emrys
joins it to `plan/<name>` and `impl/<name>` with one "/", and ignores a
"/" at its end. emrys does not check the name itself: git checks a
branch, and its fault is shown.

## Reason
Brief branch-prefix, accepted in a fast-forward by Andrew Morger,
2026-12-07. More than one root of emrys can live in one repository
(feature in-a-folder), and two roots with a brief of the same name shared
one branch. A folder of branches per root keeps them apart, and both
forms that a person writes, with or without the "/", give one name.
Rejected: a prefix joined with no "/", where `samples-demo` and
`samples-demo/` give two names; a check of the name by emrys, a second
copy of the rules of git (engine record 0010).

## Consequences
A branch with the name of the folder, for example `samples`, cannot
exist beside `samples/demo/plan/x`: git refuses, and emrys shows its
fault. A team that adds or changes the setting while a brief is in work
renames its branch with git: emrys does not.
