# 0002. A release carries one file that esbuild bundles from the Node build

Status: accepted
Date: 2026-12-06
Level: client
Superseded by:

## Decision or non-goal
Each release of emrys carries one asset, `emrys-v<version>.mjs`: the Node
build, bundled into one file by esbuild, a dependency for development only,
pinned in `package.json`. One script, `tools/bundle <tag>`, builds it, for
the gate and for the workflow Release. The workflow runs the file on Linux
and on Windows with Node 22 and no Gleam, and makes the release only after
that passes.

## Reason
Andrew Morger, 2026-12-05: "One .mjs file", and "Yes, smoke-test it". Most
people who will use emrys have Node and no Gleam (engine record 0002). The
command for Node imports the Gleam build, so today a person must build from
source. esbuild made one file of 395 KB in 18 ms, with the same text as the
source build (brief release-bundle, "Verified facts"), and the site already
uses it through vite. Alternatives that were rejected: an archive of the
`build/` folder (a person must unpack it and keep its layout), a standalone
executable (a non-goal of the brief), and an npm package (the next brief).

## Consequences
A person downloads one file and runs it with Node. The release job depends
on the test job, so a failed build or test makes no release, and the tag
stays. The specifications of the command line can run the bundle, built by
the same script. What happens on GitHub (the asset, the notes, no release
after a failure) has no specification: the first release checks it. A
failed upload of the asset can leave a draft release, which the publisher
deletes.
