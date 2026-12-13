# Finding: Part 2 found the feature built, after the Product Owner had written all of Part 1

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: skill
Status: open

## What happened
The team could not find a feature of their large project that was small
enough for a first brief. They chose a feature of a prototype of the
front end. The prototype was not built with emrys, so it had no
specifications, and the map did not show the feature as built. The
Product Owner wrote Part 1, which took a long time while they learned
the process. Then Part 2, with the skill emrys-plan, read the code and
found that the feature was 100% built.

No step before Part 2 can find this. emrys-brief says "You do not plan
the solution, and you do not read the code". Its context is the map,
the specifications and the records (steps 1 and 4). emrys-discover, in
step 2, looks only in the map. When the code has a feature that has no
specification, the map and the specifications cannot show it.

The note `docs/discovery/scale-to-a-large-codebase.md`, item 7, says
the same from the other side: "A codebase that exists cannot enter the
map".

## What you expected
The team learns that the feature exists before the Product Owner spends
time on Part 1.

## What you did then
Nothing in emrys.

## Proposed change to the design
Andrew Morger, 2026-12-11: it is not known yet whether this is a fault
of the ideas of emrys, or only a result of adding emrys to a codebase
that exists. Both are possible changes:

1. A check of existence before Part 1. When the feature has no
   specification, emrys-brief, or emrys-discover, makes one read-only
   search of the code for the outcome before the draft. It tells the
   Product Owner "this can exist already, in <place>". This is not a
   plan. It changes the rule "you do not read the code", whose purpose
   is to keep the solution out of Part 1.
2. A route to start emrys on a codebase that exists: a state of a
   feature that says "built, with no specification yet". A team then
   maps what exists before its first brief.

See also the finding `no-mark-on-work-done-outside-emrys`: work done
outside emrys gives the same gap later.
