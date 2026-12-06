# Finding: brief new accepts a feature that is not in the map

Date: 2026-12-03
Found by: Claude Code (Opus 5.5)
During: brief findings-in-docs, Brief skill, step 3
About: command
Status: done

## What happened
`emrys brief new findings-in-docs finding` answered "ok    created
docs/briefs/findings-in-docs.md" with "Feature: finding". The map has
no feature "finding": the findings belong to "notes". `emrys brief
check` gives the fault later (the recorded case all/brief-fault).

## What you expected
`brief new` refuses an id that is not in `docs/feature-map.yml`, with
the ids of the map, and writes no file.

## What you did then
Changed the line to "Feature: notes" by hand, before Part 1.

## Proposed change to the design
`emrys brief new <name> <feature>` checks the feature against the map,
as `brief check` does, and refuses with exit code 1.

## Why it is done
On the word of Andrew Morger (2026-12-03), as a defect: `emrys brief new
<name> <feature>` refuses an id that is not in `docs/feature-map.yml`
with "FAIL  Feature "<id>" is not in docs/feature-map.yml.", exit code
1, and writes no file, as `emrys record new` does. "none" and no feature
are still accepted. The specification "says that the feature "ghost" is
not in docs/feature-map.yml, with exit code 1, and does not write" states
it; it failed on the old code. The recorded cases feature-not-in-the-map
and feature-of-two-words are refusals now, and with-feature and
two-of-each-field have a map with the feature "a".
