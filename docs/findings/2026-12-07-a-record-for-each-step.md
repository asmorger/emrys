# Finding: an agent wrote an engine record for each step of a refactor

Date: 2026-12-07
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the architect change `refactor/domain-model`, no brief
About: guidance
Status: done

## What happened
The plan of the refactor gave each step an engine record, and the agent
wrote ten (0028 to 0037) in two days. Most of them said what a new type
of the code says: the compiler already keeps it. Andrew Morger found them
too many for their worth.

## What you expected
A record keeps a reason that the code cannot keep: an alternative that
was rejected, a port or a gate that changes, a decision that a later
person could reverse without knowing its cost. AGENTS.md and the skills
say when a brief needs a record ("Architecture: yes"), and not when a
change of the code by the architect needs one, nor how large one is.

## What you did then
On the word of Andrew Morger, the ten records became one, engine record
0028, with the rejected alternatives. How the Gleam is written moved to
a skill of this repository, `.claude/skills/gleam/SKILL.md`, and the two
"only" rules of the skill to `specs/test/unit/one_home_test.gleam`.
AGENTS.md names the skill.

## Proposed change to the design
A rule of how to write the code is a line of a skill of the repository,
checked by a test where it can be, and not a record. One record for one
change of the architect, with its rejected alternatives. The skill gleam
says this in its section "Do not".
