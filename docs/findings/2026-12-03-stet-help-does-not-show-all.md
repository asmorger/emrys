# Finding: stet help does not show --all

Date: 2026-12-03
Found by: Claude Code (Opus 5.5), while the gate learned the forms of stet help
During: foundation work on the architecture gate (engine record 0017)
About: command
Status: done

## What happened
`stet help` prints `stet feature specs <feature>`. The command also takes
`--all` (the full page of a feature), and its refusal says so:
"Use: stet feature specs <feature> [--all]". A person who reads the list
of commands does not learn the full page.

## What you expected
That `stet help` prints each form that a command takes, as its refusal
does.

## What you did then
Nothing in the product: the usage is the feature `usage`, and a change
to it is a brief. The architecture gate refuses `--all` in a view until
the usage prints it.

Then the brief help-shows-each-form (Andrew Morger, 2026-12-03): the list
prints `stet feature specs <feature> [--all]`, and a test compares the
words and flags of the 13 refusals "Use: stet ..." with the list.

## Proposed change to the design
A small brief on `usage`: `stet help` prints
`stet feature specs <feature> [--all]`, and a test compares each form of
the usage with the refusal of its command, so that the two stay the same.
