# 0039. A template of a stack is a set of files that emrys writes, with its adapter in the language of the stack

Status: accepted
Date: 2026-12-13
Level: engine
Superseded by:

## Decision or non-goal
emrys ships the templates bobcat, serenity-js and dream_test. A template holds an
adapter in the language of its stack, a stack record, one example pending
specification, and a prompt that an agent uses to create the specification project. The
files of each template are in `templates/stacks/<template>/` of this repository, and a
tool writes them into a Gleam module of the core, as the starting files (engine record
0030). `emrys stack add <name> <template>` writes the files and the settings of the
stack, and then the files belong to the team: emrys does not read or update them.

## Reason
The findings `each-repository-writes-the-same-adapter` and
`no-route-to-install-the-tools-of-a-stack`: at an onsite, agents wrote the same adapters
for four repositories. Andrew Morger, 2026-12-13, the brief add-a-known-stack: the
change belongs to the product, "emrys ships the three templates", and "the adapter is
written in the host language". The runtime of a stack is on the computer of each
developer of that stack, so an adapter in that language runs on each system with no
other program. Rejected:
- Adapters in Node for each stack: a .NET or Gleam team may have no Node (the finding
  `po-macs-have-no-node`).
- Adapters inside the core of emrys: the core then knows the test tools, against engine
  record 0011.
- Templates in a separate repository: a team must find, copy and fit them by hand, which
  is the work that the onsite showed.

## Consequences
The core still knows no test tool. Only the files of the templates know them. emrys
ships C#, TypeScript and Gleam as text, and does not compile them. Each template is
tested on a sample project of its tool, on Windows, macOS and Linux, in a workflow of
this repository: the gate of `tools/precommit` cannot need .NET or Playwright. A change
of Bobcat, Playwright, Serenity/JS or dream_test can break a template, and the
workflow finds it before a release. An adapter that a team wrote stays as it is, and a
team that wants the new template writes it again by hand.
