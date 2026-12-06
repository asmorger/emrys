# Philosophy

emrys rests on four principles. Each command and each rule of the
process comes from one of them. [Concepts](./concepts) describes the
files and roles that put them into practice; this page says why they
have that shape.

Few of these ideas are new. Each principle names where it comes from.

| # | Principle | The question it answers |
| --- | --- | --- |
| 1 | [People decide, agents type](#_1-people-decide-agents-type) | Who is in charge? |
| 2 | [Running code is the truth](#_2-running-code-is-the-truth) | What do we trust? |
| 3 | [Small steps, intent first](#_3-small-steps-intent-first) | How does work move? |
| 4 | [The process can be wrong](#_4-the-process-can-be-wrong) | What happens when it does not work? |

## 1. People decide, agents type

An agent can type a brief, a specification or the code faster than a
person. It cannot own the result. So each decision of the process has a
named person: the Product Owner decides the intent and accepts the
result, the architect accepts a record, and a developer approves the
code. An agent types a decision only on the word of that person, and the
commit names them.

*From:* the accountability of the Product Owner in
[the Scrum Guide](https://scrumguides.org/scrum-guide.html), and the
[human in the loop](https://en.wikipedia.org/wiki/Human-in-the-loop)
of automated systems.

## 2. Running code is the truth

A description of the system that nothing checks becomes wrong in
silence, and an agent reads a wrong document as if it were true. So
emrys writes each fact once, where it can be checked, and keeps nothing
else:

- **Behavior is tests that run.** A specification is a test with a
  sentence as its name. When the code and a sentence disagree, a test
  fails. The pages that people read are generated from these tests.
- **Reasons are short records.** A test shows what the system does, but
  not why. Each decision that a test cannot show is a record, at the
  level of the product, a stack or a feature.
- **Each fact has one home.** Behavior in the specifications, reasons in
  the records, order in the feature map. A fact with two homes is wrong
  in one of them sooner or later.
- **Everything else is temporary.** A brief is deleted when its change
  merges, after each of its facts moves to its one home, or is marked
  "expires". Each document is a cost, so emrys writes as little as it
  can.

*From:* *working software over comprehensive documentation* and
*simplicity, the art of maximizing the amount of work not done*, in the
[Agile Manifesto](https://agilemanifesto.org/); the simplicity of
[extreme programming](https://en.wikipedia.org/wiki/Extreme_programming);
the living documentation of
[Specification by Example](https://gojko.net/books/specification-by-example/);
[Don't repeat yourself](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself),
from *The Pragmatic Programmer*; and
[Architecture Decision Records](https://adr.github.io/), from
[Michael Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions).

## 3. Small steps, intent first

A large design up front is a large guess. So each change is small, and
it moves in one order: intent, then failing tests, then code.

- **Small.** A brief is one change of a feature, merged and judged
  before the next one starts. A feature grows through many briefs, and
  `emrys brief check` proposes a split when the Product Owner has too
  much to judge.
- **Intent first, in the words of the business.** A change starts with
  a short brief: why, what is done, what it does not do, and examples as
  rows of input and result. The Product Owner judges it without reading
  code.
- **Red first.** The specifications are written as stubs, in the words
  of the domain, and approved before the code. A stub is the failing
  test that defines the work. The code changes to fit the sentence, not
  the sentence to fit the code.

*From:* the pitch of [Shape Up](https://basecamp.com/shapeup);
[Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/);
[behavior-driven development](https://en.wikipedia.org/wiki/Behavior-driven_development)
and the ubiquitous language of
[domain-driven design](https://en.wikipedia.org/wiki/Domain-driven_design);
[test-driven development](https://en.wikipedia.org/wiki/Test-driven_development),
by Kent Beck; and the small releases of
[extreme programming](https://en.wikipedia.org/wiki/Extreme_programming)
and the small batches of
[continuous delivery](https://en.wikipedia.org/wiki/Continuous_delivery).

## 4. The process can be wrong

A rule, a command or a gate of emrys can be wrong. When one is, the
person or agent who finds it stops, records a finding, and a person
decides the change. Nobody goes around a gate in silence: if a gate is
wrong, it is corrected, and the finding says why. emrys builds itself
with its own process, and its findings are how the process improves.

*From:* the [andon cord](https://en.wikipedia.org/wiki/Andon_(manufacturing))
of the Toyota Production System, which stops the line at a fault, and
[kaizen](https://en.wikipedia.org/wiki/Kaizen), continuous improvement.

## How the principles show in emrys

| Principle | In emrys |
| --- | --- |
| People decide, agents type | `emrys brief advance --by "<person>"`, and each status commit names the person |
| Running code is the truth | Specifications in your test tool, read through a [test adapter](./adapters); `emrys record new`; the endings at the close of a brief, and `emrys check` |
| Small steps, intent first | Part 1 of a brief, the page of pending specifications, `emrys brief check`, and two pull requests for each change |
| The process can be wrong | `emrys finding new`, and a gate is corrected, not skipped |

[Compared to other flows](./compare/) shows how these principles set
emrys apart from tools that trust documents.
