# Finding: "shipped" has two meanings in the map

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: a review of the features of the map, before emrys starts in a repository at work
About: guidance
Status: open

## What happened
The Product Owner holds source-survey and code-archaeology at "now"
until a team uses them on real work. The 17 features of 2026-12-15 and
2026-12-16 became "shipped" on the day after their merge, or on the same
day.

Some of those 17 were not used in this repository. No commit of
`docs/feature-map.yml` has a line "queue". `tools/settings.env` has
`PULL_REQUESTS=no`, and gives no value to `DRAFT_PULL_REQUESTS`,
`HAND_OFF` and `BRIEF_LIMIT`. Their specifications pass, and no team has
used them.

## What you expected
One meaning for "shipped", so that a reader of the map or of a cycle
report knows what was proved.

## What you did then
Nothing. The horizon is the decision of the Product Owner.

## Proposed change to the design
Not decided. The glossary says what the Product Owner must see before
"shipped": passing specifications, or one real use. See the finding
`2026-12-17-the-map-cannot-say-merged-and-waiting`.
