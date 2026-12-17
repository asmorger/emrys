# For Product Owners

You own **what** the team builds, **why**, and **in which order**. In
emrys you do that with two kinds of document: the **brief**, where you
state the intent of one change, and the **specifications**, where you
check that the team understood it, before the code exists.

You do not read code, and you do not type commands of git. You read
short texts in the words of your domain, and you decide. An agent does
the typing and the bookkeeping, and names you in each commit that
records your decision.

## Set up your computer

Follow [Your computer](/guide/getting-started#your-computer): it has three
steps, and the third one is for you. `emrys role product-owner` says your
role one time. emrys keeps it in `~/.config/emrys/role`, and no file of the
repository changes. From then on, `emrys ready` checks only what your steps
need: git, the feature map, the templates, the settings and your skills.
A command that needs a tool of a developer says so. The exact rules are on
the page of the feature
[Work as a Product Owner](/reference/features/product-owner-mode).

## The feature map: what, and in which order

`docs/feature-map.yml` lists the features of the product. Each has an
outcome in one sentence, and a **horizon**: `now`, `next`, `later`,
`shipped`, `built` or `dropped`. A limit in the settings keeps the
features `now` few, so the team finishes work before it starts more.
`built` is for a feature of the code that existed before emrys: it works,
and it has no specification yet.

The map is yours. You decide the order, and you move a feature to
`shipped` when you have seen it work. Ask an agent, or run:

- `emrys map list`: the map as a table.
- `emrys map next`: what can start now.

A large product can split its map into [areas](/guide/areas), each with
an owner.

## The brief: the intent of one change

A brief is one change, in two parts. **Part 1 is yours.** An agent
drafts it with you, and you correct and approve each line:

| Section | What you give |
| --- | --- |
| Why | One or two sentences: the problem, and why now |
| Done when | One sentence that a person can check, true only when the work is complete |
| Goals | What the change does |
| Non-goals | What it does **not** do. Each one is your decision |
| Examples from the domain | Real input and the expected result, as rows, with the source of each row |
| Open questions | What nobody knows yet |

The **examples** are the heart of the brief. They are concrete cases
that you can judge without the code: "a cart with two items and the code
SUMMER10 costs 18.00, not 20.00". Each row names its source: you, a
customer, a tester, or an agent that suggested it and that you accepted.
Anybody may propose a row; it goes in only with your agreement.

Part 2 is the plan of a developer. You do not write it, but you accept
it.

Keep a brief small. `emrys brief check` counts your load: the example
rows, the non-goals and the open questions that you must judge. Above
the limit of the settings, the agent proposes a split.

[Concepts: the brief](/guide/concepts#the-brief) gives more.

## The specifications: check the understanding

Before the code exists, a developer turns your examples into
**specifications**: tests whose names are full sentences with their
values. At first each one is a **stub**, a test with only its sentence.
You read the sentences, and nothing else:

```sh
emrys spec list <feature> --pending
```

Ask one question of each sentence: *is this what I meant?* A sentence
that is wrong, or a case that is missing, is cheap to fix now. You
approve the sentences, and the code is written until each one passes.

After the change, the same sentences say what the feature does, and a
test checks each one on each run. `emrys spec list <feature>`, and
the [feature pages](/reference/features/) of this site, show them. The
brief is deleted when its change merges: each example now lives in a
specification or a test, and each reason in a record.

[Concepts: specifications](/guide/concepts#specifications) gives more.

## What is expected of you

Each step of a change ends with one question for one person. These are
yours:

| When | Your decision |
| --- | --- |
| Part 1 is written | **Propose** the brief |
| Part 2 is written | **Accept** the plan |
| The stubs are written | Set the brief to **specified**: the sentences say what you meant |
| Before the planning merges | Say **no**: the change does not continue, and why |
| At the close | Answer each open question, and agree before a non-goal expires |
| After the merge | Compare the result with "Done when", and set the **horizon** of the feature |

You answer in plain words: "proposed", "accepted, by Ana Ruiz",
"shipped". The agent runs the command that records it. When you trust
the agent to suggest each line, ask for a
[fast-forward](/guide/process#the-fast-forward): Part 1, Part 2 and the
stubs in one review, and one word from you for the three decisions.

A "no" is a decision too. Say it with your reason, in one sentence. The
agent deletes the brief, and the history keeps your name and your
reason. It tells you which ticket a person must close. After the
planning merges, a developer removes the change by hand.

When your team uses GitHub Issues and lets emrys create them, your
word "proposed" also creates the issue of the brief, and the issue of
its feature when it has none. Your agent tells you which issues your
word creates. You do not move a card: the board follows the work. See
[GitHub and GitHub Issues](/guide/github#what-it-is-like-one-change).

During the work, a sentence can still change. The developer lists each
change for you at the close, so nothing changes without you seeing it.

You also accept the **product records**: a decision or a non-goal for
the whole product, with its reason.

## Read next

- [The process](/guide/process): the five steps, and where you decide.
- [Working with an agent](/guide/agents): how a session goes.
- [Tickets and boards](/guide/tickets): what a ticket is for, when the
  brief holds the intent.
- [Starting a new project](/guide/new-project#_4-the-first-requests):
  how a request becomes the features that you let into the map.
- [Reports for people outside git](/guide/reports/): what you send to
  the client and the leadership.
- [What emrys is not](/guide/not): where a feature comes from, before
  the brief.
