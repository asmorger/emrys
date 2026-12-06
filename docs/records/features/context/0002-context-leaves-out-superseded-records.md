# 0002. context leaves out a superseded record, and tools/flow lists it

Status: accepted
Date: 2026-12-03
Level: feature
Feature: context
Superseded by:

## Decision or non-goal
`emrys context` leaves out a record whose status is superseded, at each
level and in the records of a feature. The record that replaces it is in
the list. `tools/flow context` lists each record of a folder: this is a
difference from the script, and it adds to the rows of record 0001.

## Reason
Finding context-lists-a-superseded-record, corrected on the word of
Andrew Morger, 2026-12-03. `emrys context` listed engine record 0005,
superseded by 0012, and AGENTS.md says to read the files that it gives:
a reader could take a reason that is no longer true. The version history
and the line "Superseded by:" keep the old record for a person who looks
for it.

## Consequences
A list of the files to read has only the records that are true now. No
recorded case of `context` has a superseded record, so no snapshot of
the script differs today.
