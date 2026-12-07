# Discovery: how emrys can pair with beads

Expires: when each item below has a brief, a record, a finding, or is
dropped. This note is not a requirement. A person decides each item.

Asked by Andrew Morger, 2026-12-07: beads (`bd`,
https://beads.gascity.com/) has made agents faster for him. Can it pair
with emrys, so that emrys scales to large systems and the work stays
safe?

Written by Claude Code (Opus 5.5), from the documentation of beads 1.3.4
and from this repository on 2026-12-07. Nothing here was tried. A
read-only helper read these pages of beads.gascity.com: the
introduction, `llms.txt`, `core-concepts`, `cli-reference`,
`integrations/claude-code` and `core-concepts/sync-concepts`. It did not
read the pages of molecules, formulas, multi-agent coordination or
federation, or the README of the repository of beads.

## The answer in one paragraph

emrys and beads work at two levels. emrys keeps the decisions: what we
build, in which order, why, and who approved it. beads keeps the work
between the decisions: the next task of an agent, what it claimed, and
what it found. AGENTS.md says "agents do the work between the
decisions", and emrys has no place for that work today. beads can be
that place. It helps the speed of the work inside a brief that a person
approved. It does not help the limits of emrys in
`scale-to-a-large-codebase.md`, which are limits of one map, one
context and one gate.

## What beads is (verified 2026-12-07, from the documentation)

| Fact | Detail |
| --- | --- |
| A bead is an issue, with a hash id | `bd-a1b2`. Types `bug`, `task`, `feature`, `epic`, `chore`. Priority `0` to `4`. Status `open`, `in_progress`, `closed` |
| Dependencies | `blocks` and `parent-child` change what is ready. `discovered-from` and `related` do not |
| The next work | `bd ready` gives the open beads with no open blocker. `--claim` takes one |
| Storage | A Dolt database in `.beads/`, ignored by git. It syncs with `bd dolt push` and `bd dolt pull`, through the git ref `refs/dolt/data`, and not through the branches of the code |
| Many agents | Claims with a lease: `bd update --claim`, `bd heartbeat`, `bd reclaim`, `bd unclaim`, `bd assign`, `bd merge-slot`. A server mode for many writers at one time |
| Agents | `bd setup claude` adds a SessionStart hook with `bd prime`. Each command has `--json` |
| Other features | Memories (`bd remember`, `bd recall`), gates that wait for a person or a pull request (`bd gate`), templates of work (formulas, molecules, wisps), decay of old beads (`bd gc`, `bd compact`) |
| Maturity | Version 1.3.4. The documentation has schema migrations and many pages of recovery |

## Where they pair well

| # | What | Why |
| --- | --- | --- |
| 1 | The pending specifications of a brief become beads | At `specified`, `emrys feature pending <feature>` lists the stubs. Each stub is one bead, a child of one epic for the brief. A bead closes when its specification passes. The list is in emrys, so no fact is copied |
| 2 | beads is the home of the work outside the briefs | AGENTS.md puts defects and engineering hygiene outside the brief process. Item 8 of `scale-to-a-large-codebase.md` says that work across features has no route. beads gives that work a place, with no new kind of work in emrys |
| 3 | `discovered-from` separates two kinds of discovery | An agent that finds a fault of the code makes a bead with `--deps discovered-from:<id>`. An agent that finds a fault of the process makes a finding, as today |
| 4 | More agents on one brief | Item 6 of `scale-to-a-large-codebase.md`: one brief in work for each feature makes large features slow. The claims of beads let several agents implement one approved brief and not take the same task |
| 5 | emrys already links to a tracker | `REQUIRE_TICKET` links a brief to a ticket `AB#<number>`, and engine record 0009 puts the test adapters in the settings as commands. A tracker adapter in `tools/settings.env` follows the same form. emrys does not depend on beads, and beads is one adapter |

## Where they disagree

| # | What | Why | Where |
| --- | --- | --- | --- |
| 1 | The rule "No orchestration" | AGENTS.md says: do not start a second agent to do work. The claims of beads are made for many agents. To use beads for scale, this rule changes. That is a decision of the Product Owner, and it needs a record | `AGENTS.md`, Rules |
| 2 | One home for each fact | The memories of beads and the description of a bead are a second home for reasons and behavior, and no gate checks them. A bead links its brief and its specification, and does not repeat them. The memories of beads do not keep a decision | `AGENTS.md`, Rules |
| 3 | Two answers to "what is next" | `emrys map next` gives the brief, and `bd ready` gives the task inside a brief that has started. The order of the map is not copied into beads as `blocks` ("Order is in the map") | `app/src/emrys/map_next.gleam` |
| 4 | The state of beads is not reviewed | It is in Dolt, outside the branches and the pull requests, and `tools/precommit` does not read it. That is correct for the state of a task. A status of a brief never follows a bead, and a gate of beads does not replace a decision of a person | `app/src/emrys/brief_advance.gleam` |
| 5 | A heavy dependency | beads needs Dolt, and it is young. emrys and `emrys ready` work with no beads | Engine record 0011 |

## What beads does not change

From the table of `scale-to-a-large-codebase.md`: the context still
grows with the age of the repository (item 1), nothing leads from a
feature to its code (item 2), the roles are for one team (item 3), the
gate needs a fast full run (item 4), and a codebase that exists cannot
enter the map (item 7).

## Possible steps

A proposal, in an order. A person decides each one.

1. **Try beads by convention, with no code in emrys.** In one brief,
   make the pending specifications into beads by hand, under one epic
   with the name of the brief. Record a finding for each step where
   emrys or beads is in the way.
2. **A record for more than one agent on one brief** (disagreement 1).
   It says when a second agent can work, which work it can take, and
   that each agent still runs `tools/precommit`.
3. **A tracker adapter in the settings** (pair 5). At `specified`,
   `emrys brief advance` asks the adapter to make the epic and its
   children. `emrys brief close` stops while the epic has an open
   child. With no adapter, emrys works as today. Done by the brief
   trackers-of-a-brief (engine record 0029), with more than one tracker
   for each brief, and in another form: emrys asks each adapter `check`
   and `done` about the link of the brief, and creates nothing.
4. **A rule for the work outside the briefs** (pair 2). Defects and
   work across features go to beads, and a person decides when one
   becomes a brief.
