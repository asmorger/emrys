# Finding: the gate of the architecture read the text of a string as an import

Date: 2026-12-13
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the brief add-a-known-stack, skill emrys-implement
About: test tool
Status: open

## What happened
The new module `app/src/emrys/template_texts.gleam` holds the files of the
templates of a stack as strings (engine record 0039). The dream_test
template has Gleam files, with lines such as `import dream_test/runner`.
`node tools/architecture/check.mjs` read each line that starts with
`import` in the file, also inside a string, and failed:

    FAIL  app/src/emrys/template_texts.gleam imports dream_test/runner, which the model does not list in "uses" of emrys.core.

The core does not import dream_test.

## What you expected
The gate compares only the imports of the code with the model.

## What you did then
Corrected the gate: `tools/architecture/check.mjs` now removes the strings
and the comments of a Gleam file, and keeps its lines, before it reads the
imports. The gate then passed, and still finds a real import.

## Proposed change to the design
none
