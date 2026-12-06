# 0004. brief close checks a test ending on the full page of the feature, and tools/flow reads the test files

Status: accepted
Date: 2026-12-03
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief close` checks a "(test: <name>)" ending against the full
page of the feature, which the engine adapter gives (engine record
0019). It asks for the page one time for each close. A name that is not
there is looked for on the pages of the other features of the map, so
that the fault can say that the test belongs to another feature.
`tools/flow brief close` looks for the name in the test files and in
the folders of the recorded cases. This is a difference from the
script; it adds to the rows of record 0001.

## Reason
The brief stack-agnostic-adapter, planned with Andrew Morger on
2026-12-03: the page is the one list of the tests of a feature, in any
stack, and a name that the page shows must be a name that the close
accepts.

## Consequences
A test ending needs the engine adapter, and a close with one takes the
time of one run of the tests, about 3 seconds here. A wrong name takes
one run more for each feature of the map. No recorded case of brief
close has a test ending, so the comparison with the script does not
change.
