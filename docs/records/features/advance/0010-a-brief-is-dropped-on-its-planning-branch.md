# 0010. A brief is dropped on its planning branch, and emrys closes nothing outside git

Status: accepted
Date: 2026-12-17
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief drop` deletes a brief in one commit on its planning branch,
with the person, the reason and the event `dropped`. It works only while
main does not have the brief. The reason is required.

It is a non-goal to drop a brief whose planning is merged. It is a
non-goal to delete the planning branch. emrys closes no issue and no pull
request: it names them.

## Reason
Brief drop-a-brief, Andrew Morger, 2026-12-17, from the finding
`no-command-drops-a-brief`. A "no" is a decision of a person, as a "yes"
is, and the history says who decided it and why.

The test is if main has the brief, and not its status: with pull
requests, a specified brief waits on its branch. After the merge, main
has the pending specifications, the changed sentences and the records of
the planning too. emrys does not know which of them belong to the change.

emrys does not close an issue, because it cannot know what a person
changed on the board (feature record `ticket-create/0002`). A ticket can
also be a request that a person wrote before the brief.

"dropped" is an event and not a status of the kind: the brief is
deleted, so no file has it.

## Consequences
Main has no trace of a dropped brief: a reader of the trailers reads the
planning branches too. The branch stays until a person deletes it, and
its name is not free for a new brief. `emrys branch prune` does not delete
it, because main does not have its commits. A planning that merged on the
host, when the main branch of this computer is old, looks like one that
did not merge: the person finds its pull request merged, and does the
work by hand.
