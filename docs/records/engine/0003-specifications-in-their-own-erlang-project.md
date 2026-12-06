# 0003. The specifications are a second Gleam project, with the target Erlang

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
`specs/` is a Gleam project of its own with the target Erlang. It
depends on `emrys` by path (`../app`) and on dream_test. `app/` has no
`test` folder.

## Reason
`gleam build --target javascript` compiles the `test` folder of a
project too. dream_test has no JavaScript implementation, so a test
module that uses it stops the JavaScript build of the whole project
("Unsupported target"). Found on 2026-12-02 (finding
`javascript-build-compiles-the-tests`). The Gleam compiler has no option
to build without the tests.

## Consequences
One `gleam test` in `specs/` runs all specifications. A developer test
that must run on JavaScript has no place yet. When dream_test supports
JavaScript, this record can be superseded.
