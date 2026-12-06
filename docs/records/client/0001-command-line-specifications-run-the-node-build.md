# 0001. A command-line specification runs the Node build as a process, in the same form as the core

Status: accepted
Date: 2026-12-02
Level: client
Superseded by:

## Decision or non-goal
In this repository, the "client" is the command line as a person uses
it. Its specifications are in `specs/test/command/<name>_test.gleam`.
Each one starts the Node build (`node app/bin/emrys.mjs`) as a process,
with `emrys([...])` from `specs/test/support/terminal.gleam`, and reads
what the person sees: the text and the exit code. The form is the form
of engine record 0001: an `it` in a `describe`, the feature id with
`feature("<id>", [...])`, and a stub is a pending specification,
`pending("<sentence>")`.

## Reason
The core specifications run on Erlang, so they do not prove the build
that people run. These do. They state only what a person sees at the
terminal: a rule of the core is specified once, in the core.

## Consequences
The gate builds for Node before it runs them. They are slower: about
0.2 seconds each. A specification that needs a repository must make it
in a temporary folder.
