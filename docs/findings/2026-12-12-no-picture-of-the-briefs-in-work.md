# Finding: the Product Owners have no picture of the briefs in work and their dependencies

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: other
Status: open

## What happened
The Product Owners asked for more pictures. They want to see the briefs
that wait or are in work, and how they depend on each other. Today
`emrys map render` prints one table for each area, with the columns
Horizon, After and Brief. The cycle report is one HTML page of tables.
The LikeC4 model shows the architecture, not the briefs.

## What you expected
A Product Owner sees a diagram: the features in work and waiting, the
brief of each one and its status, and the arrows of `after`.

## What you did then
Nothing in the code.

## Proposed change to the design
A view generated from the map and the briefs, for Product Owners. The
choice of tool is open, and the one that a Product Owner reads most
easily wins. Suggestions only: Mermaid shows on GitHub and in many
editors with nothing to install. LikeC4 is already the tool of the
architecture model, but it needs a build. The view can be output of
`emrys map render`, a part of the cycle report, or a page of the site.
