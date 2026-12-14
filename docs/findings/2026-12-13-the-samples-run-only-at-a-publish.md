# Finding: the samples of the templates run only at a publish

Date: 2026-12-13
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the brief add-a-known-stack, after the merge
About: test tool
Status: open

## What happened
The workflow `.github/workflows/samples.yml` checks each template of a
stack on its sample, on Linux, macOS and Windows (engine record 0039). As
the other workflows, it runs only in the public repository
(`if: github.repository == 'asmorger/emrys'`), on a push to main and from
the workflow Release. Only `tools/publish` pushes to the public
repository. So the merge of add-a-known-stack checked the templates only
on the macOS of the developer, with `node tools/samples/check.mjs
<template>`. A template that fails on Windows or Linux is found at the
next publish, or at a release, which then stops.

## What you expected
A change to a template is checked on the three systems before a person
publishes it.

## What you did then
Nothing. The feature stack-templates waits for a run on the three systems
before the Product Owner decides "shipped".

## Proposed change to the design
One of these, for the architect to decide:
- The workflow also runs on `workflow_dispatch` in the private repository,
  and `tools/publish` names it to run before a publish.
- The workflow runs in the private repository on a push of a branch that
  changes `templates/stacks/` or `tools/samples/`.
