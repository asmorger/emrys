# Finding: the example stub of a template fails emrys check until a person changes it

Date: 2026-12-13
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the brief add-a-known-stack, after the skill emrys-close
About: template
Status: done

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

**Again, 2026-12-17.** Andrew Morger saw it in the setup of the bobcat and
serenity-js adapters. A fresh repository has no features, so no id can make
the example pass: `emrys check` reports a failure until the map has its first
feature. Claude Code (Fable 5.2) repeated it with `emrys stack new demo
serenity-js` and `features: []`: the same FAIL, and exit code 1. The command
`stack add` is now `stack new`.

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
- Andrew Morger, 2026-12-17: "This should be expected during the setup
  process." While the map has no feature, `emrys check` does not count the
  example as a fault. It says that the example waits for the first feature.
  The prompt of the template says the same to the agent.

The first two proposals do not help a fresh repository: it has no feature
whose id the example can carry.

## Why it is done
While the map has no feature, `emrys check` warns about the example and passes.
With a feature, the example stays a fault, and the prompt tells the agent to
ask for its id, or to delete it. The brief templates-fit-a-project made the
change (Andrew Morger, 2026-12-17).
