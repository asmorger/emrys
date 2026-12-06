# 0007. The core gets the date and writes files through Files, and the edge reads the date with gleam_time

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
emrys reads the date of today, in UTC, with gleam_time. The type `Files`
of the core gets two functions: `today`, and `write`, which makes the
folders of a file and writes it with simplifile (record 0004). The core
decides the path and the text, and only the edge acts.

## Reason
Andrew Morger, 2026-12-02: "gleam_time is well supported and should work
great. Take that dependency". Records and findings carry a date, and no
library of emrys gave one. Checked on 2026-12-02 in a scratch project with
Gleam 1.19.2: gleam_time 1.11.0 builds for JavaScript and Erlang, and the
two give the date of `date -u`. Alternative: a function of our own for
each target, which is code for a general need.

## Consequences
A test gives a date and catches a write, so no test depends on the day
and no core test writes a file. A command that writes is a function of
the same `Files` as a command that reads.
