# Finding: the gate passes when specs/manifest.toml still locks the old version of emrys

Date: 2026-12-07
Found by: Claude Code (Opus 5.5)
During: the release v0.4.0, after brief harness-plugins
About: test tool
Status: done

## What happened
The version commit of 0.4.0 changed `app/gleam.toml`, `cli.version` and
`usage_test.gleam`, and not `specs/manifest.toml`, which still locked
`emrys` at 0.3.0. `tools/premerge` passed on this computer, and
`tools/publish --release v0.4.0` published. The workflow "Documentation
site" of the public repository then failed two times, at the publish of
v0.4.0 and at the next publish: in a fresh checkout, `gleam test` stops
with "emrys is specified with the requirement `== 0.4.0`, but it is locked
to 0.3.0", so the adapter says "the specifications did not run", and the
reference pages cannot be generated. The site stayed at the publish
before 0.4.0. The workflow Release does not run the specifications, so
npm and the GitHub release were not touched.

## What you expected
That `tools/premerge` fails on what a fresh checkout cannot run. On this
computer the build folder of `specs/` already had the packages, and gleam
did not resolve them again.

## What you did then
Reproduced the failure in a fresh clone of the public repository,
changed the line of `emrys` in `specs/manifest.toml` to 0.4.0, as the
version commit of 0.3.0 did, and checked that the adapter and
`npm run site:build` pass in that clone.

On 2026-12-13, on the word of Andrew Morger: the step
`tools/precommit.d/15-specs-manifest` fails when `specs/manifest.toml`
locks emrys at another version than `app/gleam.toml`, names both, and
names the repair, `(cd specs && gleam deps update emrys)`. It runs before
each build, so a cache of this computer cannot hide the old lock.

## Proposed change to the design
A step of `tools/precommit` fails when the version of `emrys` in
`specs/manifest.toml` is not the version of `app/gleam.toml`, and names
both. Or `tools/publish --release` runs the gate in a fresh clone. The
first is smaller.
