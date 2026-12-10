# Finding: the close asks the Product Owner before the approval, and the tables say it does not

Date: 2026-12-10
Found by: Claude Code (Opus 5.5), in a run with no person, on the word of Andrew Morger
During: brief intake-funnel, skill emrys-close, step 3
About: skill
Status: open

## What happened
Andrew Morger asked for three specified briefs to be implemented and
closed overnight, with a stop only at the approval of the
implementation. The specifications of intake-funnel passed, and each
goal, row and decision got an ending that `emrys brief close` accepts.
The six non-goals did not: step 3 of emrys-close says "Ask the Product
Owner before you let one expire or make one a product record", and
`emrys brief close intake-funnel` refuses each non-goal with no ending.
So the brief stays, and the branch waits for a word of the Product
Owner before the approval.

## What you expected
The table of the skills in `AGENTS.md` says that Close starts when all
specifications pass and stops at "The approval of the implementation",
and emrys-implement says "No decision of a person is between the two"
(Implement and Close). Both read as one route with one stop. But each
brief has at least one non-goal (the template asks for one), so the
close always has a second stop for the Product Owner before the
approval.

## What you did then
Stopped the brief at that step, with the gate passing, and committed
the other endings. The endings that I propose for the non-goals are in
my summary to the Product Owner, for one answer.

## Proposed change to the design
Name the stop where the process has it. For example: the table of the
skills says that Close stops at "the endings of the non-goals and the
open questions, for the Product Owner, then the approval"; or the
skill emrys-specify asks the Product Owner for the ending of each
non-goal when they decide `specified`, so that the close has only the
approval left.
