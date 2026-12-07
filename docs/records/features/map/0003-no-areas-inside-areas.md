# 0003. No areas inside areas

Status: accepted
Date: 2026-12-06
Level: feature
Feature: map
Superseded by:

## Decision or non-goal
An area of the map holds features, and not other areas. The areas are one
level: a feature names one area, and a feature can come after a whole area
with `after_areas`.

## Reason
Andrew Morger, 2026-12-06, in the brief after-an-area: "It would allow
unlimited growth, but it also sounds like unneeded complexity right now."
Areas inside areas would let a map grow with no limit, but each rule that
reads an area (its limit, its owner, its records, `after_areas` and
`emrys map next <area>`) would have to say what the parent and the child
each mean. No map needs that today.

## Consequences
The rules of an area stay simple: one owner, one limit, one folder of
records. A very large product names more areas side by side, or splits
the map. A later brief that proposes areas inside areas supersedes this
record, and gives the reason that changed.
