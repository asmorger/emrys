# 0001. The instructions for an agent are an option of emrys help, and not a command of their own

Status: accepted
Date: 2026-12-10
Level: feature
Feature: usage
Superseded by:

## Decision or non-goal
An agent reads its instructions with `emrys help --agent`. emrys has no
command such as `emrys agent` for them, and the instructions are not a
file that emrys ships.

## Reason
Brief help-for-agents, accepted in a fast-forward by Andrew Morger,
2026-12-10, from the finding `an-agent-guesses-the-commands-and-json`:
an agent in a repository of a user guessed the commands. `help` is the
word that each refusal of emrys already names, so an agent that guessed
wrong one time is one word from its instructions. The text comes from
the installed emrys, so it has the commands of that version. Rejected: a
new command (one more word to guess, and to keep free of a later
command); a file of instructions in the package of npm (the package is
one file, client record 0002); `llms.txt` on the documentation site
alone (an agent in a terminal does not read a site before it types a
command).

## Consequences
`--agent` is given alone, as `--json` is: `emrys help brief --agent` is
refused. A later text for an agent, for example on one command, is a new
form of `help`, and not a new command. The site can show the text, from
the command, and must not copy it.
