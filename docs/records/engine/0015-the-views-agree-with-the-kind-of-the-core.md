# 0015. The architecture model is a LikeC4 model, and its dynamic views agree with the core

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
The architecture model is a LikeC4 model in `docs/architecture/`, with
the people, the systems and the containers, and no element below a
container. The LikeC4 command line is a dependency for development only,
pinned in `package.json`. The gate step `tools/precommit.d/25-architecture`
runs after the Node build. It validates the model, compares it with the
imports of `app/src` (the metadata `paths` and `uses`), and compares each
dynamic view with the kind of work of the core (engine record 0008): the
decisions come in the order of the statuses, and the person of each
decision, or of a merge, is the one that the line "who" of the core
names. The model and the core state the rules; the check has no list of
its own. This record supersedes 0013, which it repeats with the views.

## Reason
The second cold reading of the flow (2026-12-03,
`trial/cold-reader/flow.md`) showed that the views carry the sequence of
a change, and that one view said more than the process: who merges each
pull request (finding `a-dynamic-view-says-more-than-the-process`).
Andrew Morger chose "a person", and asked for this comparison before
the next work, so that the site for stakeholders cannot drift from the
process. The reasons of 0013 hold: the picture for stakeholders, and a
model at the level of the boundaries. Alternatives: an executable story
(no picture), or a list of steps in the check (a second copy of the
kind).

## Consequences
A view that names the wrong person, or the statuses in another order,
fails the gate. The step must run after the Node build, because it
imports the compiled core. It does not check what a step does to git,
the words of a command in a view, or the relations to systems outside
the code. Open doors of 0013 that stay: `emrys ready`, `emrys context` and
`emrys brief close` do not know the model, and the site has no host.
