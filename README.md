# emrys

emrys is a command-line tool for a development process where agents type
and people approve. A Product Owner states the intent of a change in a
short brief; developers and agents make it into executable
specifications and then into code; and a person decides at each step.
emrys gives the commands for that process: what can start, what comes
next, which files to read, the checks, and the bookkeeping after each
decision.

emrys does not depend on a language or a test tool. A repository names
its stacks in `tools/settings.env`, and each stack has a test adapter: a
command that answers which specifications of a feature pass, and prints
their sentences (engine records 0009, 0011 and 0020).

## The state of this repository

emrys builds itself with its own process: the briefs, the records, the
feature map, the specifications and the gate of this repository are
the ones it checks. It is not packaged yet (the feature `packaging`),
and it has not run on Windows. It does not compare an API contract yet
(the feature `contract`).

| Path | What it is |
| --- | --- |
| `app/` | The tool: Gleam, compiled to JavaScript for Node. The core also compiles to Erlang. |
| `specs/` | The specifications and tests: Gleam files with `describe` and `it`, run with dream_test on Erlang, and the recorded cases in `specs/fixtures` |
| `tools/precommit`, `tools/precommit.d/` | The gate: one command, and its steps |
| `tools/adapters/` | The test adapter of this repository, for Gleam and dream_test |
| `tools/settings.env` | The settings that emrys reads |
| `AGENTS.md`, `.agents/skills/` | The instructions and the five skills for agents |
| `templates/` | The templates of a brief, a record and a finding |
| `site/` | The documentation site: VitePress, with written pages, and reference pages generated from emrys when it is built |
| `docs/` | The feature map, the briefs in work, the records of reasons, the findings, and the architecture model (`docs/architecture/`, LikeC4) |

## Requirements

To use the command: Node.js 22 or later.

To develop: Gleam 1.19 or later, Erlang/OTP 27 or later, Node.js and
`npm ci` (for the LikeC4 command line and VitePress), git, and bash
(for the gate).

## To start

```
npm ci
(cd app && gleam build --target javascript)
node app/bin/emrys.mjs
tools/precommit
node app/bin/emrys.mjs ready
node app/bin/emrys.mjs map next
```

To read the documentation site on your machine, run `npm run site:dev`
and open the address that it prints.

An agent reads `AGENTS.md` first.

## Licence

MIT. See `LICENSE`.
