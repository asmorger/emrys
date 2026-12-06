# 0002. record new refuses a level that is not a stack, and tools/flow shows its form

Status: accepted
Date: 2026-12-03
Level: feature
Feature: notes
Superseded by:

## Decision or non-goal
`emrys record new <level> <slug>` with a level that is not product,
feature or a stack of the settings is refused on the error stream with
the levels of the repository, and exit code 2. `tools/flow record new`
prints its form, "FAIL  Use: flow record new
<product|engine|client|feature> <slug> [feature]", with exit code 1. This
is a difference from the script; it adds to the rows of record 0001.

## Reason
Andrew Morger, 2026-12-03, at the Plan step of the brief named-stacks:
one rule in each repository, because the levels come from the settings
(engine record 0020), and a form with engine and client is wrong in a
repository with other stacks.

## Consequences
The recorded cases level-team and level-and-slug-wrong are removed; the
specification of named-stacks for "record new team x" and a unit test of
a wrong level and a wrong slug keep the answer of emrys. The help of
`record new` still lists engine and client: it reads no settings.
