# 0013. The architecture model is a LikeC4 model, with a gate

Status: superseded
Date: 2026-12-03
Level: engine
Superseded by: docs/records/engine/0015-the-views-agree-with-the-kind-of-the-core.md

## Decision or non-goal
The architecture model is a LikeC4 model in `docs/architecture/`. It has
the people, the systems and the containers, and no element below a
container. Dynamic views show the flow of a change, as sequences. The
LikeC4 command line is a dependency for development only, pinned in
`package.json` (1.61.1), and emrys itself does not need it. The gate step
`tools/precommit.d/15-architecture` validates the model, and compares it
with the imports of `app/src`: the metadata `paths` of a container says
which files it owns, and `uses` says which modules it may import. The
model states the rules, and the check has no list of its own.

## Reason
Andrew Morger, 2026-12-03: "I've used it for a long time now, I'm
confident it's a tool & layer I want", and "The published website
replaces Lucidchart for diagram sharing and it's invaluable for
communicating with stakeholders". The retrospective of the earlier
project kept a model "cut to the 15 boundary elements" with a gate, and
the kit lost it (finding `the-architecture-model-was-dropped`). The same
retrospective: "LikeC4 went too deep", with 73 of 120 elements as data
entities, so the model stops at the containers. Checked on 2026-12-03,
with 1.61.1: `validate` fails on a fault, `export json` gives the
metadata, the relations and the steps of a dynamic view, and `build`
makes a static site in 2 seconds. Alternatives: an executable story only
(no picture for a stakeholder), Mermaid in Markdown (no model, no gate).

## Consequences
A developer runs `npm ci` once. A change that adds a container, or an
import between containers, changes the model in the same commit. Drift is
allowed for now, with Andrew Morger's agreement ("allowing it some leeway
to drift to get it in today ... we'll want to close those doors
eventually"). Open doors: the relations to systems outside the code are
not checked; the steps of a dynamic view are not compared with the steps
of a kind (engine record 0008); `emrys ready`, `emrys context` and
`emrys brief close` do not know the model yet; the site has no host.
