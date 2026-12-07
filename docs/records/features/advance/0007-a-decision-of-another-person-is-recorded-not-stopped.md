# 0007. A decision of a person who is not the owner is recorded, and not stopped

Status: accepted
Date: 2026-12-06
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief advance` takes a decision of the planning by any person.
When `--by` is not the owner of the area of the feature of the brief,
the commit of the status names the owner beside the person, and the
answer ends with one note. emrys never stops or refuses a decision
because of the owner. This supersedes feature record map/0002.

## Reason
Brief a-decision-by-another-person, Andrew Morger, 2026-12-06: "I don't
want to hard-block against a single owner, though - that is not the sign
of a high-trust team environment. Also, that means that person can never
take a vacation while work is active in that area. I want to record when
a non-owner decides, but not stop/block." The commit already names who
decided, so it is the one home of the record. Rejected: a refusal unless
`--by` names the owner; a separate log of such decisions.

## Consequences
`git log --grep "owner "` finds the decisions that another person took.
The owner of a record of an area still accepts it (feature record
advance/0006), and nothing checks who did.
