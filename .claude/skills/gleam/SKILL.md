---
name: gleam
description: >
  How the Gleam of this repository is written: the domain in types, parse
  once, faults as values, decide then act, and the one home of git and of
  the marks of a line. Use before you write or change Gleam in app/src or
  specs/ of the emrys repository.
---

# The Gleam of emrys

User: a developer or an agent who changes the code of emrys. This skill is
for this repository only. It is not a skill of emrys, and `emrys install`
does not write it.

Engine record 0028 gives the reasons, and the alternatives that were
rejected. This skill says how. When a rule here is wrong, change this
skill, and the architect reviews the change. A new rule here needs no new
record, unless it rejects a real alternative or changes a port of the core.

## Before you start

- `app/` compiles to JavaScript, and it must also compile to Erlang
  (engine record 0002). Build both: `(cd app && gleam build --target
  javascript && gleam build --target erlang)`.
- `specs/` is a second project, on Erlang (engine record 0003).
- Run `gleam format src` in `app/` and `gleam format test` in `specs/`
  before `tools/precommit`. Its format step fails otherwise.
- When you pipe `tools/precommit` into `tail`, use `set -o pipefail`, or a
  failure looks like a pass.
- A new import of a package in the core must be in "uses" of the core in
  `docs/architecture/emrys.c4`. The gate of the architecture fails
  otherwise.

## The domain is in types

1. **No text for a closed set.** A horizon, the status of a record, the
   answer of a review trigger, the feature of a brief: each is a custom
   type with a case for each value (`Horizon`, `RecordStatus`, `Answer`,
   `FeatureRef`). Only the module that reads the text compares it with a
   word.
2. **No "" and no -1 for none.** Use `Option`. No owner is `None`, not "".
3. **No two booleans for one choice.** Use one type with a case for each
   form that exists, as `commands.Arity` has `One`, `MaybeOne` and `Any`.
4. **No free number where the meaning is fixed.** A refusal has the exit
   code 2 by its case (`cli.exit_code`), and not by a field.
5. **A value that the file does not allow stays a case of its own**, as
   `Horizon.Other(text)` and `AreaLimit.BadLimit(text)`. The commands read
   a map or a brief that has faults, and show the faults. Do not refuse to
   read it: that is new behavior.
6. **Two ids that can be swapped are two types.** `AreaId` is a type, so
   that it is never taken for the id of a feature.

Do not make a type that only moves a text around. The id of a feature
stays a `String`: it is the word of each command and file, and a type
would reach about twenty modules for no more safety. The rules of a kind
of work stay functions from a text to its faults (engine record 0006).

## Parse once

- A document that the core reads more than once is an opaque type, made
  only by its `parse`: `brief.Brief` (`brief.parse(path, text)`) and
  `settings.Settings` (`settings.parse` or `settings.read(files)`). Read
  its fields with its functions. Do not pass `#(path, text)`.
- The defaults of the settings are in `settings`, and only there.
- The text of the document stays the one home of the fact. A module that
  writes a document writes its text, and reads it again into a value.

## Only the kind knows the statuses

- The order of the statuses and the move from one to the next are asked of
  `kind`: `first`, `last`, `after`, `faults_at`, and the opaque `Move`.
- Only `kind.written(move, text)` writes a status into a brief. A writer
  cannot write a status that the kind did not allow.
- A question about the order that needs no map and no settings uses
  `feature_work.shape()`.
- The status is a name in the value of the kind, not a case of a type:
  a second kind of work must need no new code (engine record 0006).

## Faults are values

- A check gives values (`MapFault`, `RecordFault`, `kind.Stop`). One
  function of the module, `describe_fault`, writes the words that a
  person reads.
- A unit test checks a rule by its value. A recorded case in
  `specs/fixtures` checks the words.

## Decide, then act

- A decision is a pure function of what was read: it takes values and
  gives a value, with no `Files`. See `brief_advance.route`,
  `plan_branch` and `implementation_actions`.
- A small runner does the actions through `Files`, at the end. Keep the
  order of a check after a write when the check reads what was written.
- `Files` is the one port of the core to the world (engine records 0007
  and 0010). The edge gives the real one; `specs/test/support/files.gleam`
  gives the fakes. Do not add a function to `Files` for one action.

## One home for git and for the marks

- **git:** only the module `git` calls `files.git`. Ask by intent:
  `git.branch_exists`, `git.is_clean`, `git.commit_all`, `git.merge`. A
  new question of git is a new function there.
- **A line that a command says** is a `report.Said`: `Done`, `Failed`,
  `Warned`, `Stopped`, `Noted`, `Kept`, `Skipped`, `ToDo`, `Field` or
  `Text`. Only `report.render` writes the marks "ok", "FAIL", "warn",
  "stop", "note", "kept", "skip", "todo". A command gives `Said` values,
  and `cli` renders them.
- The unit test `specs/test/unit/one_home_test.gleam` fails when a module
  breaks one of these two rules.

## Tests

- A new rule of a type gets a unit test in `specs/test/unit`, by value.
- Do not change a file of `specs/test/core`, `specs/test/command` or
  `specs/fixtures` in a refactor, except the code that a changed type
  needs. A changed sentence or recorded case is a change of behavior: list
  it for the Product Owner.

## Do not

- Do not compare a text of the domain outside the module that reads it.
- Do not write a mark of a line, or a word of git, outside `report` and
  `git`.
- Do not write a new engine record for a type that the compiler now
  keeps. The type is its record. Write it in the commit message.
