# Finding: a Gleam project cannot hold dream_test tests and build for JavaScript

Date: 2026-12-02
Found by: agent (Claude Code, Fable 5.2), in the foundation session
During: foundation, the scaffold
About: test tool
Status: done

## What happened
The first layout had the dream_test specifications in `app/test`.
`gleam test --target erlang` passed. `gleam build --target javascript`
failed: "Unsupported target ... This value is not available as it is
defined using externals, and there is no implementation for the
JavaScript target", at `discover.to_suite` and `runner.run` in the test
module. The build compiles the `test` folder too, and `gleam build` has
no option to leave it out.

## What you expected
The plan: one project, the command on JavaScript, the tests on Erlang.

## What you did then
Moved the specifications to a second project, `specs/`, with the target
Erlang and a path dependency on `app/`. Engine record 0003 (proposed).

## Proposed change to the design
none. A fact for the plan of the tool.
