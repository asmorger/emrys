# 0008. The steps of the work belong to the status of a kind, and git answers one question for them

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
Each status of a `Kind` (record 0006) also holds its step: what comes
next, with which skill, and who does it; and what a person reads when a
document gets this status. Both are functions that give lines. A step
gets the name of the document, and if the document waits for a merge.
`Files` gets one function for that: is this path on the main branch, or
is there nothing to wait for. Only the edge calls git.

## Reason
Product record 0001: the steps of the work must not need a refactor for a
second kind, and the plan of the brief that brings them decides the form
in an engine record. Alternatives: the steps in a branch on the status in
each command (the refactor that record 0001 refuses); the steps in a file
of the repository (a person could change them with no change to emrys, but
no person has asked for it, and a language of steps would be made before
a second kind shows what it needs).

## Consequences
`emrys brief next` and `emrys brief status` name no status. A second kind
gives its steps with its statuses, in its own module. The text of a step
names commands, so it changes when emrys gets one that a step names.
