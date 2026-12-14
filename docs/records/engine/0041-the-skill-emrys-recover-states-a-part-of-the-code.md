# 0041. The skill emrys-recover states a part of the code, through a discovery note

Status: accepted
Date: 2026-12-13
Level: engine
Superseded by:

## Decision or non-goal
The skill emrys-recover is a ninth skill (engine record 0024), after emrys-survey in the
order of `node tools/skills`. For one part of the code, it writes a discovery note
`docs/discovery/recover-<part>.md` (engine record 0032): a candidate for each feature,
and below the table a section of specification sentences, which emrys does not read. The
features that the Product Owner lets enter go to the map as `built`. The sentences that
they approve become specifications that pass on the code as it is. emrys gets no command
and no check for it. The architecture model says "the nine skills" where it said eight.

## Reason
Andrew Morger, 2026-12-13, the brief recover-a-part-of-the-code: people cannot define
the features and the specifications of a whole codebase, so an agent proposes them, one
part at a time, and people approve. An agent reads each language and each test tool;
emrys does not, as for the survey (engine record 0037). The discovery note already has
candidates whose endings `emrys check` compares with the map. Rejected: a command
`emrys recover`, because it would need to know the code; a folder of its own, because a
second kind of note gives the candidates two homes; a brief for each part, because a
recovery changes no behavior.

## Consequences
A specification of a recovery passes on its first run, so it cannot fail first. The
skill makes it fail once on purpose, with a changed expected value. A team that recovers
a large codebase has many notes at a time: one for each part in work.
