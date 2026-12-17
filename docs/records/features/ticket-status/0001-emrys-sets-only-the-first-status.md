# 0001. emrys sets only the first status, on an issue that it created in the same decision

Status: accepted
Date: 2026-12-16
Level: feature
Feature: ticket-status
Superseded by:

## Decision or non-goal
With the setting `FIRST_TICKET_STATUS`, emrys sets that status on an
issue directly after it creates the issue, in the same decision. emrys
sets no later status, and no status on an issue that it did not create
in that decision. emrys does not write the field "Status" of a project.

When gh does not set the status, emrys warns, and no later decision
tries again.

## Reason
Andrew Morger, 2026-12-16, in the review of the brief
first-status-of-an-issue and at its close. He wants the work to be
"visible to everyone". GitHub moves an issue by itself from the
implementation pull request: "In progress" for a draft, "In review"
when it is ready, and closed at the merge. A planning pull request
has no closing keyword, so GitHub does not link it, and a new issue
stays at "Backlog" for the whole planning. The first status fills that
one gap.

emrys cannot know what a person changed on the board. An issue that
emrys created a moment before has no change of a person yet. So this
is the only issue that emrys changes (feature record
`ticket-create/0002`).

A project can follow the status of its issues by its own setting.
A write to the field of a project needs the ids of one project, which
is more for a team to keep in order.

A later decision does not try the status again, because the brief has
its ticket then, and emrys creates nothing. A status that emrys sets
later could go against a change of a person.

## Consequences
The status of an issue is a public preview of GitHub. When GitHub
changes it, one function of the module gh changes. A person needs
triage access to set a status. After a warning, a person sets the
status on the board. emrys does not check the name of the status:
GitHub refuses a name that it does not know.
