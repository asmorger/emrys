# 0011. emrys checks no tool of a stack, and the settings name the gate

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
The core of emrys does not know a language, a test tool or a gate step.
`emrys ready` checks what each repository of emrys needs: git and its
branch main, specification files, an adapter of each stack that runs, the
records, and the gate. It does not ask for a program such as Erlang. The
settings give the command of the gate, `GATE`, with the same rules as an
adapter (engine record 0009), and emrys reads only if it ends with a
fault. What an adapter answers does not change.

## Reason
Andrew Morger, 2026-12-02: "we shouldn't be testing for dev dependencies
like Erlang". `tools/flow ready` names Gleam, Erlang, dream_test and
`app/gleam.toml`: those are facts of the development of emrys, and a
person who uses emrys does not have them. When a tool is not there, the
adapter or the gate does not run. Alternative: one more question for an
adapter, `ready`. Each project must then write it, and it says what a run
of the tests says too.

## Consequences
A missing tool shows as an adapter that did not run, with the text of the
adapter. The checks of the tools, the prototypes and the people stay in
`tools/flow ready`, for the developers of this repository. Here, the gate
is `bash tools/precommit`, so this repository needs bash for its gate.
