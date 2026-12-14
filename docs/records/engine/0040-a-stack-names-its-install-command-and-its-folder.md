# 0040. A stack names its install command and the folder where its commands start

Status: accepted
Date: 2026-12-13
Level: engine
Superseded by:

## Decision or non-goal
Each stack can give two more settings. `<NAME>_INSTALL` is the command that installs
the tools of the stack, with the rules of an adapter (engine record 0009). `<NAME>_ROOT`
is the folder, from the repository root, where emrys starts the adapter and the install
command of the stack; with no value, the repository root. `emrys stack install <name>`
runs the install command on the word of a person, and `emrys ready` names it when the
adapter or the gate fails. emrys says when the first word of a command is not a program
of the computer. This record amends engine records 0009 and 0011.

## Reason
The finding `no-route-to-install-the-tools-of-a-stack`: people of a team could not
install .NET and Playwright, and `emrys ready` only said that a command fails. Andrew
Morger, 2026-12-11: "an extension of the idea of a stack". Andrew Morger, 2026-12-13,
the brief add-a-known-stack: the feature stack-install folds into stack-templates.
`gleam run` has no option for a folder, and stops outside the folder of its project
(checked on 2026-12-13), so an adapter in Gleam must start in the folder of the
specification project. Rejected:
- A Gleam adapter that a launcher in another language starts: the stack then needs a
  second runtime.
- emrys runs the install command in `emrys ready`: an install changes the computer, and
  a person decides it.
- The name `emrys install` for the new command: it installs the skills.

## Consequences
emrys still knows no tool: it runs the command that the team names, and does not guess
one. A stack with no install command gets a line that names the setting. A team with a
specification project in a folder starts its adapter there, in any language. A
command of a stack still cannot have a space in a word, and cannot use `&&`: a
template asks its own adapter to do two steps.
