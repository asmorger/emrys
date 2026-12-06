# Finding: context lists a superseded record

Date: 2026-12-03
Found by: Claude Code (Opus 5.5)
During: the brief feature-full-page, Brief skill
About: command
Status: done

## What happened
`stet context feature-full-page` listed
`docs/records/engine/0005-specifications-are-a-small-part-of-the-tests.md`,
which has the status superseded, next to 0012, which replaces it.

## What you expected
A reader gets the records that are true now: not a superseded one.

## What you did then
Read 0012, and not 0005.

## Proposed change to the design
`stet context` leaves out a record with the status superseded. A defect,
outside the brief process.

## Why it is done
`emrys context` leaves out a record with the status superseded, at each
level and for a feature (feature record `docs/records/features/context/0002-context-leaves-out-superseded-records.md`).
On the word of Andrew Morger, 2026-12-03.
