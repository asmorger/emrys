# 0003. emrys uninstall removes only the names of the skills of its own version

Status: accepted
Date: 2026-12-06
Level: feature
Feature: skills
Superseded by:

## Decision or non-goal
`emrys uninstall` removes only the folders whose names are the skills of
its own version of emrys. It does not remove a folder that only starts
with `emrys-`.

## Reason
Andrew Morger, 2026-12-06, brief uninstall-skills: the name is the only
proof that emrys wrote a folder, and a person can have a skill of their
own named `emrys-<something>`. The alternative that was rejected: remove
each folder `emrys-*`.

## Consequences
A brief that renames or removes a skill decides what happens to the folder
of the old name, which this version no longer knows.
