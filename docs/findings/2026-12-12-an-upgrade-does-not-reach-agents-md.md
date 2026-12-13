# Finding: an upgrade of emrys does not reach AGENTS.md, so the agents read the JavaScript of emrys

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: command
Status: done

## What happened
At the onsite, the agents of the repositories of the team read the
JavaScript of emrys to learn what a command does. The brief
`help-for-agents`, released in 0.7.0, gives `emrys help --agent`, and
`emrys init` writes an `AGENTS.md` that says to run it first. Andrew
Morger thinks that he upgraded to 0.7.0, but did not change
`AGENTS.md`. It is also possible that the team was still on 0.6.0.

An upgrade cannot reach `AGENTS.md` today:

- `emrys init` in a folder that has a map writes nothing: "it is a
  root already" (`app/src/emrys/init.gleam`, `IsARoot`).
- In a folder with an `AGENTS.md`, `init` keeps the file and only
  prints "Add this line to AGENTS.md: Before the first command of emrys,
  run \"emrys help --agent\"." (`agents_line`).
- No skill names `emrys help --agent`
  (`grep -l "help --agent" .agents/skills/*/SKILL.md` finds none).

## What you expected
After an upgrade, the agent of each repository learns the commands from
emrys, and not from its source.

## What you did then
Nothing in the code. First, confirm the version on the repositories of
the team. If an agent reads the source on 0.7.0 with the line in
`AGENTS.md`, write a new finding.

On 2026-12-12, the brief skills-speak-plainly added one sentence to each
of the seven skills: "Before your first command of emrys, run `emrys help
--agent` and read it." `emrys install` writes the skills again, so the
sentence reaches each repository at its next install, with no change to
`AGENTS.md`. The merge was approved by Andrew Morger on 2026-12-12. Not
done: `emrys ready` does not warn when `AGENTS.md` has no line on
`emrys help --agent` (a non-goal of the brief). The version on the
repositories of the team was not confirmed.

## Proposed change to the design
- Each skill tells the agent to run `emrys help --agent` before its
  first command. `emrys install` writes the skills again, so this
  reaches a repository at each upgrade.
- `emrys ready` warns when `AGENTS.md` does not have the line.
