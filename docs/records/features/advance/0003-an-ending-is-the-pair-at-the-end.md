# 0003. Every ending of a brief is the pair of parentheses at the end of its line, and tools/flow takes the last pair

Status: accepted
Date: 2026-12-03
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief close` reads the ending of a non-goal, an open question and
a decision as it reads the ending of a goal and a row: the "( ... )"
that closes at the end of the line, with the parentheses inside it in
pairs. `tools/flow brief close` takes the last "( ... )" of the line: this
is a difference from the script, and it adds to the rows of record 0001.

## Reason
Finding an-ending-cannot-name-a-sentence-with-parentheses, corrected on
the word of Andrew Morger, 2026-12-03. A decision whose specification
had parentheses in its sentence could not name it, so it expired. In the
brief help-for-agents, two sentences were reworded to avoid this. The
rule of the script was kept only while the recorded cases compared
`brief close` with it, and the port is done.

## Consequences
The recorded case `nested-parentheses` is removed: `- a (expires (x))`
is now an expiry with the text "(x)", which the close refuses, and the
script said "no ending". A unit test keeps that answer. Each line of a
brief ends the same way, and the Close skill has no exception for it.
