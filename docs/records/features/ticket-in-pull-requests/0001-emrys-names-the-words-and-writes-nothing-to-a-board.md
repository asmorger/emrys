# 0001. emrys names the words for a pull request, and writes nothing to a board

Status: accepted
Date: 2026-12-16
Level: feature
Feature: ticket-in-pull-requests
Superseded by:

## Decision or non-goal
emrys names the words that move a ticket, in the step of a pull
request. A person writes them in the description. emrys does not write
to a board, does not open a pull request, and does not write its
description.

emrys takes the ticket only from the line "Ticket: AB#<number>" of a
brief. It does not use the link of a tracker of the settings.

## Reason
Azure Boards links a pull request, and moves a work item, from words in
the description. So a card can move with no call from emrys to a
service. emrys needs no token, the gate starts no program of a board,
and a failure of the service cannot stop a decision.

Engine record 0029 says that emrys writes nothing to a tracker, because
of the effects outside git. This feature keeps that decision.

The form "AB#<number>" is the form of Azure Boards, and the line
"Ticket" holds exactly that form. A link of a tracker has no fixed
form: the adapter of the tracker reads it, and emrys does not.

The words are a state name from the settings, and not "Fixes". "Fixes"
moves a work item to a state of the category Resolved, and the
documentation lists no such state for a Product Backlog Item of the
process Scrum. Andrew Morger agreed to these two non-goals in the
review of the brief ticket-words, and to this record at its close
(2026-12-16). The facts of Azure Boards are from its documentation of
that day, and were not tried on a board.

## Consequences
A card moves only when a person copies the words. emrys cannot know
that the board has the state of the settings, or that the repository is
connected to the board. A team with another ticket system gets nothing
from this feature. A card that emrys writes itself would reverse engine
record 0029, and needs a decision of the architect.
