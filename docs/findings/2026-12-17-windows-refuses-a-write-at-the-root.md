# Finding: Windows refuses a write at the root

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: the release of v0.12.0
About: command
Status: done

## What happened
On Windows, at the root of a repository, `emrys stack new` said
`FAIL  could not write emrys.toml`. The three Windows jobs of the workflow
"Samples of the templates" failed, so the release published nothing to npm.
`emrys settings migrate` and `emrys agents sync` write a file at the root in
the same way.

Before a write, emrys creates the folder of the file. For a file at the root
it asked for the folder "/". macOS and Linux accept that, because the folder
exists. Windows refuses it.

## What you expected
A command writes a file at the root on each system.

## What you did then
A run of Node that refuses to create "/" gave the same fault for the three
commands on macOS.

## Proposed change to the design
emrys creates no folder for a file at the root. The check of the samples also
runs `emrys settings migrate`, so that Windows runs it before each release.

## Why it is done
The same change makes the two corrections. A unit test states which folder a
write creates.
