# 0034. A cycle ends at the commit of its report, and the report is written with nakai

Status: accepted
Date: 2026-12-10
Level: engine
Superseded by:

## Decision or non-goal
A cycle report is `docs/reports/<date>.html`, and it keeps the commit
where it was made in one line of its head. A cycle is the range of
commits from the newest report to the last commit. The core finds what
shipped by a comparison of the map at the two ends, and what was closed
from the briefs that git deleted in the range; it reads no commit
message. The module `git` gets four questions that only read: a file at
a commit, the files deleted in a range, the branches of a folder, and
whether git has a commit (engine record 0010). The frame of the page is
the template `templates/report.html`, a starting file (engine record
0030). The core builds each section with the library nakai, version
1.1.2 or later below 2.0.0, and puts it in place of a mark of the
template. This record adds to engine record 0004.

## Reason
Andrew Morger, 2026-12-10, the brief cycle-report: "how do we know when
the last iteration stopped? Is it as simple as when the last report was
generated?" and "We can version these". The report is then its own
mark, and no second fact says where a cycle ended. Rejected: a date as
the end, because two reports on one day and a wrong clock lose or
repeat a change; a tag of git, because a report can exist with no tag;
the messages of the commits, because a person can write one by hand.
Andrew Morger named nakai. It was built on JavaScript and on Erlang
with Gleam 1.19.2, it needs only gleam_stdlib, and it writes text
escaped. Rejected: lustre, a framework for applications and much
larger; htmb, with no release since 2024; a function of emrys that
escapes text, because engine record 0004 asks for a library first; the
whole page in Gleam, because a team could then not change the style.

## Consequences
A report needs no setting and no state outside the repository. A
history that is rewritten loses the end of the last cycle, and the
command says so. The release carries one more library. A team changes
the look of the report in one file, and cannot change the content of a
section, only leave it out.
