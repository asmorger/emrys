# 0001. The cycle report measures decisions, and no time

Status: accepted
Date: 2026-12-12
Level: feature
Feature: cycle-report
Superseded by:

## Decision or non-goal
The cycle report measures a cycle in the decisions that the Product
Owner judged: the load of each brief that the cycle closed. It is a
non-goal to measure time: emrys counts no hours and no days, for a
person or for an agent.

## Reason
Andrew Morger, 2026-12-12, the brief load-in-the-cycle-report: the goal
is to "plan enough briefs to cover 1 day of human attention". The
attention of the Product Owner is what limits a cycle, and emrys counts
it already for each brief. The budget of a next cycle is then the load
that the last cycle finished, the "yesterday's weather" of Extreme
Programming, with no estimate. Rejected: hours of a person, because
emrys cannot see them and a person must then report them; the time
between two commits, because it measures the clock of an agent and not
the attention of a person; a count of briefs, because a brief has no
size.

## Consequences
The number needs no input from a person. It compares only cycles of one
team, because a decision of one team is not a decision of another. A
brief that makes its lines many at the close counts a little more than
the Product Owner read. A team that wants to know its speed in days
reads the dates of its reports.
