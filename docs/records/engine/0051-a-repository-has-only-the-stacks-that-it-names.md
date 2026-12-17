# 0051. A repository has only the stacks that it names

Status: accepted
Date: 2026-12-17
Level: engine
Superseded by:

## Decision or non-goal
A stack exists when `emrys.toml` has its table `[[stacks]]`. With no table, the
repository has no stack. emrys does not assume engine and client.

This replaces two parts of engine record 0020: the default "With no value, the
stacks are engine and client", and the rule that a brief needs the line
"Contract" when the settings have no list of stacks. The line is needed only
with `contract_compare = true`.

## Reason
Finding `ready-asks-for-the-stacks-engine-and-client`, Andrew Morger,
2026-12-17. The two names are the stacks of this repository. A team with other
stacks got six wrong lines from `emrys ready`, and `emrys stack new` wrote the
two stacks into its settings.

The default came from the kit before the settings named the stacks. It has no
use now: an adapter needs a table, and a stack with no adapter does nothing.

Rejected alternatives:

- Only `emrys ready` leaves out the two stacks. A brief, a record and the other
  commands then still have them.
- The default counts when the folders of engine and client exist. The stacks of
  a repository then depend on a fact that no setting shows.

## Consequences
Between `emrys init` and the first stack, a repository has no stack. Each
command must say so in words, and not fail or print an empty list.

A repository that used the default must write the two tables. One that has the
tables sees no change. A team can have tables of engine and client that an
earlier `emrys stack new` wrote: it deletes them by hand.

Most tests of emrys have no settings file. Their support gives them the two
tables now.
