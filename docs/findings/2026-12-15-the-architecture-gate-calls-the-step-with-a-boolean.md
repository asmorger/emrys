# Finding: the architecture gate calls the step of a status with a boolean

Date: 2026-12-15
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: the brief worktree-merge, skill emrys-implement
About: other
Status: open

## What happened
The brief worktree-merge changes the step of a status. The step took a
boolean, "waits for a merge". It now takes one of three values: on
main, waits for a pull request, or waits for the merge of the command.

`tools/architecture/check.mjs` imports the Node build of the core, and
calls `step("x", false)` and `step("x", true)`. With the new type,
both calls gave the step of the third value. `tools/precommit` failed:

```
FAIL  view change: Architect decides "approved", and the step of "specified" names another person: the person who decided "specified"
```

The compiler of Gleam does not see this call, because it is in a file
of JavaScript.

## What you expected
A change of a type of the core gives a fault of the compiler in each
place that uses it.

## What you did then
Corrected the gate, in `tools/architecture/check.mjs`: it now calls
`kinds.planning(!waits, true)` for the value. A view with a merge by a
person is a view of a repository with pull requests. The gate is a
part of the foundation, so the architect must read this change.

## Proposed change to the design
Not decided. One possible change: the core gives one function for the
gate, with the person of each step, so that the gate does not know the
types of the core.
