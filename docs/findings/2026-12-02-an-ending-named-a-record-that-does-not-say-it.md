# Finding: an ending named a record that does not say it

Date: 2026-12-02
Found by: Claude Code (Opus 5.5)
During: the cold reader of advance
About: command
Status: done

## What happened
The brief brief-advance ended the non-goal "It does not push, and it
does not resolve a merge" with engine record 0010. The record says the
first half only. `brief close` confirmed that the file exists.

## What you expected
An ending names a record that holds the whole line.

## What you did then
Wrote a feature record for the second half, proposed. The agent wrote
the ending, so the fault is the agent's.

## Proposed change to the design
The Close skill asks the writer to read the record and find the line in
it, as it does for a specification. A line with two statements is two
lines.

## Why it is done
The Close skill has asked for this since commit ac49835 (2026-12-02,
decided by Andrew Morger), step 1: "Open the specification or the
record, and find the line in it, before you write its name: do not name
it from memory. An item with two statements is two lines, each with its
ending." `emrys brief close` checks that a record exists, and not what
it says: that is a reading, which the skill asks for. The status was
left open; marked done on 2026-12-03, at the request of Andrew Morger.
