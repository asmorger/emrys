# Finding: each repository writes the same adapter again

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: test tool
Status: open

## What happened
The team set up emrys on four repositories. For each one, an agent
wrote the adapter of each stack from nothing, and that took a long time.
The test tools are always the same few: Bobcat for the specifications
on .NET, Serenity/JS on JavaScript, and dream_test on Gleam (the adapter
of this repository, `tools/adapters/emrys.mjs`). The contract of an
adapter is in engine records 0009, 0020 and 0031. emrys ships no adapter
and no template of one. `emrys init` writes no adapter (engine record
0030).

## What you expected
A team that uses a known test tool starts from an adapter that works,
and that runs on each operating system of the team.

## What you did then
Nothing in the code.

## Proposed change to the design
- emrys ships templates of adapters for known stacks, first Bobcat,
  Serenity/JS and dream_test. A command writes one into a repository
  with the lines of its settings: the folder, the pattern of the
  specification files, the form of the feature id, the adapter, and the
  install command of the finding
  `no-route-to-install-the-tools-of-a-stack`.
- Each template runs on Windows, macOS and Linux. To decide in the
  record: the language of the templates. Node runs everywhere, but the
  finding `po-macs-have-no-node` moves away from Node. The runtime of
  the stack itself (`dotnet` for .NET) is on the computer of each
  developer of that stack already.
- Each template is tested against the contract, as the adapter of this
  repository is.
- An adapter is part of the technical foundation, which a person
  supplies (`AGENTS.md`, engine record 0011). A template does not
  change that. The architect decides to adopt it, and this needs a
  record of the architect.
