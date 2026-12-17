# Finding: the close of a brief ran for more than five minutes for a test name that the feature does not have

Date: 2026-12-15
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: the brief queue-in-the-map, skill emrys-close
About: command
Status: open

## What happened
A goal of the brief ended with `(test: <name>)`. The test of that name
was in a unit test file with no feature id, so the feature
`brief-queue` did not have it.

```
$ emrys brief close queue-in-the-map
```

The command gave no line for more than five minutes. In that time it
started the adapter of the engine again and again, and each start ran
the unit tests: the processes showed
`node tools/adapters/emrys.mjs engine render advance tests` and
`gleam test -- --json --only unit`. The agent stopped the command.

After the test moved to a file with the feature id, the same command
answered in 6 seconds.

The cause was not read in the code. It looks as if the close asks the
adapter for the tests of each feature of the map, one after the other,
when the name is not in the feature of the brief.

## What you expected
One line in a few seconds: the feature has no test of this name.

## What you did then
Moved the test to a file that carries the feature id. The close then
worked.

## Proposed change to the design
Not decided. The close reads the tests of the feature of the brief
only, and gives the fault for a name that it does not find there.
