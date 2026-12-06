# Finding: a dynamic view says more than the process

Date: 2026-12-03
Found by: Claude Code (Opus 5.5), in the second cold reading of the flow
During: the review of the LikeC4 addition
About: other
Status: done

## What happened
The view `changeWithPullRequests` in `docs/architecture/stet.c4` says
that the Product Owner merges the planning pull request, and the
architect merges the implementation pull request. AGENTS.md says only
"a person merges it", and that "the architect or the lead developer
approves the implementation". The agent wrote the view on 2026-12-03 and
chose the roles itself. A cold reader that had the model repeated the
claim as fact.

## What you expected
That the views draw the process as it is written, and add nothing.

## What you did then
Andrew Morger chose "a person" (2026-12-03). The view now has an actor
"A person" who merges, and the step of `advance` after the merge of the
planning pull request, which the view did not have. The gate compares
the views with the kind of the core (engine record 0015).

## Proposed change to the design
Either the process decides who merges each pull request and the view
keeps it, or the view says "a person". Until the gate compares the steps
of the views with the steps of the kind in the core (step 8 of
`docs/discovery/likec4.md`), a view is prose that nothing checks.
