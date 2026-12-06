# Compared to other flows

emrys is one of several ways to give an agent a written intent before it
writes code. These pages set it beside other tools, with the strengths
and the weaknesses of each side.

::: warning emrys is young
emrys started on 2026-12-02, and its first release, v0.1.0, was on
2026-12-06. One person builds it, and it runs the process of its own
repository. Its commands, skills and settings still change from one
release to the next. The tools on these pages are older, have more
users, and have answered more questions in practice.
:::

The pages are written from the public documentation of each tool, as
read on 2026-12-06. Each tool changes quickly: check its own
documentation before you choose.

| Tool | In one line | Page |
| --- | --- | --- |
| [OpenSpec](https://github.com/Fission-AI/OpenSpec) | A change is a proposal and a delta of Markdown specs, merged into the specs of the system when it is archived | [emrys and OpenSpec](./openspec) |
| [Spec Kit](https://github.com/github/spec-kit) | Each feature goes from a spec to a plan to tasks to code, under a constitution of the project | [emrys and Spec Kit](./spec-kit) |

## The difference in philosophy

All three tools ask for intent before code. They differ in how much they
write down, and in what they trust as the truth.

**Spec Kit and OpenSpec trust documents.** Each change, or each feature,
produces a set of Markdown files. Spec Kit writes a spec, a plan,
research, a data model, contracts, a quickstart and tasks for each
feature, and keeps them. OpenSpec writes a proposal, a delta of the
specs, a design and tasks for each change, merges the delta into the
specs of the system, and keeps the change in an archive. The documents
are the source of truth, and the code follows them.

**emrys trusts running code, and writes as little as it can**, two of
its [principles](../philosophy). It follows a line of the
[Agile Manifesto](https://agilemanifesto.org/): *working software over
comprehensive documentation*.

- **Behavior is written once, as tests that run.** A specification is a
  test with a sentence as its name. There is no second document that
  describes what the system does, so there is nothing to go out of
  date: when the code and a sentence disagree, a test fails.
- **The documents of a change are temporary.** A brief is short, and it
  is deleted when its change merges. Each of its facts moves to one
  permanent home first, or is marked "expires".
- **Few permanent documents, each with one job.** The feature map holds
  the order. The specifications hold the behavior. The records hold the
  reasons, and only the reasons that a test cannot show. Nothing else is
  kept.
- **The pages that people read are generated.** The page of a feature,
  for the Product Owner, comes from the tests, and so do the
  [Reference](/reference/) pages of this site.

The cost is real. A team must write a test adapter before the first
change, a reason must be written as a record or it is lost with the
brief, and a reader who wants a long design document will not find one.
emrys accepts that cost, because a document that nothing checks becomes
wrong in silence, and an agent reads a wrong document as if it were
true.

## People decide, by name

The second difference is who moves a change forward. In emrys, each
status of a brief is the decision of a named person, and the commands
record it in the commit. An agent types, and a person approves. The
cost: a team needs a Product Owner who reads and answers, and a small
change still passes each decision. The
[fast-forward](../process#the-fast-forward) makes that one review, not
three.
