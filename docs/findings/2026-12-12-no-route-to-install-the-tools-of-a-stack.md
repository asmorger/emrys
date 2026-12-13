# Finding: emrys gives no route to install the tools of a stack

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: command
Status: open

## What happened
Several people of the team could not install .NET and Playwright
correctly. Their specifications need these tools. emrys did not help:
`emrys ready` runs the gate and the adapters, and for a fault it says
only "<command> fails. Run it and correct the faults."
(`app/src/emrys/ready.gleam`, function `gate`). Engine record 0011
says that emrys checks no tool of a stack. The settings name the
commands of each stack (`<STACK>_ADAPTER`, `GATE`), but no command to
install its tools.

## What you expected
Andrew Morger, 2026-12-11: an extension of the idea of a stack. Each
stack names its install command in the settings. `emrys ready` shows
it, and a later step runs it.

## What you did then
Nothing in the code.

## Proposed change to the design
- A setting for each stack, for example `<STACK>_INSTALL`, with the same
  rules as an adapter (engine record 0009). It is the command that
  installs or restores the tools of the stack, for example the .NET
  tools and the Playwright browsers.
- `emrys ready` names that command when the adapter or the gate of the
  stack fails.
- Later, a command that runs it on the word of a person. The name
  `emrys install` is taken: it installs the skills.
- This amends engine record 0011. emrys still knows no tool. It runs a
  command that the team names.
- See the findings `each-repository-writes-the-same-adapter` (a
  template of a stack can bring its install command) and
  `ready-runs-the-gate-for-a-product-owner` (a Product Owner skips it).
