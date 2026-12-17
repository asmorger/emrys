# 0001. A closed brief that waits for its pull request is not in work

Status: accepted
Date: 2026-12-16
Level: feature
Feature: stacked-changes
Superseded by:

## Decision or non-goal
With pull requests, the next brief of a queue starts on the branch of
the closed brief before it. A brief is closed and waits when its
implementation branch does not have the brief, and main still has it.
Such a brief is not "in work" for the rule "One implementation in work
for each feature".

emrys does not bring a stack up to date. After a change of the branch
below, a person merges that branch into the branch above.

## Reason
With pull requests, the approval of a closed brief merges nothing: a
person merges on the host. Until then, the next brief of the queue
waited, and the worktree of the feature stopped. The work of the
closed brief is complete, so the rule of one implementation does not
protect anything there.

The start is the branch of the closed brief, and not main. Main does
not have the code that the next brief builds on. The line of the pull
request names that branch as the base, so that the review shows only
the commits of the one brief.

emrys does not update a stack, because that is a merge or a rebase
with a possible collision in each branch above. A person decides how
to resolve it. The landing still stops for a collision with main.

Without pull requests, the approval merges at once, and nothing waits.
So no brief starts on another one there. Andrew Morger agreed to this
reading of the rule in the review of the brief stack-on-a-closed-brief
(2026-12-16), and to this record at its close.

## Consequences
A worktree of a feature does not stop for a review. The pull requests
of a stack must merge from the lowest one, each with a merge commit: a
host that merges as one new commit leaves the old commits in the
branch above. A review that changes a lower branch gives the person
one merge for each branch above it.
