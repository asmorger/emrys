# 0047. emrys creates an issue of GitHub with gh, in one module, and only on a decision

Status: accepted
Date: 2026-12-16
Level: engine
Superseded by:

## Decision or non-goal
With `TICKET_SYSTEM=github-issues` and `CREATE_TICKETS=yes`, emrys
creates the issue of a brief itself. It starts the program `gh`, the
command line of GitHub. One module, `gh`, starts that program, as one
module starts git. No other module names it.

emrys writes to a board only inside a command that types a decision of
a person. A check, the gate and `emrys ready` never create or change an
issue.

A failure of `gh` does not stop a decision. emrys warns, the decision
stays, and the next decision tries the create again. The line "Ticket"
of the brief is the guard: a brief with that line has its issue, and
emrys creates no second one.

`emrys ready` checks that `gh` is installed and signed in, for a
developer and for a Product Owner, but only when the settings ask for
the create. With no such setting, emrys does not start `gh`.

This record replaces one sentence of engine record 0029, "emrys writes
nothing to a tracker", for an issue of GitHub. It adds one program to
engine record 0011: `emrys ready` asks for `gh` when the settings name
it. The adapters of the trackers, with their two questions, stay.

## Reason
Andrew Morger, as architect, 2026-12-16: "yes, emrys calls gh itself",
and "update the readiness check to only check for `gh` if the settings
call for it". His reasons, from that day: the Product Owners of the
first team install emrys with no Node, and will not keep a script or a
token in order. He wants the create "predictably deterministic", so an
instruction for the agent is out. He accepted this record on the same day, in the review of the
brief issue-of-a-brief.

Rejected: an adapter script in each repository. A Product Owner has no
`node` command. emrys can load a script with its own Node: a trial on
macOS proved it, with a single executable of Node 24.22.2 that loaded a
script from the disk. But that way needs a loader, a set of questions
with versions, and a file in each repository that a new version of
emrys does not correct. Rejected for now: a plug for other ticket
systems. One team and one system ask for a create. The core knows
GitHub Issues by name already, for the form of a ticket and for the
closing keyword (feature `ticket-forms`).

Rejected: a create that stops the decision when `gh` fails. A person
decides in the repository, and a board that does not answer must not
hold that decision.

## Consequences
`gh` must be on the machine of each person who types a decision, also
a Product Owner, and it must be signed in. emrys depends on the words
that `gh` prints: a change of `gh` needs a new version of emrys. An
issue that `gh` created is not in the history of git: when emrys cannot
write the line after the create, it prints the number, and a person
writes the line. A second ticket system that emrys writes to needs new
code in emrys, or the plug that this record did not build. Azure Boards
gets no create.
