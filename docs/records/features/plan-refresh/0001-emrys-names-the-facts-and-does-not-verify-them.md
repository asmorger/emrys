# 0001. emrys names the facts of a plan to verify, and does not verify them

Status: accepted
Date: 2026-12-16
Level: feature
Feature: plan-refresh
Superseded by:

## Decision or non-goal
emrys does not verify a fact of a plan. For a specified brief, the
context names each file of the plan that changed since the plan, and
each row of "Verified facts" that names such a file. The agent verifies
each fact again.

## Reason
The outcome of the feature in the map is: "When the turn of a brief
comes, the developer learns which facts of its plan are not true now."
emrys cannot know that. A row of "Verified facts" holds a fact and how
it was checked, in the words of a person: a command, or a file to read.
emrys has no rule that runs those words, or that compares a result.

A changed file is what emrys can know from git. It is a place to start,
and not a result: a fact can be true after a change of its file, and
false with no change of a file that the plan names. Andrew Morger
agreed to this limit in the review of the brief changed-since-the-plan
(2026-12-16), and to this record at its close.

## Consequences
The lines of the context are short, and need no new form of a fact.
The skill emrys-implement still says to verify each row. A check of a
fact by emrys needs a new brief, and a form of a fact that a program
can run.
