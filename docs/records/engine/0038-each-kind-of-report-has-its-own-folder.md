# 0038. Each kind of report has its own folder, and the cycle report moves its old reports there

Status: accepted
Date: 2026-12-12
Level: engine
Superseded by:

## Decision or non-goal
A report that emrys writes for people is in a folder of its kind:
`docs/reports/<kind>/`. A cycle report is
`docs/reports/cycle/<date>.html`, and only the files of that folder are
cycle reports. At each run, `emrys cycle report` first moves each file
`docs/reports/<date>.html` of the old place into that folder, with
`write` and `remove` of `Files`, and no word of git. It moves nothing
and writes no report when one of the names is taken. This record amends
the path of engine record 0034. The other parts of 0034 stay: a cycle
ends at the commit of its report.

## Reason
The finding `2026-12-10-reports-share-one-folder`: a second kind of
report with a date as its name would be taken for the last cycle report,
and the next cycle would start at the wrong commit. Andrew Morger,
2026-12-12, the brief reports-by-kind: "We should classify this so we
can have more than 1", and "we should move the old report". Rejected: a
prefix in the name, `cycle-<date>.html`, because one folder with each
kind in it is hard to read, and the map already says "each kind of
report has its own folder"; to read the old place for ever, because two
places for one kind need a rule for each pair of files; a command of its
own for the move, because a person must then know that a move is needed;
`git mv`, because only `brief close` and `brief advance` change git
(engine record 0010), and a person commits a report.

## Consequences
A second kind of report needs no change of the cycle report. The first
run after an update changes files that the person did not make: the
command names each one, and git shows the move as a rename when the
person commits. A report in a folder of its own is never moved, so a
team must not name a folder of `docs/reports` as a date. The feature
base-folder can later let a team choose `docs/reports`, and the folder
of a kind stays inside it.
