# 0026. The Feature Map declares its areas, and the limit of an area is in the map

Status: accepted
Date: 2026-12-06
Level: engine
Superseded by:

## Decision or non-goal
`docs/feature-map.yml` has a list `areas` beside `features`: each area
has an id, a name, and a limit of "now" that can be absent. A feature
names its area by the id. The limit of an area is in the map, and
`NOW_LIMIT` stays in `tools/settings.env` as the limit of the whole map.
The site reads the areas from `emrys map render`, and keeps no table of
its own.

## Reason
Brief feature-groups, Andrew Morger, 2026-12-06: a team with hundreds of
features needs its own part of the map and its own limit of work in
progress (`docs/discovery/scale-to-a-large-codebase.md`, item 3). The
Product Owner owns the map and its order, so the limit of an area is
beside the area that it limits. Alternatives that were rejected: a
setting for each area (`<AREA>_NOW_LIMIT`: an area is named in two
files, and the team, not the Product Owner, owns the settings); an area
as a free text on the feature with no list (a typing mistake makes a new
area, and an area has no place for its name or its limit); the table
`groupsOfSite` of the site generator (a second home of the areas, which
a command of emrys cannot read). The brief feature-groups named them
"groups"; the brief groups-become-areas rewrote this record in place
with "area", on the word of Andrew Morger as architect, 2026-12-06,
before any release had it: "group" said nothing, and was already the
word of the groups of commands.

## Consequences
A map with no list `areas` reads and checks as before, so a repository
that does not use areas changes nothing. An area is a place for what a
later brief adds to it, such as an owner or records of its own. The
site depends on the layout of `emrys map render`: a change of that
layout is a change of the site generator too.
