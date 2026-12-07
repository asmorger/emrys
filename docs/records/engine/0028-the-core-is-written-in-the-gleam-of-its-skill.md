# 0028. The core keeps its domain in types, decides before it acts, and the skill gleam says how

Status: accepted
Date: 2026-12-07
Level: engine
Superseded by:

## Decision or non-goal
The Gleam of the core keeps the domain in types: a closed set is a custom
type and not a text, none is `Option` and not "", a document that is read
more than once is parsed once into an opaque value, and a fault is a value
whose words one function writes. A command decides in pure functions, and
then acts through `Files`; only the module `git` asks git, and only the
module `report` writes the marks of a line. `.claude/skills/gleam/SKILL.md`
says how, and a unit test keeps the two "only" rules.

## Reason
Andrew Morger, as architect, 2026-12-06 and 2026-12-07, accepted this in
advance for the branch `refactor/domain-model`, after a review from the
views of Scott Wlaschin and Vladimir Khorikov. Before it, the same words
("none", "", "<yes", "ok    ") were compared or written in many modules,
each in its own way, and a decision could be tested only through a fake
git. Ten records for ten steps were rejected for one: a type that the
compiler keeps is its own record, and the skill is the one home of the
how. These alternatives were rejected, and stay rejected:
- A map or a brief that has faults is not refused: the commands read it
  and show the faults. A value that the file does not allow stays a case
  of its own, as `Horizon.Other`.
- The id of a feature stays text: it is the word of each command and
  file. Only the id of an area is a type, to keep the two ids apart.
- A status is a name in the value of a kind, not a case of a type, so
  that a second kind of work needs no new code (engine record 0006). Only
  `kind` gives a `Move`, and only a move writes a status.
- The rules of a kind still give text, and the steps of a kind too
  (engine record 0008): a type for each of them was rejected for its size.
- `Files` keeps its one function for git (engine record 0010). The
  intents are functions of the core above it, and not of `Files`.
- `brief advance` does not plan all its actions before the first one: a
  check reads the text after it is written, and a failed commit writes the
  old text back.

## Consequences
A new value of a closed set is a new case, and the compiler names each
place that must handle it. A rule is tested by its value, and its words
by a recorded case. A change of how the Gleam is written is a change of
the skill, which the architect reviews, and not a new record. A feature of
the map with the id "none" has no briefs, because "none" always means
maintenance. A brief name is still not limited to `docs/briefs`: that is
new behavior, for the Product Owner.
