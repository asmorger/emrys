# 0044. emrys owns a section of AGENTS.md, between two marks, and no other line of the file

Status: accepted
Date: 2026-12-14
Level: engine
Superseded by:

## Decision or non-goal
emrys owns the lines of `AGENTS.md` from the line `<!-- emrys:start -->`
to the line `<!-- emrys:end -->`, and `emrys agents sync` writes them
again from a constant of the core. emrys reads and writes no line outside
the two marks, with one exception: a file that is exactly the text that
an older `emrys init` wrote is written again with the marks. The text of
the section has one home, the tool `tools/starting-files`, and `emrys
init` writes the same section into a new file. This record adds to
engine record 0030, and replaces one sentence of feature record
init/0001: "emrys never changes an `AGENTS.md` that exists".

## Reason
The brief a-section-of-agents-md-that-emrys-owns, Andrew Morger,
2026-12-13: "emrys should own it", and "perhaps we fence a section of the
agents.md so we know what we can safely replace", as the package
usage_rules of Elixir does for its managed text. An upgrade did not reach
the `AGENTS.md` of the repositories of a team (finding
`2026-12-12-an-upgrade-does-not-reach-agents-md`). Two marks say which
lines emrys wrote, so that it can replace them and prove that it changed
no other line. A mark is an HTML comment: a person who reads the rendered
file does not see it, and an agent that reads the text does. Rejected:
- A whole file that emrys owns: a team writes its own instructions in
  `AGENTS.md`.
- A second file that `AGENTS.md` links: not each harness follows a link
  from its instructions file.
- A search for the two sentences with no marks: a team can change a
  word, and emrys then does not know which lines are its own.

## Consequences
A team upgrades the section with one command, and its own text is safe
outside the marks. A change that a person makes between the marks is
lost at the next sync: a line inside the section says so. A file with
one mark, or with two sections, is a fault that a person corrects:
emrys does not guess. A later brief can put more text into the section;
feature record init/0001 still says why it holds no copy of the commands.
