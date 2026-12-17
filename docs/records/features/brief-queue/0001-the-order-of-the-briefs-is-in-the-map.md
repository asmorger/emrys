# 0001. The order of the briefs of a feature is a line of the map

Status: accepted
Date: 2026-12-15
Level: feature
Feature: brief-queue
Superseded by:

## Decision or non-goal
A feature of the map has a line `queue`, with the names of its briefs
in the order of their work. `emrys map queue` writes the whole line. A
person decides the order, and a skill proposes it. The line is written
on the main branch, and not on a planning or an implementation branch.
A name of the queue with no brief is passed over, and is not a fault.

## Reason
A Product Owner writes several briefs for one feature in one morning,
and a developer takes them in order (Andrew Morger, 2026-12-15). The
order needs one home.

Three homes were possible. A line "After" in each brief makes a chain:
a change of the order edits two or three briefs. The order of the
planning merges needs nothing written, but it is only in the history of
git, and nobody can change it. The map holds all other order already,
the Product Owner owns it, and one line changes the order of three
briefs. Andrew Morger chose the map: "It feels more orthoginal."

The map has one danger. When each planning branch writes its own name
into the line, two plans of one morning collide in the map at the
second merge. So the command refuses on a branch of a brief.

A brief is temporary, and the map is permanent. So the line can name a
brief that is closed, or one whose planning is not merged yet. A fault
for such a name would stop the Product Owner who writes the order
first, and would make each close edit the map.

## Consequences
The Product Owner can write the order before the plans merge, and
change it in one place. A wrong name in the queue is not found as a
fault: `emrys map next` shows a brief that the queue does not name. The
names of closed briefs stay in the line until a person writes it again.
