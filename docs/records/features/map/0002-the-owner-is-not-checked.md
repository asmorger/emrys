# 0002. The owner of an area is a name that no command checks

Status: superseded
Date: 2026-12-06
Level: feature
Feature: map
Superseded by: docs/records/features/advance/0007-a-decision-of-another-person-is-recorded-not-stopped.md

## Decision or non-goal
The map names the owner of an area, and `emrys map render` and
`emrys map next` show it. No command checks the owner: `emrys brief
advance --by` takes any name for a decision about a feature of that
area, as it does for a feature with no area.

## Reason
Brief area-owner, Andrew Morger, 2026-12-06: the first step makes the
owner visible, so a reader sees whom to ask. A rule that only the owner
decides is a breaking change for a team that uses areas, and it was the
option that Andrew Morger did not choose. Rejected for now: `--by` must
name the owner of the area for proposed, specified and shipped.

## Consequences
A later brief can make the owner a rule, on the word of the Product
Owner, and supersede this record. Until then, the name after `--by` and
the owner can differ, and nothing warns.
