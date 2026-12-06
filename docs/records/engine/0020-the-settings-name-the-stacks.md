# 0020. The settings name the stacks of a repository

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
`STACKS` in `tools/settings.env` lists the names of the stacks, separated
by spaces. With no value, the stacks are engine and client. Each stack
gives its settings with its name in capitals, "_" for "-": `<NAME>_DIR`,
`<NAME>_SPEC_FILES`, `<NAME>_FEATURE_ID` (engine record 0019) and
`<NAME>_ADAPTER` (engine record 0009). engine and client keep the
defaults of today; another stack has its name as its folder, "*" as its
pattern, and `feature("{id}"` as its form. The levels of a record are
product, each stack, and feature. A brief has one Stacks line for each
stack, read with the case ignored. `TESTS_STACK` names the stack whose
adapter gives the page of the tests; with no value, the first stack. The
Contract line belongs to the stacks of the kit: it is needed with no list
of stacks, or when `CONTRACT_COMPARE` is yes.

## Reason
Andrew Morger, 2026-12-03, the brief named-stacks, from the finding
kit-words-engine-and-client-do-not-fit-one-tool: a repository with one
stack or three acted as if it had two. Rejected: one list of names and
fixed folders, which a repository could not place; a stack as a section
of a second file, which adds a format for a few lines.

## Consequences
This repository needs no new setting. A wrong level is refused in each
repository with the levels of its settings. Engine record 0014, "emrys
asks only the engine adapter", is now the default of `TESTS_STACK`. The
contract between a pair of named stacks is not decided here.
