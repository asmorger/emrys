# Finding: the release tests of the programs fail on the runners, and emrys is correct

Date: 2026-12-13
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the release v0.8.0, the first run of the jobs test-programs and test-windows-program of `.github/workflows/release.yml`
About: test tool
Status: open

## What happened
`tools/publish --release v0.8.0` pushed the tag. The workflow Release of
the public repository (run 49044749718) failed in two jobs, so it made no
release and published nothing to npm. The tag v0.8.0 stays.

- test-programs on ubuntu-24.04: install.sh said "~/.local/bin is on the
  path already", because the path of the runner has that folder. It
  wrote no start file. The next step starts a new shell with
  `PATH=/usr/bin:/bin`, and that shell said "emrys: command not found".
  The job on macOS was cancelled with it.
- test-windows-program: each command gave the correct output and exit
  code. The last one, `emrys install` with no terminal, exits with 2, as
  expected. Windows PowerShell under GitHub Actions then ends the step
  with exit code 1, and prints no error.

A temporary workflow on a branch of emrys-src (run 49045363260, then
deleted) showed both: each command of the Windows step, one by one, and
the install of the next item on Linux and macOS.

## What you expected
The jobs pass when emrys and install.sh are correct. These jobs ran for
the first time on a release: no run before the tag tested them.

## What you did then
Changed `.github/workflows/release.yml`: install.sh runs with the path of
a new shell (`env -i HOME=... PATH=/usr/bin:/bin`), and the Windows step
ends with `exit 0` after its last check. Both changes passed in the
temporary workflow. The tag v0.8.0 has the old workflow, so a run again
of that tag fails again.

## Proposed change to the design
Test the jobs of the release before a tag needs them: for example, a
`workflow_dispatch` of release.yml that runs the build and the tests and
skips npm and the release. A failed first run then costs no tag.
