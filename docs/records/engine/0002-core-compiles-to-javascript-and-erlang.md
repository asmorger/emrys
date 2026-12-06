# 0002. The tool is Gleam, the command runs on Node, and the core also compiles to Erlang

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
The package `emrys` in `app/` has the target JavaScript: people run the
command with Node. Every module of the core also compiles to Erlang. A
function that needs the platform (a file, a process, the exit code) is
an external function with an implementation for each target.

## Reason
Most people who will use the tool work on Windows, some with no WSL,
and they have Node. The specification tool, dream_test, runs only on
Erlang. A core that compiles to both lets the specifications call it
directly, which is fast. The gate builds both targets with warnings as
errors. Alternatives that were rejected: shell scripts (the kit that
this repository starts from; they need bash), and a test tool for the
JavaScript target (the person prefers the specification style of
dream_test and has used it).

## Consequences
A dependency must support both targets. A specification of the core
proves the logic on Erlang, not the build that people run: the
command-line specifications cover that build (client record 0001).
Keep the core pure, so that little code depends on the platform.
