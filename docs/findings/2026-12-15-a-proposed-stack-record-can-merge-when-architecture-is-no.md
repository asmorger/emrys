# Finding: a proposed record of a stack can merge when "Architecture" is no

Date: 2026-12-15
Found by: Claude Code, in the session of the repository arete_cipher_cli, on the request of Andrew Morger. Written here by Claude Code (Fable 5.2)
During: the plan to adopt emrys in arete_cipher_cli. Tests of emrys 0.9.0 in scratch git repositories, 2026-12-15
About: command
Status: done

## What happened
A brief said "Architecture: no." The planning added a new record of a
stack, `docs/records/cli/0002-another.md`, with "Status: proposed",
and one pending stub. The folders were real folders, with no symlinks.
Then:

```
$ emrys brief advance <name> --by "<person>" --fast-forward
```

The statuses proposed, accepted and specified all passed. The planning
merged to main, and the record was still proposed. The exit code was 0,
and there was no warning.

This is what the code says: `acceptance` and `forward_faults` in
`app/src/emrys/brief_advance.gleam` read the records of the stacks
only with "Architecture: yes" (read on 2026-12-15). Only the
fast-forward was tested, and not the route with one step for each
status. The test was not run again in this repository.

## What you expected
The command stops when the planning adds a proposed record of a stack,
with "yes" or with "no" on the line. Or it gives a fault: the line and
the records do not agree.

The process says that the architect accepts a record of a stack before
`specified`, because the code is built on it.

## What you did then
Nothing in the code. The finding is recorded only.

## Proposed change to the design
Not decided. `advance` reads the records that the planning adds,
whatever the line "Architecture" says. A proposed record of a stack
stops `specified`, and names the architect.

## Why it is done
The advance reads the records of the stacks that the planning adds, with
"yes" and with "no" on the line "Architecture". A proposed one stops
"specified", and a fast-forward stops at "accepted" for it. The brief
proposed-record-stops made the change (Andrew Morger, 2026-12-15). The
test of this finding was not run again with real git: the
specifications of the advance state it.
