# 0002. emrys creates the issue of a feature with its first brief, and changes no issue

Status: accepted
Date: 2026-12-16
Level: feature
Feature: ticket-create
Superseded by:

## Decision or non-goal
emrys creates the issue of a feature only when it creates the issue of
a brief of that feature, and the feature has no ticket in the map. It
creates no issue for a feature that has no brief.

emrys creates an issue, and does not change one. An issue that exists
gets no parent, also when its feature gets a ticket later.

One exception, agreed by Andrew Morger, 2026-12-16: emrys sets the
first status of an issue that it created in the same decision (feature
record `ticket-status/0001`).

When gh creates no issue for the feature, emrys creates no issue for
the brief in that decision.

## Reason
Andrew Morger, 2026-12-16, in the review of the brief issue-of-a-feature
and at its close. A map can hold many features that wait. A copy of the
whole map on the board is a backlog that nobody decided. With this
rule, the board gets a feature when its work starts.

A create has a guard in the repository: the line of the ticket. A
change of an issue has none, and emrys cannot know what a person
changed on the board. So emrys only creates.

An issue of a brief that is made with no parent would stay with no
parent, because emrys does not change an issue. So the issue of the
brief waits for the issue of its feature.

## Consequences
A brief that had its ticket before its feature had one is linked by
hand. Two briefs of one feature in planning at the same time can each
create an issue for the feature: the two lines collide in the map at
the join, and a person keeps one. A person closes the issue of a
feature. The feature `ticket-status` can decide that again.
