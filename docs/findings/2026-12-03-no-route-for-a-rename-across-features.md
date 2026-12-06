# Finding: no route for a rename that touches every feature

Date: 2026-12-03
Found by: agent (Claude Code, Opus 5.5)
During: foundation, outside an increment
About: rule
Status: done

## What happened
The Product Owner and architect decided to rename the product from stet to
emrys. The rename changes behavior that the specifications state: the usage
text, the "next" lines of `brief advance`, and the name of each command in the
messages. About 1075 occurrences in 150 files, and about 390 in `specs/test`.
A brief needs one feature id of the map, and the rule is one brief in work
for each feature. The rename belongs to no feature, and to all of them.

## What you expected
A route in AGENTS.md for a change of behavior that crosses all features, or a
clear word that a rename of the product is foundation work.

## What you did then
Asked the person. On the word of Andrew Morger (architect and Product Owner,
2026-12-03), the rename was done as an architect change outside the brief
process, with this finding. Prompt logs, findings, and `trial/design-log.md`
keep the name stet as history. The current files and the records say emrys.

## Proposed change to the design
Name the route in AGENTS.md, "What this process does not cover": a rename of
the product, or another change that crosses all features with no new intent,
is a change by the architect on the word of the Product Owner, with a finding.

## Why it is done
`AGENTS.md`, "What this process does not cover", names the route, on
the word of Andrew Morger (2026-12-03): a change by the architect on the
explicit word of the Product Owner, on its own branch, with a finding;
each changed specification sentence is listed for the Product Owner, and
a person approves the merge. Rejected: a brief with "Feature: none",
which no feature id of the changed specifications follows.
