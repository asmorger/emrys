# 0001. emrys has no Homebrew formula and no container image

Status: accepted
Date: 2026-12-12
Level: feature
Feature: packaging
Superseded by:

## Decision or non-goal
A non-goal: emrys is not installed with a Homebrew formula, and is not
published as a container image. A person with no Node installs a program of
the release with `install.sh` or `install.ps1` (client record 0007).

## Reason
Andrew Morger, 2026-12-12, a non-goal of the brief install-without-node,
from the finding `po-macs-have-no-node`. The Product Owners of the teams
must install emrys with no developer tools. Homebrew needs the command line
tools of Xcode, which a Product Owner does not have and should not need
(confirmed by Andrew Morger in the finding). A container image needs Apple's
`container` tool or Docker Desktop, itself a large install. It also needs a
mount of the repository, the git identity of the person, and a wrapper on the
path, so the problem of the path comes back.

## Consequences
A person who has Homebrew uses the install script, the same as a person with
no Homebrew. A later brief that proposes a formula or an image must show that
a Product Owner can install it with no developer tools. Otherwise it is a
second install for developers only.
