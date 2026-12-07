# 0031. An adapter can name the report of its test tool, for a person

Status: accepted
Date: 2026-12-07
Level: engine
Superseded by:

## Decision or non-goal
An adapter answers a fourth question, `report <feature>`: it runs the
tests, makes the report of its test tool that a person reads, and prints
one line, `feature` or `all`, a tab, and a path from the root or a URL.
It prints nothing when its tool has no such report. With no feature,
the question is `report` alone, and the answer is `all` or nothing. emrys asks it each
time, checks that the path exists and that git ignores it, and does not
read the report. This record adds to engine records 0009 and 0011.

## Reason
Andrew Morger, 2026-12-07, the brief test-reports: tools such as Bobcat
and Serenity/JS make a report for a person, and the Product Owner, the
architect and the testers do not see it. "emrys can trigger it": the
report is made at the question, so it is not old. "Design as if we can
filter to a feature, but ... allow for an elegant fallback": the word
`feature` or `all` says what the tool could do, so emrys shows the
fallback and does not guess it. "Gitignored for now". "If someone doesn't define <feature> ... explicitly
allow for that": the whole run is a question of its own. Rejected:
- emrys reads the report files of each tool: it ties emrys to the tools,
  against record 0011.
- A setting with the path of each report: the path changes with the
  feature, and an old file looks like a new one.
- A second command, such as `report-all`, that emrys tries after a fault:
  emrys sees only "did not run", not why.

## Consequences
An adapter written before this record fails on `emrys feature report`,
and the line says what to print. A tool with a UI that is a server can
give a URL, and emrys does not check it. The written page of the
adapters gets the question. A later change can show the place of the
report in other commands, or on the documentation site.
