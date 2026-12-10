# Finding: the Feature Map has no path to retire, merge or delete a feature

Date: 2026-12-09
Found by: Claude Code (Opus 5.5)
During: a question of Andrew Morger, on main, with no brief: "Is the Feature Map ever-growing? Do we have a time-bomb if we never delete things from it?"
About: rule
Status: open

## What happened
Andrew Morger expects the team to ask whether `docs/feature-map.yml`
only grows. Today it has 18 features in 135 lines. A feature is a
capability and not a change: a new brief for a capability uses the
id of its feature, so the map grows with the surface of the product,
and not with the number of changes.

A feature id joins permanent things: each specification file carries
it (`emrys check` fails for a file with no feature id), the records of
`docs/records/features/<id>/`, and the `after` of other features (the
check of the map reports an `after` that is not in the map,
`AfterUnknownFeature` in `app/src/emrys/feature_map.gleam`). So a
shipped feature must stay while its behavior exists.

The horizon `dropped` exists, and `feature_work.gleam` reports a brief
of a dropped feature: "Delete the brief, or change the horizon." No
rule, skill or command says:

- when a feature that is `dropped` can leave the map, for example one
  with no specification, no record and no `after` that names it;
- how to retire a shipped feature whose behavior was removed, or to
  merge one into another: move its specification files to the new id,
  supersede or move its records, correct each `after`;
- who decides it. The Product Owner owns the map, and since engine
  record 0026 an area can have an owner.

`emrys map next` shows only the work that can start, so it does not
grow with shipped features. `emrys map render` gives each feature of
each area, with the shipped ones.

## What you expected
A rule for the end of the life of a feature, as there is one for each
status of a brief and of a record. At the scale of
`docs/discovery/scale-to-a-large-codebase.md` (hundreds of features,
areas with their own owners) this matters more: item 6 of that note
says that with small features "the map has a thousand entries".

## What you did then
Answered the question: the map grows with the capabilities, a shipped
entry stays on purpose because it indexes specifications and records,
and the path to remove one is not defined. Recorded this finding on the
word of Andrew Morger. Changed nothing in the process.

## Proposed change to the design
A product record decided by the Product Owner, with these parts:

1. A feature that is `dropped`, with no specification, no feature
   record and no `after` that names it, may be deleted from the map.
   `emrys check` could say which dropped features can be deleted.
2. A route to retire or merge a shipped feature: the change crosses
   the specifications and the records of a feature, so it is a brief
   of that feature (to retire) or of the feature that receives it (to
   merge), and the check refuses an id that is left with specifications
   or records and no entry in the map.
3. For the large scale, consider separately: a view of `map render`
   with no shipped features, or of one area; and one map file for each
   area, so that many teams do not change one file.
