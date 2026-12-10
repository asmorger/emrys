# What emrys is not

emrys covers one narrow path: a change to a feature, from the intent
that a Product Owner states to code that passes its specifications and
merges. On that path it keeps three things in agreement: the intent,
the tests, and the code. It names the person who made each decision.

That is a small part of software development. emrys is not a full
approach to it. Most of what makes software good happens outside that
path, and emrys expects the team to bring it: a practice for product
discovery, an engineering discipline, a test strategy, and the checks of
quality that the system needs.

This page shows those edges through four ordinary weeks of a team that
uses emrys.

## Where a feature comes from

Customers say that their invoices arrive late. Before emrys sees
anything, the team does a lot of work. Someone talks to customers.
Someone reads the support tickets. The Product Owner weighs this problem
against other work, decides that it matters, and decides what "fixed"
means.

emrys has no opinion about that work. It has no backlog, no user
research, no catalog of requirements, and no trace from a requirement to
a test. The team chooses how it finds and keeps its requirements: story
maps, discovery interviews, a requirements tool, or a ticket on a board.

emrys keeps only the step into the map. A **discovery note** holds a
request in the words of the person who asked, and the candidates that
it could become, until the Product Owner decides each one. A note is
not a requirement, and it expires. See
[Starting a new project](./new-project#_4-the-first-requests).

emrys starts at **intake**, at the moment when a decided intent becomes
a change that a team can build and check:

- the feature goes into the [feature map](./concepts#the-feature-map),
  with its outcome and its place in the order;
- a [brief](./concepts#the-brief) states one change: why, what is done,
  what it does not do, and examples with their results.

The brief is the end of requirements work, not a tool for it. If the
Product Owner cannot give the result of an example, the brief keeps
that as an open question; emrys does not help them find the answer.
[Tickets and boards](./tickets) shows how a brief and a ticket point to
each other.

## The checkout must be fast and safe

The Product Owner writes: *Done when a customer can pay with a saved
card.* The specifications check that a saved card can pay, that an
expired card is refused, and what the customer sees in each case.

They do not check that a payment takes less than 300 ms at peak load,
that the card data meets PCI DSS, that the service survives the loss of
one zone, or that a screen reader can use the page. These are
**system quality attributes**: performance, security, reliability,
availability, accessibility, operability. They cross every feature, and
each one has its own tools and people: load tests, threat models,
security scans, service level objectives and monitoring, audits.

emrys does not replace any of them, and it has no step for them. It
does not replace other engineering practice either: code review, static
analysis, dependency updates, observability, release management.

Two places in emrys can carry a part of this work:

- **A record** keeps a decision that a later change needs, with its
  reason. For example: *card data never leaves the payment service*, a
  stack record that the architect accepts before code is built on it.
- **The gate** is the team's own command (`GATE` in
  [the settings](/reference/settings)), which `emrys ready` runs. A team
  can put a security scan or a load test in it. emrys only reads if the
  gate passes; it does not know what the gate checks.

A defect is also outside the brief process. A bug can stay a ticket from
its start to its end.

## How many tests are enough

A developer closes a brief with 8 specifications and 70 other tests,
and asks: is that the right number? Should the specifications be unit
tests or end-to-end tests? Should they mock the database?

emrys has one rule about tests: a **specification** is a test whose
sentence the Product Owner must judge. Each other test is a test like
any other, in the team's own test tool, written in the team's own style.
A brief can point to one of them when it states a line that no
specification states.

The share of specifications, about 5 to 10 percent of the tests, is
rough guidance from the repository of emrys itself. No check fails on
it. emrys is not a theory of unit testing: it gives no test pyramid, no
target for coverage, no opinion about mocks, and no rule for how the
other tests are written or when. The specifications are written before
the code, as failing tests. How the rest of the tests are written is
the decision of the team.

## The database must move

The team must move from one database to another, split a service in
two, and plan the capacity for next year. This is engineering at the
level of the system, with a capital E: architecture, migration of data,
capacity, security architecture, operations, and the response to an
incident. emrys does not do this work, and it does not plan it.

It holds two small parts of it:

- the decision and its reason, as a stack record that the architect
  accepts;
- the [architecture model](./concepts#the-architecture-model), which a
  gate compares with the code.

A change that crosses all features with no new intent, such as a
migration or a rename, has no brief. It is the work of the architect, on
the word of the Product Owner, on its own branch. The technical
foundation that emrys needs, the test tools, the adapters and the gate,
is also built by people before the first brief. `emrys ready` checks
that each part exists. It does not judge if it is good.

## In short

| The team needs | What emrys gives |
| --- | --- |
| Discovery, requirements, a backlog | A discovery note, from a request to the candidates that the Product Owner lets into the map |
| Intake of a decided feature | The feature map and the brief |
| Performance, security, reliability, accessibility | A record for a decision, and the team's gate for a check |
| A strategy for unit tests | Nothing. Only the specifications have a rule |
| Architecture, migrations, operations | A record for a decision, and the architecture model |

emrys does one thing: it keeps the intent of each change, its tests and
its code in agreement, with a person at each decision. It works best
beside a team that already does the rest well. The
[Philosophy](./philosophy) page gives the four principles behind that
one thing.
