# 0001. The specifications of @@stack@@ are dream_test specifications on Erlang

Status: proposed
Date: @@date@@
Level: @@stack@@
Superseded by:

## Decision or non-goal
The specifications of the stack @@stack@@ are dream_test specifications, in the Gleam
project in `specs/@@stack@@`, on Erlang. A specification file is a `*_test.gleam` in
`specs/@@stack@@/test/specifications`, with a function `tests()`. It gives its feature id
with `feature("<id>", [...])` of `emrys/spec`, around the `it` of a `describe`. A pending
specification is `pending("<sentence>")`. The adapter is the module `emrys/adapter` of the
project, and the BDD report of dream_test is the report for a person.

## Reason
emrys wrote this record from its template dream_test. dream_test runs on Erlang only. The
adapter is in Gleam, the language of the stack, so it needs no other program. It runs the
specifications in its own process, with the runner of dream_test: `gleam run` starts it in
the folder of the project, which the setting `root` names (engine record 0040 of emrys).

## Consequences
A developer of @@stack@@ needs Gleam and Erlang. `emrys stack install @@stack@@` downloads
the packages. A new specification file needs no registration: the adapter and `gleam test`
find each file in `test/specifications`. The adapter, `emrys/spec` and the main module of
the tests belong to the team, and emrys does not update them. The architect accepts this
record.
