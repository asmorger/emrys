# Finding: a port with a known inventory needs fewer decisions of a person

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: foundation, before the first brief
About: rule
Status: done

## What happened
The person has all roles and asked for small, incremental briefs, with
the work as agentic as possible. They answer questions with no clear
recommendation and decide architecture. The rules ask for their word at
five points of each brief: proposed, accepted, specified, the approval
of the implementation, and shipped. `AGENTS.md` says that an agent never
decides these, and the Brief skill says that each expected result is
theirs.

## What you expected
A rule for work whose behavior is known already: the scripts.

## What you did then
Stopped before the first brief, and asked. Andrew Morger approved the
delegation on 2026-12-02. It is in `AGENTS.md`.

## Proposed change to the design
A delegation in `AGENTS.md`, for the port of the scripts only:

- The agent may decide proposed, accepted and specified, and approve and
  merge the implementation into the local main branch. The commit says
  "Claude Code, delegated by <person>" and not only the person.
- The source of each example is the output of the script, run now. The
  agent does not make up a result.
- The agent stops and asks for: a difference from the script with no
  clear recommendation, an architecture decision or a new dependency, a
  change to a gate, and the move of the process from a script to stet.
- The person still decides the order of the map, the status of a record,
  and shipped.
- Each brief, stub page and close is still written, one brief at a time,
  in the same steps.
