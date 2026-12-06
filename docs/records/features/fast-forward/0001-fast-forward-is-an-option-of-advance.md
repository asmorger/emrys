# 0001. A fast-forward is an option of brief advance, checks every status first, and is marked only in the messages of git

Status: accepted
Date: 2026-12-06
Level: feature
Feature: fast-forward
Superseded by:

## Decision or non-goal
A fast-forward is `emrys brief advance <name> --by <person>
--fast-forward`, not a new command. Before it changes anything, it reads
the faults of the last status of the planning on the draft, the pending
specifications of the feature from the engine adapter, and with
"Architecture: yes" the new record. The route is marked only in the
commit and merge messages, "(decided by <person>, fast-forward)": the
brief gets no new field.

## Reason
The plan of the brief fast-forward, accepted by Andrew Morger,
2026-12-06. Most briefs were suggested by the agent and taken by the
Product Owner, in three sessions for one judgement. The finding
delegated-steps-became-one-step showed the risk: statuses set seconds
apart that nobody reviewed. So one word still comes from a person, and
the history says that it covered three statuses. Rejected: a new command
(the bookkeeping of a decision keeps one home, engine record 0018); a
field in the brief that names the route (new state for one warning of
`brief check`); a fast-forward from any status (a brief whose Part 1 was
proposed alone was not judged as one block).

## Consequences
A fast-forward never stops halfway on a fault: it changes nothing, or it
reaches "specified", or it stops after "accepted" for the architect. The
check of the pending specifications asks the engine adapter, about 6 s
here, only on this route. The commit "proposed" holds Part 2 and the
specifications, so the history does not show the plan apart. `emrys
brief check` still warns that Part 2 has text at draft.
