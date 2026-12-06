# 0001. emrys handles features now, and other kinds of work later without a new core

Status: accepted
Date: 2026-12-02
Level: product
Superseded by:

## Decision or non-goal
emrys handles the work of a feature now. Workflows for a bug and for
tech-debt are future work: this is a non-goal for now. The code must not
need a refactor of the whole application when they come.

## Reason
The person who owns this repository, 2026-12-02: "Bug and tech-debt
workflows are future work. I just want to ensure we don't have to
refactor the whole app when we move beyond `features`." The scripts
assume the feature: the statuses are one fixed list, the required
sections are written in the code, and `map next` starts from features.

## Consequences
A brief that puts the statuses, the required sections or the steps of
the work into emrys says how a second kind of work would add its own. The
plan of that brief decides the form, in an engine record. No behavior
for a bug or for tech-debt is written before its own brief.
