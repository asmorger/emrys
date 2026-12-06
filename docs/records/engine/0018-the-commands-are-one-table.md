# 0018. The commands are one table in the core, and a parser of emrys reads it

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
The commands of emrys are one value in the core: for each command, its
words, its arguments and the values that they accept, its options, its
description, its examples, and its exit codes. One parser in the core,
written for emrys, reads the table. The list of `emrys help`, the help
of one command or group, each "Use:" refusal, the name of the nearest
command, and the OpenCLI document of `emrys help --json` all come from
the table. The document is written with gleam_json; it follows the draft
of spectreconsole/open-cli, and a copy of its schema.json at one commit
is kept in the repository. This record adds to engine records 0004 and
0017.

## Reason
Andrew Morger, 2026-12-03, approved the steps "one table of commands",
"the help forms that agents try", and "an export that a program can
read". Before, each form was written in three places: the list in
`usage()`, the patterns of `run`, and the "Use:" texts, some in other
modules. A fourth copy, for the JSON, would drift. Record 0004 says to
look for a Gleam library first. Rejected:
- glint 1.3.0: its tree of commands is opaque, so the document would
  need a second list; a flag value must be written `--by=value`, which
  breaks `--by <person>` of AGENTS.md and the skills; its errors go to
  standard output with exit code 1, not 2; no `-h`, no `help <command>`,
  no nearest command; accepted values only for flags.
- clip: accepts `--name value` and `-h`, but it builds a parser from
  functions, and its README shows no way to read the commands as data.
- The patterns that exist, with a separate table for the help: two
  homes for each form.
gleam_json 3.1.0 builds for JavaScript and Erlang (OTP 29 here) and
gives the same text on both (checked in a scratch project, 2026-12-03).
Three specifications are named "OpenCLI": opencli.org (spectreconsole,
draft 0.1, a JSON schema, the most users), opencli.dev (bcdxn, a document
written first and code generated from it) and openclispec.org (one
author, no change since 2025-10). The first fits a description exported
from a tool that exists.

## Consequences
A new command is one row of the table, and the help, the refusals and
the document follow. `--help` and `-h` are reserved in each command. The
parser is code of emrys, with its tests in `specs/test/unit`. The core
may import `gleam/json`: the model allows it (`uses` of the core). The
schema of OpenCLI can change while it is a draft; the copy is updated
by a person, and the test that validates the document runs ajv (a
development dependency in package.json) with the copy. The schema at
commit 2118553 has a pattern for an e-mail address that ajv refuses in
its default unicode mode, so the check turns that mode off. The layout
of `emrys help` does not change, so the gate of record 0017 reads it as
before.
