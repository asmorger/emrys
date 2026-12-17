# 0001. emrys names no closing keyword before the implementation

Status: accepted
Date: 2026-12-16
Level: feature
Feature: ticket-forms
Superseded by:

## Decision or non-goal
For GitHub Issues, emrys names a closing keyword, "Closes", only for
the implementation pull request. The step of a planning pull request
names the ticket alone, "#<number>". A commit of a decision names
"Refs #<number>". The skill for the implementation tells the agent to
write no closing keyword in a commit.

One commit of emrys has the keyword: the merge of an implementation,
which emrys makes for a team with no pull requests. It names "Closes
#<number>" (brief close-at-the-merge, agreed by Andrew Morger,
2026-12-16). The code is on the main branch with that merge, so it is
not before the implementation.

## Reason
GitHub closes an issue when a pull request, or a commit, with a closing
keyword for it merges into the default branch. A change of emrys merges
there two times: the planning first, with the brief and the pending
specifications, and then the implementation. The commits of the
decisions merge with the planning. A closing keyword in one of them
closes the issue before the code exists, and the board shows a work
that is done when it has not started.

A commit names "Refs #<number>", and not "#<number>" alone, because git
removes a line that starts with "#" when a person amends the commit.
"Refs" is not a closing keyword.

The two settings of a state, for Azure Boards, are not read for GitHub
Issues: a state name does nothing there, and a team that writes
"Closes" as the state of a planning gets the fault above.

Andrew Morger agreed to this non-goal in the review of the brief
form-of-a-ticket, and to this record at its close (2026-12-16). He
said then that the team will probably come back to it, as a new
feature. The facts of GitHub are from its documentation of that day,
and were not tried.

## Consequences
At the planning, nothing moves the issue by itself: a link of a pull
request that does not close does not exist in GitHub. The features
`draft-pull-requests` and `ticket-status` are the planned answers. A
team that wants one issue for the planning and one for the code can
ask for a keyword at the planning: that is a new feature, and it
replaces this record.
