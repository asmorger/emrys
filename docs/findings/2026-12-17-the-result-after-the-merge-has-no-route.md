# Finding: a result that the Product Owner does not accept has no route

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: a review of the features of the map, before emrys starts in a repository at work
About: rule
Status: open

## What happened
`AGENTS.md` says: "After the merge, the Product Owner accepts the result
and decides the horizon of the feature." This is a decision of a person,
and it has no command. A person or an agent edits
`docs/feature-map.yml` and writes the commit by hand. The commits
c16b709 and 798523d, which set nine features to "shipped", have no
trailer of emrys. Feature record `advance/0008` says that a horizon has
none.

No text says what occurs when the Product Owner does not accept the
result. A defect that a person finds later has no route too. That is a
non-goal for now (product record 0001), and
`docs/discovery/requirements-intake.md` names it as later work.

## What you expected
The last decision of a change has a command, as each decision before it.
A result that is not accepted has a next step.

## What you did then
Nothing in the code.

## Proposed change to the design
Not decided. Two parts, for the Product Owner:
- A command that types the horizon of a feature, with the person.
- A rule for a result that is not accepted: for example, a new brief of
  the same feature, which names the difference.
The route of a defect is a decision about product record 0001.
