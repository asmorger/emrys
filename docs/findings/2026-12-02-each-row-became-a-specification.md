# Finding: each example row became a specification, and there were no other tests

Date: 2026-12-02
Found by: person, then agent (Claude Code, Opus 5.5)
During: brief check-records, Implement skill
About: skill
Status: done

## What happened
The agent changed the Specify skill in this session to "one pending
specification for each row". Two briefs then gave 36 specifications and
no other test. The person said that specifications are 5 to 10 percent
of the tests. The new test suite found a fault in stet that 36
specifications and a comparison by hand did not: a heading that is in a
record two times.

## What you expected
A few specifications that the Product Owner judges, and a full test
suite.

## What you did then
Added 219 tests (89 of them snapshots of `tools/flow`), moved 19
specifications into them, corrected the fault and the skills. Engine
record 0005 (proposed).

## Proposed change to the design
The Specify and Implement skills name the two kinds of test.

## Why it is done
The skills, AGENTS.md and engine record 0005 name the two kinds of test. The process runs on stet (Andrew Morger, 2026-12-02).
