# 0049. A release waits for macOS only for its programs

Status: accepted
Date: 2026-12-17
Level: engine
Superseded by:

## Decision or non-goal
The package of npm waits for no job on macOS: it waits for the tests of the
release file, and for the samples of the templates on Linux and Windows. The
GitHub release also waits for the programs of client record 0007, which are
built and tested on macOS. The samples run on macOS only on a push to main.

This replaces the part of engine record 0039 that checks each template on
macOS before a release. The rest of that record stays.

## Reason
Andrew Morger, 2026-12-17: "do we need to run these on every release? This
'not having any macOS runners available' is terrible". GitHub cancels a job
that gets no runner. The release v0.11.0 needed a second run for that reason,
and v0.12.1 needed more than two. No test had failed. The same samples ran two
times for one commit, on the push to main and in the release.

The samples on Windows stay before a release. They stopped v0.12.0, which
could not write its settings there (finding
`2026-12-17-windows-refuses-a-write-at-the-root`).

Rejected alternatives:

- No samples before a release. The fault of v0.12.0 was then on npm.
- A computer of the team as a runner. The repository is public, and the code
  of a pull request from a stranger could run on that computer.
- The programs built on Linux. The macOS programs need a signature, and nobody
  has checked a tool that signs them there.

## Consequences
A fault of a template that only macOS shows does not stop a release. The run
on main shows it, and a person must look at that run.

npm can have a version before GitHub has its release. The scripts install.sh
and install.ps1 then still install the version before it. When a job of the
programs fails for a real reason, that version stays on npm with no release,
and the correction is a new version.
