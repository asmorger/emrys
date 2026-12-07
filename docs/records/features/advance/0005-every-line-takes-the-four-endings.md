# 0005. Every line of a brief takes the same four endings

Status: accepted
Date: 2026-12-06
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief close` accepts the four endings spec, test, record and
expires on a line of each section: a goal, a non-goal, an example row,
an open question and a decision. The section of a line does not choose
its ending; what keeps the line does. This adds to feature records 0002
and 0003, whose lists of endings by section it replaces.

## Reason
Brief one-set-of-endings, Andrew Morger, 2026-12-06, from the findings
`a-decision-cannot-end-with-a-test` and `a-goal-cannot-end-with-a-record`.
A decision about an edge that a unit test states, and a goal whose
reason a record keeps, had to end with `(expires)`, so the brief no
longer said where the line was kept. Rejected: a rule in the skill alone
that such a line expires (the brief then loses the pointer), and a new
ending for a line that a build checks (a non-goal of the brief).

## Consequences
A line that a section never ended that way before, such as a decision
with a test, now runs the engine adapter for the page of the tests, as a
goal with a test does. A goal can end with a record, so the Close skill
must still ask first whether a specification or a test states it: a
record does not describe behavior.
