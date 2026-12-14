# Finding: the build of the documentation site runs all tests again for each feature page

Date: 2026-12-14
Found by: Claude Code (Fable 5.2), on a question of Andrew Morger
During: after the brief rules-of-the-process-in-the-section-of-agents-md, at `tools/premerge`
About: test tool
Status: done

## What happened
`tools/premerge` took about six minutes. Measured on one computer:
the seven steps before the tests 4 s, `gleam test` 11 s, `node
tools/site/generate.mjs` 330 s, `vitepress build site` 3 s. The
generator runs `emrys spec list <id>` for each of the 36 features of the
map. Each run asks the two test adapters, and each adapter builds the
release file and runs the tests of its suite: about 9 s for one feature.
The time grows with each feature that enters the map.

## What you expected
That the build of the site runs the tests one time. The gate already ran
them in the step before.

## What you did then
Changed two files of the foundation, on the word of Andrew Morger as
architect ("fix the gate speed"):
- `tools/adapters/emrys.mjs` reads the variable `EMRYS_ADAPTER_REPORT`,
  a path from the root, as it reads "--report": for the questions
  "results" and "render" it reads that report and runs nothing.
- `tools/site/generate.mjs` builds the release file and runs the tests
  one time, writes their report to `build/site-tests.json`, which git
  ignores, and sets the variable for each `emrys spec list`.
The generator then takes 26 s, and each generated page is the same as
before, byte for byte (`diff -r` of `site/reference`).

## Proposed change to the design
None for emrys. A team with many features meets the same cost when it
makes a page for each feature: `emrys spec list` has no form for all
features in one run of the adapters. That is a possible feature of the
map, and the Product Owner decides it.
