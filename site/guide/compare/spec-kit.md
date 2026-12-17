# emrys and Spec Kit

[Spec Kit](https://github.com/github/spec-kit) is GitHub's toolkit for
spec-driven development. A project writes a constitution once. Then each
feature goes through a fixed line of commands: `specify`, `plan`,
`tasks` and `implement`, with a review of each result before the next.
Its files for a feature are in `specs/<feature>/`: the spec, the plan,
research, a data model, contracts, a quickstart and the tasks.

This page is written from its README and its
[methodology](https://github.com/github/spec-kit/blob/main/spec-driven.md),
as read on 2026-12-06.

::: warning emrys is young
emrys started on 2026-12-02, and is at v0.12.0. Spec Kit is older, has a large
community, and has the support of GitHub. Read
the table below with that in mind.
:::

## Strengths, side by side

| Spec Kit | emrys |
| --- | --- |
| Mature and widely used: version 1.0, thousands of commits, and the support of GitHub | Small steps: a brief is one change of a feature, and `emrys brief check` proposes a split when the Product Owner has too much to judge |
| Works with many coding agents, not only one | The specifications are tests that run, so they cannot go out of date in silence |
| Generates much of the design for you: research, a data model, contracts, a quickstart, and the tasks | Each change is merged and judged before the next one starts |
| A constitution states the principles of the project once, and each plan is checked against it | Each status of a brief is the decision of a named person, and the commands record it |
| Test-first is a rule of the constitution: tests are written, approved and seen to fail before the code | The brief is deleted when its change merges, so the repository has one home for each fact |
| Good for a new project: from an idea to a working system quickly | Reasons have their own home, the records, at the level of the product, a stack, or a feature |

## Weaknesses, side by side

| Spec Kit | emrys |
| --- | --- |
| The unit is a whole feature. The spec, the plan and the tasks are complete before the code: a large design up front | Young: one person builds it, few teams use it, and its commands still change |
| A spec is Markdown. Its documentation says that the spec generates the code, but no test checks the spec against the code later | A team writes a test adapter for each stack before the first change |
| Its documentation does not describe one place for the current behavior of the whole system: there is a spec for each feature | Generates less: no research note, data model or contracts. The plan of a brief is short, and written by a developer or an agent |
| Approval of the spec and the plan is a review by convention; the tools do not record who approved | Needs a Product Owner who reads each page of sentences and answers |
| A spec of an old feature stays in `specs/<feature>/`, next to the newer ones | Proven on few stacks: Gleam in its own repository, and C#, Go and TypeScript in trials. Not yet used on a large application |

## The main difference: small steps, not a return to waterfall

Spec Kit's documentation says that a first generation can be
exploratory, and that a spec is revisited for each new feature. But its
unit of work is the feature: the whole feature is specified, planned and
broken into tasks before `implement`. When a feature is large, that is a
large design up front, and a long time until the team learns whether the
design was right.

emrys makes the step small on purpose. A feature of the
[map](../concepts#the-feature-map) grows through many briefs. Each brief
states one change, its examples and its non-goals; it is specified,
built, merged, and judged by the Product Owner, who then decides whether
the feature needs more work. The plan of a brief is only as long as its
change, and a reason that outlives the change goes to a
[record](../concepts#records).

## When to choose which

- **Spec Kit** fits a team that starts a new system, wants an agent to
  produce much of the design, and works in features of a known size.
- **emrys** fits a team that changes a living system in small steps,
  wants the description of the system checked on each run, and has a
  Product Owner who decides each step.
