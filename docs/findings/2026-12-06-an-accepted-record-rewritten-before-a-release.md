# Finding: an accepted record was rewritten in place, before any release had it

Date: 2026-12-06
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: brief groups-become-areas, skill emrys-fast-forward
About: rule
Status: open

## What happened
The brief groups-become-areas renames the "groups" of the Feature Map to
"areas". Engine record 0026, accepted the same day, says "groups". The
rule of the skill emrys-close is "Do not edit a record that has the
status accepted. Write a new record, and set the old one to superseded."
Record 0026 was on `origin` only: no tag and no publish to `public` had
it (checked with `git merge-base --is-ancestor` against `v0.3.0`).

The brief first said "Architecture: no", because no new record was
written. `emrys brief close` refused it: the renamed file of 0026 counts
as a new stack record, so the line must say yes. That was right: the
words of an accepted record changed, and an architect decided it. The
line was changed to yes, naming the decision.

## What you expected
A rule for a record that is accepted but not yet released: whether a
correction of its words supersedes it, or may rewrite it.

## What you did then
Andrew Morger, as architect, 2026-12-06: "If it's a local edit, just
rewrite in place", and then, told that it was on `origin`, chose "Rewrite
in place". Record 0026 is rewritten with "area", and its file becomes
`0026-the-map-declares-its-areas.md`. A superseding record would have
added one more record to the reading of each brief, for a word that no
user ever saw.

## Proposed change to the design
The rule names the exception: an accepted record that no release has may
be rewritten in place, on the word of the architect, with the reason in
the commit. After a release, it is superseded. `emrys check` cannot see
the difference today: it would need the tags of git.
