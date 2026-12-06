# Finding: the architecture model was dropped

Date: 2026-12-03
Found by: Claude Code (Opus 5.5), on a question of Andrew Morger
During: the plan of step 1, after the cold readings
About: template
Status: done

## What happened
The retrospective of the earlier project ("Spec Layers Retrospective")
named four permanent records. One was a small LikeC4 model, at the level
of system, context and external interface only, with a gate: an
architecture test that reads the model as JSON. It said that this gate
was a design only, to build in the first week of the next project. The
kit kept one row of it, in the table of artifacts in `AGENTS.md`:
"Architecture model and rules in the build | With the code | Permanent |
Architect". The kit has no template, no readiness item, no skill step and
no check for the model, and it does not name LikeC4. The Plan skill and
the brief template still say "or changes the architecture model". stet
has no model.

The session that wrote the kit added this, at the request of Andrew
Morger (2026-12-03). Nobody decided to drop the model: the retrospective
said "keep, cut to the 15 boundary elements", and the approach document
still lists it as a permanent record, in the technical foundation, with a
test that compares the model with the real dependencies. The kit was
scoped as "process only" on 2026-12-01, so the foundation became "a
person supplies it", and the model became one row. The foundation of the
.NET and React example and the foundation of stet then skipped it, and
the smoke run did not touch a model. The text "changes the architecture
model" is also in the fixtures and snapshots of stet that copy
`templates/brief.md`. Not verified here: the approach document itself.

## What you expected
Each permanent record has a home, a form, an item in READINESS.md, and a
check, as the other records have.

## What you did then
Nothing in the kit. Andrew Morger named LikeC4, and its dynamic views as
sequence diagrams, as a candidate for the layer of the flow (2026-12-03).
The plan in `docs/discovery/showing-the-tests.md` holds the decision.

## Proposed change to the design
A permanent record that has no form, no readiness item and no check is
removed from the table, or gets all three. For the model: decide it as an
architecture decision, with its gate.

Done 2026-12-03: the model is back as LikeC4 in `docs/architecture/`, with
its gate (engine records 0015, 0016, 0017), a readiness item, and a check
in `stet ready`.
