# Finding: a goal cannot end with a record

Date: 2026-12-06
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: brief feature-groups, skill emrys-close
About: command
Status: done

## What happened
The goal "The site takes its groups from the map, and the table
`groupsOfSite` is removed." is kept by engine record 0026, whose decision
says "The site reads the groups from `emrys map render`, and keeps no
table of its own." No specification or test states it: the site is not a
stack, and the build of the site in `tools/premerge` checks it. With the
ending `(record: docs/records/engine/0026-the-map-declares-its-groups.md)`,
`emrys brief close feature-groups` printed:

    FAIL  Goals: "- The site takes its groups from the map, and the table
    `groupsOfSite` is removed. (record: docs/records/engine/0026-...)" has
    no ending. End it with (spec: <name of the specification that states
    it>), (test: <name of the test, as "emrys feature specs <feature>
    --all" shows it>), or (expires).

In the same brief, two decisions (the faults of the form of a group, and
the order of the faults) are stated by unit tests, and had to end with
`(expires)`: the finding `a-decision-cannot-end-with-a-test` again.

## What you expected
The skill emrys-close asks of each line "would a later brief be incorrect
without the reason in this line?", and a record is the answer. It asks
that question of non-goals and decisions only, and lets a goal or a row
end with a spec, a test, or expires. A goal that a record keeps, and that
no specification can state, has no ending that says where it is kept.

## What you did then
Ended the goal with `(expires)`, and committed the change (`5e2a817`).
Engine record 0026 still holds the reason, and the build of the site
still checks it, but the brief does not point to either.

Corrected by the brief one-set-of-endings, on the word of Andrew Morger,
2026-12-06: each line of a brief takes the four endings spec, test,
record and expires, and the skill emrys-close asks one order of
questions for every line.

## Proposed change to the design
One set of endings for each line of a brief: `(spec: <name>)`,
`(test: <name>)`, `(record: <path>)` and `(expires)`, each checked as it
is checked today in the section that accepts it. The skill emrys-close
gives the questions in one order for every line. This also closes the
finding `a-decision-cannot-end-with-a-test`.
