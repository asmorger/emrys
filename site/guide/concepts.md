# Concepts

emrys works with a few kinds of file. Each one has one job, and one
owner. Behavior lives in one place only: the specifications.

## The feature map

`docs/feature-map.yml` lists what the team builds, in order. Each feature
has an id, a name, an outcome, a horizon (`now`, `next`, `later`,
`shipped` or `dropped`) and the features it comes after. The Product
Owner owns the map. A limit in the settings keeps the number of features
with the horizon `now` small.

## The brief

A brief is one change, in two parts, in `docs/briefs/<name>.md`.

- **Part 1, the intent**, by the Product Owner: why, a "done when"
  sentence that a person can check, the goals, the non-goals, and
  examples as rows of input and expected result.
- **Part 2, the plan**, by a developer: the facts that the plan depends
  on, each checked with a command; which stacks change; the triggers that
  call the architect; the decisions and the risks.

A brief moves through `draft`, `proposed`, `accepted` and `specified`,
and is deleted when its change merges. Its history stays in git. At the
close, each goal, row, non-goal and decision gets an **ending**: the
specification or test that now holds it, a record that keeps its reason,
or "expires".

## Specifications

A specification is a test whose name is a full sentence with its values,
for example: *says that the feature "ghost" is not in
docs/feature-map.yml, with exit code 1, and does not write*. The Product
Owner reads only these sentences. Before the code exists, they are
**stubs**: pending tests that the Product Owner reads and approves. Each
specification file carries the id of its feature.

Specifications are a small share of the tests. The other tests keep their
own names, and a brief can end a row on one of them.

## Records

A record keeps one decision or one non-goal, and its reason, in
`docs/records/`. Records are permanent: a later record supersedes an
earlier one. There are levels: the product, each stack, and each
feature. An architect accepts the records of a stack.

## Findings

A finding records where the process, a command, a skill or a template did
not work, and the change that it proposes. Findings are in
`docs/findings/`, with a status. A process that cannot be wrong cannot
learn, so emrys asks for a finding instead of a silent workaround.

## Stacks

A stack is one part of the system with its own specifications and test
tool, for example the core and the command line, or one service. The
settings name the stacks. Each stack has a folder of specifications, a
pattern of file names, the form of its feature id, and a test adapter.

## The people

<LikeC4View view-id="index" />

| Role | Decides |
| --- | --- |
| Product Owner | The intent of a change, each status of a brief, each non-goal, and when a feature is shipped |
| Architect | The records of the stacks, and the approval of an implementation |
| Developer | Writes Part 2, the specifications and the code, with an agent |
| Agent | Nothing. It types the work between the decisions, and names the person in each commit |
