# 0003. emrys does not check the version of Node

Status: accepted
Date: 2026-12-06
Level: client
Superseded by:

## Decision or non-goal
emrys does not check the version of Node, and refuses none. The README
names the versions that are tested: Node 22 and later. The workflow
Release runs the release file with Node 22, and with Node 20 on Linux.

## Reason
Andrew Morger, 2026-12-05: "Drop the refusal and change row 3". The plan
of the brief release-bundle first refused Node 20. But the release file
gave the same text and exit codes on Node 16, 18, 20, 22 and 24, for 13
commands that read and 7 that write and use git: a refusal would block
people for no reason. Node 22 is the oldest Node with upstream support,
until 2027-04-30 (endoflife.date, checked on 2026-12-05).

## Consequences
A person with an old Node runs emrys. If a later version of emrys or of a
Gleam dependency needs a newer Node, a person with an old one sees a
fault of JavaScript, not a clear message: a check of the version is then
a brief of its own, and supersedes this record.
