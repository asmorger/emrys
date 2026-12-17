# 0050. A release needs no runner of macOS

Status: accepted
Date: 2026-12-17
Level: engine
Superseded by:

## Decision or non-goal
A Mac of the team does the work of a release that needs macOS. Before its
first push, `tools/publish --release` runs `tools/release-macos`. That
script builds the two programs of macOS, installs and runs them, and
checks the templates on their samples. The programs go into a draft release.

The workflow builds the programs of Linux and Windows on Linux. It
publishes nothing when a program of macOS is missing, or does not hold the
bundle of the tag, byte for byte. npm waits for each job, as the release does.

The templates are checked on their samples at a release, and not at a push to
main.

This replaces the parts of engine record 0049 about macOS, about the order
of npm and the programs, and about the samples at a push to main. It also replaces the sentence of client
record 0007 that builds the programs of macOS on a runner.

## Reason
Andrew Morger, 2026-12-17: "can we remove the macOS runner requirements and
move to a signoff process?" GitHub cancels a job that gets no runner in 15
minutes. The release v0.12.1 started its jobs of macOS six times or more,
and no test of them had failed.

The idea is the local signoff of 37signals: the developer runs the checks,
and GitHub relies on the result. Here the programs are the proof, and not a
status of a commit. A status says only that a person ran the checks.

A fault of macOS now stops a release before its tag is public.

A release pushes main and a tag, and each one started the same six jobs of
the samples for the same commit.

Rejected alternatives:

- `gh signoff`. It permits the merge of a pull request, and the public
  repository has none.
- A Mac of the team as a runner. Engine record 0049 rejected it: the code of
  a stranger could run on that computer. Here the Mac only sends files.
- Signing the programs of macOS on Linux. Nobody has checked a tool for it.

## Consequences
A release needs a Mac with Apple silicon, Rosetta, Node 24, Gleam, Erlang,
.NET 10 and a login of `gh`. The Mac has more tools than the Mac of a new
person. The install test uses an empty home and a short path for that reason.

A person runs a program that was built on a computer of the team. The check
of the bundle does not prove the Node around it: `tools/programs` compares
that download with the checksums of nodejs.org.

The programs of macOS can have another patch version of Node 24 than the
other programs.

A publish with no release does not check the templates. A person can start
the workflow of the samples by hand (finding
`2026-12-13-the-samples-run-only-at-a-publish`).
