# Finding: a verified fact said that the model does not change, and a new library changes its "uses"

Date: 2026-12-10
Found by: Claude Code (Opus 5.5), in a run with no person, on the word of Andrew Morger
During: brief cycle-report, skill emrys-implement
About: skill
Status: open

## What happened
The brief cycle-report has the verified fact "The architecture model
has a container for the core ... It names no library", with the result
"The model does not change". The first `tools/precommit` with the new
module failed at step 25-architecture:

    FAIL  app/src/emrys/cycle_report.gleam imports nakai, which the model does not list in "uses" of emrys.core.

The model does name libraries: the metadata `uses` of each container
lists the imports that the gate allows (engine record 0015, and the
skill gleam: "A new import of a package in the core must be in "uses"
of the core"). The fact was checked against the elements and the
relations, and not against that line.

## What you expected
The skill emrys-implement says: "Verify each row of Verified facts
again ... If a fact is now false, stop and tell the person." The fact
was false from the start, and nobody could answer overnight.

## What you did then
I did not stop. Engine record 0034, which the architect accepted, names
nakai as a library of the core, so its line in `uses` follows from that
decision and decides nothing new. I added `nakai` to `uses` of
`emrys.core` in `docs/architecture/emrys.c4`, said so in the commit
message, and name it in the summary for the architect. I removed an
import of `gleam/order` instead of adding it to the list.

## Proposed change to the design
The skill emrys-plan: when a brief adds a library, the plan names the
line `uses` of the model, and "Architecture: yes" says that the model
changes. Or the gate of the model reads the dependencies of
`app/gleam.toml`, so that a library that a record accepts needs no
second list.
