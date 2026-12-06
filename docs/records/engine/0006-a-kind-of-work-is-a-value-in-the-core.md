# 0006. A kind of work is a value in the core: its statuses in order, and the rules that each status adds

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
The core has a type `Kind`: a name, and a list of statuses in order. Each
status has a name and the rules that apply from it on. A rule is a
function from the text of a document to its faults. The feature is the
only kind now. A command takes the kind as a value, and no code outside
the module of the kind names a status or a section.

## Reason
Product record 0001: bug and tech-debt must not need a refactor of the
application. Alternatives: a kind in a settings file (a language of rules
must be made before a second kind shows what it needs); a branch for each
kind in each command (that is the refactor); a type with one variant for
each status (the compiler checks each case, but a second kind has other
statuses).

## Consequences
A second kind is a new module and one line in the list of kinds. A status
is a text and not a type, so a test checks the names. How a document says
its kind is not decided: a field with "feature" when it is absent is the
likely form, and the brief of the second kind decides it. A team cannot
add a kind with no change to emrys.
