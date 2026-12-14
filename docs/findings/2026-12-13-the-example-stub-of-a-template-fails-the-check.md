# Finding: the example stub of a template fails emrys check until a person changes it

Date: 2026-12-13
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the brief add-a-known-stack, after the skill emrys-close
About: template
Status: open

## What happened
`emrys stack add api bobcat` writes one example pending specification,
`specs/api/ExampleSpecs.cs`, with the feature id `example`. In a new root
whose map has the feature `greet` and no feature `example`, the next
`emrys spec check` fails:

    FAIL  specs/api/ExampleSpecs.cs carries no feature id of docs/feature-map.yml. Add the id of its feature, in the form that the stack records give.

`tools/precommit` of a team runs `emrys check`, so its gate fails right
after `stack add`. The stubs of serenity-js and dream_test do the same.
The id is `example` on purpose: the id of a real feature would give that
feature a pending specification, and it could not be shipped.

## What you expected
A stack that a template adds passes the checks of emrys, or the next step
says what to change first. The next step names only the prompt and
`emrys ready`.

## What you did then
Nothing. The behavior is as specified. The comment in each stub says to
give it the id of a feature, or to delete it.

## Proposed change to the design
One of these, for a person to decide:
- `emrys stack add <name> <template> [feature]`: the stub carries that id.
  With no id, the stub has the id `example`, as now.
- The line "Next:" of `stack add` also says to give the stub the id of a
  feature, or to delete it.
