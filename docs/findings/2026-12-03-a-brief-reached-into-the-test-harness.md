# Finding: a brief reached into the test harness

Date: 2026-12-03
Found by: Andrew Morger, at the plan of brief case-results; written by Claude Code (Opus 5.5)
During: brief case-results, Plan skill
About: guidance
Status: done

## What happened
Step 6 of `docs/discovery/showing-the-tests.md` asked to name the tests
of each feature. The 566 recorded cases had folder names that state no
result, so the agent proposed a brief: the full page reads each case's
`expected.snap` and shows its exit code and one line. The plan needed
the folder of each case in a test tag, the snapshot format, and the
words that the comparison with `tools/flow` changes. The Product Owner
refused the tag as fragile, and asked whether the work was creeping into
"how" instead of relying on engineering practice. It was: the page
would depend on the inside of one test harness. The brief was dropped.

## What you expected
That a gap in the documentation is closed by stet. The pilot showed that
the gap was the names of the tests, and a name is an engineering
practice.

## What you did then
Dropped the brief (the commit keeps it). Changed step 6: names improve
when a row of a brief ends with a test, through the Close skill. No
sweep of all tests.

## Proposed change to the design
A rule for the Plan skill: when Part 2 needs the format of a test tool's
files or its folder layout, stop and ask if the change belongs to the
product or to the engineering practice of the team. stet reads the test
report through an adapter, and goes no deeper.

## Why it is done
Step 1 of the Plan skill, on the word of Andrew Morger (2026-12-03):
when a fact that the plan needs is the format of a test tool's files,
its report or its folder layout, the agent stops and asks the Product
Owner whether the change belongs to the product or to the engineering
practice of the team. Engine records 0009, 0011 and 0019 hold why emrys
reads the tests only through an adapter.
