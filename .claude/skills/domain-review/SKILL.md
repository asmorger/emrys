---
name: domain-review
description: >
  Review the domain and the tests of emrys from the views of Scott Wlaschin
  and Vladimir Khorikov, and suggest at most 5 improvements, with no
  nitpicks. Use when a person asks for a review of the domain model, of the
  design of the core, or of the value of the tests. Not for a review of a
  diff for bugs: use code-review for that.
---

# Review of the domain and the tests

User: the architect of emrys. This skill is for this repository only. It is
not a skill of emrys, and `emrys skills install` does not write it.

The result is a short list of improvements that are worth a change. The
review changes no file. The first two reviews of this kind gave engine
record 0028 and the skill `gleam` (finding `2026-12-07-domain-model-refactor`).

## Scope

With no other word from the person, review `app/src/emrys` and `specs/test`.
The person can name less: a module, a feature, or the changes since a commit.
Leave out the generated modules `skill_texts`, `template_texts` and
`starting_files`.

## Before you start

1. Read `.claude/skills/gleam/SKILL.md`, and engine records 0028, 0006, 0007,
   0010 and 0021. They hold the decisions, and the alternatives that were
   rejected.
2. Do not suggest a rejected alternative again, unless its reason is no
   longer true. Then say what changed, with the evidence.
3. Read the open findings: `node app/bin/emrys.mjs finding list`. Do not
   report one as new.

## Where to look

Do not read all modules with the same care. Start with the modules that:

- are the largest: `wc -l app/src/emrys/*.gleam | sort -n`;
- change the most: `git log --since=<date> --name-only --format= -- app/src |
  sort | uniq -c | sort -rn`;
- had a fault: the findings, and the commits that correct something.

Then follow two or three real workflows from the command to the last write,
such as `brief advance`. A fault of a design shows in a workflow, and seldom in
one module.

## The view of Scott Wlaschin: the domain in types

- **Illegal states.** Which value can the code make that the process does not
  allow? Look for fields that must agree, two `Option` values where only some
  pairs exist, and a `Bool` whose meaning depends on another field.
- **Parse at the edge.** Is a fact checked more than once, or a text compared
  far from the module that reads it?
- **Total functions.** Where does a function have a case that "cannot happen",
  a `let assert`, or a default that hides a fault?
- **Workflows as pipelines.** Is a command a line of steps, each with its
  input and output type? Or must a reader hold flags in mind?
- **Errors that the domain knows.** Is an expected fault a value with a name?
- **The language.** Do the types have the words of `site/guide/glossary.md`?

## The view of Vladimir Khorikov: the value of the tests

- **The four properties.** Protection against regressions, resistance to
  refactoring, fast feedback, and low cost to maintain. The second one is
  almost yes or no: name each test that fails when only the structure changes.
- **Observable behavior.** Does a test check a result that a caller needs, or
  a step inside? A script of git words is a step inside, unless the words are
  what a person or git sees.
- **The style.** Output first, then state, then communication. Which decision
  is tested only through a fake, because it is mixed with a read or a write?
- **The four kinds of code.** Domain logic needs unit tests. A controller
  needs few integration tests. Trivial code needs none. Code that is both
  complex and has many collaborators must be split first.
- **Doubles.** A fake is for a system outside the process. Does a fake of
  `Files` accept something that the real system refuses? (Example: the folder
  "/" on Windows, finding `2026-12-17-windows-refuses-a-write-at-the-root`.)
- **What no test sees.** Which fault can reach a person while the gate passes?
- **Tests to delete.** A test with little value has a cost. A deletion is an
  improvement.

The two views can disagree. More types can cost more than they protect, and a
pure core can need reads that are too slow or too early. Say so, and
recommend one side for this code.

## What is an improvement

Keep an item only when each of these is true:

1. You can name a **concrete failure**: a wrong value that the code can make,
   a fault that the gate does not see, or a likely change that costs too much.
2. You have **evidence**: a file and a line that you opened in this review.
3. The gain is larger than the change, also for a team of a few people.

**Leave out nitpicks:** names, format, comments, the length of a function,
one missing test of an edge, a rule of style, and a pattern for its own sake.

Try to prove each item wrong before you keep it. Look for the test, the record
or the caller that answers it. For a fault that you can show, show it: run a
small example outside the repository.

Give **at most 5 items**, for the domain and the tests together. Fewer is
better than a weak one. "Nothing is worth a change" is a correct answer. When
one cause is behind several items, report the cause.

## The answer

Start with one or two sentences: the state of the domain and of the tests.
Then give the items, with the largest gain first:

> **1. <The change, in one sentence>**
> - **Problem:** what is wrong today, with `file:line`.
> - **What can fail:** the concrete case.
> - **Change:** the smallest change that removes it, with a type or a
>   signature of a few lines when it helps.
> - **View:** Wlaschin, Khorikov, or both, and the idea in a few words.
> - **Cost:** small, medium or large, and the modules that it touches.
> - **Behavior:** "no change", or each specification sentence or recorded
>   case that changes. New behavior needs a brief.

Then write one line for each strong candidate that you rejected, with the
reason, so that the person can disagree. At most three lines.

Give the ideas of the two authors, and do not write quotes in their names.
Write in Simplified Technical English, as AGENTS.md asks.

## Stop

Stop and ask one question: "Which of these do we do?" Change nothing before
the answer. Then:

- A change of the structure only: a branch, with the skill `gleam`. The
  architect approves the merge.
- New or changed behavior: a brief, with the skill emrys-brief.
- An item for later: `node app/bin/emrys.mjs finding new <name>`.
- A rule that must stay true for new code: a change of the skill `gleam`.
