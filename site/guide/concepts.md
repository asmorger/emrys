# Concepts

emrys works with a few kinds of file. Each one has one job, and one
owner. Behavior lives in one place only: the specifications.

Few of these ideas are new. emrys puts known practices together, and
gives them commands and checks. [Philosophy](./philosophy) gives the
principles behind them. Each section links its sources, and
[Where the ideas come from](#where-the-ideas-come-from) lists them all.

## The feature map

`docs/feature-map.yml` lists what the team builds, in order. Each feature
has an id, a name, an outcome, a horizon (`now`, `next`, `later`,
`shipped`, `built` or `dropped`) and the features it comes after. The
Product Owner owns the map. A limit in the settings keeps the number of
features with the horizon `now` small.

The horizon `built` is for a feature that worked before the team used
emrys, and that has no specification yet. It is not a fault, and a
feature that comes after it can start, as after a `shipped` feature. A
brief gives it specifications, and the Product Owner then moves it to
`shipped`. Do not use `built` for new work: a new feature with no
specification is not shipped.

The skill `emrys-recover` finds the built features of a codebase, one
part at a time, such as an aggregate or a page. An agent reads the code
and the tests of the part, and proposes features and specification
sentences in a discovery note. The Product Owner decides which features
enter the map and which sentences are correct. The approved sentences
become specifications that pass on the code as it is.

A large map can declare areas: the parts of a product that a team owns.
Each feature then names its area, and an area can have its own limit of
features `now`, an owner, and records of its own.
[Large products: areas](./areas) explains how a team uses them.

## The brief

A brief is one change, in two parts, in `docs/briefs/<name>.md`.

- **Part 1, the intent**, by the Product Owner: why, a "done when"
  sentence that a person can check, the goals, the non-goals, and
  examples as rows of input and expected result.
- **Part 2, the plan**, by a developer: the facts that the plan depends
  on, each checked with a command; which stacks change; the triggers that
  call the architect; the decisions and the risks.

A brief moves through `draft`, `proposed`, `accepted` and `specified`,
and is deleted when its change merges. On the
[fast-forward](./process#the-fast-forward), one word of the Product
Owner covers `proposed`, `accepted` and `specified`. Its history stays in git. At the
close, each goal, row, non-goal and decision gets an **ending**: the
specification or test that now holds it, a record that keeps its reason,
or "expires".

The brief borrows from two practices. Like the pitch of
[Shape Up](https://basecamp.com/shapeup), it states the problem and the
things that the change does not do before any work starts. Its rows of
examples come from
[Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/):
real input and the expected result, which the Product Owner can judge
without the code.

## Specifications

A specification is a test whose name is a full sentence with its values,
for example: *says that the feature "ghost" is not in
docs/feature-map.yml, with exit code 1, and does not write*. Each
specification file carries the id of its feature.

A specification does three critical jobs, one after the other:

1. **It is the plan, in the words of the business.** Before the code
   exists, a specification is a **stub**: a pending test with only its
   sentence. The Product Owner reads these sentences, and no code, and
   approves them (`emrys spec list <feature> --pending`).
2. **It is the red test of test-driven development.** A stub states a
   behavior that the code does not have yet. The developer or the agent
   writes the code that makes it pass, and does not change its sentence
   to fit the code. The change is done when each stub passes.
3. **It reports what the system does.** When the code exists, the same
   sentences describe the system, and a test checks each one on each run
   (`emrys spec list <feature>`, and the
   [Features](/reference/features/) pages of this site). This is why the
   brief can be deleted when its change merges, with no loss of context:
   each goal and each example of the brief now lives in a specification
   or a test, which cannot go out of date without a failed run, and each
   reason in a record.

Specifications are a small share of the tests. The other tests keep their
own names, and a brief can end a row on one of them.

This is [Specification by Example](https://en.wikipedia.org/wiki/Specification_by_example),
the practice that Gojko Adzic describes in his
[book of the same name](https://gojko.net/books/specification-by-example/):
the team agrees on the behavior with real examples, and the examples
become tests that run, a documentation that cannot go stale. Like
[behavior-driven development](https://en.wikipedia.org/wiki/Behavior-driven_development),
the name of a specification is in the words of the domain. emrys writes
no Gherkin: a specification is a test in your own test tool, and a
[test adapter](./adapters) reads it.

## Records

Records are [Architecture Decision Records](https://adr.github.io/)
(ADRs), at four levels. A record keeps one decision or one non-goal,
and its reason, in `docs/records/`, in the form that Michael Nygard gave
in [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions):
a title, a status, the decision, the reason, and the consequences.
Records are permanent: a later record supersedes an earlier one, and
does not change it.

| Level | Folder | What it keeps | Who accepts it |
| --- | --- | --- | --- |
| Product | `docs/records/product` | A decision or a non-goal for the whole product | The Product Owner |
| Stack | `docs/records/<stack>`, one folder for each stack | A decision about how one stack is built and tested | The architect, before the code is built on it |
| Area | `docs/records/areas/<id>`, for an area of the map | A decision for the features of one area, such as one part of a large product | The owner of the area, or the Product Owner when it has none, before `specified` |
| Feature | `docs/records/features/<id>` | The reason behind a choice in one feature, kept when its brief closes | The people who decided it in the brief |

The four levels give a reason the right scope. A later brief reads the
records of its levels with `emrys context`: the product, its stacks, the
area of its feature, and the feature. An agent learns why the system is
as it is before it changes it, and a decision of one area is not read
by the briefs of the others.

## The architecture model

The feature map says what the team builds and in which order. The
architecture model says where each feature lives in the system, and how
a change moves through it. It is a [LikeC4](https://likec4.dev/) model,
in the levels of the [C4 model](https://c4model.com/): the people, the
systems, and the containers of each system. Its folder is `model_folder` in
the settings, `docs/architecture/` by default.

The model is part of the process, not only a drawing:

- `emrys ready` asks for a model before the first brief.
- `emrys context` names the model for each brief, because a change can
  change the architecture.
- A change of the model is a review trigger: Part 2 says
  "Architecture: yes", a stack record gives the reason, and the
  architect reviews it. `emrys brief close` compares that line with the
  files of the model that the change touched.

The gate of the emrys repository goes further, and a team can do the
same: it validates the model, compares its containers with the imports of
the code, and compares each view of a change with the statuses and the
people of the process. A view that says more than the process fails the
gate.

The views on these pages, the people below and
[the flow of a change](./process), come from the model of emrys itself.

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

The Product Owner is the role of the same name in
[Scrum](https://scrumguides.org/scrum-guide.html): one person who owns
what is built and in which order.

## Where the ideas come from

- [Specification by Example](https://en.wikipedia.org/wiki/Specification_by_example),
  and the [book by Gojko Adzic](https://gojko.net/books/specification-by-example/):
  examples that become tests, and the tests as documentation.
- [Behavior-driven development](https://en.wikipedia.org/wiki/Behavior-driven_development):
  specifications in the words of the domain.
- [Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/):
  rules and examples, agreed before the code.
- [Architecture Decision Records](https://adr.github.io/), from
  [Michael Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions):
  one decision and its reason in one short file.
- The [C4 model](https://c4model.com/), drawn and checked with
  [LikeC4](https://likec4.dev/): the architecture at the level of its
  boundaries.
- [Shape Up](https://basecamp.com/shapeup): a short written pitch, and the
  things that a change does not do.
- [The Scrum Guide](https://scrumguides.org/scrum-guide.html): the role of
  the Product Owner.
- [Ports and adapters](https://alistair.cockburn.us/hexagonal-architecture/):
  the core of emrys knows no test tool, and a small adapter connects
  each one.
- Spec-driven development for coding agents, such as
  [OpenSpec](https://openspec.dev/) and
  [Spec Kit](https://github.com/github/spec-kit): the
  [fast-forward](/reference/features/fast-forward) of a brief comes from
  the fast-forward of OpenSpec.
