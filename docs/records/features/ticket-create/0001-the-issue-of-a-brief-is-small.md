# 0001. The issue of a brief is small, and the repository is its home

Status: accepted
Date: 2026-12-16
Level: feature
Feature: ticket-create
Superseded by:

## Decision or non-goal
The issue that emrys creates for a brief has a title and a short text:
"Why", "Done when" and the path of the brief. emrys gives it no parent,
no type, no label and no project. emrys does not copy the goals, the
examples or the plan into the issue.

## Reason
Andrew Morger, 2026-12-16, in the review of the brief issue-of-a-brief
and at its close. The repository is the one home of a brief. A brief
changes until it closes, and a copy in the issue goes stale. The path
leads a reader to the text that is true.

A project of GitHub adds each new issue by its own rule, so emrys does
not need the name of a project. A label, a type and a parent are names
of one team. A setting for each of them is more to keep in order than
the rule of the project.

The issue of a feature follows the same rule (brief issue-of-a-feature,
agreed by Andrew Morger, 2026-12-16). It has the name of the feature as
its title, and its outcome and its id as its text. It has no type, no
label and no project.

## Consequences
A reader of the board opens the repository for the details. A team
that wants a label or a type sets it with a rule of the project, or by
hand. The issue of a feature, and the parent link from the issue of a
brief to it, wait for a later brief of this feature.
