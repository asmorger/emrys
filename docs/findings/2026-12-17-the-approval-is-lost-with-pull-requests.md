# Finding: with pull requests, emrys does not record who approved an implementation

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: a review of the features of the map, before emrys starts in a repository at work
About: command
Status: done

## What happened
With `PULL_REQUESTS=yes`, the architect or the lead developer says
"approved", and the agent runs `emrys brief advance <name> --by
"<person>"` on the branch of the closed brief. In
`app/src/emrys/brief_advance.gleam`, `land` gives `OpenPullRequest`: it
prints the step, and writes nothing. The name after `--by` is not used.

A person then merges on the host. That merge has no trailer (feature
record `advance/0008`, Consequences). So a program that reads the
trailers sees "specified", and no event after it: it does not see that
a change ended, and nobody finds in git who approved it.

This repository has `PULL_REQUESTS=no`, so its own history does not
show the fault. The first teams at work merge with pull requests.

## What you expected
"Each status commit names the person" (`site/guide/philosophy.md`) is
true for the approval too, with and without pull requests.

## What you did then
Nothing in the code.

## Proposed change to the design
The advance records the approval in a commit on the branch of the
implementation, before it names the pull request. Andrew Morger asked
for a brief on 2026-12-17.

## Why it is done
With pull requests, `emrys brief advance` records the approval in a commit
on the branch of the implementation. The brief
approval-with-pull-requests made the change (Andrew Morger, 2026-12-17;
feature record `advance/0009`).
