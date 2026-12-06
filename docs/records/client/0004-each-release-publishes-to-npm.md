# 0004. Each release also publishes the release file to npm, as the package emrys

Status: accepted
Date: 2026-12-06
Level: client
Superseded by:

## Decision or non-goal
Each release publishes the release file of client record 0002 to npm, as
the package `emrys` with the command `emrys`, from the workflow Release
with trusted publishing: no npm token is kept. npm comes before the GitHub
release. The first version is published by hand, and then the trusted
publisher is set. This record adds to client record 0002.

## Reason
Andrew Morger, 2026-12-05: npm is where the documentation site will send
people, and the GitHub release is the first step. The same file keeps one
build: a package from it installed and ran with `npm install -g` and with
`npx`, with the same result as the file (brief npm-package, "Verified
facts"). Trusted publishing needs no secret to keep or rotate. The npm
docs do not say that a trusted publisher can be set before the package
exists. Alternatives that were rejected: a token in a secret of the
repository (a long-lived secret), and the GitHub release before npm (its
notes could name a version that npm does not have).

## Consequences
A person installs emrys with npm. A release needs the trusted publisher of
npmjs.com to match the public repository and the file of the workflow; a
mistake shows only at the publish, and stops the release before GitHub.
The job of npm passes when npm already has the version, so a failed run
can run again.
