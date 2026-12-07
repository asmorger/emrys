# Finding: a decision cannot end with a test

Date: 2026-12-06
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: brief uninstall-skills, skill emrys-close
About: command
Status: done

## What happened
The decision "A file that cannot be removed ends as `install` does when it
cannot write: a FAIL line, exit code 1." says what the system does. A unit
test states it: "a SKILL.md that cannot be removed: FAIL for it, the next
skills still, and exit code 1" (feature skills). With the ending
`(test: <that name>)`, `emrys brief close uninstall-skills` printed:

    FAIL  Decisions: "- A file that cannot be removed ... (test: a SKILL.md
    that cannot be removed: ...)" has no ending. End the line with
    (record: <path>), (spec: <name of the specification that states it>),
    or (expires).

## What you expected
The skill emrys-close says that a line about behavior gets a `spec`
ending, and that a goal or a row can end with `(test: <name>)`. It does
not say what a decision about an edge gets, when a test and not a
specification states it. Specifications are 5 to 10 percent of the tests
(engine record 0012), and the Product Owner did not read this edge as a
row, so a new specification at the close would add an example that is
not in the brief.

## What you did then
Ended the decision with `(expires)`. The test stays, with the feature id
skills, and `emrys feature specs skills --all` shows it.

Corrected by the brief one-set-of-endings, on the word of Andrew Morger,
2026-12-06: each line of a brief takes the four endings spec, test,
record and expires, and the skill emrys-close asks one order of
questions for every line.

## Proposed change to the design
`emrys brief close` accepts `(test: <name>)` on a line of "Decisions",
checked as for a goal, and the skill emrys-close says so. Or the skill
says that a decision about an edge that a test states ends with
`(expires)`.
