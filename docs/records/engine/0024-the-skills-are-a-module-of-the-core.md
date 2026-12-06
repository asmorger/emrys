# 0024. The skills are a generated module of the core, and the person answers through Files

Status: accepted
Date: 2026-12-06
Level: engine
Superseded by:

## Decision or non-goal
The text of each skill is a constant of a Gleam module of the core,
`app/src/emrys/skill_texts.gleam`, that `node tools/skills` writes from
`.agents/skills/emrys-<name>/SKILL.md`. A unit test fails when the module
and the files differ. The type `Files` gets four functions for `emrys
install`: `home` and `here` (the absolute folders of the person and of the
current folder), `terminal` (a person can answer), and `ask` (a question,
and the answer or an error at the end of input).

## Reason
Andrew Morger, 2026-12-06: `emrys install` writes the skills from the
package of npm, which is one file (client record 0002), with no folder of
skills next to it. A module of the core compiles to JavaScript and to
Erlang (record 0002), and runs the same from the source build and the
bundle. The files `SKILL.md` stay the one home of the text: the module is
a copy that a test checks. Alternatives that were rejected: a text import
of esbuild (only the bundle has it, not the source build or Erlang), and
a folder of skills in the package (a second file to ship and to find at
run time). The questions go through `Files`, as the date and the writes do
(record 0007), so that a test gives the answers and no core test waits for
a person.

## Consequences
A change of a skill is two steps: the file, then `node tools/skills`; the
test names the step when it is missing. The core decides each question,
answer and write of `emrys install`, and the specifications of the engine
cover them with given answers. Each `Files` of the edge and of the tests
gives the four functions.
