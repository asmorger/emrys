# 0027. An area of the map is a level of records, between the stacks and the features

Status: accepted
Date: 2026-12-06
Level: engine
Superseded by:

## Decision or non-goal
The levels of a record are product, each stack, area, and feature. A
record of an area is in `docs/records/areas/<area id>`, with the line
`Area: <area id>` in place of `Feature:`, and the area is an area of
the map (engine record 0026). `emrys context` gives the records of the
area of a feature, after the records of the stacks. This record adds to
engine record 0020, which gave the levels product, each stack, and
feature.

## Reason
Brief area-records, Andrew Morger, 2026-12-06, from item 1 of
`docs/discovery/scale-to-a-large-codebase.md`: the records that a brief
must read grow with the age of the repository, because a decision about
one area of a large product has no level between the whole stack and one
feature. The areas of the map (engine record 0026) are that level, and
the map already declares them.
Rejected: an area as a sub-folder of a stack (an area crosses the
stacks, and the folders of the stacks are named by the settings); the
records of the area in the folder of each of its features (one decision
in many places); a new setting with the areas (a second home of the
areas).

## Consequences
A team can keep a decision of an area where only the briefs of that area
read it. The reading is smaller only when the team writes such a
decision in its area and not in a stack: `emrys context` still gives
each record of the product and of the stacks of a brief. A stack named
"area" would collide with the level; no repository has one.
