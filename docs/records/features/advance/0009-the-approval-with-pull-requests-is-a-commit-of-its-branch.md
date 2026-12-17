# 0009. With pull requests, the approval of an implementation is a commit of its branch

Status: accepted
Date: 2026-12-17
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
With `PULL_REQUESTS=yes`, `emrys brief advance` records the approval of an
implementation in a commit that changes no file, on the branch of the
implementation. The commit has the three trailers of feature record
`advance/0008`, with the event `implementation-approved`. The format stays
1. A commit that fails stops the advance, and no pull request is named.

It is a non-goal to record who merged the pull request, or when. It is a
non-goal to keep the trailers through a merge with a squash.

## Reason
Brief approval-with-pull-requests, Andrew Morger, 2026-12-17, from the
finding `the-approval-is-lost-with-pull-requests`. The architect says
"approved" before the pull request is named, and emrys received that name
and wrote it nowhere. A person makes the merge on the host, so emrys
cannot put a trailer there. A commit of the branch reaches main with the
merge, and a program reads it there with no access to the host.

The event is not `implementation-merged`: at this moment nothing is
merged, and a review on the host can still find a fault.

Rejected: the trailers in the description of the pull request (a setting
of the host decides if they reach the merge commit); a commit on main
after the merge (main is protected in a team with pull requests).

## Consequences
A reader of the trailers takes a change as ended when the commit of its
approval is on main. The date of that commit is the date of the approval,
and not of the merge. A correction after an approval, and a new word,
give a second commit with the same event: a reader takes the earliest, as
advance/0008 says. The commit must be on the host before the merge:
`HAND_OFF=yes` pushes it, and without it emrys tells the person. A reader
that does not know the event skips it.
