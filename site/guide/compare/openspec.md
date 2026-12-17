# emrys and OpenSpec

[OpenSpec](https://github.com/Fission-AI/OpenSpec) is the closest of the
other tools to emrys. A change is a folder,
`openspec/changes/<name>/`, with a proposal, a delta of the specs, a
design when one is needed, and tasks. The workflow is explore, propose,
review, apply and archive. Archive merges the delta into
`openspec/specs/`, which its documentation calls "the source of truth
for what the system does", and moves the change to
`openspec/changes/archive/`.

This page is written from its README and
[openspec.dev](https://openspec.dev) (v2.3.0), as read on 2026-12-06.

::: warning emrys is young
emrys started on 2026-12-02, and is at v0.11.0. OpenSpec has had two
major versions, a wider community, and more teams that use it. Read the
table below with that in mind.
:::

## Strengths, side by side

| OpenSpec | emrys |
| --- | --- |
| Mature: version 2.3.0, with a documentation site and a community | The specifications are tests that run: when the code and a sentence disagree, a test fails |
| Light to start: no test adapter, and works with any language from the first day | The brief is deleted when its change merges. Each fact has one home, and there is no archive to read as if it were still true |
| Built for existing systems: the explore step reads the code before a proposal | Each status of a brief is the decision of a named person, and the commands record it |
| A delta says exactly which requirements a change adds, modifies or removes, so a review is easy | The Product Owner reads one page of sentences, generated from the tests, before the code and after it |
| The CLI validates the structure of a change, and refuses to archive one that is not valid | Reasons have their own home, the records, at the level of the product, a stack, or a feature |
| The archive keeps the history of each change in the repository, next to the specs | `emrys brief check` counts what the Product Owner must judge, and proposes a split |

## Weaknesses, side by side

| OpenSpec | emrys |
| --- | --- |
| A spec is Markdown. Nothing checks it against the code, so a requirement can describe a behavior that the code no longer has | Young: one person builds it, few teams use it, and its commands still change |
| The archive grows with each change, and an agent can read an old change as if it were still true | A team writes a test adapter for each stack before the first change |
| The review of the proposal, the specs and the tasks is by convention; the tools do not record who approved | A specification is a test, so a person who does not read code depends on the page of sentences that emrys generates |
| No role for a product owner is named | Needs a Product Owner who reads each page and answers |
| Its guide to building in a sequence of small changes is not written yet | Proven on few stacks: Gleam in its own repository, and C#, Go and TypeScript in trials. Not yet used on a large application |

## The main difference: who owns the current state

Both tools have a permanent description of what the system does, and a
temporary document for each change. The difference is what the
permanent description is, and what happens to the temporary one.

In OpenSpec, the description is Markdown in `openspec/specs/`. It is
true when the archive step merges a delta, and it stays true as long as
each change of the code goes through a change of the specs. Nothing
fails when it does not.

In emrys, the description is the specifications: tests with a sentence
as their name, in your own test tool. They are the current state, and
each run checks them. The brief is temporary in the strict sense: at the
close, each goal, example and decision gets an ending (the
specification or test that now holds it, a record that keeps its
reason, or "expires"), and then the brief is deleted. Its history stays
in git, out of the way of an agent that reads the repository.

## When to choose which

- **OpenSpec** fits a team that wants to start today on an existing
  system, in any language, with the lightest setup, and reviews each
  change itself.
- **emrys** fits a team that wants the description of the system checked
  on each run, one home for each fact, and a named person for each
  decision, and can write a test adapter first.
