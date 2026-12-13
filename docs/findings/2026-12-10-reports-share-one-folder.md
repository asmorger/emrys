# Finding: all reports would share one folder, and the cycle report reads each file there as its own

Date: 2026-12-10
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the site section "Reports", after the merge of cycle-report
About: rule
Status: done

## What happened
The site now has a section for reports, with room for more than the
cycle report. `emrys cycle report` writes `docs/reports/<date>.html` or
`docs/reports/<date>-<n>.html` directly in `docs/reports` (engine record
0034). To find where a cycle starts, it takes the newest file of that
folder whose name is a date, with or without a number, and reads the
commit in it.

## What you expected
A second kind of report can live beside the cycle report. Today it
cannot: if it also wrote `docs/reports/<date>.html`, the cycle report
would take it for the last cycle report. The next cycle would start at
the wrong commit, or two reports of one day would collide on the
number. A file in a subfolder, or one whose name is not a date, is
ignored today, so nothing breaks while the cycle report is the only
report.

## What you did then
Nothing in the code: the cycle report is the only report, and it works
as specified. Andrew Morger asked to keep this as a finding and fix it
later.

## Proposed change to the design
Before a second kind of report, a record that gives each kind its own
folder, for example `docs/reports/cycle/<date>.html`, and a brief that
moves the cycle report there. Say in that record what happens to the
cycle reports that are already in `docs/reports`. It changes specified
behavior, so the Product Owner reads the changed sentences.

## What was done
The brief reports-by-kind, 2026-12-12, on the word of Andrew Morger:
"We should classify this so we can have more than 1". A cycle report is
`docs/reports/cycle/<date>.html`, and `emrys cycle report` moves each
report of the old place there at its next run (engine record 0038).
