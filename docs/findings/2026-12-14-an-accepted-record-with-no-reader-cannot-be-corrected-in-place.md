# Finding: an accepted record with no reader yet cannot be corrected in place

Date: 2026-12-14
Found by: Claude Code (Fable 5.2), with Andrew Morger
During: the brief trailers-without-a-role, skill emrys-fast-forward
About: rule
Status: open

## What happened
Feature record advance/0008 was accepted on 2026-12-14. On the same day,
before a publish, a review of the format showed that the record must
change: the role leaves `Emrys-Decided-By`, and the record must give the
rules for a reader and the date of a decision. The skill emrys-close says:
"Do not edit a record that has the status accepted. Write a new record,
and set the old one to superseded."

## What you expected
A record that no person outside this repository has read can be corrected.
A superseded record and its successor, both of the same day, tell a later
reader about a format that no version carried.

## What you did then
Andrew Morger, 2026-12-14: "Record items 2 and 3, and edit it in place".
The implementation of the brief trailers-without-a-role edits the record
in place, and its commit names him. The version history keeps the first
text.

## Proposed change to the design
For the architect to decide: the skill emrys-close allows an edit of an
accepted record on the explicit word of the person who accepted it, while
no published version holds the record. The commit names that person.
