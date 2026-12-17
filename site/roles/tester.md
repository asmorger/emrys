# For testers

In emrys, the agreement on what a feature does **is** a set of test
cases. The Product Owner writes examples, a developer turns them into
specifications, and each specification is a test that runs. Your skill,
finding the cases that matter and the edges that break, fits at each of
these points.

## Examples: test cases before the code

Each brief has a table of **examples from the domain**: real input, and
the expected result, with the source of each row.

| Source | Input | Expected result |
| --- | --- | --- |
| Ana Ruiz, Product Owner | A cart of 20.00 with the code SUMMER10 | 18.00 |
| Proposed by a tester, accepted by Ana Ruiz | The same code a second time | Refused: "The code SUMMER10 is used already." The total stays 18.00 |

Each row is a test case in the words of the business, agreed before the
code exists. **Anybody may propose a row**, at any status of the brief:
the missing case, the boundary, the input that a customer really sends.
It goes into the brief with the agreement of the Product Owner, and your
name as its source. This is
[Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/):
the questions of a tester, asked before the work instead of after it.

## Specifications: the test cases, as sentences

A developer turns the rows into **specifications**: tests whose names
are full sentences with their values. For example:

> says that the feature "ghost" is not in docs/feature-map.yml, with
> exit code 1, and does not write

A sentence like this is a complete test case: the condition, the input,
and each observable result. Before the code exists, it is a **stub**,
with only its sentence. Read them while they are still cheap to change:

```sh
emrys spec list <feature> --pending
```

Look for what a tester looks for: a row of the brief with no sentence,
a result that is not observable, two cases that are really one, a
sentence that does not say what happens to the rest of the system.

## The other tests

Specifications are a small share of the tests: the cases that the
Product Owner judges. The edges, the error paths and the combinations
are tests too, with their own names in the form *condition: result*.
At the close, each row of the brief ends on a specification or on one of
these tests, by name, so every agreed case has a test that runs.

To see all of them for one feature:

```sh
emrys spec list <feature> --all
```

It gives the specifications, then the other tests of the feature. With
`emrys spec search <word>`, you find each specification that names a
word: a field, a message, a status.

## Generate test cases from the specifications

The specifications are a good input for more tests, by a person or by an
agent:

- **Each sentence names its values.** Vary one at a time: the boundary
  of a number, an empty text, a missing file, a second time. Each
  variation that matters is a new row or a new test.
- **Each sentence names its results.** Each result that the sentence
  does not name, such as a write, a message or an exit code, is a
  question to ask.
- **Each feature carries an id.** Every specification and test names its
  feature, so a gap is a feature with few cases, and
  `emrys spec list <feature>` shows it.
- **An agent can draft the variations.** Give it the page of a feature
  and ask for the edges that it does not cover. The person who owns the
  decision still decides which ones become rows: the Product Owner, or
  the developer for a test that is not a specification.

A failed run is the signal that a sentence is no longer true. The
sentences cannot go out of date without a test that fails, so the
[feature pages](/reference/features/) of this site are a current
description of what the system does.

## Read next

- [Concepts: specifications](/guide/concepts#specifications): the three
  jobs of a specification.
- [What emrys is not: how many tests are
  enough](/guide/not#how-many-tests-are-enough).
- [The process](/guide/process): where the examples and the
  specifications are decided.
- [Features](/reference/features/): every specification of every
  feature.
